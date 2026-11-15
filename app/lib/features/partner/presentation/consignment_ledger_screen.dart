import 'package:flutter/material.dart';

import '../../../data/app_scope.dart';
import '../../../models/virtual_consignment.dart';
import '../../../services/pricing_simulation_service.dart';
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
          ),
        );
      }

      if (!mounted) return;

      setState(() {
        _loans = loans;
        _consignments = loadedConsignments;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _isLoading = false;
        _errorMessage = e.toString();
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
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Đã cập nhật phiếu cân thành công!'),
              ),
            );
          }
        },
      ),
    );
  }
Future<void> _showSimulation(VirtualConsignment item) async {
    final priceController = TextEditingController(
      text: item.donGia > 0
          ? item.donGia.toStringAsFixed(0)
          : '115000',
    );

    final weightController = TextEditingController(
      text: item.weightKg.toStringAsFixed(0),
    );

    PriceSimulationResult? result;
    String? error;

    final loans = _getDealerLoans(item.dealerId);

    await showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: const Text('Mô phỏng chốt giá'),
              content: SingleChildScrollView(
                child: SizedBox(
                  width: 420,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Phiếu: ${item.id}'),
                      Text('Đại lý: ${item.dealer}'),
                      const SizedBox(height: 16),
                      TextField(
                        controller: weightController,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: 'Khối lượng chốt (kg)',
                          border: OutlineInputBorder(),
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: priceController,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: 'Đơn giá chốt (đ/kg)',
                          border: OutlineInputBorder(),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text('Khoản ứng còn dư nợ: ${loans.length}'),
                      const SizedBox(height: 12),
                      if (error != null)
                        Text(
                          error!,
                          style: const TextStyle(color: Colors.red),
                        ),
                      if (result != null) ...[
                        const Divider(),
                        _buildInfoRow(
                          'Tổng tiền bán',
                          '${_formatNumber(result!.tongTienBan)} đ',
                        ),
                        _buildInfoRow(
                          'Tiền gốc cần trừ',
                          '${_formatNumber(result!.tienGocCanTru)} đ',
                        ),
                        _buildInfoRow(
                          'Tiền lãi phát sinh',
                          '${_formatNumber(result!.tienLaiPhatSinh)} đ',
                        ),
_buildInfoRow(
                          'Tổng khấu trừ',
                          '${_formatNumber(result!.tongKhauTruCongNo)} đ',
                        ),
                        _buildInfoRow(
                          'Thực lĩnh dự kiến',
                          '${_formatNumber(result!.tienThucLinh)} đ',
                        ),
_buildInfoRow(
                          'Dư nợ gốc còn lại',
                          '${_formatNumber(result!.duNoGocConLaiSauChot)} đ',
                        ),
                        _buildInfoRow(
                          'Khối lượng còn lại',
                          '${_formatNumber(result!.khoiLuongTonConLaiKg)} kg',
                        ),
                        const SizedBox(height: 8),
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
                  onPressed: () => Navigator.pop(dialogContext),
                  child: const Text('Đóng'),
                ),
                FilledButton.icon(
                  onPressed: () {
                    final weight = _toDouble(weightController.text);
                    final price = _toDouble(priceController.text);

                    if (weight <= 0 || price <= 0) {
                      setDialogState(() {
                        error =
                            'Vui lòng nhập khối lượng và đơn giá hợp lệ.';
                        result = null;
                      });
                      return;
                    }

                    if (weight > item.weightKg) {
                      setDialogState(() {
                        error =
                            'Khối lượng chốt không được vượt quá khối lượng thực nhận.';
                        result = null;
                      });
                      return;
                    }

                    try {
                      final simulation =
                          _pricingService.simulatePriceClosure(
                        khoiLuongTonHienTaiKg: item.weightKg,
                        khoiLuongChotKg: weight,
                        donGiaDaiLyChot: price,
                        loans: loans,
                      );

                      setDialogState(() {
                        result = simulation;
                        error = null;
                      });
                    } catch (e) {
                      setDialogState(() {
                        error = 'Không thể mô phỏng: $e';
                        result = null;
                      });
                    }
                  },
                  icon: const Icon(Icons.calculate),
                  label: const Text('Tính thử'),
                ),
              ],
            );
          },
        );
      },
    );

    priceController.dispose();
    weightController.dispose();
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
          _error = 'Không thể lưu: $e';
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
