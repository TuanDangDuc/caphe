// Trang chủ: tóm tắt mùa vụ, lợi nhuận, thu chi và thao tác nhanh.
import 'package:flutter/material.dart';

import '../../data/app_scope.dart';
import '../../data/app_store.dart';
import '../../theme/app_theme.dart';
import '../../utils/money.dart';
import '../widgets/price_board.dart';
import '../widgets/ui_kit.dart';
import 'close_season_screen.dart';
import 'compare_screen.dart';
import 'expense_form_screen.dart';
import 'expense_ledger_screen.dart';
import 'harvest_form_screen.dart';
import 'prices_screen.dart';
import 'production_screen.dart';
import 'settlement_table_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({
    super.key,
    required this.onOpenTab,
    this.showSettingsButton = true,
  });

  final ValueChanged<int> onOpenTab;
  final bool showSettingsButton;

  @override
  Widget build(BuildContext context) {
    final store = AppScope.of(context);
    final season = store.season;
    final expense = store.expenseTotal();
    final revenue = store.revenue();
    final profit = revenue - expense;

    return ListView(
      cacheExtent: 800,
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 28),
      children: [
        _GreetingHeader(
          onOpenSettings: showSettingsButton ? () => onOpenTab(5) : null,
        ),
        const SizedBox(height: 12),
        _SeasonHero(
          season: season,
          freshWeight: store.freshWeight(),
          onDetail: () => Navigator.of(context).push(
            MaterialPageRoute<void>(builder: (_) => const ProductionScreen()),
          ),
          onHarvest: () => Navigator.of(context).push(
            MaterialPageRoute<void>(builder: (_) => const HarvestFormScreen()),
          ),
        ),
        if (store.expenses.isEmpty && store.harvests.isEmpty) ...[
          const SizedBox(height: 12),
          _EmptyDataCard(onSync: store.onSyncNow),
        ],
        const SizedBox(height: 14),
        const _QuickActions(),
        const SizedBox(height: 14),
        SurfaceCard(
          padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Tóm tắt ${season.ten}',
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: ink,
                      ),
                    ),
                  ),
                  const SoftPill(
                      label: 'Cả vụ', icon: Icons.summarize_outlined),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  const Expanded(
                    flex: 4,
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: Text(
                        'Lợi nhuận gộp',
                        maxLines: 1,
                        style: TextStyle(fontSize: 13.5, color: muted),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    flex: 5,
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerRight,
                      child: Text(
                        '${profit >= 0 ? '+' : ''}${formatDong(profit)}',
                        maxLines: 1,
                        style: TextStyle(
                          fontSize: 19,
                          fontWeight: FontWeight.w800,
                          color: profit >= 0 ? olive : statusRed,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              const Divider(height: 1),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: _CompactMetric(
                      label: 'Tổng thu',
                      value: formatDong(revenue),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _CompactMetric(
                      label: 'Tổng chi',
                      value: formatDong(expense),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: _CompactMetric(
                      label: 'Giá bán TB',
                      value: '${formatVnd(store.avgSellingPrice())} đ/kg',
                    ),
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: _CompactMetric(
                      label: 'Giá vốn TB',
                      value: '${formatVnd(store.costPerKg())} đ/kg',
                    ),
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: _CompactMetric(
                      label: 'Cà nhân',
                      value: '${formatKg(store.greenWeight())} kg',
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        _StageCard(store: store),
        const SizedBox(height: 16),
        const SectionHeader(title: 'Quyết toán & so sánh'),
        SurfaceCard(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
          child: Column(
            children: [
              _LinkRow(
                icon: Icons.table_chart_outlined,
                title: 'Bảng quyết toán mùa',
                caption: 'Xem lại tổng thu – chi – lợi nhuận từng năm',
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => const SettlementTableScreen(),
                  ),
                ),
              ),
              const Divider(height: 1),
              _LinkRow(
                icon: Icons.compare_arrows_rounded,
                title: 'So sánh mùa vụ',
                caption: 'Đối chiếu năng suất, chi phí giữa hai mùa',
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => const CompareScreen(),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        const PriceBoard(),
      ],
    );
  }
}

class _GreetingHeader extends StatelessWidget {
  const _GreetingHeader({this.onOpenSettings});

  final VoidCallback? onOpenSettings;

  @override
  Widget build(BuildContext context) {
    final store = AppScope.of(context);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Xin chào,',
                style: TextStyle(fontSize: 12.5, color: muted),
              ),
              Text(
                store.farmer,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  color: ink,
                  letterSpacing: -0.3,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 8),
        Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          mainAxisSize: MainAxisSize.min,
          children: [
            const SeasonSwitcher(),
            const SizedBox(height: 6),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                _SyncStatusPill(store: store),
                if (onOpenSettings != null) ...[
                  const SizedBox(width: 6),
                  _SettingsShortcutButton(onTap: onOpenSettings!),
                ],
              ],
            ),
          ],
        ),
      ],
    );
  }
}

