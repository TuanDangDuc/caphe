import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../services/pricing_simulation_service.dart';
import '../../../theme/app_theme.dart';
import '../../../ui/widgets/price_board.dart';
import '../../../utils/formatters.dart';
import '../../partner/data/partner_api_service.dart';
import '../../partner/models/dealer.dart';
import '../data/transaction_repository.dart';
import '../models/closure_source.dart';
import '../models/price_settlement.dart';
import '../models/weighing_ticket.dart';

/// Chốt giá thật: chọn nguồn phiếu cân / kho đại lý, trừ sổ, chặn quá tồn.
class RealPriceClosureScreen extends StatefulWidget {
  const RealPriceClosureScreen({super.key});

  @override
  State<RealPriceClosureScreen> createState() => _RealPriceClosureScreenState();
}

class _RealPriceClosureScreenState extends State<RealPriceClosureScreen> {
  static const _pricing = PricingSimulationService();
  final _partnerApi = PartnerApiService();

  final giaController = TextEditingController();
  final gocTruController = TextEditingController();
  final laiTruController = TextEditingController();

  PriceSimulationResult? _preview;
  String? _formError;
  List<Dealer> _dealers = [];
  final Set<String> _onTickets = {};
  final Set<String> _onWarehouses = {};
  final Map<String, TextEditingController> _kg = {};
  String _tenDaiLy = '';

  @override
  void initState() {
    super.initState();
    _loadDealers();
  }

  @override
  void dispose() {
    giaController.dispose();
    gocTruController.dispose();
    laiTruController.dispose();
    _disposeKg();
    super.dispose();
  }

  void _disposeKg() {
    for (final c in _kg.values) {
      c.dispose();
    }
    _kg.clear();
  }

  Future<void> _loadDealers() async {
    try {
      final dealers = await _partnerApi.getDealers();
      if (!mounted) return;
      for (final dealer in dealers) {
        transactionRepo.rememberWarehouseStock(
          dealer.id,
          dealer.tongTonKhoNguyenKg,
        );
      }
      setState(() => _dealers = dealers);
    } catch (_) {
      if (mounted) setState(() => _dealers = []);
    }
  }

  double _parse(String text) =>
      double.tryParse(text.trim().replaceAll(',', '.')) ?? 0;

  String _fmtKg(double value) {
    if (value <= 0) return '';
    if ((value - value.roundToDouble()).abs() < 0.05) {
      return value.round().toString();
    }
    return value.toStringAsFixed(1);
  }

  TextEditingController _kgOf(String key) {
    return _kg.putIfAbsent(key, () => TextEditingController());
  }

  void _setKg(String key, double remaining) {
    final c = _kgOf(key);
    final current = _parse(c.text);
    if (c.text.trim().isEmpty || current > remaining + 0.05 || current <= 0) {
      c.text = _fmtKg(remaining);
    }
  }

  List<ClosureSourceLine> _selectedLines() {
    final lines = <ClosureSourceLine>[];
    for (final ticket in transactionRepo.getTickets()) {
      if (!_onTickets.contains(ticket.id)) continue;
      final left = transactionRepo.ticketRemainingKg(ticket);
      final raw = _parse(_kgOf('t:${ticket.id}').text);
      final kg = math.min(raw <= 0 ? left : raw, left);
      lines.add(
        ClosureSourceLine(
          loai: ClosureSourceLine.phieuCan,
          id: ticket.id,
          ten: ticket.tenDaiLy.isEmpty ? ticket.id : ticket.tenDaiLy,
          kg: kg,
        ),
      );
    }
    for (final dealer in _dealers) {
      if (!_onWarehouses.contains(dealer.id)) continue;
      transactionRepo.rememberWarehouseStock(
        dealer.id,
        dealer.tongTonKhoNguyenKg,
      );
      final left = transactionRepo.warehouseRemainingKg(dealer.id);
      final raw = _parse(_kgOf('w:${dealer.id}').text);
      final kg = math.min(raw <= 0 ? left : raw, left);
      lines.add(
        ClosureSourceLine(
          loai: ClosureSourceLine.khoDaiLy,
          id: dealer.id,
          ten: dealer.tenDaiLy,
          kg: kg,
        ),
      );
    }
    return lines;
  }

