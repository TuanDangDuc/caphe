import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../data/app_scope.dart';
import '../../../services/pricing_simulation_service.dart';
import '../../../services/weighing_calculator_service.dart';
import '../../../theme/app_theme.dart';
import '../../../ui/widgets/price_board.dart';
import '../../../ui/widgets/ui_kit.dart';
import '../../../utils/formatters.dart';
import '../../../utils/money.dart';
import '../../partner/data/partner_api_service.dart';
import '../../partner/models/advance_loan.dart';
import '../../partner/models/dealer.dart';
import '../data/transaction_repository.dart';
import '../models/closure_source.dart';
import '../models/price_settlement.dart';
import '../models/weighing_ticket.dart';

/// Chốt giá thật: chọn 1 đại lý, hiển thị tổng cà phê đang gửi (không trùng nguồn)
/// và tự trừ FIFO vào phiếu cân ký gửi + tồn kho đại lý khi lưu.
class RealPriceClosureScreen extends StatefulWidget {
  const RealPriceClosureScreen({super.key});

  @override
  State<RealPriceClosureScreen> createState() => _RealPriceClosureScreenState();
}

class _DealerBucket {
  _DealerBucket({
    required this.key,
    required this.name,
    this.dealerId,
    this.warehouseRemaining = 0,
  });

  final String key;
  final String name;
  final String? dealerId;
  final double warehouseRemaining;
  final List<WeighingTicket> tickets = [];

  double get ticketRemainingKg => tickets.fold<double>(
        0.0,
        (sum, ticket) => sum + transactionRepo.ticketRemainingKg(ticket),
      );

  /// Hợp nhất nguồn từ phiếu cân ký gửi và kho đại lý để không cộng trùng.
  double get availableKg => math.max(ticketRemainingKg, warehouseRemaining);

  /// Phần tồn kho khai báo trực tiếp trước đó chưa có phiếu cân kèm theo.
  double get openingOnlyKg =>
      math.max(0.0, warehouseRemaining - ticketRemainingKg);
}

class _RealPriceClosureScreenState extends State<RealPriceClosureScreen> {
  static const _pricing = PricingSimulationService();
  final _calculator = WeighingCalculatorService();
  final _partnerApi = PartnerApiService();

  final kgChotController = TextEditingController();
  final giaController = TextEditingController();
  final gocTruController = TextEditingController();
  final laiTruController = TextEditingController();
  final doAmController = TextEditingController();
  final doTapController = TextEditingController();
  final soBaoController = TextEditingController();
  final kgBaoController = TextEditingController();
  final kgTruThucTeController = TextEditingController();

  bool _applyMoistureDeduction = false;
  bool _coTruBi = false;
  bool _coDuDi = false;

  WeighingCalculationResult? _weighingPreview;
  PriceSimulationResult? _preview;
  String? _formError;
  List<Dealer> _dealers = [];
  List<AdvanceLoan> _loans = [];
  String? _selectedBucketKey;
  final Set<String> _expandedBuckets = {};

  @override
  void initState() {
    super.initState();
    transactionRepo.addListener(_onRepoChanged);
    _loadDealers();
  }

  @override
  void dispose() {
    transactionRepo.removeListener(_onRepoChanged);
    kgChotController.dispose();
    giaController.dispose();
    gocTruController.dispose();
    laiTruController.dispose();
    doAmController.dispose();
    doTapController.dispose();
    soBaoController.dispose();
    kgBaoController.dispose();
    kgTruThucTeController.dispose();
    super.dispose();
  }

  void _onRepoChanged() {
    if (mounted) setState(() {});
  }

  Future<void> _loadDealers() async {
    try {
      final dealers = await _partnerApi.getDealers();
      List<AdvanceLoan> loans = [];
      try {
        loans = await _partnerApi.getLoans(dealers: dealers);
      } catch (_) {}
      if (!mounted) return;
      for (final dealer in dealers) {
        transactionRepo.rememberWarehouseStock(
          dealer.id,
          dealer.tongTonKhoNguyenKg,
        );
      }
      setState(() {
        _dealers = dealers;
        _loans = loans;
      });
    } catch (_) {
      if (mounted) {
        setState(() {
          _dealers = [];
          _loans = [];
        });
      }
    }
  }