class _SettingsShortcutButton extends StatelessWidget {
  const _SettingsShortcutButton({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: surfaceLift,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: hairline),
          ),
          child: const Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.settings_outlined, size: 16, color: clayDeep),
              SizedBox(width: 4),
              Text(
                'Cài đặt',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: ink,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SyncStatusPill extends StatelessWidget {
  const _SyncStatusPill({required this.store});

  final AppStore store;

  @override
  Widget build(BuildContext context) {
    final bool synced = store.isSynced;
    final bool syncing = store.isSyncing;
    final Color fg = synced ? olive : clayDeep;
    final Color bg = synced ? softGreen : sandTint;
    final String label = syncing
        ? 'Đang lưu…'
        : synced
            ? 'Đã đồng bộ'
            : 'Chờ đồng bộ';
    final IconData icon = syncing
        ? Icons.sync_rounded
        : synced
            ? Icons.cloud_done_outlined
            : Icons.cloud_upload_outlined;

    return Tooltip(
      message: synced ? 'Dữ liệu đã đồng bộ' : 'Chạm để đồng bộ lên máy chủ',
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: syncing
            ? null
            : () async {
                if (synced) {
                  final at = store.lastBackupAt;
                  showAppToast(
                    context,
                    at == null
                        ? 'Dữ liệu đã đồng bộ.'
                        : 'Dữ liệu đã đồng bộ lúc ${formatClock(at)}.',
                  );
                  return;
                }
                final sync = store.onSyncNow;
                if (sync == null) {
                  showAppToast(context, 'Dữ liệu đang lưu trên thiết bị.');
                  return;
                }
                await sync();
                if (!context.mounted) return;
                showAppToast(
                  context,
                  store.isSynced
                      ? 'Đã đồng bộ dữ liệu lên máy chủ.'
                      : store.backupState,
                  isError: !store.isSynced,
                );
              },
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            color: bg,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: synced ? olive.withValues(alpha: 0.3) : hairline,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 14, color: fg),
              const SizedBox(width: 4),
              Text(
                label,
                style: TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w700,
                  color: fg,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SeasonHero extends StatelessWidget {
  const _SeasonHero({
    required this.season,
    required this.freshWeight,
    required this.onDetail,
    required this.onHarvest,
  });

  final VuMua season;
  final double freshWeight;
  final VoidCallback onDetail;
  final VoidCallback onHarvest;

  @override
  Widget build(BuildContext context) {
    final progress = season.mucTieuTuoiKg <= 0
        ? 0.0
        : (freshWeight / season.mucTieuTuoiKg).clamp(0.0, 1.0);
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: clayDeep,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Flexible(
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: surfaceLift.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.circle,
                          size: 6, color: Color(0xFFB7C68B)),
                      const SizedBox(width: 5),
                      Flexible(
                        child: Text(
                          season.trangThai.toUpperCase(),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 10.5,
                            letterSpacing: 0.6,
                            fontWeight: FontWeight.w700,
                            color: surfaceLift,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                formatDate(season.batDau),
                style: TextStyle(
                  fontSize: 11.5,
                  color: surfaceLift.withValues(alpha: 0.68),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            season.khuVuon,
            style: const TextStyle(
              fontSize: 23,
              fontWeight: FontWeight.w700,
              color: surfaceLift,
              letterSpacing: -0.4,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            '${formatDecimal(season.dienTichHa, decimals: 1)} ha · Cà phê Robusta · ${season.ten}',
            style: TextStyle(
              fontSize: 12.5,
              color: surfaceLift.withValues(alpha: 0.78),
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: Text(
                  'Đã hái ${formatKg(freshWeight)} kg',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                    color: surfaceLift,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Flexible(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerRight,
                  child: Text(
                    'Mục tiêu ${formatKg(season.mucTieuTuoiKg)} kg',
                    maxLines: 1,
                    style: TextStyle(
                      fontSize: 11.5,
                      color: surfaceLift.withValues(alpha: 0.72),
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 7,
              backgroundColor: surfaceLift.withValues(alpha: 0.18),
              valueColor: const AlwaysStoppedAnimation(Color(0xFFD9C9A6)),
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                flex: 3,
                child: SizedBox(
                  height: 46,
                  child: FilledButton(
                    onPressed: onHarvest,
                    style: FilledButton.styleFrom(
                      backgroundColor: surfaceLift,
                      foregroundColor: clayDeep,
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    child: const FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        'Ghi nhận thu hoạch',
                        maxLines: 1,
                        style: TextStyle(
                            fontSize: 13.5, fontWeight: FontWeight.w700),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                flex: 2,
                child: SizedBox(
                  height: 46,
                  child: TextButton(
                    onPressed: onDetail,
                    style: TextButton.styleFrom(
                      foregroundColor: surfaceLift.withValues(alpha: 0.92),
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                    ),
                    child: const FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        'Xem chi tiết vụ',
                        maxLines: 1,
                        style: TextStyle(
                            fontSize: 12.5, fontWeight: FontWeight.w600),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _CompactMetric extends StatelessWidget {
  const _CompactMetric({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontSize: 11.5, color: muted),
        ),
        const SizedBox(height: 2),
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: Text(
            value,
            maxLines: 1,
            style: const TextStyle(
              fontSize: 14.5,
              fontWeight: FontWeight.w700,
              color: ink,
            ),
          ),
        ),
      ],
    );
  }
}

class _QuickActions extends StatelessWidget {
  const _QuickActions();

  @override
  Widget build(BuildContext context) {
    final actions = <_QuickEntry>[
      _QuickEntry(
        'Ghi chi phí',
        Icons.edit_note_rounded,
        () => Navigator.of(context).push(
          MaterialPageRoute<void>(builder: (_) => const ExpenseFormScreen()),
        ),
      ),
      _QuickEntry(
        'Thu hoạch',
        Icons.agriculture_rounded,
        () => Navigator.of(context).push(
          MaterialPageRoute<void>(builder: (_) => const HarvestFormScreen()),
        ),
      ),
      _QuickEntry(
        'Xem sổ',
        Icons.menu_book_rounded,
        () => Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => const ExpenseLedgerScreen(showBack: true),
          ),
        ),
      ),
      _QuickEntry(
        'Giá cà phê',
        Icons.trending_up_rounded,
        () => Navigator.of(context).push(
          MaterialPageRoute<void>(builder: (_) => const PricesScreen()),
        ),
      ),
      _QuickEntry(
        'So sánh mùa',
        Icons.compare_arrows_rounded,
        () => Navigator.of(context).push(
          MaterialPageRoute<void>(builder: (_) => const CompareScreen()),
        ),
      ),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionHeader(title: 'Thao tác thường dùng'),
        SurfaceCard(
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 10),
          child: Column(
            children: [
              Row(
                children: [
                  for (final action in actions.take(3))
                    Expanded(child: _QuickActionTile(action: action)),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  for (final action in actions.skip(3))
                    Expanded(child: _QuickActionTile(action: action)),
                  const Expanded(child: SizedBox.shrink()),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _QuickActionTile extends StatelessWidget {
  const _QuickActionTile({required this.action});

  final _QuickEntry action;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: action.onTap,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
        child: Column(
          children: [
            Container(
              width: 46,
              height: 46,
              decoration: BoxDecoration(
                color: sandTint,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(action.icon, size: 23, color: clayDeep),
            ),
            const SizedBox(height: 7),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                action.label,
                maxLines: 1,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                  color: ink,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _QuickEntry {
  const _QuickEntry(this.label, this.icon, this.onTap);

  final String label;
  final IconData icon;
  final VoidCallback onTap;
}

class _StageCard extends StatelessWidget {
  const _StageCard({required this.store});

  final AppStore store;

  Future<void> _advance(BuildContext context, String next) async {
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
    if (confirmed != true || !context.mounted) return;
    store.advanceStage();
    if (!context.mounted) return;
    showAppToast(context, 'Đã chuyển sang giai đoạn $next.');
  }

  Future<void> _pickStage(BuildContext context) async {
    final current = store.currentStageIndex;
    final picked = await showModalBottomSheet<int>(
      context: context,
      isScrollControlled: true,
      backgroundColor: surfaceLift,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetCtx) => SafeArea(
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.sizeOf(sheetCtx).height * 0.72,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Padding(
                padding: EdgeInsets.fromLTRB(20, 18, 20, 4),
                child: Text(
                  'Chọn giai đoạn hiện tại của vườn',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: ink,
                  ),
                ),
              ),
              const Padding(
                padding: EdgeInsets.fromLTRB(20, 0, 20, 8),
                child: Text(
                  'Dùng khi mới bắt đầu dùng app giữa vụ hoặc cần chỉnh lại giai đoạn.',
                  style: TextStyle(fontSize: 11, color: muted),
                ),
              ),
              Flexible(
                child: ListView.builder(
                  shrinkWrap: true,
                  itemCount: growthStages.length,
                  itemBuilder: (ctx, i) {
                    final selected = i == current;
                    return ListTile(
                      dense: true,
                      leading: CircleAvatar(
                        radius: 13,
                        backgroundColor: selected ? clayDeep : sandTint,
                        child: Text(
                          '${i + 1}',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: selected ? surfaceLift : ink,
                          ),
                        ),
                      ),
                      title: Text(
                        growthStages[i],
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight:
                              selected ? FontWeight.w700 : FontWeight.w500,
                          color: selected ? clayDeep : ink,
                        ),
                      ),
                      trailing: selected
                          ? const Icon(Icons.check_rounded,
                              size: 18, color: clayDeep)
                          : null,
                      onTap: () => Navigator.pop(sheetCtx, i),
                    );
                  },
                ),
              ),
              const SizedBox(height: 8),
            ],
          ),
        ),
      ),
    );
    if (picked == null || picked == current || !context.mounted) return;
    store.setStage(picked);
    showAppToast(
      context,
      'Đã đặt giai đoạn hiện tại là ${growthStages[picked]}.',
    );
  }

  @override
  Widget build(BuildContext context) {
    final index = store.currentStageIndex;
    final next = store.nextStage;
    return SurfaceCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Giai đoạn hiện tại · ${index + 1}/${growthStages.length}',
                  style: const TextStyle(fontSize: 12, color: muted),
                ),
              ),
              const Icon(Icons.spa_rounded, size: 20, color: clay),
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
            style: const TextStyle(fontSize: 12, color: muted),
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            height: 46,
            child: OutlinedButton.icon(
              onPressed: next == null ? null : () => _advance(context, next),
              icon: Icon(
                next == null
                    ? Icons.check_rounded
                    : Icons.arrow_forward_rounded,
                size: 18,
              ),
              label: Text(
                next == null ? 'Đã hoàn tất chu kỳ' : 'Chuyển sang $next',
                style: const TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
              style: OutlinedButton.styleFrom(
                foregroundColor: clayDeep,
                disabledForegroundColor: graphite,
                side: BorderSide(
                  color:
                      next == null ? hairline : clay.withValues(alpha: 0.45),
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
          ),
          const SizedBox(height: 4),
          SizedBox(
            width: double.infinity,
            child: Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 12,
              runSpacing: 4,
              children: [
                TextButton.icon(
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => const CloseSeasonScreen(),
                    ),
                  ),
                  icon: const Icon(Icons.lock_outline_rounded, size: 17),
                  label: const Text(
                    'Khép vụ và mở vụ mới',
                    style:
                        TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                  ),
                  style: TextButton.styleFrom(
                    foregroundColor: clay,
                    padding: EdgeInsets.zero,
                    minimumSize: const Size(0, 36),
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                ),
                TextButton.icon(
                  onPressed: () => _pickStage(context),
                  icon: const Icon(Icons.swap_horiz_rounded, size: 17),
                  label: const Text(
                    'Đổi giai đoạn',
                    style:
                        TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                  ),
                  style: TextButton.styleFrom(
                    foregroundColor: ink,
                    padding: EdgeInsets.zero,
                    minimumSize: const Size(0, 36),
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _EmptyDataCard extends StatefulWidget {
  const _EmptyDataCard({this.onSync});

  final Future<void> Function()? onSync;

  @override
  State<_EmptyDataCard> createState() => _EmptyDataCardState();
}

class _EmptyDataCardState extends State<_EmptyDataCard> {
  bool _dismissed = false;

  @override
  Widget build(BuildContext context) {
    if (_dismissed) return const SizedBox.shrink();
    final store = AppScope.of(context);
    final showSyncButton =
        widget.onSync != null && !store.isSynced && !store.isSyncing;
    return SurfaceCard(
      color: sandTint,
      borderColor: sandTint,
      padding: const EdgeInsets.fromLTRB(12, 8, 6, 8),
      child: Row(
        children: [
          const Icon(Icons.inbox_outlined, size: 17, color: clay),
          const SizedBox(width: 8),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Sổ chưa có số liệu',
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w700,
                    color: ink,
                  ),
                ),
                Text(
                  'Thêm khoản chi hoặc thu hoạch đầu tiên để tự tính lãi/lỗ.',
                  style: TextStyle(fontSize: 10, color: muted),
                ),
              ],
            ),
          ),
          if (showSyncButton)
            TextButton(
              onPressed: () async {
                final sync = widget.onSync;
                if (sync != null) await sync();
              },
              style: TextButton.styleFrom(
                foregroundColor: clayDeep,
                padding: const EdgeInsets.symmetric(horizontal: 8),
                minimumSize: const Size(0, 30),
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              child: const Text(
                'Đồng bộ',
                style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700),
              ),
            ),
          IconButton(
            tooltip: 'Ẩn thông báo',
            onPressed: () => setState(() => _dismissed = true),
            icon: const Icon(Icons.close_rounded, size: 16, color: muted),
            visualDensity: VisualDensity.compact,
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(minWidth: 28, minHeight: 28),
          ),
        ],
      ),
    );
  }
}

class _LinkRow extends StatelessWidget {
  const _LinkRow({
    required this.icon,
    required this.title,
    required this.caption,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String caption;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 11),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: claySoft,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, size: 20, color: clayDeep),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: ink,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    caption,
                    style: const TextStyle(fontSize: 12, color: muted),
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right_rounded, size: 19, color: graphite),
          ],
        ),
      ),
    );
  }
}