  double _tonDaChon() {
    var sum = 0.0;
    for (final ticket in transactionRepo.getTickets()) {
      if (_onTickets.contains(ticket.id)) {
        sum += transactionRepo.ticketRemainingKg(ticket);
      }
    }
    for (final dealer in _dealers) {
      if (_onWarehouses.contains(dealer.id)) {
        sum += transactionRepo.warehouseRemainingKg(dealer.id);
      }
    }
    return sum;
  }

  void _recalc() {
    final lines = _selectedLines();
    final chotKg = lines.fold(0.0, (s, n) => s + n.kg);
    final gia = _parse(giaController.text);
    if (chotKg <= 0 || gia <= 0) {
      setState(() {
        _preview = null;
      });
      return;
    }
    setState(() {
      _preview = _pricing.simulatePriceClosure(
        khoiLuongTonHienTaiKg: _tonDaChon(),
        khoiLuongChotKg: chotKg,
        donGiaDaiLyChot: gia,
        tienGocCanTru: _parse(gocTruController.text),
        tienLaiPhatSinh: _parse(laiTruController.text),
        isSimulatedOnly: false,
      );
    });
  }

  void _refreshTenDaiLy() {
    final names = <String>[];
    for (final dealer in _dealers) {
      if (_onWarehouses.contains(dealer.id) && dealer.tenDaiLy.trim().isNotEmpty) {
        names.add(dealer.tenDaiLy.trim());
      }
    }
    for (final ticket in transactionRepo.getTickets()) {
      if (!_onTickets.contains(ticket.id)) continue;
      final ten =
          ticket.tenDaiLy.trim().isEmpty ? ticket.id : ticket.tenDaiLy.trim();
      names.add(ten);
    }
    if (_tenDaiLy.isNotEmpty && names.contains(_tenDaiLy)) return;
    _tenDaiLy = names.isEmpty ? '' : names.last;
  }

  void _toggleTicket(WeighingTicket ticket) {
    final left = transactionRepo.ticketRemainingKg(ticket);
    setState(() {
      _formError = null;
      if (_onTickets.contains(ticket.id)) {
        _onTickets.remove(ticket.id);
        _refreshTenDaiLy();
      } else {
        if (left <= 0) {
          _formError = 'Phiếu này đã chốt hết.';
          return;
        }
        _onTickets.add(ticket.id);
        _setKg('t:${ticket.id}', left);
        _tenDaiLy =
            ticket.tenDaiLy.trim().isEmpty ? ticket.id : ticket.tenDaiLy.trim();
      }
    });
    _recalc();
  }

  void _toggleWarehouse(Dealer dealer) {
    transactionRepo.rememberWarehouseStock(
      dealer.id,
      dealer.tongTonKhoNguyenKg,
    );
    final left = transactionRepo.warehouseRemainingKg(dealer.id);
    setState(() {
      _formError = null;
      if (_onWarehouses.contains(dealer.id)) {
        _onWarehouses.remove(dealer.id);
        _refreshTenDaiLy();
      } else {
        if (left <= 0) {
          _formError = 'Kho ${dealer.tenDaiLy} đã hết tồn.';
          return;
        }
        _onWarehouses.add(dealer.id);
        _setKg('w:${dealer.id}', left);
        _tenDaiLy = dealer.tenDaiLy;
      }
    });
    _recalc();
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
    for (final line in settlement.nguonHang) {
      if (!line.isWarehouse) continue;
      Dealer? dealer;
      for (final item in _dealers) {
        if (item.id == line.id) dealer = item;
      }
      if (dealer == null) continue;
      try {
        await _partnerApi.updateDealer(
          Dealer(
            id: dealer.id,
            tenDaiLy: dealer.tenDaiLy,
            soDienThoai: dealer.soDienThoai,
            diaChi: dealer.diaChi,
            tongTonKhoNguyenKg:
                transactionRepo.warehouseRemainingKg(dealer.id),
            trangThaiSo: dealer.trangThaiSo,
          ),
        );
      } catch (_) {}
    }
    if (!mounted) return;
    setState(() {
      _formError = null;
      _preview = null;
    });
    await _loadDealers();
  }

