import 'package:flutter/material.dart';

import '../../data/app_scope.dart';
import '../../data/app_store.dart';
import '../../theme/app_theme.dart';
import '../../utils/money.dart';
import '../widgets/ui_kit.dart';
import 'close_season_screen.dart';
import 'compare_screen.dart';
import 'expense_form_screen.dart';
import 'expense_ledger_screen.dart';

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
    final next = store.nextStage;
    final previous = store.previousSeason;

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            PageHead(
              title: 'Vườn & chi phí',
              showBack: showBack,
              trailing: IconButton(
                tooltip: 'Trợ giúp',
                onPressed: () => _showHelp(context),
                icon: const Icon(Icons.help_outline_rounded,
                    size: 20, color: ink),
              ),
            ),
            const DemoSourceBar(),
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
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          '${formatDecimal(season.dienTichHa, decimals: 1)} ha · Cư M\'gar, Đắk Lắk',
                          style: const TextStyle(fontSize: 10.5, color: muted),
                        ),
                      ),
                      const SoftPill(
                        label: 'Mùa hiện tại',
                        icon: Icons.eco_rounded,
                        color: olive,
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  SurfaceCard(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                'Giai đoạn hiện tại · ${index + 1}/${growthStages.length}',
                                style: const TextStyle(
                                    fontSize: 10.5, color: muted),
                              ),
                            ),
                            const Icon(Icons.spa_rounded,
                                size: 20, color: clay),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          store.currentStage,
                          style: const TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w700,
                            color: ink,
                            letterSpacing: -0.4,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            for (var i = 0; i < growthStages.length; i++)
                              Expanded(
                                child: Padding(
                                  padding: EdgeInsets.only(
                                    right: i == growthStages.length - 1 ? 0 : 3,
                                  ),
                                  child: Container(
                                    height: 5,
                                    decoration: BoxDecoration(
                                      color: i < index
                                          ? olive
                                          : i == index
                                              ? clayDeep
                                              : sandTint,
                                      borderRadius: BorderRadius.circular(3),
                                    ),
                                  ),
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Text(
                          '$index giai đoạn đã qua · Tiếp theo: ${next ?? 'Hoàn tất'}',
                          style: const TextStyle(fontSize: 10, color: muted),
                        ),
                        const SizedBox(height: 12),
                        SizedBox(
                          width: double.infinity,
                          height: 44,
                          child: OutlinedButton.icon(
                            onPressed: next == null
                                ? null
                                : () => _confirmAdvance(context, store, next),
                            icon: Icon(
                              next == null
                                  ? Icons.check_rounded
                                  : Icons.arrow_forward_rounded,
                              size: 16,
                            ),
                            label: Text(
                              next == null
                                  ? 'Đã hoàn tất chu kỳ'
                                  : 'Chuyển sang $next',
                              style: const TextStyle(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: clayDeep,
                              disabledForegroundColor: graphite,
                              side: BorderSide(
                                color: next == null
                                    ? hairline
                                    : clay.withValues(alpha: 0.45),
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 7),
                        const Text(
                          'Cần xác nhận trước khi chuyển giai đoạn.',
                          style: TextStyle(fontSize: 9.5, color: graphite),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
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
                  const SizedBox(height: 14),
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
                            onTap: () => _openLedger(context),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  PrimaryAction(
                    label: 'Ghi khoản chi',
                    icon: Icons.add_rounded,
                    onPressed: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => const ExpenseFormScreen(),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  SectionHeader(
                    title: 'Mùa trước',
                    actionLabel: 'So sánh',
                    onAction: () => _openCompare(context),
                  ),
                  if (previous == null)
                    const SurfaceCard(
                      child: EmptyNote(
                          text: 'Chưa có dữ liệu mùa trước để so sánh.'),
                    )
                  else
                    SurfaceCard(
                      padding: const EdgeInsets.all(14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  previous.nhan,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w700,
                                    color: ink,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              const SoftPill(
                                label: 'Đã quyết toán',
                                icon: Icons.verified_rounded,
                                color: olive,
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          Row(
                            children: [
                              const Expanded(
                                child: Text(
                                  'Tiền thu thực tế',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(fontSize: 11, color: muted),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Text(
                                formatDong(store.revenue(previous.id)),
                                maxLines: 1,
                                style: const TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w700,
                                  color: ink,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          GhostAction(
                            label: 'Xem bảng quyết toán',
                            onPressed: () =>
                                _showSettlement(context, store, previous),
                          ),
                        ],
                      ),
                    ),
                  const SizedBox(height: 10),
                  GhostAction(
                    label: 'Khép chu kỳ / Mở mùa mới',
                    icon: Icons.lock_outline_rounded,
                    onPressed: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => const CloseSeasonScreen(),
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Chỉ khép chu kỳ khi đã kết thúc thu hoạch và chốt số liệu. '
                    'Mùa hiện tại vẫn đang mở.',
                    style:
                        TextStyle(fontSize: 9.5, color: graphite, height: 1.5),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _openLedger(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => const ExpenseLedgerScreen(showBack: true),
      ),
    );
  }

  void _openCompare(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => const CompareScreen()),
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
                '${formatDecimal(season.dienTichHa, decimals: 1)} ha · Cư M\'gar, Đắk Lắk',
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

  Future<void> _confirmAdvance(
    BuildContext context,
    AppStore store,
    String next,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Chuyển sang $next?'),
        content: const Text(
          'Giai đoạn hiện tại sẽ được đánh dấu hoàn tất. '
          'Các khoản chi đã ghi vẫn được giữ nguyên.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Hủy'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            style: FilledButton.styleFrom(backgroundColor: clayDeep),
            child: const Text('Chuyển giai đoạn'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    store.advanceStage();
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Đã chuyển sang giai đoạn $next.')),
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
                'Vườn & chi phí',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: ink,
                ),
              ),
              const SizedBox(height: 6),
              const Text(
                'Theo dõi giai đoạn sinh trưởng của vườn, tổng chi và chi tiết '
                'từng giai đoạn. Chuyển giai đoạn cần xác nhận để tránh ghi nhầm sổ.',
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

  void _showSettlement(BuildContext context, AppStore store, VuMua season) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: surfaceLift,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (_) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 20),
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
              Text(
                'Quyết toán ${season.ten}',
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: ink,
                ),
              ),
              Text(
                '${formatDate(season.batDau)} – ${formatDate(season.ketThuc)}',
                style: const TextStyle(fontSize: 10.5, color: muted),
              ),
              const SizedBox(height: 12),
              SurfaceCard(
                color: sandTint,
                borderColor: sandTint,
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
                child: Column(
                  children: [
                    StatLine(
                      label: 'Tổng thu',
                      value: formatDong(store.revenue(season.id)),
                    ),
                    const Divider(height: 1),
                    StatLine(
                      label: 'Tổng chi',
                      value: formatDong(store.expenseTotal(season.id)),
                    ),
                    const Divider(height: 1),
                    StatLine(
                      label: 'Lợi nhuận',
                      value: formatDong(store.profit(season.id)),
                      bold: true,
                      valueColor: olive,
                    ),
                    const Divider(height: 1),
                    StatLine(
                      label: 'Sản lượng nhân',
                      value: '${formatKg(store.greenWeight(season.id))} kg',
                    ),
                    const Divider(height: 1),
                    StatLine(
                      label: 'Giá vốn',
                      value: '${formatVnd(store.costPerKg(season.id))} đ/kg',
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              PrimaryAction(
                label: 'Đóng',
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
