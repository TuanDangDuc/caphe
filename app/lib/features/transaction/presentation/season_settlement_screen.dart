import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../services/farming_cycle_and_settlement_service.dart';
import '../../../theme/app_theme.dart';
import '../../../utils/formatters.dart';
import '../data/transaction_mock_repository.dart';
import '../models/season_settlement_snapshot.dart';

/// Quyết toán mùa vụ — gọi [FarmingCycleAndSettlementService.calculateSeasonSettlement].
class SeasonSettlementScreen extends StatefulWidget {
  const SeasonSettlementScreen({super.key});

  @override
  State<SeasonSettlementScreen> createState() => _SeasonSettlementScreenState();
}

class _SeasonSettlementScreenState extends State<SeasonSettlementScreen> {
  static const _settlement = FarmingCycleAndSettlementService();

  final chiPhiController = TextEditingController();
  final laiVayController = TextEditingController();
  final nhanKgController = TextEditingController();
  final doanhThuController = TextEditingController();
  final tonKgController = TextEditingController();
  final giaThamChieuController = TextEditingController();

  SeasonSettlementReport? _report;

  @override
  void dispose() {
    chiPhiController.dispose();
    laiVayController.dispose();
    nhanKgController.dispose();
    doanhThuController.dispose();
    tonKgController.dispose();
    giaThamChieuController.dispose();
    super.dispose();
  }

  void _fillFromLedger() {
    nhanKgController.text =
        transactionRepo.totalGreenBeanKgSold().toStringAsFixed(0);
    doanhThuController.text =
        transactionRepo.totalRealizedRevenue().toStringAsFixed(0);
    _recalculate();
  }

  double _parse(String text) =>
      double.tryParse(text.trim().replaceAll(',', '')) ?? 0;

  List<double> _parseExpenseList() {
    final parts = chiPhiController.text.split(RegExp(r'[;,]'));
    return parts
        .map((p) => double.tryParse(p.trim().replaceAll(',', '')) ?? 0)
        .where((v) => v > 0)
        .toList();
  }

  void _recalculate() {
    final expenses = _parseExpenseList();
    final greenKg = _parse(nhanKgController.text);
    if (expenses.isEmpty && greenKg <= 0) {
      setState(() => _report = null);
      return;
    }
    setState(() {
      _report = _settlement.calculateSeasonSettlement(
        expenseAmounts: _parseExpenseList(),
        accruedLoanInterest: _parse(laiVayController.text),
        totalGreenBeanKg: _parse(nhanKgController.text),
        realizedRevenue: _parse(doanhThuController.text),
        unsoldInventoryKg: _parse(tonKgController.text),
        localReferencePricePerKg: _parse(giaThamChieuController.text),
      );
    });
  }

  void _save() {
    final report = _report;
    if (report == null) return;
    transactionRepo.saveSeasonSettlement(
      SeasonSettlementSnapshot(
        id: transactionRepo.generateId('qt'),
        muaVuId: 'mv-001',
        tenVu: 'Vụ 2025–2026',
        calculatedAt: DateTime.now(),
        report: report,
      ),
    );
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Đã lưu bảng quyết toán vụ.')),
    );
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final saved = transactionRepo.getLatestSeasonSettlement();
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
      children: [
        const Text(
          'Tổng hợp chi phí, doanh thu đã chốt và tồn còn để tính lời/lỗ cả vụ.',
          style: TextStyle(fontSize: 11, color: muted, height: 1.45),
        ),
        const SizedBox(height: 12),
        OutlinedButton.icon(
          onPressed: _fillFromLedger,
          icon: const Icon(Icons.sync_rounded, size: 18),
          label: const Text('Lấy số từ phiếu cân & chốt giá'),
          style: OutlinedButton.styleFrom(
            foregroundColor: clayDeep,
            side: const BorderSide(color: hairline),
          ),
        ),
        const SizedBox(height: 14),
        _field(
          'Tổng chi phí sản xuất (đ; cách nhau dấu phẩy)',
          chiPhiController,
          hint: 'Vd: 20000000, 15000000',
          onChanged: (_) => _recalculate(),
        ),
        const SizedBox(height: 10),
        _field(
          'Lãi vay tích lũy (đ)',
          laiVayController,
          hint: 'Vd: 1000000',
          onChanged: (_) => _recalculate(),
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: _field(
                'Nhân bán (kg)',
                nhanKgController,
                hint: 'Vd: 3920',
                onChanged: (_) => _recalculate(),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _field(
                'Doanh thu đã thực hiện (đ)',
                doanhThuController,
                hint: 'Vd: 71210000',
                onChanged: (_) => _recalculate(),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: _field(
                'Tồn chưa bán (kg)',
                tonKgController,
                hint: 'Vd: 200',
                onChanged: (_) => _recalculate(),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _field(
                'Giá tham chiếu vùng (đ/kg)',
                giaThamChieuController,
                hint: 'Vd: 115000',
                onChanged: (_) => _recalculate(),
              ),
            ),
          ],
        ),
        if (_report != null) ...[
          const SizedBox(height: 16),
          _reportCard(_report!),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: _save,
              style: FilledButton.styleFrom(
                backgroundColor: clayDeep,
                foregroundColor: surfaceLift,
                padding: const EdgeInsets.symmetric(vertical: 14),
              ),
              child: const Text('Lưu quyết toán vụ'),
            ),
          ),
        ],
        if (saved != null) ...[
          const SizedBox(height: 20),
          const Text(
            'Bản đã lưu gần nhất',
            style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: ink),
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
          inputFormatters: [
            FilteringTextInputFormatter.allow(RegExp(r'[\d,;]+')),
          ],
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

  Widget _reportCard(SeasonSettlementReport r, {bool compact = false}) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: compact ? surfaceLift : sandTint,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: hairline),
      ),
      child: Column(
        children: [
          _row('Tổng chi phí + lãi', '${formatCurrency(r.totalAllInCost)} đ'),
          _row('Giá hòa vốn', '${formatCurrency(r.breakEvenPricePerKg)} đ/kg'),
          _row('Doanh thu đã bán', '${formatCurrency(r.realizedRevenue)} đ'),
          _row('Định giá tồn', '${formatCurrency(r.unsoldInventoryValuation)} đ'),
          const Divider(height: 16),
          _row('Giá trị cả vụ', '${formatCurrency(r.totalSeasonValue)} đ', bold: true),
          _row(
            'Lời ròng (ước tính)',
            '${formatCurrency(r.estimatedTotalNetProfit)} đ',
            bold: true,
            valueColor: r.estimatedTotalNetProfit >= 0 ? olive : statusRed,
          ),
          _row('ROI', '${r.roiPercent.toStringAsFixed(1)} %'),
        ],
      ),
    );
  }

  Widget _row(String l, String v,
      {bool bold = false, Color? valueColor}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Flexible(child: Text(l, style: const TextStyle(fontSize: 11, color: muted))),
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

String formatDateTime(DateTime d) =>
    '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year} '
    '${d.hour.toString().padLeft(2, '0')}:${d.minute.toString().padLeft(2, '0')}';