  Future<void> _save() async {
    for (final ticket in transactionRepo.getTickets()) {
      if (_onTickets.contains(ticket.id)) {
        _setKg('t:${ticket.id}', transactionRepo.ticketRemainingKg(ticket));
      }
    }
    for (final dealer in _dealers) {
      if (_onWarehouses.contains(dealer.id)) {
        _setKg(
          'w:${dealer.id}',
          transactionRepo.warehouseRemainingKg(dealer.id),
        );
      }
    }

    final lines = _selectedLines();
    final error = transactionRepo.validateClosureSources(lines);
    if (error != null) {
      setState(() => _formError = error);
      return;
    }
    if (_parse(giaController.text) <= 0) {
      setState(() => _formError = 'Nhập đơn giá chốt (đ/kg).');
      return;
    }
    _recalc();
    final result = _preview;
    if (result == null || result.khoiLuongChotKg <= 0) {
      setState(() => _formError = 'Nhập đơn giá chốt (đ/kg).');
      return;
    }

    final warehouse = lines.where((n) => n.isWarehouse);
    final ten = _tenDaiLy.trim().isNotEmpty
        ? _tenDaiLy.trim()
        : (lines.isEmpty ? '' : lines.first.ten);
    try {
      await transactionRepo.addSettlement(
        PriceSettlement(
          id: transactionRepo.generateId('cg'),
          daiLyId: warehouse.isNotEmpty ? warehouse.first.id : '',
          muaVuId: '',
          tenDaiLy: ten,
          khoiLuongChotKg: lines.fold(0.0, (s, n) => s + n.kg),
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

    for (final line in warehouse) {
      Dealer? dealer;
      for (final item in _dealers) {
        if (item.id == line.id) dealer = item;
      }
      if (dealer == null) continue;
      final left = transactionRepo.warehouseRemainingKg(dealer.id);
      try {
        await _partnerApi.updateDealer(
          Dealer(
            id: dealer.id,
            tenDaiLy: dealer.tenDaiLy,
            soDienThoai: dealer.soDienThoai,
            diaChi: dealer.diaChi,
            tongTonKhoNguyenKg: left,
            trangThaiSo: dealer.trangThaiSo,
          ),
        );
      } catch (_) {}
    }

    _onTickets.clear();
    _onWarehouses.clear();
    _disposeKg();
    _tenDaiLy = '';
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Đã chốt $ten và trừ sổ nguồn hàng.')),
    );
    setState(() {
      _formError = null;
      _preview = null;
    });
    await _loadDealers();
  }

  @override
  Widget build(BuildContext context) {
    final settlements = transactionRepo.getSettlements();
    final lines = _selectedLines();
    final chotKg = lines.fold(0.0, (s, n) => s + n.kg);
    final ton = _tonDaChon();

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
      children: [
        const Text(
          'Tick nguồn hàng. Ô kg tự lấy phần còn lại — không lớn hơn “còn”. '
          'Tên đại lý theo nguồn vừa tick. Lưu xong trừ sổ nguồn đó.',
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
        _ticketBlock(),
        const SizedBox(height: 14),
        _warehouseBlock(),
        const SizedBox(height: 14),
        _readOnly(
          'Chốt cho đại lý',
          _tenDaiLy.isEmpty ? 'Tick một nguồn ở trên' : _tenDaiLy,
        ),
        const SizedBox(height: 8),
        _readOnly('Còn trên nguồn đã tick', '${ton.toStringAsFixed(1)} kg'),
        const SizedBox(height: 8),
        _readOnly('Kg lần này (đã giới hạn theo còn)', '${chotKg.toStringAsFixed(1)} kg'),
        const SizedBox(height: 10),
        _field(
          label: 'Đơn giá chốt (đ/kg)',
          controller: giaController,
          hint: 'Vd: 38500',
          onChanged: (_) => _recalc(),
        ),
        const SizedBox(height: 10),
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
          _resultCard(_preview!),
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
          'Đã chốt trong vụ',
          style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: ink),
        ),
        const SizedBox(height: 8),
        if (settlements.isEmpty)
          const Text('Chưa có phiếu chốt.',
              style: TextStyle(color: muted, fontSize: 11))
        else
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
                  '${s.nguonHang.isEmpty ? '' : ' · ${s.nguonHang.map((n) => n.ten).join(', ')}'}',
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
      ],
    );
  }