  List<_DealerBucket> _buildDealerBuckets() {
    final buckets = <_DealerBucket>[];
    final byId = <String, _DealerBucket>{};
    final byName = <String, _DealerBucket>{};

    for (final dealer in _dealers) {
      transactionRepo.rememberWarehouseStock(
        dealer.id,
        dealer.tongTonKhoNguyenKg,
      );
      final bucket = _DealerBucket(
        key: 'd:${dealer.id}',
        name: dealer.tenDaiLy,
        dealerId: dealer.id,
        warehouseRemaining: transactionRepo.warehouseRemainingKg(dealer.id),
      );
      buckets.add(bucket);
      if (dealer.id.isNotEmpty) {
        byId[dealer.id] = bucket;
      }
      final nameKey = dealer.tenDaiLy.trim().toLowerCase();
      if (nameKey.isNotEmpty) {
        byName.putIfAbsent(nameKey, () => bucket);
      }
    }

    for (final ticket in transactionRepo.getTickets()) {
      if (ticket.loaiXuLy == 'BAN_NGAY') continue;
      _DealerBucket? target;
      if (ticket.daiLyId.isNotEmpty) {
        target = byId[ticket.daiLyId];
      }
      final nameKey = ticket.tenDaiLy.trim().toLowerCase();
      target ??= nameKey.isNotEmpty ? byName[nameKey] : null;

      if (target == null) {
        final displayName = ticket.tenDaiLy.trim().isEmpty
            ? 'Chưa rõ đại lý'
            : ticket.tenDaiLy.trim();
        final bucketKey =
            nameKey.isNotEmpty ? 'n:$nameKey' : 't:${ticket.id}';
        target = _DealerBucket(
          key: bucketKey,
          name: displayName,
          dealerId: ticket.daiLyId.isEmpty ? null : ticket.daiLyId,
          warehouseRemaining: ticket.daiLyId.isNotEmpty
              ? transactionRepo.warehouseRemainingKg(ticket.daiLyId)
              : 0.0,
        );
        buckets.add(target);
        if (ticket.daiLyId.isNotEmpty) {
          byId[ticket.daiLyId] = target;
        }
        if (nameKey.isNotEmpty) {
          byName[nameKey] = target;
        }
      }
      target.tickets.add(ticket);
    }

    for (final bucket in buckets) {
      bucket.tickets.sort((a, b) => a.ngayCan.compareTo(b.ngayCan));
    }

    buckets.sort((a, b) {
      final aHas = a.availableKg > 0.05 ? 0 : 1;
      final bHas = b.availableKg > 0.05 ? 0 : 1;
      if (aHas != bHas) return aHas.compareTo(bHas);
      return a.name.toLowerCase().compareTo(b.name.toLowerCase());
    });

    return buckets;
  }

  _DealerBucket? _findSelectedBucket(List<_DealerBucket> buckets) {
    if (_selectedBucketKey == null) return null;
    for (final b in buckets) {
      if (b.key == _selectedBucketKey) return b;
    }
    return null;
  }

  List<AdvanceLoan> _activeLoansForDealer(_DealerBucket? bucket) {
    if (bucket == null) return const [];
    final targetName = bucket.name.trim().toLowerCase();
    return _loans.where((l) {
      if (l.daTatToan || l.duNoConLai <= 0) return false;
      if (bucket.dealerId != null &&
          bucket.dealerId!.isNotEmpty &&
          l.daiLyId == bucket.dealerId) {
        return true;
      }
      return targetName.isNotEmpty &&
          l.tenDaiLy.trim().toLowerCase() == targetName;
    }).toList();
  }

  double _parse(String text) =>
      double.tryParse(text.trim().replaceAll(',', '.')) ?? 0;

  double _parsePrice(String text) =>
      double.tryParse(text.trim().replaceAll(',', '').replaceAll('.', '')) ?? 0;

  String _fmtKg(double value) {
    if (value <= 0) return '';
    if ((value - value.roundToDouble()).abs() < 0.05) {
      return value.round().toString();
    }
    return value.toStringAsFixed(1);
  }

  void _selectBucket(_DealerBucket bucket) {
    setState(() {
      _formError = null;
      if (_selectedBucketKey == bucket.key) {
        _selectedBucketKey = null;
        kgChotController.clear();
        _preview = null;
        return;
      }
      _selectedBucketKey = bucket.key;
      kgChotController.text = _fmtKg(bucket.availableKg);
    });
    _recalc();
  }

