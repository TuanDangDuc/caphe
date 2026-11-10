import 'package:flutter/material.dart';

import '../../../theme/app_theme.dart';
import '../../../utils/formatters.dart';
import '../data/partner_api_service.dart';
import '../models/advance_loan.dart';
import '../models/dealer.dart';
import 'advance_form.dart';

class AdvanceScreen extends StatefulWidget {
  const AdvanceScreen({
    super.key,
    required this.isWide,
  });

  final bool isWide;

  @override
  State<AdvanceScreen> createState() => _AdvanceScreenState();
}

class _AdvanceScreenState extends State<AdvanceScreen> {
  final PartnerApiService _apiService = PartnerApiService();

  String? filterDealerId;

  List<Dealer> dealers = [];
  List<AdvanceLoan> loans = [];

  bool isLoading = true;
  String? errorMessage;

  double get totalOutstanding => loans
      .where((loan) => !loan.daTatToan)
      .fold(
        0.0,
        (sum, loan) => sum + loan.duNoConLai,
      );

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  // Tải dữ liệu đại lý và khoản ứng từ backend
  Future<void> _loadData() async {
    if (!mounted) return;

    setState(() {
      isLoading = true;
      errorMessage = null;
    });

    try {
      final loadedDealers = await _apiService.getDealers();

      final loadedLoans = await _apiService.getLoans(
        dealers: loadedDealers,
        daiLyId: filterDealerId,
      );

      if (!mounted) return;

      setState(() {
        dealers = loadedDealers;
        loans = loadedLoans;
        isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        isLoading = false;
        errorMessage = e.toString().replaceFirst(
          'Exception: ',
          '',
        );
      });
    }
  }

  // Lọc khoản ứng theo đại lý
  Future<void> _filterByDealer(String? dealerId) async {
    setState(() {
      filterDealerId = dealerId;
    });

    await _loadData();
  }

  // Mở biểu mẫu tạo khoản ứng
  Future<void> _openForm() async {
    if (isLoading) return;

    if (dealers.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Vui lòng thêm đại lý trước khi tạo khoản ứng.',
          ),
        ),
      );
      return;
    }

    final result = await showModalBottomSheet<AdvanceLoan>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => AdvanceForm(
        dealers: dealers,
      ),
    );

    if (result == null || !mounted) return;

    try {
      await _apiService.createLoan(
        result,
        dealers: dealers,
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Tạo khoản ứng thành công.'),
        ),
      );

      await _loadData();
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
content: Text(
            'Không thể tạo khoản ứng: ${e.toString().replaceFirst('Exception: ', '')}',
          ),
        ),
      );
    }
  }

  // Xóa khoản ứng trên backend
  Future<void> _deleteLoan(AdvanceLoan loan) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Xóa khoản ứng?'),
        content: Text(
          'Bạn có chắc muốn xóa khoản ứng của ${loan.tenDaiLy} không?',
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(dialogContext, false);
            },
            child: const Text('Hủy'),
          ),
          FilledButton(
            onPressed: () {
              Navigator.pop(dialogContext, true);
            },
            style: FilledButton.styleFrom(
              backgroundColor: Colors.red,
            ),
            child: const Text('Xóa'),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;

    try {
      await _apiService.deleteLoan(loan.id);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Đã xóa khoản ứng.'),
        ),
      );

      await _loadData();
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Không thể xóa khoản ứng: ${e.toString().replaceFirst('Exception: ', '')}',
          ),
        ),
      );
    }
  }