  Widget _ticketBlock() {
    final tickets = transactionRepo.getTickets();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Nguồn 1 — phiếu cân',
          style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: ink),
        ),
        const SizedBox(height: 6),
        if (tickets.isEmpty)
          const Text(
            'Chưa có phiếu cân. Tạo ở tab Phiếu cân.',
            style: TextStyle(fontSize: 11, color: muted, height: 1.4),
          )
        else
          for (final ticket in tickets)
            _sourceRow(
              selected: _onTickets.contains(ticket.id),
              title:
                  '${ticket.tenDaiLy.isEmpty ? 'Phiếu' : ticket.tenDaiLy}  ·  ${ticket.id}',
              remain: transactionRepo.ticketRemainingKg(ticket),
              enabled: transactionRepo.ticketRemainingKg(ticket) > 0.05,
              onToggle: () => _toggleTicket(ticket),
              kgController: _onTickets.contains(ticket.id)
                  ? _kgOf('t:${ticket.id}')
                  : null,
            ),
      ],
    );
  }

  Widget _warehouseBlock() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Nguồn 2 — kho đại lý',
          style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: ink),
        ),
        const SizedBox(height: 6),
        if (_dealers.isEmpty)
          const Text(
            'Chưa có kho đại lý (OTP + tab Đối tác). Vẫn chốt được bằng phiếu cân.',
            style: TextStyle(fontSize: 11, color: muted, height: 1.4),
          )
        else
          for (final dealer in _dealers)
            _sourceRow(
              selected: _onWarehouses.contains(dealer.id),
              title: dealer.tenDaiLy,
              remain: () {
                transactionRepo.rememberWarehouseStock(
                  dealer.id,
                  dealer.tongTonKhoNguyenKg,
                );
                return transactionRepo.warehouseRemainingKg(dealer.id);
              }(),
              enabled: transactionRepo.warehouseRemainingKg(dealer.id) > 0.05,
              onToggle: () => _toggleWarehouse(dealer),
              kgController: _onWarehouses.contains(dealer.id)
                  ? _kgOf('w:${dealer.id}')
                  : null,
            ),
      ],
    );
  }

  Widget _sourceRow({
    required bool selected,
    required String title,
    required double remain,
    required bool enabled,
    required VoidCallback onToggle,
    TextEditingController? kgController,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Opacity(
        opacity: enabled || selected ? 1 : 0.45,
        child: Container(
          padding: const EdgeInsets.fromLTRB(8, 4, 8, 8),
          decoration: BoxDecoration(
            color: surfaceLift,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: selected ? clay : hairline),
          ),
          child: Column(
            children: [
              Row(
                children: [
                  Checkbox(
                    value: selected,
                    activeColor: clayDeep,
                    onChanged: enabled || selected ? (_) => onToggle() : null,
                  ),
                  Expanded(
                    child: Text(
                      '$title\nCòn ${remain.toStringAsFixed(1)} kg'
                      '${remain <= 0.05 ? ' — đã chốt hết' : ''}',
                      style: const TextStyle(fontSize: 12, color: ink, height: 1.35),
                    ),
                  ),
                ],
              ),
              if (selected && kgController != null)
                TextField(
                  controller: kgController,
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                  inputFormatters: [
                    FilteringTextInputFormatter.allow(RegExp(r'[\d.,]')),
                  ],
                  onChanged: (_) {
                    _formError = null;
                    _recalc();
                  },
                  decoration: InputDecoration(
                    labelText: 'Kg lấy lần này (tối đa ${remain.toStringAsFixed(1)})',
                    labelStyle: const TextStyle(fontSize: 11, color: muted),
                    isDense: true,
                    filled: true,
                    fillColor: sandTint,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: const BorderSide(color: hairline),
                    ),
                  ),
                ),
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
          decoration: InputDecoration(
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
          ),
        ),
      ],
    );
  }

  Widget _resultCard(PriceSimulationResult r) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: sandTint,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: hairline),
      ),
      child: Column(
        children: [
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
