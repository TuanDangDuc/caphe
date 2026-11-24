import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;

import '../../../data/app_scope.dart';
import '../../../models/virtual_consignment.dart';
import '../../../services/pricing_simulation_service.dart';
import '../../../services/weighing_calculator_service.dart';
import '../../../ui/widgets/ui_kit.dart';
import '../../transaction/data/transaction_repository.dart';
import '../data/partner_api_service.dart';
import '../models/dealer.dart';
import '../models/advance_loan.dart';

class ConsignmentLedgerScreen extends StatefulWidget {
  const ConsignmentLedgerScreen({
    super.key,
    required this.isWide,
    this.onOpenSimulation,
    this.api,
    this.pricingService,
  });

  final bool isWide;
  final ValueChanged<VirtualConsignment>? onOpenSimulation;
  final PartnerApiService? api;
  final PricingSimulationService? pricingService;

  @override
  State<ConsignmentLedgerScreen> createState() =>
      _ConsignmentLedgerScreenState();
}

class _ConsignmentLedgerScreenState
    extends State<ConsignmentLedgerScreen> {
  late final PartnerApiService _api = widget.api ?? PartnerApiService();

  late final PricingSimulationService _pricingService =
      widget.pricingService ?? const PricingSimulationService();

  final TextEditingController _searchController =
      TextEditingController();

  List<VirtualConsignment> _consignments = [];
  List<AdvanceLoan> _loans = [];

  bool _isLoading = true;
  String? _errorMessage;
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  double _toDouble(dynamic value) {
    if (value == null) return 0;

    if (value is num) {
      return value.toDouble();
    }

    return double.tryParse(
          value.toString().replaceAll(',', '.'),
        ) ??
        0;
  }

  int _toInt(dynamic value) {
    if (value == null) return 0;

    if (value is num) {
      return value.toInt();
    }

    return int.tryParse(value.toString()) ?? 0;
  }

  String _toText(dynamic value) {
    return value?.toString() ?? '';
  }

  String _friendlyError(Object e) => _friendlyLedgerError(e);

  Future<void> _loadData() async {
    if (!mounted) return;

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final dealers = await _api.getDealers();
      final seasons = await _api.getSeasons();
      final receipts = await _api.getConsignments();
      final loans = await _api.getLoans(dealers: dealers);

      final dealerMap = <String, Dealer>{
        for (final dealer in dealers) dealer.id: dealer,
      };

      final seasonMap = <String, Map<String, dynamic>>{
        for (final season in seasons)
          _toText(season['id']): season,
      };

      final loadedConsignments = <VirtualConsignment>[];

      for (final receipt in receipts) {
        final dealerId = _toText(receipt['daiLyId']);
        final seasonId = _toText(receipt['muaVuId']);

        final dealer = dealerMap[dealerId];
        final season = seasonMap[seasonId];

        loadedConsignments.add(
          VirtualConsignment(
            id: _toText(receipt['id']),
            dealer: dealer?.tenDaiLy ?? 'Đại lý không xác định',
            cropYear: _toInt(season?['namCanhTac']),
            weightKg: _toDouble(
              receipt['khoiLuongThucNhanKg'],
            ),
            note: _toText(receipt['loaiXuLy']),
            dealerId: dealerId,
            muaVuId: seasonId,
            donGia: _toDouble(receipt['donGiaGiaoDich']),
            thanhTien: _toDouble(receipt['thanhTien']),
            tongSoCanKg: _toDouble(receipt['tongSoCanKg']),
            coTruBi: receipt['coTruBi'] == true || receipt['coTruBi'] == 1,
            soLuongBao: _toDouble(receipt['soLuongBao']),
            trongLuongVoBao: _toDouble(receipt['trongLuongVoBao']),
            doAmDoDuoc: _toDouble(receipt['doAmDoDuoc']),
            doTapDoDuoc: _toDouble(receipt['doTapDoDuoc']),
            soKyTruThucTe: _toDouble(receipt['soKyTruThucTe']),
            coDuDiTruChuan: receipt['coDuDiTruChuan'] == true ||
                receipt['coDuDiTruChuan'] == 1,
          ),
        );
      }

      if (widget.api == null) {
        final existingIds = {for (final c in loadedConsignments) c.id};
        for (final t in transactionRepo.getTickets()) {
          if (existingIds.contains(t.id)) continue;
          loadedConsignments.add(
            VirtualConsignment(
              id: t.id,
              dealer: t.tenDaiLy.isEmpty ? 'Đại lý không xác định' : t.tenDaiLy,
              cropYear: t.ngayCan.year,
              weightKg: t.khoiLuongThucNhanKg,
              note: t.loaiXuLy,
              dealerId: t.daiLyId,
              muaVuId: t.muaVuId,
              donGia: t.donGiaGiaoDich,
              thanhTien: t.thanhTien,
              tongSoCanKg: t.tongSoCanKg,
              coTruBi: t.coTruBi,
              soLuongBao: t.soLuongBao,
              trongLuongVoBao: t.trongLuongVoBao,
              doAmDoDuoc: t.doAmDoDuoc,
              doTapDoDuoc: t.doTapDoDuoc,
              soKyTruThucTe: t.soKyTruThucTe,
              coDuDiTruChuan: t.coDuDiTruChuan,
            ),
          );
        }
      }

      if (!mounted) return;

      setState(() {
        _loans = loans;
        _consignments = loadedConsignments;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      if (widget.api == null && transactionRepo.getTickets().isNotEmpty) {
        final localConsignments = [
          for (final t in transactionRepo.getTickets())
            VirtualConsignment(
              id: t.id,
              dealer: t.tenDaiLy.isEmpty ? 'Đại lý không xác định' : t.tenDaiLy,
              cropYear: t.ngayCan.year,
              weightKg: t.khoiLuongThucNhanKg,
              note: t.loaiXuLy,
              dealerId: t.daiLyId,
              muaVuId: t.muaVuId,
              donGia: t.donGiaGiaoDich,
              thanhTien: t.thanhTien,
              tongSoCanKg: t.tongSoCanKg,
              coTruBi: t.coTruBi,
              soLuongBao: t.soLuongBao,
              trongLuongVoBao: t.trongLuongVoBao,
              doAmDoDuoc: t.doAmDoDuoc,
              doTapDoDuoc: t.doTapDoDuoc,
              soKyTruThucTe: t.soKyTruThucTe,
              coDuDiTruChuan: t.coDuDiTruChuan,
            ),
        ];
        setState(() {
          _consignments = localConsignments;
          _isLoading = false;
          _errorMessage = null;
        });
        return;
      }

      setState(() {
        _isLoading = false;
        _errorMessage = _friendlyError(e);
      });
    }
  }

  List<VirtualConsignment> get _filteredConsignments {
    final query = _searchQuery.trim().toLowerCase();

    if (query.isEmpty) {
      return _consignments;
    }

    return _consignments.where((item) {
      return item.id.toLowerCase().contains(query) ||
          item.dealer.toLowerCase().contains(query) ||
          item.note.toLowerCase().contains(query);
    }).toList();
  }

  double get _totalWeight {
    return _consignments.fold(
      0,
      (total, item) => total + item.weightKg,
    );
  }

  int get _dealerCount {
    return _consignments
        .map((item) => item.dealerId)
        .where((id) => id.isNotEmpty)
        .toSet()
        .length;
  }

  List<AdvanceLoanRecord> _getDealerLoans(String dealerId) {
    return _loans
        .whereType<AdvanceLoan>()
        .where(
          (loan) =>
              loan.daiLyId == dealerId &&
              !loan.daTatToan &&
              loan.duNoConLai > 0,
        )
        .map(
          (loan) => AdvanceLoanRecord(
            id: loan.id,
            daiLyId: loan.daiLyId,
            loaiUng: loan.loaiUng,
            soTienGoc: loan.soTienGoc,
            laiSuatThoaThuan: loan.laiSuatThoaThuan,
ngayUng: loan.ngayUng,
            duNoConLai: loan.duNoConLai,
            daTatToan: loan.daTatToan,
          ),
        )
        .toList();
  }
String _formatNumber(double value) {
    return value.toStringAsFixed(0).replaceAllMapped(
          RegExp(r'\B(?=(\d{3})+(?!\d))'),
          (match) => '.',
        );
  }

  Widget _buildSummaryCard(
    String title,
    String value,
    IconData icon,
  ) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.grey.shade200),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(
              icon,
              color: Colors.green.shade700,
              size: 22,
            ),
            const SizedBox(height: 10),
            Text(
              value,
              style: const TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              title,
              style: TextStyle(
                fontSize: 11,
                color: Colors.grey.shade600,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(String title, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 7),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 145,
            child: Text(
              title,
              style: TextStyle(
                color: Colors.grey.shade600,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildConsignmentCard(VirtualConsignment item) {
    double baseCost = 0.0;
    try {
      baseCost = AppScope.read(context).costPerKg();
    } catch (_) {}
    final effectiveBase = baseCost > 0 ? baseCost : 40000.0;
    final report = _pricingService.calculateDynamicBreakEvenPrice(
      baseBreakEvenPricePerKg: effectiveBase,
      consignedWeightKg: item.weightKg,
      loans: _getDealerLoans(item.dealerId),
    );

    final showWarning = (item.donGia > 0 &&
            item.donGia < report.currentDynamicBreakEvenPricePerKg) ||
        report.isErosionWarning;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 1,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    item.id,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                ),
                const Text(
                  'PHIẾU CÂN',
                  style: TextStyle(
                    color: Colors.green,
                    fontWeight: FontWeight.bold,
                    fontSize: 11,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            _buildInfoRow('Đại lý', item.dealer),
            _buildInfoRow(
              'Năm canh tác',
              item.cropYear == 0
                  ? 'Chưa xác định'
                  : item.cropYear.toString(),
            ),
            _buildInfoRow(
              'Khối lượng thực nhận',
              '${_formatNumber(item.weightKg)} kg',
            ),
            _buildInfoRow(
              'Đơn giá giao dịch',
              '${_formatNumber(item.donGia)} đ/kg',
            ),
            _buildInfoRow(
              'Thành tiền',
              '${_formatNumber(item.thanhTien)} đ',
            ),
            if (item.note.isNotEmpty)
              _buildInfoRow('Loại xử lý', item.note),
            if (showWarning) ...[
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFF8E1),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: const Color(0xFFFFB300)),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(
                      Icons.warning_amber_rounded,
                      color: Color(0xFFE65100),
                      size: 20,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            item.donGia > 0 &&
                                    item.donGia <
                                        report.currentDynamicBreakEvenPricePerKg
                                ? 'Cảnh báo: Giá ký gửi (${_formatNumber(item.donGia)} đ/kg) thấp hơn giá hòa vốn (${_formatNumber(report.currentDynamicBreakEvenPricePerKg)} đ/kg).'
                                : 'Cảnh báo: Lãi vay đang xói mòn lợi nhuận. Giá hòa vốn: ${_formatNumber(report.currentDynamicBreakEvenPricePerKg)} đ/kg.',
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFFBF360C),
                            ),
                          ),
                          if (report.monthlyBreakEvenIncreasePerKg > 0) ...[
                            const SizedBox(height: 2),
                            Text(
                              'Lãi vay làm tăng giá hòa vốn: +${_formatNumber(report.monthlyBreakEvenIncreasePerKg)} đ/kg/tháng.',
                              style: const TextStyle(
                                fontSize: 11,
                                color: Color(0xFFE65100),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _showEditConsignmentDialog(item),
                    icon: const Icon(Icons.edit_outlined, size: 18),
                    label: const Text('Sửa phiếu'),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () {
                      if (widget.onOpenSimulation != null) {
                        widget.onOpenSimulation!(item);
                      } else {
                        _showSimulation(item);
                      }
                    },
                    icon: const Icon(Icons.calculate_outlined, size: 18),
                    label: const Text('Chốt giá thử'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _showEditConsignmentDialog(VirtualConsignment item) async {
    await showDialog<void>(
      context: context,
      builder: (dialogContext) => _EditConsignmentDialog(
        item: item,
        onSave: (weight, price, note) async {
          final requestBody = <String, dynamic>{
            'khoiLuongThucNhanKg': weight,
            'donGiaGiaoDich': price,
            'thanhTien': weight * price,
            'loaiXuLy': note,
            if (item.dealerId.isNotEmpty) 'daiLyId': item.dealerId,
            if (item.muaVuId.isNotEmpty) 'muaVuId': item.muaVuId,
          };
          await _api.updateConsignment(item.id, requestBody);
          await _loadData();
          if (widget.api == null) {
            unawaited(transactionRepo.syncNow());
          }
          if (mounted) {
            showAppToast(context, 'Đã cập nhật phiếu cân thành công!');
          }
        },
      ),
    );
  }
  Future<void> _showSimulation(VirtualConsignment item) async {
    final loans = _getDealerLoans(item.dealerId);
    await showDialog<void>(
      context: context,
      builder: (dialogContext) => _SimulateConsignmentDialog(
        item: item,
        loans: loans,
        pricingService: _pricingService,
      ),
    );
  }
@override
  Widget build(BuildContext context) {
    final items = _filteredConsignments;

    return Scaffold(
      backgroundColor: const Color(0xFFF5F7F5),
      body: RefreshIndicator(
        onRefresh: _loadData,
        child: _isLoading
            ? const Center(
                child: CircularProgressIndicator(),
              )
            : _errorMessage != null
                ? ListView(
                    children: [
                      const SizedBox(height: 100),
                      const Icon(
                        Icons.cloud_off,
                        size: 48,
                        color: Colors.grey,
                      ),
                      const SizedBox(height: 12),
                      const Center(
                        child: Text(
                          'Không tải được dữ liệu phiếu cân.',
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.all(20),
                        child: Text(
                          _errorMessage!,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: Colors.grey.shade700,
                            fontSize: 12,
                          ),
                        ),
                      ),
                      Center(
                        child: ElevatedButton.icon(
                          onPressed: _loadData,
                          icon: const Icon(Icons.refresh),
                          label: const Text('Thử lại'),
                        ),
                      ),
                    ],
                  )
                : ListView(
                    padding: const EdgeInsets.all(16),
                    children: [
                      const Text(
                        'Sổ ký gửi',
                        style: TextStyle(
                          fontSize: 23,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Danh sách phiếu cân được tải từ máy chủ.',
                        style: TextStyle(
                          color: Colors.grey.shade600,
                        ),
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          _buildSummaryCard(
                            'Tổng khối lượng',
                            '${_formatNumber(_totalWeight)} kg',
                            Icons.scale_outlined,
                          ),
                          const SizedBox(width: 10),
                          _buildSummaryCard(
                            'Số phiếu',
                            _consignments.length.toString(),
Icons.receipt_long_outlined,
                          ),
                          const SizedBox(width: 10),
                          _buildSummaryCard(
                            'Số đại lý',
                            _dealerCount.toString(),
                            Icons.store_outlined,
                          ),
                        ],
                      ),
                      const SizedBox(height: 18),
                      TextField(
                        controller: _searchController,
                        autocorrect: false,
                        smartDashesType: SmartDashesType.disabled,
                        smartQuotesType: SmartQuotesType.disabled,
                        onChanged: (value) {
                          setState(() {
                            _searchQuery = value;
                          });
                        },
                        decoration: InputDecoration(
                          hintText: 'Tìm mã phiếu, đại lý...',
                          prefixIcon: const Icon(Icons.search),
                          suffixIcon: _searchQuery.isEmpty
                              ? null
                              : IconButton(
                                  onPressed: () {
                                    _searchController.clear();
                                    setState(() {
                                      _searchQuery = '';
                                    });
                                  },
                                  icon: const Icon(Icons.clear),
                                ),
                          filled: true,
                          fillColor: Colors.white,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide.none,
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      if (items.isEmpty)
                        Padding(
                          padding: const EdgeInsets.symmetric(
                            vertical: 50,
                          ),
                          child: Column(
                            children: [
                              Icon(
                                Icons.inbox_outlined,
                                size: 52,
                                color: Colors.grey.shade400,
                              ),
                              const SizedBox(height: 12),
                              Text(
                                _consignments.isEmpty
                                    ? 'Chưa có phiếu cân nào trên máy chủ.'
                                    : 'Không tìm thấy phiếu phù hợp.',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: Colors.grey.shade600,
                                ),
                              ),
                            ],
),
                        )
                      else
                        ...items.map(_buildConsignmentCard),
                      const SizedBox(height: 20),
                    ],
                  ),
      ),
    );
  }
}

class _EditConsignmentDialog extends StatefulWidget {
  const _EditConsignmentDialog({
    required this.item,
    required this.onSave,
  });

  final VirtualConsignment item;
  final Future<void> Function(double weight, double price, String note) onSave;

  @override
  State<_EditConsignmentDialog> createState() => _EditConsignmentDialogState();
}

class _EditConsignmentDialogState extends State<_EditConsignmentDialog> {
  late final TextEditingController _weightController;
  late final TextEditingController _priceController;
  late final TextEditingController _processingController;

  String? _error;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _weightController = TextEditingController(
      text: widget.item.weightKg > 0
          ? widget.item.weightKg
              .toStringAsFixed(1)
              .replaceAll(RegExp(r'\.0$'), '')
          : '',
    );
    _priceController = TextEditingController(
      text: widget.item.donGia > 0
          ? widget.item.donGia.toStringAsFixed(0)
          : '',
    );
    _processingController = TextEditingController(text: widget.item.note);
  }

  @override
  void dispose() {
    _weightController.dispose();
    _priceController.dispose();
    _processingController.dispose();
    super.dispose();
  }

  double _toDouble(dynamic value) {
    if (value == null) return 0;
    if (value is num) return value.toDouble();
    return double.tryParse(value.toString().replaceAll(',', '.')) ?? 0;
  }

  Future<void> _submit() async {
    final weight = _toDouble(_weightController.text);
    final price = _toDouble(_priceController.text);
    final note = _processingController.text.trim();

    if (weight <= 0) {
      setState(() {
        _error = 'Khối lượng thực nhận phải lớn hơn 0.';
      });
      return;
    }

    setState(() {
      _isSaving = true;
      _error = null;
    });

    try {
      await widget.onSave(weight, price, note);
      if (mounted) {
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isSaving = false;
          _error = 'Không thể lưu: ${_friendlyLedgerError(e)}';
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Sửa phiếu cân'),
      content: SingleChildScrollView(
        child: SizedBox(
          width: 400,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Mã phiếu: ${widget.item.id}',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              Text(
                'Đại lý: ${widget.item.dealer}',
                style: TextStyle(color: Colors.grey.shade700),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _weightController,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: const InputDecoration(
                  labelText: 'Khối lượng thực nhận (kg) *',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _priceController,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: const InputDecoration(
                  labelText: 'Đơn giá giao dịch (đ/kg)',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _processingController,
                autocorrect: false,
                smartDashesType: SmartDashesType.disabled,
                smartQuotesType: SmartQuotesType.disabled,
                decoration: const InputDecoration(
                  labelText: 'Loại xử lý / ghi chú',
                  border: OutlineInputBorder(),
                ),
              ),
              if (_error != null) ...[
                const SizedBox(height: 12),
                Text(
                  _error!,
                  style: const TextStyle(color: Colors.red, fontSize: 13),
                ),
              ],
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: _isSaving ? null : () => Navigator.pop(context),
          child: const Text('Hủy'),
        ),
        FilledButton(
          onPressed: _isSaving ? null : _submit,
          child: _isSaving
              ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Colors.white,
                  ),
                )
              : const Text('Lưu thay đổi'),
        ),
      ],
    );
  }
}

String _friendlyLedgerError(Object e) {
  final raw = e.toString().replaceFirst('Exception: ', '').trim();
  if (e is TimeoutException ||
      e is http.ClientException ||
      raw.contains('SocketException') ||
      raw.contains('Connection refused') ||
      raw.contains('Failed host lookup') ||
      raw.contains('Network is unreachable')) {
    return 'Không kết nối được máy chủ. Vui lòng kiểm tra mạng và thử lại.';
  }
  return raw.isEmpty ? 'Có lỗi xảy ra. Vui lòng thử lại.' : raw;
}

class _SimulateConsignmentDialog extends StatefulWidget {
  const _SimulateConsignmentDialog({
    required this.item,
    required this.loans,
    required this.pricingService,
  });

  final VirtualConsignment item;
  final List<AdvanceLoanRecord> loans;
  final PricingSimulationService pricingService;

  @override
  State<_SimulateConsignmentDialog> createState() =>
      _SimulateConsignmentDialogState();
}

class _SimulateConsignmentDialogState
    extends State<_SimulateConsignmentDialog> {
  final _calculator = WeighingCalculatorService();

  late final TextEditingController _weightController;
  late final TextEditingController _priceController;
  late final TextEditingController _moistureController;
  late final TextEditingController _impurityController;
  late final TextEditingController _bagCountController;
  late final TextEditingController _bagWeightController;
  late final TextEditingController _overrideDeductionController;

  late bool _coTruBi;
  late bool _coDuDi;

  WeighingCalculationResult? _weighingResult;
  PriceSimulationResult? _priceResult;
  double _remainingWeightKg = 0;
  String? _error;

  String _fmtNum(double v) =>
      (v - v.roundToDouble()).abs() < 0.01
          ? v.round().toString()
          : v.toStringAsFixed(1);

  @override
  void initState() {
    super.initState();
    final item = widget.item;
    _coTruBi = item.coTruBi;
    _coDuDi = item.coDuDiTruChuan;
    _weightController = TextEditingController(
      text: item.weightKg > 0 ? _fmtNum(item.weightKg) : '',
    );
    _priceController = TextEditingController(
      text: item.donGia > 0 ? item.donGia.toStringAsFixed(0) : '115000',
    );
    _moistureController = TextEditingController(
      text: item.doAmDoDuoc > 0 ? _fmtNum(item.doAmDoDuoc) : '',
    );
    _impurityController = TextEditingController(
      text: item.doTapDoDuoc > 0 ? _fmtNum(item.doTapDoDuoc) : '',
    );
    _bagCountController = TextEditingController(
      text: item.soLuongBao > 0 ? _fmtNum(item.soLuongBao) : '',
    );
    _bagWeightController = TextEditingController(
      text: item.trongLuongVoBao > 0 ? _fmtNum(item.trongLuongVoBao) : '',
    );
    _overrideDeductionController = TextEditingController(
      text: item.coDuDiTruChuan && item.soKyTruThucTe > 0
          ? _fmtNum(item.soKyTruThucTe)
          : '',
    );
  }

  @override
  void dispose() {
    _weightController.dispose();
    _priceController.dispose();
    _moistureController.dispose();
    _impurityController.dispose();
    _bagCountController.dispose();
    _bagWeightController.dispose();
    _overrideDeductionController.dispose();
    super.dispose();
  }

  double _parseNum(String text) =>
      double.tryParse(text.trim().replaceAll(',', '.')) ?? 0;

  double _parsePrice(String text) =>
      double.tryParse(text.trim().replaceAll(',', '').replaceAll('.', '')) ??
      0;

  String _formatVnd(double value) => value
      .toStringAsFixed(0)
      .replaceAllMapped(RegExp(r'\B(?=(\d{3})+(?!\d))'), (_) => '.');

  void _calculate() {
    final weight = _parseNum(_weightController.text);
    final price = _parsePrice(_priceController.text);
    final maxWeight = widget.item.weightKg;

    if (weight <= 0 || price <= 0) {
      setState(() {
        _error = 'Vui lòng nhập khối lượng và đơn giá hợp lệ.';
        _weighingResult = null;
        _priceResult = null;
      });
      return;
    }
    if (maxWeight > 0 && weight > maxWeight + 0.05) {
      setState(() {
        _error = 'Khối lượng chốt không được vượt quá khối lượng thực nhận.';
        _weighingResult = null;
        _priceResult = null;
      });
      return;
    }

    final moistureRaw = _moistureController.text.trim();
    final moisture = moistureRaw.isEmpty ? 15.0 : _parseNum(moistureRaw);
    final impurity = _parseNum(_impurityController.text);
    final bagCount = _coTruBi ? _parseNum(_bagCountController.text) : 0.0;
    final bagWeight = _coTruBi ? _parseNum(_bagWeightController.text) : 0.0;
    final overrideKg = _coDuDi &&
            _overrideDeductionController.text.trim().isNotEmpty
        ? _parseNum(_overrideDeductionController.text)
        : null;

    final weighing = _calculator.calculateWeighing(
      tongSoCanKg: weight,
      coTruBi: _coTruBi,
      soLuongBao: bagCount,
      trongLuongVoBao: bagWeight,
      doAmDoDuoc: moisture,
      doTapDoDuoc: impurity,
      overrideActualDeductionKg: overrideKg,
      donGiaGiaoDich: price,
    );

    if (!weighing.isMoistureInKettRange && overrideKg == null) {
      setState(() {
        _error =
            'Độ ẩm trên 25% ngoài bảng Kett II — bật Dư dị để nhập kg trừ thỏa thuận.';
        _weighingResult = null;
        _priceResult = null;
      });
      return;
    }

    final netKg = math.min(weighing.khoiLuongThucNhanKg, weight);
    try {
      final simulation = widget.pricingService.simulatePriceClosure(
        khoiLuongTonHienTaiKg: maxWeight > 0 ? maxWeight : weight,
        khoiLuongChotKg: netKg,
        donGiaDaiLyChot: price,
        loans: widget.loans,
      );
      setState(() {
        _weighingResult = weighing;
        _priceResult = simulation;
        _remainingWeightKg = math.max(0.0, maxWeight - weight);
        _error = null;
      });
    } catch (e) {
      setState(() {
        _error = 'Không thể mô phỏng: ${_friendlyLedgerError(e)}';
        _weighingResult = null;
        _priceResult = null;
      });
    }
  }

  Widget _row(String title, String value, {bool bold = false}) => Padding(
        padding: const EdgeInsets.only(bottom: 6),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Text(
                title,
                style: TextStyle(
                  color: bold ? Colors.black87 : Colors.grey.shade700,
                  fontSize: 12.5,
                  fontWeight: bold ? FontWeight.w700 : FontWeight.normal,
                ),
              ),
            ),
            const SizedBox(width: 8),
            Text(
              value,
              style: TextStyle(
                fontWeight: bold ? FontWeight.bold : FontWeight.w600,
                fontSize: 13,
              ),
            ),
          ],
        ),
      );

  @override
  Widget build(BuildContext context) {
    final w = _weighingResult;
    final p = _priceResult;
    return AlertDialog(
      title: const Text('Mô phỏng chốt giá'),
      content: SingleChildScrollView(
        child: SizedBox(
          width: 420,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Phiếu: ${widget.item.id}'),
              Text('Đại lý: ${widget.item.dealer}'),
              const SizedBox(height: 12),
              TextField(
                controller: _weightController,
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                inputFormatters: [
                  FilteringTextInputFormatter.allow(RegExp(r'[\d.,]')),
                ],
                decoration: const InputDecoration(
                  labelText: 'Khối lượng chốt (kg)',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _moistureController,
                      keyboardType:
                          const TextInputType.numberWithOptions(decimal: true),
                      inputFormatters: [
                        FilteringTextInputFormatter.allow(RegExp(r'[\d.,]')),
                      ],
                      decoration: const InputDecoration(
                        labelText: 'Độ ẩm (%)',
                        hintText: '<15% không trừ',
                        border: OutlineInputBorder(),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: TextField(
                      controller: _impurityController,
                      keyboardType:
                          const TextInputType.numberWithOptions(decimal: true),
                      inputFormatters: [
                        FilteringTextInputFormatter.allow(RegExp(r'[\d.,]')),
                      ],
                      decoration: const InputDecoration(
                        labelText: 'Tạp chất (%)',
                        hintText: '>1% mới trừ',
                        border: OutlineInputBorder(),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                dense: true,
                title: const Text('Trừ bì vỏ bao', style: TextStyle(fontSize: 13)),
                value: _coTruBi,
                onChanged: (v) => setState(() => _coTruBi = v),
              ),
              if (_coTruBi)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _bagCountController,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(
                            labelText: 'Số bao',
                            border: OutlineInputBorder(),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: TextField(
                          controller: _bagWeightController,
                          keyboardType: const TextInputType.numberWithOptions(
                              decimal: true),
                          decoration: const InputDecoration(
                            labelText: 'Kg / bao',
                            border: OutlineInputBorder(),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                dense: true,
                title: const Text('Dư dị / kg trừ thỏa thuận',
                    style: TextStyle(fontSize: 13)),
                value: _coDuDi,
                onChanged: (v) => setState(() => _coDuDi = v),
              ),
              if (_coDuDi)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: TextField(
                    controller: _overrideDeductionController,
                    keyboardType:
                        const TextInputType.numberWithOptions(decimal: true),
                    decoration: const InputDecoration(
                      labelText: 'Kg trừ thực tế (kg)',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
              TextField(
                controller: _priceController,
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                decoration: const InputDecoration(
                  labelText: 'Đơn giá chốt (đ/kg)',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 8),
              Text('Khoản ứng còn dư nợ: ${widget.loans.length}'),
              const SizedBox(height: 8),
              if (_error != null)
                Text(
                  _error!,
                  style: const TextStyle(color: Colors.red, fontSize: 12.5),
                ),
              if (w != null && p != null) ...[
                const Divider(),
                _row('Khối lượng tịnh', '${w.khoiLuongTinhKg.toStringAsFixed(1)} kg'),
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
                  _row(
                    'Kg trừ thực tế (du di)',
                    '−${w.soKyTruThucTe.toStringAsFixed(1)} kg',
                  ),
                _row(
                  'Khối lượng thực nhận tính tiền',
                  '${w.khoiLuongThucNhanKg.toStringAsFixed(1)} kg',
                  bold: true,
                ),
                const Divider(),
                _row('Tổng tiền bán', '${_formatVnd(p.tongTienBan)} đ'),
                _row('Tiền gốc cần trừ', '${_formatVnd(p.tienGocCanTru)} đ'),
                _row('Tiền lãi phát sinh', '${_formatVnd(p.tienLaiPhatSinh)} đ'),
                _row('Tổng khấu trừ', '${_formatVnd(p.tongKhauTruCongNo)} đ'),
                _row('Thực lĩnh dự kiến', '${_formatVnd(p.tienThucLinh)} đ',
                    bold: true),
                _row(
                  'Dư nợ gốc còn lại',
                  '${_formatVnd(p.duNoGocConLaiSauChot)} đ',
                ),
                _row(
                  'Khối lượng còn lại',
                  '${_remainingWeightKg.toStringAsFixed(1)} kg',
                ),
                const SizedBox(height: 6),
                Text(
                  'Đây chỉ là kết quả mô phỏng, chưa ghi vào hệ thống.',
                  style: TextStyle(
                    color: Colors.orange.shade800,
                    fontSize: 12,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Đóng'),
        ),
        FilledButton.icon(
          onPressed: _calculate,
          icon: const Icon(Icons.calculate),
          label: const Text('Tính thử'),
        ),
      ],
    );
  }
}