@override
  Widget build(BuildContext context) {
    final p = widget.isWide ? 32.0 : 18.0;

    return Scaffold(
      backgroundColor: const Color(0xFFF5F4EF),
      body: RefreshIndicator(
        onRefresh: _loadData,
        child: ListView(
          padding: EdgeInsets.fromLTRB(p, 24, p, 30),
          children: [
            if (widget.isWide) ...[
              const Text(
                'ĐỐI TÁC',
                style: TextStyle(
                  color: muted,
                  fontSize: 9,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1.1,
                ),
              ),
              const SizedBox(height: 6),
              Row(
                children: [
                  const Expanded(
                    child: Text(
                      'Khoản ứng trước',
                      style: TextStyle(
                        color: forest,
                        fontSize: 24,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  FilledButton.icon(
                    onPressed: isLoading ? null : _openForm,
                    icon: const Icon(Icons.add_rounded, size: 18),
                    label: const Text('Tạo khoản ứng'),
                    style: FilledButton.styleFrom(
                      backgroundColor: forest,
                      foregroundColor: surfaceLift,
                      side: const BorderSide(color: graphite),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 12,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              const Text(
                'Theo dõi tiền mặt và vật tư đã ứng, tính lãi theo tháng.',
                style: TextStyle(color: muted, fontSize: 11),
              ),
              const SizedBox(height: 20),
            ],

            if (isLoading) ...[
              const SizedBox(height: 40),
              const Center(
                child: CircularProgressIndicator(color: forest),
              ),
              const SizedBox(height: 12),
              const Center(
                child: Text(
                  'Đang tải dữ liệu khoản ứng...',
                  style: TextStyle(color: muted, fontSize: 11),
                ),
              ),
            ] else if (errorMessage != null) ...[
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: surfaceLift,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: graphite),
                ),
                child: Column(
                  children: [
                    const Icon(
                      Icons.cloud_off_outlined,
color: Colors.redAccent,
                      size: 32,
                    ),
                    const SizedBox(height: 10),
                    const Text(
                      'Không thể tải dữ liệu',
                      style: TextStyle(
                        color: ink,
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      errorMessage!,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: muted,
                        fontSize: 11,
                      ),
                    ),
                    const SizedBox(height: 12),
                    FilledButton.icon(
                      onPressed: _loadData,
                      icon: const Icon(Icons.refresh),
                      label: const Text('Thử lại'),
                      style: FilledButton.styleFrom(
                        backgroundColor: forest,
                        foregroundColor: surfaceLift,
                      ),
                    ),
                  ],
                ),
              ),
            ] else ...[
              if (loans.isNotEmpty && totalOutstanding > 0) ...[
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: irisGlow,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Tổng dư nợ còn lại',
                              style: TextStyle(
                                color: Colors.white70,
                                fontSize: 10,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '${formatCurrency(totalOutstanding)} đ',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 22,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const Icon(
                        Icons.account_balance_wallet_outlined,
                        color: Colors.white54,
                        size: 32,
                      ),
                    ],
                  ),
                ),
const SizedBox(height: 14),
              ],

              if (dealers.isNotEmpty) ...[
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      _filterChip(
                        'Tất cả',
                        filterDealerId == null,
                        () => _filterByDealer(null),
                      ),
                      const SizedBox(width: 8),
                      for (final dealer in dealers) ...[
                        _filterChip(
                          dealer.tenDaiLy,
                          filterDealerId == dealer.id,
                          () => _filterByDealer(dealer.id),
                        ),
                        const SizedBox(width: 8),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 14),
              ],

              if (loans.isEmpty)
                _emptyState()
              else
                for (final loan in loans) ...[
                  _AdvanceLoanCard(
                    loan: loan,
                    onDelete: () => _deleteLoan(loan),
                  ),
                  const SizedBox(height: 10),
                ],
            ],

            if (!widget.isWide) const SizedBox(height: 80),
          ],
        ),
      ),
      floatingActionButton: widget.isWide
          ? null
          : FloatingActionButton(
              onPressed: isLoading || errorMessage != null
                  ? null
                  : _openForm,
              backgroundColor: forest,
              foregroundColor: surfaceLift,
              shape: const CircleBorder(
                side: BorderSide(color: graphite),
              ),
              child: const Icon(Icons.add_rounded),
            ),
    );
  }

  Widget _filterChip(
    String label,
    bool selected,
    VoidCallback onTap,
  ) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 8,
        ),
        decoration: BoxDecoration(
          color: selected ? forest : surfaceLift,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: selected ? forest : graphite,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: selected ? surfaceLift : ink,
            fontSize: 11,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }

  Widget _emptyState() {
    return Container(
      padding: const EdgeInsets.symmetric(
        vertical: 48,
        horizontal: 20,
      ),
      decoration: BoxDecoration(
        color: surfaceLift,
        borderRadius: BorderRadius.circular(16),
border: Border.all(color: graphite),
      ),
      child: const Column(
        children: [
          Icon(
            Icons.account_balance_wallet_outlined,
            size: 32,
            color: forestLight,
          ),
          SizedBox(height: 12),
          Text(
            'Chưa có khoản ứng nào',
            style: TextStyle(
              color: ink,
              fontSize: 13,
              fontWeight: FontWeight.w700,
            ),
          ),
          SizedBox(height: 6),
          Text(
            'Ghi nhận các khoản tiền mặt hoặc vật tư đã ứng để theo dõi lãi suất.',
            style: TextStyle(
              color: muted,
              fontSize: 11,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

// Thẻ hiển thị khoản ứng
class _AdvanceLoanCard extends StatelessWidget {
  const _AdvanceLoanCard({
    required this.loan,
    required this.onDelete,
  });

  final AdvanceLoan loan;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final isDone = loan.daTatToan;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDone
            ? const Color(0xFFF8F8F5)
            : surfaceLift,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isDone
              ? graphite.withValues(alpha: 0.5)
              : graphite,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: isDone
                      ? graphite.withValues(alpha: 0.3)
                      : gold.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  loan.loaiUng.contains('Vật tư')
                      ? Icons.eco_outlined
                      : Icons.account_balance_wallet_outlined,
                  color: isDone ? muted : gold,
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      loan.loaiUng,
                      style: TextStyle(
                        color: isDone ? muted : ink,
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        decoration: isDone
                            ? TextDecoration.lineThrough
                            : null,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      loan.tenDaiLy,
                      style: const TextStyle(
                        color: muted,
                        fontSize: 10,
                      ),
                    ),
                  ],
                ),
              ),
              GestureDetector(
                onTap: onDelete,
                child: const Icon(
                  Icons.close_rounded,
                  size: 18,
                  color: muted,
                ),
              ),
            ],
          ),

          const SizedBox(height: 14),

          if (!isDone) ...[
            const Divider(
              color: graphite,
              height: 1,
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _stat(
'Gốc vay',
                    '${formatCurrency(loan.soTienGoc)} đ',
                  ),
                ),
                Expanded(
                  child: _stat(
                    'Lãi suất',
                    '${loan.laiSuatThoaThuan}%/tháng',
                  ),
                ),
                Expanded(
                  child: _stat(
                    'Số tháng',
                    '${loan.thangDaVay} tháng',
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 12,
                vertical: 10,
              ),
              decoration: BoxDecoration(
                color: const Color(0xFFFFF3E0),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: gold.withValues(alpha: 0.4),
                ),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.warning_amber_rounded,
                    color: gold,
                    size: 15,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Dư nợ: ${formatCurrency(loan.duNoConLai)} đ  ·  Lãi lũy kế: ~${formatCurrency(loan.laiLuyKe)} đ',
                      style: const TextStyle(
                        color: irisGlow,
                        fontSize: 10,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ] else ...[
            Row(
              children: [
                const Icon(
                  Icons.check_circle_rounded,
                  color: statusGreen,
                  size: 15,
                ),
                const SizedBox(width: 6),
                const Text(
                  'Đã tất toán',
                  style: TextStyle(
                    color: statusGreen,
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const Spacer(),
                Text(
                  'Gốc: ${formatCurrency(loan.soTienGoc)} đ',
                  style: const TextStyle(
                    color: muted,
                    fontSize: 10,
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _stat(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            color: muted,
            fontSize: 9,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          value,
style: const TextStyle(
            color: ink,
            fontSize: 11,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }
}
