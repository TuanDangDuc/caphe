// Expense ledger screen: full expense history with filter and summary.
import 'package:flutter/material.dart';

import '../../data/app_scope.dart';
import '../../data/app_store.dart';
import '../../theme/app_theme.dart';
import '../../utils/money.dart';
import '../widgets/ui_kit.dart';
import 'expense_form_screen.dart';

class ExpenseLedgerScreen extends StatefulWidget {
  const ExpenseLedgerScreen({super.key, this.showBack = false});

  final bool showBack;

  @override
  State<ExpenseLedgerScreen> createState() => _ExpenseLedgerScreenState();
}

class _ExpenseLedgerScreenState extends State<ExpenseLedgerScreen> {
  int filter = 0;

  Future<void> _addCategory() async {
    final controller = TextEditingController();
    final name = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Thêm danh mục'),
        content: TextField(
          controller: controller,
          autofocus: true,
          textCapitalization: TextCapitalization.sentences,
          decoration: const InputDecoration(hintText: 'Ví dụ: Thuốc diệt cỏ'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Hủy'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, controller.text.trim()),
            style: FilledButton.styleFrom(backgroundColor: clayDeep),
            child: const Text('Thêm'),
          ),
        ],
      ),
    );
    controller.dispose();
    if (!mounted || name == null || name.isEmpty) return;
    AppScope.read(context).addCategory(name);
    setState(() => filter = expenseCategories.indexOf(name) + 1);
  }

  @override
  Widget build(BuildContext context) {
    final store = AppScope.of(context);
    final all = store.expensesFor(store.seasonId);
    final entries = filter == 0
        ? all
        : all.where((e) => e.loai == expenseCategories[filter - 1]).toList();
    final total = entries.fold<double>(0, (sum, e) => sum + e.soTien);

    final grouped = <String, List<KhoanChi>>{};
    for (final entry in entries) {
      grouped.putIfAbsent(formatDate(entry.ngay), () => []).add(entry);
    }

    return Material(
      color: paper,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 10, 16, 28),
        children: [
          Row(
            children: [
              if (widget.showBack)
                Padding(
                  padding: const EdgeInsets.only(right: 6),
                  child: IconButton(
                    onPressed: () => Navigator.maybePop(context),
                    icon:
                        const Icon(Icons.arrow_back_ios_new_rounded, size: 18),
                    tooltip: 'Quay lại',
                  ),
                ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Sổ chi phí',
                      style: TextStyle(
                        fontSize: 21,
                        fontWeight: FontWeight.w700,
                        color: ink,
                        letterSpacing: -0.3,
                      ),
                    ),
                    Text(
                      '${store.season.ten} · ${all.length} khoản',
                      style: const TextStyle(fontSize: 11, color: muted),
                    ),
                  ],
                ),
              ),
              IconButton(
                tooltip: 'Thêm khoản chi',
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                      builder: (_) => const ExpenseFormScreen()),
                ),
                icon: const Icon(Icons.add_circle_outline_rounded,
                    size: 24, color: clayDeep),
              ),
            ],
          ),
          const SizedBox(height: 6),
          const SeasonSwitcher(),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: clayDeep,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  filter == 0
                      ? 'Tổng chi phí vụ này'
                      : 'Chi phí ${expenseCategories[filter - 1].toLowerCase()}',
                  style: TextStyle(
                    fontSize: 10.5,
                    color: surfaceLift.withValues(alpha: 0.72),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  formatDong(total),
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w700,
                    color: surfaceLift,
                    letterSpacing: -0.5,
                  ),
                ),
                const SizedBox(height: 12),
                Container(
                    height: 1, color: surfaceLift.withValues(alpha: 0.16)),
                const SizedBox(height: 10),
                Row(
                  children: [
                    _SummaryMini(
                      label: 'Thu nhập',
                      value: formatDong(store.revenue()),
                    ),
                    _SummaryMini(
                      label: 'Lợi nhuận',
                      value: formatDong(store.profit()),
                    ),
                    _SummaryMini(
                      label: 'Số khoản',
                      value: '${entries.length}',
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: Text(
                  'Lọc theo hạng mục',
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: muted,
                  ),
                ),
              ),
              GestureDetector(
                onTap: _addCategory,
                child: const Text(
                  '+ Danh mục',
                  style: TextStyle(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w600,
                    color: clay,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          PillTabs(
            tabs: ['Tất cả', ...expenseCategories],
            index: filter,
            onChanged: (value) => setState(() => filter = value),
          ),
          const SizedBox(height: 14),
          if (grouped.isEmpty)
            const SurfaceCard(
              child: EmptyNote(text: 'Chưa có khoản chi nào trong mục này.'),
            )
          else
            for (final group in grouped.entries) ...[
              Padding(
                padding: const EdgeInsets.only(bottom: 6, top: 4),
                child: Row(
                  children: [
                    Text(
                      group.key,
                      style: const TextStyle(
                        fontSize: 10.5,
                        fontWeight: FontWeight.w700,
                        color: muted,
                      ),
                    ),
                    const Spacer(),
                    Text(
                      formatDong(
                        group.value.fold<double>(0, (sum, e) => sum + e.soTien),
                      ),
                      style: const TextStyle(fontSize: 10.5, color: muted),
                    ),
                  ],
                ),
              ),
              SurfaceCard(
                padding: const EdgeInsets.symmetric(horizontal: 14),
                child: Column(
                  children: [
                    for (var i = 0; i < group.value.length; i++) ...[
                      if (i > 0) const Divider(height: 1),
                      _ExpenseRow(entry: group.value[i]),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 10),
            ],
          const SizedBox(height: 6),
          PrimaryAction(
            label: 'Thêm khoản chi',
            icon: Icons.add_rounded,
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                  builder: (_) => const ExpenseFormScreen()),
            ),
          ),
        ],
      ),
    );
  }
}

class _SummaryMini extends StatelessWidget {
  const _SummaryMini({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 9.5,
              color: surfaceLift.withValues(alpha: 0.65),
            ),
          ),
          const SizedBox(height: 3),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w700,
              color: surfaceLift,
            ),
          ),
        ],
      ),
    );
  }
}

class _ExpenseRow extends StatelessWidget {
  const _ExpenseRow({required this.entry});

  final KhoanChi entry;

  static const _icons = <String, IconData>{
    'Phân bón': Icons.grass_rounded,
    'Phun thuốc': Icons.spa_rounded,
    'Tưới nước': Icons.water_drop_rounded,
    'Nhân công': Icons.groups_rounded,
    'Thuê đất': Icons.landscape_rounded,
    'Đóng gói': Icons.inventory_2_rounded,
    'Vận chuyển': Icons.local_shipping_rounded,
    'Sửa chữa': Icons.handyman_rounded,
    'Vật tư khác': Icons.category_rounded,
  };

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () => Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => ExpenseFormScreen(existing: entry),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 11),
        child: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: sandTint,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(
                _icons[entry.loai] ?? Icons.receipt_long_rounded,
                size: 17,
                color: clayDeep,
              ),
            ),
            const SizedBox(width: 11),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    entry.loai,
                    style: const TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                      color: ink,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${formatKg(entry.soLuong)} ${entry.donVi} · ${formatDong(entry.donGia)}/${entry.donVi}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 10, color: muted),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  formatDong(entry.soTien),
                  style: const TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                    color: ink,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  entry.giaiDoan,
                  style: const TextStyle(fontSize: 9.5, color: graphite),
                ),
              ],
            ),
            const SizedBox(width: 2),
            const Icon(Icons.chevron_right_rounded, size: 16, color: graphite),
          ],
        ),
      ),
    );
  }
}

