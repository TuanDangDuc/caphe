import 'package:flutter/material.dart';
import '../../../theme/app_theme.dart';
import '../../../utils/formatters.dart';
import '../data/production_mock_repository.dart';
import '../models/crop_season.dart';
import '../models/expense_entry.dart';
import 'expense_form.dart';

class ExpenseScreen extends StatefulWidget {
  const ExpenseScreen({super.key, required this.isWide});
  final bool isWide;

  @override
  State<ExpenseScreen> createState() => _ExpenseScreenState();
}

class _ExpenseScreenState extends State<ExpenseScreen> {
  String? selectedSeasonId;

  List<CropSeason> get seasons => productionRepo.getSeasons();
  List<ExpenseEntry> get expenses => productionRepo.getExpenses(muaVuId: selectedSeasonId);

  double get totalExpense => expenses.fold(0.0, (sum, e) => sum + e.soTien);

  // Group by stage
  Map<String, List<ExpenseEntry>> get grouped {
    final map = <String, List<ExpenseEntry>>{};
    for (final e in expenses) {
      map.putIfAbsent(e.giaiDoanSinhTruong, () => []).add(e);
    }
    return map;
  }

  @override
  void initState() {
    super.initState();
    if (seasons.isNotEmpty) selectedSeasonId = seasons.first.id;
  }

  Future<void> _openForm() async {
    if (selectedSeasonId == null) return;
    final result = await showModalBottomSheet<ExpenseEntry>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => ExpenseForm(muaVuId: selectedSeasonId!),
    );
    if (result != null) {
      setState(() => productionRepo.addExpense(result));
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.isWide ? 32.0 : 18.0;
    return Scaffold(
      backgroundColor: const Color(0xFFF5F4EF),
      body: ListView(
        padding: EdgeInsets.fromLTRB(p, 24, p, 30),
        children: [
          if (widget.isWide) ...[
            const Text('SẢN XUẤT',
                style: TextStyle(color: muted, fontSize: 9, fontWeight: FontWeight.w700, letterSpacing: 1.1)),
            const SizedBox(height: 6),
            Row(
              children: [
                const Expanded(
                  child: Text('Nhật ký chi phí',
                      style: TextStyle(color: forest, fontSize: 24, fontWeight: FontWeight.w800)),
                ),
                FilledButton.icon(
                  onPressed: _openForm,
                  icon: const Icon(Icons.add_rounded, size: 18),
                  label: const Text('Ghi chi phí'),
                  style: FilledButton.styleFrom(
                    backgroundColor: forest,
                    foregroundColor: surfaceLift,
                    side: const BorderSide(color: graphite),
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            const Text('Theo dõi chi tiêu theo từng giai đoạn sinh trưởng.',
                style: TextStyle(color: muted, fontSize: 11)),
            const SizedBox(height: 20),
          ],
          // Season selector
          if (seasons.isNotEmpty) ...[
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  for (final s in seasons) ...[
                    GestureDetector(
                      onTap: () => setState(() => selectedSeasonId = s.id),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 180),
                        margin: const EdgeInsets.only(right: 8),
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                        decoration: BoxDecoration(
                          color: selectedSeasonId == s.id ? forest : surfaceLift,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: selectedSeasonId == s.id ? forest : graphite),
                        ),
                        child: Text(
                          s.tenMuaVu,
                          style: TextStyle(
                            color: selectedSeasonId == s.id ? surfaceLift : ink,
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 14),
          ],
          // Summary card
          if (expenses.isNotEmpty) ...[
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: forest,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Tổng chi phí vụ này', style: TextStyle(color: Colors.white70, fontSize: 10)),
                        const SizedBox(height: 4),
                        Text(
                          '${formatCurrency(totalExpense)} đ',
                          style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w800),
                        ),
                      ],
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text('${expenses.length} khoản', style: const TextStyle(color: Colors.white70, fontSize: 10)),
                      const SizedBox(height: 4),
                      Text('${grouped.length} giai đoạn', style: const TextStyle(color: Colors.white70, fontSize: 10)),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
          ],
          // Grouped expenses by stage
          for (final stageEntry in grouped.entries) ...[
            _StageSection(
              stage: stageEntry.key,
              entries: stageEntry.value,
              onDelete: (id) => setState(() => productionRepo.deleteExpense(id)),
            ),
            const SizedBox(height: 8),
          ],
          if (expenses.isEmpty) _emptyState(),
          if (!widget.isWide) const SizedBox(height: 80),
        ],
      ),
      floatingActionButton: widget.isWide
          ? null
          : FloatingActionButton(
              onPressed: _openForm,
              backgroundColor: forest,
              foregroundColor: surfaceLift,
              shape: const CircleBorder(side: BorderSide(color: graphite)),
              child: const Icon(Icons.add_rounded),
            ),
    );
  }

  Widget _emptyState() => Container(
        padding: const EdgeInsets.symmetric(vertical: 48, horizontal: 20),
        decoration: BoxDecoration(
          color: surfaceLift,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: graphite),
        ),
        child: const Column(
          children: [
            Icon(Icons.receipt_long_outlined, size: 32, color: forestLight),
            SizedBox(height: 12),
            Text('Chưa có chi phí nào',
                style: TextStyle(color: ink, fontSize: 13, fontWeight: FontWeight.w700)),
            SizedBox(height: 6),
            Text('Ghi nhận các khoản chi để tính giá vốn chính xác.',
                style: TextStyle(color: muted, fontSize: 11), textAlign: TextAlign.center),
          ],
        ),
      );
}

class _StageSection extends StatelessWidget {
  const _StageSection({required this.stage, required this.entries, required this.onDelete});
  final String stage;
  final List<ExpenseEntry> entries;
  final ValueChanged<String> onDelete;

  static const stageColors = {
    'Ra hoa': Color(0xFFE8F5E9),
    'Nuôi trái': Color(0xFFFFF8E1),
    'Thu hoạch': Color(0xFFE3F2FD),
    'Phục hồi': Color(0xFFF3E5F5),
    'Tỉa cành': Color(0xFFFCE4EC),
  };

  @override
  Widget build(BuildContext context) {
    final bg = stageColors[stage] ?? const Color(0xFFF5F4EF);
    final total = entries.fold(0.0, (sum, e) => sum + e.soTien);
    return Container(
      decoration: BoxDecoration(
        color: surfaceLift,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: graphite),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: bg,
              borderRadius: const BorderRadius.vertical(top: Radius.circular(15)),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(stage,
                      style: const TextStyle(color: ink, fontSize: 12, fontWeight: FontWeight.w700)),
                ),
                Text('${formatCurrency(total)} đ',
                    style: const TextStyle(color: irisGlow, fontSize: 12, fontWeight: FontWeight.w800)),
              ],
            ),
          ),
          for (final e in entries)
            _ExpenseTile(entry: e, onDelete: () => onDelete(e.id)),
        ],
      ),
    );
  }
}