  void _recalc() {
    final buckets = _buildDealerBuckets();
    final selected = _findSelectedBucket(buckets);
    final rawKg = _parse(kgChotController.text);
    final gia = _parsePrice(giaController.text);
    if (selected == null || rawKg <= 0 || gia <= 0) {
      setState(() {
        _weighingPreview = null;
        _preview = null;
      });
      return;
    }
    final clampedKg = math.min(rawKg, selected.availableKg);
    if (clampedKg <= 0) {
      setState(() {
        _weighingPreview = null;
        _preview = null;
      });
      return;
    }

    WeighingCalculationResult? weighing;
    var payableKg = clampedKg;
    if (_applyMoistureDeduction) {
      final rawMoisture = doAmController.text.trim();
      final moisture = rawMoisture.isEmpty ? 15.0 : _parse(rawMoisture);
      final impurity = _parse(doTapController.text);
      final bagCount = _coTruBi ? _parse(soBaoController.text) : 0.0;
      final bagWeight = _coTruBi ? _parse(kgBaoController.text) : 0.0;
      final overrideKg =
          _coDuDi && kgTruThucTeController.text.trim().isNotEmpty
              ? _parse(kgTruThucTeController.text)
              : null;
      weighing = _calculator.calculateWeighing(
        tongSoCanKg: clampedKg,
        coTruBi: _coTruBi,
        soLuongBao: bagCount,
        trongLuongVoBao: bagWeight,
        doAmDoDuoc: moisture,
        doTapDoDuoc: impurity,
        overrideActualDeductionKg: overrideKg,
        donGiaGiaoDich: gia,
      );
      payableKg = math.min(weighing.khoiLuongThucNhanKg, clampedKg);
    }

    setState(() {
      _weighingPreview = weighing;
      _preview = _pricing.simulatePriceClosure(
        khoiLuongTonHienTaiKg: selected.availableKg,
        khoiLuongChotKg: payableKg,
        donGiaDaiLyChot: gia,
        tienGocCanTru: _parsePrice(gocTruController.text),
        tienLaiPhatSinh: _parsePrice(laiTruController.text),
        isSimulatedOnly: false,
      );
    });
  }

  List<ClosureSourceLine> _allocateFifoLines(
    _DealerBucket bucket,
    double chotKg,
  ) {
    var remaining = chotKg;
    final lines = <ClosureSourceLine>[];
    for (final ticket in bucket.tickets) {
      if (remaining <= 0.001) break;
      final ticketLeft = transactionRepo.ticketRemainingKg(ticket);
      if (ticketLeft <= 0.001) continue;
      final take = math.min(remaining, ticketLeft);
      lines.add(
        ClosureSourceLine(
          loai: ClosureSourceLine.phieuCan,
          id: ticket.id,
          ten: bucket.name,
          kg: take,
        ),
      );
      remaining -= take;
    }
    if (remaining > 0.05 &&
        bucket.dealerId != null &&
        bucket.dealerId!.isNotEmpty) {
      lines.add(
        ClosureSourceLine(
          loai: ClosureSourceLine.khoDaiLy,
          id: bucket.dealerId!,
          ten: bucket.name,
          kg: remaining,
        ),
      );
    }
    return lines;
  }

