import 'package:flutter/material.dart';

import '../../data/app_scope.dart';
import '../../data/app_store.dart';
import '../../theme/app_theme.dart';
import '../../utils/money.dart';
import '../widgets/ui_kit.dart';
import 'expense_form_screen.dart';
import 'expense_ledger_screen.dart';

/// Tab Vườn: chỉ ghi chép chi phí theo từng giai đoạn canh tác.
/// Các phần tổng quan, khép vụ, so sánh đã chuyển về Trang chủ.
class GardenScreen extends StatelessWidget {
  const GardenScreen({super.key, this.showBack = false});

  final bool showBack;

  @override
  Widget build(BuildContext context) {
    final store = AppScope.of(context);
    final season = store.season;
    final byStage = store.expenseByStage();
    final total = store.expenseTotal();
    final index = store.currentStageIndex;

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            PageHead(
              title: 'Chi phí vườn',
              showBack: showBack,
              trailing: IconButton(
                tooltip: 'Trợ giúp',
                onPressed: () => _showHelp(context),
                icon: const Icon(Icons.help_outline_rounded,
                    size: 20, color: ink),
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: CompactSelect(
                          icon: Icons.park_outlined,
                          value: season.khuVuon,
                          onTap: () => _pickGarden(context, season),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: CompactSelect(
                          icon: Icons.calendar_month_outlined,
                          value: season.ten,
                          onTap: () => _pickSeason(context, store),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Tổng chi mùa ${season.nhan}',
                          style: const TextStyle(fontSize: 10.5, color: muted),
                        ),
                      ),
                      IconButton(
                        tooltip: 'Mở sổ chi',
                        visualDensity: VisualDensity.compact,
                        onPressed: () => _openLedger(context),
                        icon: const Icon(Icons.edit_outlined,
                            size: 16, color: clay),
                      ),
                    ],
                  ),
                  Text(
                    formatDong(total),
                    style: const TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.w700,
                      color: ink,
                      letterSpacing: -0.6,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: GhostAction(
                          label: 'Ghi khoản chi',
                          icon: Icons.add_rounded,
                          onPressed: () => Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => const ExpenseFormScreen(),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: GhostAction(
                          label: 'Sổ chi phí',
                          icon: Icons.menu_book_outlined,
                          onPressed: () => _openLedger(context),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  SectionHeader(
                    title: 'Chi theo giai đoạn',
                    actionLabel: 'Xem sổ chi',
                    onAction: () => _openLedger(context),
                  ),
                  SurfaceCard(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    child: Column(
                      children: [
                        for (var i = 0; i < growthStages.length; i++)
                          _StageRow(
                            index: i,
                            name: growthStages[i],
                            amount: byStage[growthStages[i]] ?? 0,
                            state: i < index
                                ? _StageState.done
                                : i == index
                                    ? _StageState.current
                                    : _StageState.upcoming,
                            onTap: () =>
                                _openLedger(context, stage: growthStages[i]),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  const InlineNote(
                    text:
                        'Mỗi khoản chi được gắn với giai đoạn canh tác để cuối vụ '
                        'biết tiền đi vào đâu. Chạm vào một giai đoạn để xem sổ chi.',
                    icon: Icons.receipt_long_outlined,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _openLedger(BuildContext context, {String? stage}) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ExpenseLedgerScreen(
          showBack: true,
          initialStage: stage,
        ),
      ),
    );
  }

  Future<void> _pickSeason(BuildContext context, AppStore store) async {
    final id = await showSeasonSheet(context, store);
    if (id != null) store.selectSeason(id);
  }

  Future<void> _pickGarden(BuildContext context, VuMua season) async {
    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: surfaceLift,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Padding(
              padding: EdgeInsets.fromLTRB(20, 18, 20, 6),
              child: Text(
                'Chọn vườn',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: ink,
                ),
              ),
            ),
            ListTile(
              dense: true,
              leading: const Icon(Icons.park_rounded, size: 18, color: clay),
              title: Text(
                season.khuVuon,
                style: const TextStyle(fontSize: 13, color: ink),
              ),
              subtitle: Text(
                '${formatDecimal(season.dienTichHa, decimals: 1)} ha · ${season.ten}',
                style: const TextStyle(fontSize: 10, color: muted),
              ),
              trailing: const Icon(Icons.check_rounded, size: 18, color: clay),
              onTap: () => Navigator.pop(context),
            ),
            const SizedBox(height: 10),
          ],
        ),
      ),
    );
  }

  void _showHelp(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: surfaceLift,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (_) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 36,
                  height: 4,
                  decoration: BoxDecoration(
                    color: hairline,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                'Chi phí vườn',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: ink,
                ),
              ),
              const SizedBox(height: 6),
              const Text(
                'Tab này chỉ ghi chép chi phí theo từng giai đoạn canh tác. '
                'Tổng quan mùa vụ, chuyển giai đoạn, khép vụ và so sánh nằm ở Trang chủ.',
                style: TextStyle(fontSize: 11, color: muted, height: 1.5),
              ),
              const SizedBox(height: 16),
              PrimaryAction(
                label: 'Đã hiểu',
                onPressed: () => Navigator.pop(context),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

enum _StageState { done, current, upcoming }

class _StageRow extends StatelessWidget {
  const _StageRow({
    required this.index,
    required this.name,
    required this.amount,
    required this.state,
    required this.onTap,
  });

  final int index;
  final String name;
  final double amount;
  final _StageState state;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final active = state == _StageState.current;
    return InkWell(
      borderRadius: BorderRadius.circular(10),
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 1),
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 9),
        decoration: BoxDecoration(
          color: active ? sandTint : Colors.transparent,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Row(
          children: [
            _badge(),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                name,
                style: TextStyle(
                  fontSize: 11.5,
                  fontWeight: active ? FontWeight.w700 : FontWeight.w500,
                  color: ink,
                ),
              ),
            ),
            Text(
              amount == 0 ? '0 đ' : formatDong(amount),
              style: TextStyle(
                fontSize: 11.5,
                fontWeight: active ? FontWeight.w700 : FontWeight.w600,
                color: active ? clayDeep : ink,
              ),
            ),
            const SizedBox(width: 4),
            const Icon(Icons.chevron_right_rounded, size: 15, color: graphite),
          ],
        ),
      ),
    );
  }

  Widget _badge() => switch (state) {
        _StageState.done => Container(
            width: 22,
            height: 22,
            decoration: const BoxDecoration(
              color: softGreen,
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.check_rounded, size: 13, color: olive),
          ),
        _StageState.current => Container(
            width: 22,
            height: 22,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: clayDeep,
              borderRadius: BorderRadius.circular(7),
            ),
            child: Text(
              '${index + 1}',
              style: const TextStyle(
                fontSize: 9.5,
                fontWeight: FontWeight.w700,
                color: surfaceLift,
              ),
            ),
          ),
        _StageState.upcoming => Container(
            width: 22,
            height: 22,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: hairline),
            ),
            child: Text(
              '${index + 1}',
              style: const TextStyle(fontSize: 9.5, color: graphite),
            ),
          ),
      };
}