class _ExpenseTile extends StatelessWidget {
  const _ExpenseTile({required this.entry, required this.onDelete});
  final ExpenseEntry entry;
  final VoidCallback onDelete;

  static const categoryIcons = {
    'Phân bón': Icons.eco_outlined,
    'Nhân công': Icons.groups_outlined,
    'Thuốc BVTV': Icons.spa_outlined,
    'Tưới tiêu': Icons.water_drop_outlined,
  };

  @override
  Widget build(BuildContext context) {
    final icon = categoryIcons[entry.hangMucChiPhi] ?? Icons.receipt_outlined;
    final d = entry.ngayGhiNhan;
    final dateStr = '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year}';
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: const BoxDecoration(
        border: Border(top: BorderSide(color: graphite)),
      ),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: graphite.withValues(alpha: .5),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, size: 17, color: forest),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(entry.hangMucChiPhi,
                    style: const TextStyle(color: ink, fontSize: 11, fontWeight: FontWeight.w600)),
                const SizedBox(height: 2),
                Text(entry.ghiChu.isEmpty ? dateStr : '${entry.ghiChu} · $dateStr',
                    style: const TextStyle(color: muted, fontSize: 9)),
              ],
            ),
          ),
          Text('${formatCurrency(entry.soTien)} đ',
              style: const TextStyle(color: forest, fontSize: 12, fontWeight: FontWeight.w700)),
          const SizedBox(width: 8),
          GestureDetector(
            onTap: onDelete,
            child: const Icon(Icons.close_rounded, size: 16, color: muted),
          ),
        ],
      ),
    );
  }
}

