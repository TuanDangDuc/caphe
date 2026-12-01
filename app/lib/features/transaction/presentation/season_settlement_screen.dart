import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../data/app_scope.dart';
import '../../../data/app_store.dart';
import '../../../services/api/coffee_price_api.dart';
import '../../../services/farming_cycle_and_settlement_service.dart';
import '../../../theme/app_theme.dart';
import '../../../utils/formatters.dart';
import '../data/transaction_repository.dart';
import '../models/season_settlement_snapshot.dart';
import '../../../ui/widgets/price_board.dart';
import '../../../ui/widgets/ui_kit.dart';

/// Quyết toán mùa vụ — gọi hàm chuẩn, lấy số từ sổ, không bắt gõ tay.
class SeasonSettlementScreen extends StatefulWidget {
  const SeasonSettlementScreen({super.key});

  @override
  State<SeasonSettlementScreen> createState() => _SeasonSettlementScreenState();
}

class _SeasonSettlementScreenState extends State<SeasonSettlementScreen> {
  static const _settlement = FarmingCycleAndSettlementService();

  final closingCostController = TextEditingController();

  SeasonSettlementReport? _report;
  double _refPrice = 0;

  @override
  void initState() {
    super.initState();
    transactionRepo.addListener(_onRepoChanged);
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await _loadReferencePrice();
      if (mounted) _run();
    });
  }

  void _onRepoChanged() {
    if (mounted) _run();
  }

  @override
  void dispose() {
    transactionRepo.removeListener(_onRepoChanged);
    closingCostController.dispose();
    super.dispose();
  }

  Future<void> _loadReferencePrice() async {
    try {
      final sources = await activeCoffeePriceApi.fetchSources();
      final price = sources
          .map((s) => s.mainQuote?.price ?? 0)
          .firstWhere((p) => p > 0, orElse: () => 0);
      if (price > 0 && mounted) setState(() => _refPrice = price);
    } catch (_) {}
  }

  _Ledger _ledger(AppStore? store) {
    final expenses = store == null
        ? <KhoanChi>[]
        : store.expensesFor(store.seasonId);
    final expenseTotal = expenses.fold(0.0, (s, e) => s + e.soTien);
    final closing = double.tryParse(
          closingCostController.text.trim().replaceAll(',', ''),
        ) ??
        0;
    final soldKg = transactionRepo.totalGreenBeanKgSold();
    final unsoldKg = transactionRepo.remainingUnsoldKg();
    final totalGreenKg = math.max(store?.greenWeight() ?? 0.0, soldKg + unsoldKg);
    return _Ledger(
      tenVu: store?.season.ten ?? 'Vụ hiện tại',
      muaVuId: store?.seasonId ?? '',
      expenseCount: expenses.length,
      productionCost: expenseTotal,
      closingCost: closing > 0 ? closing : 0,
      loanInterest: transactionRepo.totalAccruedInterestOnClosures(),
      greenKg: totalGreenKg,
      revenue: transactionRepo.totalRealizedRevenue(),
      unsoldKg: unsoldKg,
      refPrice: _refPrice,
    );
  }

  void _run() {
    AppStore? store;
    try {
      store = AppScope.read(context);
    } catch (_) {}
    final ledger = _ledger(store);
    if (ledger.productionCost <= 0 &&
        ledger.greenKg <= 0 &&
        ledger.revenue <= 0) {
      setState(() => _report = null);
      return;
    }
    setState(() {
      _report = _settlement.calculateSeasonSettlement(
        expenseAmounts: [
          ledger.productionCost,
          if (ledger.closingCost > 0) ledger.closingCost,
        ],
        accruedLoanInterest: ledger.loanInterest,
        totalGreenBeanKg: ledger.greenKg,
        realizedRevenue: ledger.revenue,
        unsoldInventoryKg: ledger.unsoldKg,
        localReferencePricePerKg: ledger.refPrice,
      );
    });
  }

  Future<void> _save(_Ledger ledger) async {
    final report = _report;
    if (report == null) return;
    await transactionRepo.saveSeasonSettlement(
      SeasonSettlementSnapshot(
        id: transactionRepo.generateId('qt'),
        muaVuId: ledger.muaVuId,
        tenVu: ledger.tenVu,
        calculatedAt: DateTime.now(),
        report: report,
      ),
    );
    if (!mounted) return;
    showAppToast(context, 'Đã lưu bảng quyết toán vụ.');
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    AppStore? store;
    try {
      store = AppScope.of(context);
    } catch (_) {}
    final ledger = _ledger(store);
    final saved = transactionRepo.getLatestSeasonSettlement();

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
      children: [
        const Text(
          'Hàm chuẩn lấy chi phí vườn, phiếu cân, phiếu chốt và giá tham khảo. '
          'Chỉ nhập thêm chi phí tất toán nếu vụ đã kết thúc.',
          style: TextStyle(fontSize: 11, color: muted, height: 1.45),
        ),
        const SizedBox(height: 12),
        PriceBoard(
          title: 'Giá tham khảo',
          showOpenAll: true,
          onPickPrice: (price) {
            setState(() => _refPrice = price);
            _run();
          },
        ),
        const SizedBox(height: 12),
        _sourceCard(ledger),
        const SizedBox(height: 12),
        _field(
          'Chi phí quyết toán cuối vụ (đ) — không bắt buộc',
          closingCostController,
          hint: 'Vd: phí vận chuyển tất toán',
          onChanged: (_) => _run(),
        ),
        const SizedBox(height: 12),
        SizedBox(
          width: double.infinity,
          child: OutlinedButton.icon(
            onPressed: _run,
            icon: const Icon(Icons.calculate_outlined, size: 18),
            label: const Text('Tính quyết toán'),
            style: OutlinedButton.styleFrom(
              foregroundColor: clayDeep,
              side: const BorderSide(color: hairline),
            ),
          ),
        ),
        if (_report != null) ...[
          const SizedBox(height: 16),
          _reportCard(_report!),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: () => _save(ledger),
              style: FilledButton.styleFrom(
                backgroundColor: clayDeep,
                foregroundColor: surfaceLift,
                padding: const EdgeInsets.symmetric(vertical: 14),
              ),
              child: const Text('Lưu quyết toán vụ'),
            ),
          ),
        ] else
          const Padding(
            padding: EdgeInsets.only(top: 16),
            child: Text(
              'Chưa có chi phí, phiếu cân hoặc chốt giá để chạy hàm quyết toán.',
              style: TextStyle(fontSize: 11, color: muted),
            ),
          ),
        if (saved != null) ...[
          const SizedBox(height: 20),
          const Text(
            'Bản đã lưu gần nhất',
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: ink,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            '${saved.tenVu} · ${formatDateTime(saved.calculatedAt)}',
            style: const TextStyle(fontSize: 10, color: muted),
          ),
          const SizedBox(height: 8),
          _reportCard(saved.report, compact: true),
        ],
      ],
    );
  }

  Widget _sourceCard(_Ledger ledger) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: surfaceLift,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: hairline),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'SỐ LẤY TỪ SỔ · ${ledger.tenVu}',
            style: const TextStyle(
              fontSize: 9,
              fontWeight: FontWeight.w700,
              color: muted,
              letterSpacing: 0.4,
            ),
          ),
          const SizedBox(height: 8),
          _row(
            'Chi phí vườn (${ledger.expenseCount} khoản)',
            '${formatCurrency(ledger.productionCost)} đ',
          ),
          _row(
            'Lãi đã ghi trên phiếu chốt',
            '${formatCurrency(ledger.loanInterest)} đ',
          ),
          _row('Nhân từ phiếu cân', '${ledger.greenKg.toStringAsFixed(1)} kg'),
          _row(
            'Doanh thu bán & chốt',
            '${formatCurrency(ledger.revenue)} đ',
          ),
          _row('Tồn chưa bán', '${ledger.unsoldKg.toStringAsFixed(1)} kg'),
          _row(
            'Giá tham chiếu',
            ledger.refPrice <= 0
                ? 'Chưa có — bấm một nguồn giá ở trên'
                : '${formatCurrency(ledger.refPrice)} đ/kg',
          ),
        ],
      ),
    );
  }

  Widget _field(
    String label,
    TextEditingController c, {
    String? hint,
    ValueChanged<String>? onChanged,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label,
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: ink,
            )),
        const SizedBox(height: 4),
        TextField(
          controller: c,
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

  Widget _reportCard(
    SeasonSettlementReport r, {
    bool compact = false,
  }) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: compact ? surfaceLift : sandTint,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: hairline),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            compact ? 'KẾT QUẢ ĐÃ LƯU' : 'CHI TIẾT HÀM QUYẾT TOÁN',
            style: const TextStyle(
              fontSize: 9,
              fontWeight: FontWeight.w700,
              color: muted,
              letterSpacing: 0.4,
            ),
          ),
          if (!compact) ...[
            const SizedBox(height: 6),
            const Text(
              'All-in = chi phí vườn + chi phí tất toán + lãi chốt. '
              'Hòa vốn = all-in ÷ kg nhân. '
              'Giá trị vụ = doanh thu chốt + tồn × giá tham chiếu. '
              'Lời ước tính = giá trị vụ − all-in. '
              'ROI = lời ước tính ÷ all-in.',
              style: TextStyle(fontSize: 10, color: muted, height: 1.4),
            ),
          ],
          const SizedBox(height: 10),
          _row('Chi phí sản xuất', '${formatCurrency(r.totalProductionCost)} đ'),
          _row('Lãi vay / lãi chốt',
              '${formatCurrency(r.totalAccruedLoanInterest)} đ'),
          _row('Tổng all-in', '${formatCurrency(r.totalAllInCost)} đ'),
          _row('Kg nhân', '${r.totalGreenBeanKg.toStringAsFixed(1)} kg'),
          _row('Giá hòa vốn', '${formatCurrency(r.breakEvenPricePerKg)} đ/kg'),
          _row('Doanh thu đã bán', '${formatCurrency(r.realizedRevenue)} đ'),
          _row(
            'Định giá tồn (${r.unsoldInventoryKg.toStringAsFixed(1)} kg × ${formatCurrency(r.localReferencePricePerKg)})',
            '${formatCurrency(r.unsoldInventoryValuation)} đ',
          ),
          const Divider(height: 16),
          _row('Giá trị cả vụ', '${formatCurrency(r.totalSeasonValue)} đ',
              bold: true),
          _row(
            'Lời đã thực hiện (doanh thu − all-in)',
            '${formatCurrency(r.realizedNetProfit)} đ',
          ),
          _row(
            'Lời ròng ước tính',
            '${formatCurrency(r.estimatedTotalNetProfit)} đ',
            bold: true,
            valueColor:
                r.estimatedTotalNetProfit >= 0 ? olive : statusRed,
          ),
          _row('ROI', '${r.roiPercent.toStringAsFixed(1)} %'),
        ],
      ),
    );
  }

  Widget _row(String l, String v, {bool bold = false, Color? valueColor}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Flexible(
            child: Text(l, style: const TextStyle(fontSize: 11, color: muted)),
          ),
          Text(
            v,
            style: TextStyle(
              fontSize: bold ? 13 : 11,
              fontWeight: bold ? FontWeight.w800 : FontWeight.w600,
              color: valueColor ?? (bold ? clayDeep : ink),
            ),
          ),
        ],
      ),
    );
  }
}

class _Ledger {
  const _Ledger({
    required this.tenVu,
    required this.muaVuId,
    required this.expenseCount,
    required this.productionCost,
    required this.closingCost,
    required this.loanInterest,
    required this.greenKg,
    required this.revenue,
    required this.unsoldKg,
    required this.refPrice,
  });

  final String tenVu;
  final String muaVuId;
  final int expenseCount;
  final double productionCost;
  final double closingCost;
  final double loanInterest;
  final double greenKg;
  final double revenue;
  final double unsoldKg;
  final double refPrice;
}

String formatDateTime(DateTime d) =>
    '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year} '
    '${d.hour.toString().padLeft(2, '0')}:${d.minute.toString().padLeft(2, '0')}';