  Future<void> _deleteSettlement(PriceSettlement settlement) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Xóa phiếu chốt?'),
        content: Text(
          'Xóa chốt ${settlement.tenDaiLy.isEmpty ? settlement.id : settlement.tenDaiLy} '
          '(${settlement.khoiLuongChotKg.toStringAsFixed(1)} kg). '
          'Kg đã trừ sẽ trả lại phiếu cân / kho để chốt lại.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Hủy'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: FilledButton.styleFrom(backgroundColor: clayDeep),
            child: const Text('Xóa và hoàn tồn'),
          ),
        ],
      ),
    );
    if (ok != true) return;
    await transactionRepo.deleteSettlement(settlement.id);
    if (!mounted) return;
    setState(() {
      _formError = null;
      _preview = null;
    });
    await _loadDealers();
  }

  Future<void> _save() async {
    final buckets = _buildDealerBuckets();
    final selected = _findSelectedBucket(buckets);
    if (selected == null) {
      setState(() => _formError = 'Chọn một đại lý cần chốt giá.');
      return;
    }
    if (selected.availableKg <= 0.05) {
      setState(() => _formError = '${selected.name} đã chốt hết tồn.');
      return;
    }

    final chotKg = _parse(kgChotController.text);
    if (chotKg <= 0) {
      setState(() => _formError = 'Nhập khối lượng cần chốt (kg).');
      return;
    }
    if (chotKg > selected.availableKg + 0.05) {
      setState(
        () => _formError =
            'Chốt quá lượng đang gửi tại ${selected.name} (còn ${selected.availableKg.toStringAsFixed(1)} kg).',
      );
      return;
    }
    if (_parsePrice(giaController.text) <= 0) {
      setState(() => _formError = 'Nhập đơn giá chốt (đ/kg).');
      return;
    }

    final lines = _allocateFifoLines(selected, chotKg);
    final error = transactionRepo.validateClosureSources(lines);
    if (error != null) {
      setState(() => _formError = error);
      return;
    }

    _recalc();
    if (_applyMoistureDeduction &&
        _weighingPreview != null &&
        !_weighingPreview!.isMoistureInKettRange &&
        (!_coDuDi || kgTruThucTeController.text.trim().isEmpty)) {
      setState(
        () => _formError =
            'Độ ẩm ngoài bảng Kett II — bật Dư dị hoặc nhập độ ẩm ≤ 25%.',
      );
      return;
    }
    final result = _preview;
    if (result == null || result.khoiLuongChotKg <= 0) {
      setState(() => _formError = 'Nhập khối lượng và đơn giá hợp lệ.');
      return;
    }

    var seasonId = '';
    try {
      seasonId = AppScope.read(context).seasonId;
    } catch (_) {}

    try {
      await transactionRepo.addSettlement(
        PriceSettlement(
          id: transactionRepo.generateId('cg'),
          daiLyId: selected.dealerId ?? '',
          muaVuId: seasonId,
          tenDaiLy: selected.name,
          khoiLuongChotKg: chotKg,
          donGiaDaiLyChot: result.donGiaDaiLyChot,
          tongTienBan: result.tongTienBan,
          tienGocCanTru: result.tienGocCanTru,
          tienLaiPhatSinh: result.tienLaiPhatSinh,
          tienThucLinh: result.tienThucLinh,
          ngayChot: result.ngayChot,
          nguonPhieuCanIds: [
            for (final n in lines)
              if (n.isTicket) n.id,
          ],
          nguonHang: lines,
        ),
      );
    } catch (e) {
      setState(() => _formError = e.toString().replaceFirst('Bad state: ', ''));
      return;
    }

    _selectedBucketKey = null;
    kgChotController.clear();
    giaController.clear();
    gocTruController.clear();
    laiTruController.clear();
    doAmController.clear();
    doTapController.clear();
    soBaoController.clear();
    kgBaoController.clear();
    kgTruThucTeController.clear();
    _applyMoistureDeduction = false;
    _coTruBi = false;
    _coDuDi = false;
    if (!mounted) return;
    showAppToast(
      context,
      'Đã chốt ${selected.name} (${chotKg.toStringAsFixed(1)} kg) và trừ kho.',
    );
    setState(() {
      _formError = null;
      _weighingPreview = null;
      _preview = null;
    });
    await _loadDealers();
  }

  @override
  Widget build(BuildContext context) {
    final buckets = _buildDealerBuckets();
    final selected = _findSelectedBucket(buckets);
    final settlements = transactionRepo.getSettlements();
    final directSales = transactionRepo
        .getTickets()
        .where((t) => t.loaiXuLy == 'BAN_NGAY')
        .toList();
    final activeLoans = _activeLoansForDealer(selected);

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
      children: [
        const Text(
          'Chọn 1 đại lý để xem tổng lượng cà phê đang gửi và chốt giá. '
          'Hệ thống tự trừ vào tồn kho đại lý và các phiếu cân ký gửi theo thứ tự cũ trước.',
          style: TextStyle(fontSize: 11, color: muted, height: 1.45),
        ),
        const SizedBox(height: 10),
        PriceBoard(
          title: 'Giá tham khảo',
          showOpenAll: true,
          onPickPrice: (price) {
            giaController.text = price.round().toString();
            _recalc();
          },
        ),
        const SizedBox(height: 14),
        const Text(
          'Chọn đại lý để chốt giá',
          style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: ink),
        ),
        const SizedBox(height: 8),
        if (buckets.isEmpty)
          const Text(
            'Chưa có hàng ký gửi chờ chốt. Tạo phiếu cân "Ký gửi" ở tab Phiếu cân (các phiếu "Bán ngay" đã tự cộng tiền, không cần chốt lại).',
            style: TextStyle(fontSize: 11, color: muted, height: 1.4),
          )
        else
          for (final bucket in buckets)
            _dealerBucketCard(
              bucket: bucket,
              selected: selected?.key == bucket.key,
              expanded: _expandedBuckets.contains(bucket.key),
              onSelect: () => _selectBucket(bucket),
              onToggleExpand: () => setState(() {
                if (!_expandedBuckets.add(bucket.key)) {
                  _expandedBuckets.remove(bucket.key);
                }
              }),
            ),
        const SizedBox(height: 10),
        _readOnly(
          'Đại lý đang chọn',
          selected?.name ?? 'Chọn một đại lý ở trên',
        ),
        const SizedBox(height: 8),
        _readOnly(
          'Tổng đang gửi tại đại lý',
          selected == null
              ? '0.0 kg'
              : '${selected.availableKg.toStringAsFixed(1)} kg',
        ),
        const SizedBox(height: 10),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Khối lượng chốt (kg) *',
              style: TextStyle(
                  fontSize: 11, fontWeight: FontWeight.w600, color: ink),
            ),
            if (selected != null && selected.availableKg > 0.05)
              TextButton(
                onPressed: () {
                  kgChotController.text = _fmtKg(selected.availableKg);
                  _formError = null;
                  _recalc();
                },
                style: TextButton.styleFrom(
                  foregroundColor: clayDeep,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  minimumSize: Size.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                child: const Text(
                  'Chốt hết',
                  style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700),
                ),
              ),
          ],
        ),
        const SizedBox(height: 4),
        TextField(
          controller: kgChotController,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          inputFormatters: [
            FilteringTextInputFormatter.allow(RegExp(r'[\d.,]')),
          ],
          onChanged: (_) {
            _formError = null;
            _recalc();
          },
          decoration: _inputDec(
            selected == null
                ? 'Chọn đại lý trước'
                : 'Tối đa ${selected.availableKg.toStringAsFixed(1)} kg',
          ),
        ),
        const SizedBox(height: 10),
        Material(
          color: sandTint,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
            side: const BorderSide(color: hairline),
          ),
          clipBehavior: Clip.antiAlias,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
            child: SwitchListTile(
              contentPadding: EdgeInsets.zero,
              dense: true,
              value: _applyMoistureDeduction,
              activeThumbColor: clayDeep,
              title: const Text(
                'Tính thêm trừ ẩm / tạp chất / trừ bì (Barem Kett II)',
                style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w600, color: ink),
              ),
              subtitle: const Text(
                'Bật nếu tồn kho này chưa trừ ẩm/tạp ở phiếu cân.',
                style: TextStyle(fontSize: 10, color: muted),
              ),
              onChanged: (v) {
                setState(() {
                  _applyMoistureDeduction = v;
                  _formError = null;
                });
                _recalc();
              },
            ),
          ),
        ),
        if (_applyMoistureDeduction) ...[
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Độ ẩm (%)',
                        style: TextStyle(
                            fontSize: 11, fontWeight: FontWeight.w600, color: ink)),
                    const SizedBox(height: 4),
                    TextField(
                      controller: doAmController,
                      keyboardType:
                          const TextInputType.numberWithOptions(decimal: true),
                      inputFormatters: [
                        FilteringTextInputFormatter.allow(RegExp(r'[\d.,]')),
                      ],
                      onChanged: (_) => _recalc(),
                      decoration: _inputDec('Vd: 18 (<15% không trừ)'),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Tạp chất (%)',
                        style: TextStyle(
                            fontSize: 11, fontWeight: FontWeight.w600, color: ink)),
                    const SizedBox(height: 4),
                    TextField(
                      controller: doTapController,
                      keyboardType:
                          const TextInputType.numberWithOptions(decimal: true),
                      inputFormatters: [
                        FilteringTextInputFormatter.allow(RegExp(r'[\d.,]')),
                      ],
                      onChanged: (_) => _recalc(),
                      decoration: _inputDec('Vd: 2 (>1% mới trừ)'),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            dense: true,
            value: _coTruBi,
            activeThumbColor: clayDeep,
            title: const Text('Trừ bì vỏ bao', style: TextStyle(fontSize: 11.5)),
            onChanged: (v) {
              setState(() => _coTruBi = v);
              _recalc();
            },
          ),
          if (_coTruBi)
            Row(
              children: [
                Expanded(
                  child: _field(
                    label: 'Số bao',
                    controller: soBaoController,
                    hint: 'Vd: 12',
                    onChanged: (_) => _recalc(),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Kg / bao',
                          style: TextStyle(
                              fontSize: 11, fontWeight: FontWeight.w600, color: ink)),
                      const SizedBox(height: 4),
                      TextField(
                        controller: kgBaoController,
                        keyboardType: const TextInputType.numberWithOptions(
                            decimal: true),
                        inputFormatters: [
                          FilteringTextInputFormatter.allow(RegExp(r'[\d.,]')),
                        ],
                        onChanged: (_) => _recalc(),
                        decoration: _inputDec('Vd: 0,5'),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            dense: true,
            value: _coDuDi,
            activeThumbColor: clayDeep,
            title: const Text('Dư dị / kg trừ thỏa thuận',
                style: TextStyle(fontSize: 11.5)),
            onChanged: (v) {
              setState(() => _coDuDi = v);
              _recalc();
            },
          ),
          if (_coDuDi)
            TextField(
              controller: kgTruThucTeController,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r'[\d.,]')),
              ],
              onChanged: (_) => _recalc(),
              decoration: _inputDec('Kg trừ thực tế (kg)'),
            ),
        ],
        const SizedBox(height: 10),
        _field(
          label: 'Đơn giá chốt (đ/kg) *',
          controller: giaController,
          hint: 'Vd: 38500',
          onChanged: (_) {
            _formError = null;
            _recalc();
          },
        ),
        const SizedBox(height: 10),
        if (activeLoans.isNotEmpty) ...[
          _dealerDebtBanner(activeLoans),
          const SizedBox(height: 10),
        ],
        Row(
          children: [
            Expanded(
              child: _field(
                label: 'Trừ gốc ứng (đ)',
                controller: gocTruController,
                hint: 'Vd: 12000000',
                onChanged: (_) => _recalc(),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _field(
                label: 'Trừ lãi (đ)',
                controller: laiTruController,
                hint: 'Vd: 288000',
                onChanged: (_) => _recalc(),
              ),
            ),
          ],
        ),
        if (_preview != null) ...[
          const SizedBox(height: 14),
          _resultCard(_preview!, _weighingPreview),
        ],
        if (_formError != null) ...[
          const SizedBox(height: 8),
          Text(
            _formError!,
            style: const TextStyle(fontSize: 12, color: statusRed),
          ),
        ],
        const SizedBox(height: 14),
        SizedBox(
          width: double.infinity,
          child: FilledButton(
            onPressed: _save,
            style: FilledButton.styleFrom(
              backgroundColor: clayDeep,
              foregroundColor: surfaceLift,
              padding: const EdgeInsets.symmetric(vertical: 14),
            ),
            child: const Text('Lưu chốt giá thật'),
          ),
        ),
        const SizedBox(height: 22),
        const Text(
          'Đã chốt & bán trong vụ',
          style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: ink),
        ),
        const SizedBox(height: 8),
        if (settlements.isEmpty && directSales.isEmpty)
          const Text('Chưa có phiếu chốt hoặc phiếu bán ngay.',
              style: TextStyle(color: muted, fontSize: 11))
        else ...[
          for (final s in settlements) ...[
            Card(
              margin: const EdgeInsets.only(bottom: 8),
              color: surfaceLift,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
                side: const BorderSide(color: hairline),
              ),
              child: ListTile(
                title: Text(
                  s.tenDaiLy.isEmpty ? s.id : s.tenDaiLy,
                  style: const TextStyle(
                      fontWeight: FontWeight.w700, fontSize: 13),
                ),
                subtitle: Text(
                  '${s.khoiLuongChotKg.toStringAsFixed(1)} kg · ${formatCurrency(s.tienThucLinh)} đ'
                  '${s.nguonHang.isEmpty ? '' : ' · ${s.nguonHang.map((n) => n.ten).toSet().join(', ')}'}',
                  style: const TextStyle(fontSize: 10.5, color: muted),
                ),
                trailing: IconButton(
                  tooltip: 'Xóa chốt, hoàn tồn',
                  onPressed: () => _deleteSettlement(s),
                  icon: const Icon(Icons.delete_outline_rounded, color: muted),
                ),
              ),
            ),
          ],
          for (final t in directSales) ...[
            Card(
              margin: const EdgeInsets.only(bottom: 8),
              color: softGreen,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
                side: const BorderSide(color: hairline),
              ),
              child: ListTile(
                title: Text(
                  '${t.tenDaiLy.isEmpty ? t.id : t.tenDaiLy} · Bán ngay',
                  style: const TextStyle(
                      fontWeight: FontWeight.w700, fontSize: 13, color: forest),
                ),
                subtitle: Text(
                  '${t.khoiLuongThucNhanKg.toStringAsFixed(1)} kg · ${formatCurrency(t.thanhTien)} đ '
                  '(${formatCurrency(t.donGiaGiaoDich)} đ/kg) · Đã cộng tiền trực tiếp',
                  style: const TextStyle(fontSize: 10.5, color: muted),
                ),
                trailing: const Icon(Icons.check_circle_outline_rounded,
                    color: olive, size: 20),
              ),
            ),
          ],
        ],
      ],
    );
  }

  Widget _dealerBucketCard({
    required _DealerBucket bucket,
    required bool selected,
    required bool expanded,
    required VoidCallback onSelect,
    required VoidCallback onToggleExpand,
  }) {
    final available = bucket.availableKg;
    final hasStock = available > 0.05;
    final String breakdown;
    if (bucket.tickets.isNotEmpty && bucket.openingOnlyKg > 0.05) {
      breakdown =
          '${bucket.tickets.length} phiếu ký gửi (còn ${bucket.ticketRemainingKg.toStringAsFixed(1)} kg) + tồn khai báo ${bucket.openingOnlyKg.toStringAsFixed(1)} kg';
    } else if (bucket.tickets.isNotEmpty) {
      breakdown =
          'Gồm ${bucket.tickets.length} phiếu cân ký gửi tại ${bucket.name}';
    } else {
      breakdown = 'Tồn kho khai báo tại đại lý';
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Opacity(
        opacity: hasStock || selected ? 1 : 0.55,
        child: Container(
          decoration: BoxDecoration(
            color: selected ? claySoft.withValues(alpha: 0.45) : surfaceLift,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: selected ? clay : hairline,
              width: selected ? 1.5 : 1,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              InkWell(
                borderRadius: BorderRadius.circular(12),
                onTap: hasStock || selected ? onSelect : null,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(10, 10, 12, 8),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(
                        selected
                            ? Icons.radio_button_checked_rounded
                            : Icons.radio_button_off_rounded,
                        size: 20,
                        color: selected ? clayDeep : muted,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    bucket.name,
                                    style: const TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w700,
                                      color: ink,
                                    ),
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 8, vertical: 3),
                                  decoration: BoxDecoration(
                                    color: hasStock ? softGreen : sandTint,
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                  child: Text(
                                    hasStock
                                        ? 'Còn ${available.toStringAsFixed(1)} kg'
                                        : 'Đã chốt hết',
                                    style: TextStyle(
                                      fontSize: 10.5,
                                      fontWeight: FontWeight.w700,
                                      color: hasStock ? olive : muted,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 3),
                            Text(
                              breakdown,
                              style: const TextStyle(
                                  fontSize: 10.5, color: muted, height: 1.35),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              if (bucket.tickets.isNotEmpty) ...[
                Padding(
                  padding: const EdgeInsets.fromLTRB(36, 0, 10, 6),
                  child: GestureDetector(
                    onTap: onToggleExpand,
                    behavior: HitTestBehavior.opaque,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          expanded
                              ? 'Ẩn ${bucket.tickets.length} phiếu cân'
                              : 'Xem ${bucket.tickets.length} phiếu cân',
                          style: const TextStyle(
                            fontSize: 10.5,
                            fontWeight: FontWeight.w600,
                            color: clayDeep,
                          ),
                        ),
                        Icon(
                          expanded
                              ? Icons.keyboard_arrow_up_rounded
                              : Icons.keyboard_arrow_down_rounded,
                          size: 16,
                          color: clayDeep,
                        ),
                      ],
                    ),
                  ),
                ),
                if (expanded)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(36, 0, 12, 10),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        for (final t in bucket.tickets)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 4),
                            child: Text(
                              '• #${t.id.toUpperCase()} (${formatDate(t.ngayCan)}): '
                              'nhận ${t.khoiLuongThucNhanKg.toStringAsFixed(1)} kg · '
                              'còn ${transactionRepo.ticketRemainingKg(t).toStringAsFixed(1)} kg',
                              style:
                                  const TextStyle(fontSize: 10.5, color: muted),
                            ),
                          ),
                      ],
                    ),
                  ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _readOnly(String label, String value) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
      decoration: BoxDecoration(
        color: sandTint,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: hairline),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Flexible(
            child: Text(label, style: const TextStyle(fontSize: 11, color: muted)),
          ),
          Text(value,
              style: const TextStyle(
                  fontSize: 12, fontWeight: FontWeight.w700, color: ink)),
        ],
      ),
    );
  }

  InputDecoration _inputDec(String hint) => InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(color: muted, fontSize: 11),
        filled: true,
        fillColor: surfaceLift,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: hairline),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: hairline),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: clay),
        ),
      );

  Widget _field({
    required String label,
    required TextEditingController controller,
    String? hint,
    ValueChanged<String>? onChanged,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label,
            style: const TextStyle(
                fontSize: 11, fontWeight: FontWeight.w600, color: ink)),
        const SizedBox(height: 4),
        TextField(
          controller: controller,
          keyboardType: TextInputType.number,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          onChanged: onChanged,
          decoration: _inputDec(hint ?? ''),
        ),
      ],
    );
  }

  Widget _dealerDebtBanner(List<AdvanceLoan> activeLoans) {
    final principal =
        activeLoans.fold<double>(0.0, (s, l) => s + l.duNoConLai);
    final interest = activeLoans.fold<double>(
      0.0,
      (s, l) => s + (l.laiLuyKe > 0 ? l.laiLuyKe : 0),
    );
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: sandTint,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: hairline),
      ),
      child: Row(
        children: [
          const Icon(Icons.account_balance_wallet_outlined,
              size: 16, color: clayDeep),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Dư nợ đại lý (${activeLoans.length} khoản): ${formatCurrency(principal)} đ',
                  style: const TextStyle(
                      fontSize: 11, fontWeight: FontWeight.w700, color: ink),
                ),
                Text(
                  'Lãi tạm tính: ${formatCurrency(interest)} đ',
                  style: const TextStyle(fontSize: 10, color: muted),
                ),
              ],
            ),
          ),
          TextButton(
            onPressed: () {
              gocTruController.text = principal.round().toString();
              laiTruController.text = interest.round().toString();
              _recalc();
            },
            style: TextButton.styleFrom(
              foregroundColor: clayDeep,
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              minimumSize: Size.zero,
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
            child: const Text(
              'Điền tự động',
              style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );
  }

  Widget _resultCard(
    PriceSimulationResult r,
    WeighingCalculationResult? w,
  ) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: sandTint,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: hairline),
      ),
      child: Column(
        children: [
          if (w != null) ...[
            _row('Khối lượng lấy từ kho', '${w.tongSoCanKg.toStringAsFixed(1)} kg'),
            if (w.tongBiKg > 0)
              _row('Trừ bì', '−${w.tongBiKg.toStringAsFixed(1)} kg'),
            if (w.soKyTruAmChuanKg > 0)
              _row(
                'Trừ ẩm Kett II (${(w.tyLeTruAmChuanPhanTram ?? 0).toStringAsFixed(2)}%)',
                '−${w.soKyTruAmChuanKg.toStringAsFixed(1)} kg',
              ),
            if (w.soKyTruTapChuanKg > 0)
              _row(
                'Trừ tạp chất (${w.tyLeTruTapChuanPhanTram.toStringAsFixed(1)}%)',
                '−${w.soKyTruTapChuanKg.toStringAsFixed(1)} kg',
              ),
            if (w.coDuDiTruChuan)
              _row('Kg trừ thực tế', '−${w.soKyTruThucTe.toStringAsFixed(1)} kg'),
            _row(
              'Thực nhận tính tiền',
              '${w.khoiLuongThucNhanKg.toStringAsFixed(1)} kg',
              bold: true,
            ),
            const Divider(height: 14),
          ],
          _row('Tổng tiền bán', '${formatCurrency(r.tongTienBan)} đ'),
          _row('Khấu trừ', '−${formatCurrency(r.tongKhauTruCongNo)} đ'),
          const Divider(height: 16),
          _row('Thực lĩnh', '${formatCurrency(r.tienThucLinh)} đ', bold: true),
        ],
      ),
    );
  }

  Widget _row(String l, String v, {bool bold = false}) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 3),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(l, style: const TextStyle(fontSize: 11, color: muted)),
            Text(v,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: bold ? FontWeight.w800 : FontWeight.w600,
                  color: bold ? clayDeep : ink,
                )),
          ],
        ),
      );
}
