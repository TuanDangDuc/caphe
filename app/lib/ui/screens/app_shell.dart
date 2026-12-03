import 'package:flutter/material.dart';

import '../../data/app_scope.dart';
import '../../data/app_store.dart';
import '../../features/auth/auth_screen.dart';
import '../../features/auth/auth_service.dart';
import '../../services/app_repository.dart';
import '../../services/local_storage_store.dart';
import '../../theme/app_theme.dart';
import '../widgets/ui_kit.dart';
import 'expense_form_screen.dart';
import 'garden_screen.dart';
import 'harvest_form_screen.dart';
import 'harvest_hub_screen.dart';
import 'home_screen.dart';
import '../../features/partner/partner.dart';
import '../../features/transaction/data/transaction_repository.dart';
import '../../features/transaction/presentation/transaction_sale_hub_screen.dart';
import 'settings_screen.dart';
import 'yield_screen.dart';

class AppShell extends StatefulWidget {
  const AppShell({super.key});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int index = 0;

  /// Chỉ dựng tab khi người dùng mở lần đầu (tránh tải hết dữ liệu ngay).
  final Set<int> _visited = <int>{0};
  bool _attachedTransactions = false;

  @override
  void initState() {
    super.initState();
    _pullServerTickets();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_attachedTransactions) {
      AppScope.of(context).attachTransactions(transactionRepo);
      _attachedTransactions = true;
    }
  }

  Future<void> _pullServerTickets() async {
    await transactionRepo.syncNow();
    if (mounted) setState(() {});
  }

  static const _destinations = <_Destination>[
    _Destination('Trang chủ', Icons.home_outlined, Icons.home_rounded),
    _Destination('Vườn', Icons.park_outlined, Icons.park_rounded),
    _Destination(
        'Thu hoạch', Icons.agriculture_outlined, Icons.agriculture_rounded),
    _Destination(
        'Bán & chốt', Icons.receipt_long_outlined, Icons.receipt_long_rounded),
    _Destination('Đại lý', Icons.handshake_outlined, Icons.handshake_rounded),
    _Destination('Cài đặt', Icons.settings_outlined, Icons.settings_rounded),
  ];

  void _select(int value) {
    setState(() {
      index = value;
      _visited.add(value);
    });
  }

  Future<void> _openQuickAdd() async {
    final action = await showModalBottomSheet<_QuickAction>(
      context: context,
      backgroundColor: surfaceLift,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (_) => const _QuickAddSheet(),
    );
    if (action == null || !mounted) return;
    await action.open(context);
  }
@override
  Widget build(BuildContext context) {
    final store = AppScope.of(context);
    return LayoutBuilder(
      builder: (context, constraints) {
        final wide = constraints.maxWidth >= 900;
        final pages = <Widget>[
          HomeScreen(onOpenTab: _select, showSettingsButton: !wide),
          const GardenScreen(),
          const HarvestHubScreen(),
          const TransactionSaleHubScreen(embedded: true),
          PartnerHubScreen(isWide: wide),
          const SettingsScreen(),
        ];
        final content = IndexedStack(
          index: index,
          children: [
            for (var i = 0; i < pages.length; i++)
              _visited.contains(i) ? pages[i] : const SizedBox.shrink(),
          ],
        );
        if (wide) {
          return Scaffold(
            body: Row(
              children: [
                _Rail(
                  destinations: _destinations,
                  selected: index,
                  onSelect: _select,
                  onAdd: _openQuickAdd,
                  farmer: store.season.khuVuon,
                ),
                Expanded(
                  child: Container(
                    decoration: const BoxDecoration(
                      border: Border(left: BorderSide(color: hairline)),
                    ),
                    child: Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 760),
                        child: content,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          );
        }
        return Scaffold(
          body: SafeArea(bottom: false, child: content),
          floatingActionButton: index >= 3
              ? null
              : FloatingActionButton.extended(
                  onPressed: _openQuickAdd,
                  tooltip: 'Ghi nhận nhanh',
                  backgroundColor: clayDeep,
                  foregroundColor: surfaceLift,
                  icon: const Icon(Icons.add_rounded, size: 22),
                  label: const Text(
                    'Ghi nhanh',
                    style:
                        TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700),
                  ),
                ),
          bottomNavigationBar: _BottomBar(
            destinations: _destinations.sublist(0, 5),
            selected: index,
            onSelect: _select,
          ),
        );
      },
    );
  }
}

class _Destination {
  const _Destination(this.label, this.icon, this.selectedIcon);

  final String label;
  final IconData icon;
  final IconData selectedIcon;
}

class _BottomBar extends StatelessWidget {
  const _BottomBar({
    required this.destinations,
    required this.selected,
    required this.onSelect,
  });

  final List<_Destination> destinations;
  final int selected;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: surfaceLift,
        border: Border(top: BorderSide(color: hairline)),
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 68,
          child: Row(
            children: [
              for (var i = 0; i < destinations.length; i++) _navItem(i),
            ],
          ),
        ),
      ),
    );
  }

  Widget _navItem(int position) {
    final destination = destinations[position];
    final active = selected == position;
    return Expanded(
      child: InkWell(
        onTap: () => onSelect(position),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              active ? destination.selectedIcon : destination.icon,
              size: 23,
              color: active ? clayDeep : muted,
            ),
            const SizedBox(height: 3),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 2),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  destination.label,
                  maxLines: 1,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: active ? FontWeight.w700 : FontWeight.w500,
                    color: active ? clayDeep : muted,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
class _Rail extends StatelessWidget {
  const _Rail({
    required this.destinations,
    required this.selected,
    required this.onSelect,
    required this.onAdd,
    required this.farmer,
  });

  final List<_Destination> destinations;
  final int selected;
  final ValueChanged<int> onSelect;
  final VoidCallback onAdd;
  final String farmer;

  @override
  Widget build(BuildContext context) {
    final store = AppScope.of(context);
    return Container(
      width: 244,
      color: surfaceLift,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.fromLTRB(20, 24, 20, 20),
            child: Row(
              children: [
                BrandBadge(size: 38),
                SizedBox(width: 10),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Sổ Cà Phê',
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                        color: ink,
                      ),
                    ),
                    Text(
                      'SỔ TAY NÔNG HỘ',
                      style: TextStyle(
                        fontSize: 8.5,
                        letterSpacing: 1.1,
                        fontWeight: FontWeight.w700,
                        color: muted,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          const SizedBox(height: 10),
          for (var i = 0; i < destinations.length; i++)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
              child: Material(
                color: selected == i ? claySoft : Colors.transparent,
                borderRadius: BorderRadius.circular(10),
                child: InkWell(
                  borderRadius: BorderRadius.circular(10),
                  onTap: () => onSelect(i),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 12, vertical: 11),
                    child: Row(
                      children: [
                        Icon(
                          selected == i
                              ? destinations[i].selectedIcon
                              : destinations[i].icon,
                          size: 20,
                          color: selected == i ? clayDeep : muted,
                        ),
                        const SizedBox(width: 11),
                        Text(
                          destinations[i].label,
                          style: TextStyle(
                            fontSize: 13.5,
                            fontWeight: selected == i
                                ? FontWeight.w700
                                : FontWeight.w500,
                            color: selected == i ? clayDeep : ink,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 0),
            child: SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: onAdd,
                icon: const Icon(Icons.add_rounded, size: 17),
                label: const Text('Ghi nhận mới',
                    style: TextStyle(fontSize: 13.5)),
                style: FilledButton.styleFrom(
                  backgroundColor: clayDeep,
                  foregroundColor: surfaceLift,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
            ),
          ),
          const Spacer(),
          Container(
            margin: const EdgeInsets.all(14),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: paper,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: hairline),
            ),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 16,
                  backgroundColor: claySoft,
                  child: Text(
                    store.farmerInitials,
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: clayDeep,
                    ),
                  ),
                ),
                const SizedBox(width: 9),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        store.farmer,
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: ink,
                        ),
                      ),
                      Text(
                        store.garden,
                        style: const TextStyle(fontSize: 10, color: muted),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.logout_rounded, size: 18, color: graphite),
                  tooltip: 'Đăng xuất',
                  onPressed: () async {
                    final confirmed = await showDialog<bool>(
                      context: context,
                      builder: (dialogContext) => AlertDialog(
                        title: const Text('Đăng xuất'),
                        content: const Text('Bà con có chắc muốn đăng xuất?'),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.pop(dialogContext, false),
                            child: const Text('Hủy'),
                          ),
                          FilledButton(
                            onPressed: () => Navigator.pop(dialogContext, true),
                            style: FilledButton.styleFrom(
                              backgroundColor: statusRed,
                              foregroundColor: surfaceLift,
                            ),
                            child: const Text('Đăng xuất'),
                          ),
                        ],
                      ),
                    );
                    if (confirmed == true && context.mounted) {
                      await AuthService.logout();
                      for (final local in <LocalStorageStore>[
                        SecureStorageLocalStore(),
                        DurableLocalStore(),
                      ]) {
                        try {
                          await local.remove(AppRepository.snapshotKey);
                          await local.remove('caphe.farm.snapshot.v1');
                        } catch (_) {}
                      }
                      try {
                        await transactionRepo.clearLocal();
                      } catch (_) {}
                      if (context.mounted) {
                        try {
                          AppScope.read(context).replaceWith(AppStore.empty());
                        } catch (_) {}
                        Navigator.pushAndRemoveUntil(
                          context,
                          MaterialPageRoute(builder: (_) => const AuthScreen()),
                          (route) => false,
                        );
                      }
                    }
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
class BrandBadge extends StatelessWidget {
  const BrandBadge({super.key, this.size = 36});

  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: clayDeep,
        borderRadius: BorderRadius.circular(size * 0.3),
      ),
      child:
          Icon(Icons.local_cafe_rounded, size: size * 0.55, color: surfaceLift),
    );
  }
}

class _QuickAction {
  const _QuickAction(this.label, this.caption, this.icon, this.builder);

  final String label;
  final String caption;
  final IconData icon;
  final WidgetBuilder builder;

  Future<void> open(BuildContext context) async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(builder: builder),
    );
  }
}

class _QuickAddSheet extends StatelessWidget {
  const _QuickAddSheet();

  @override
  Widget build(BuildContext context) {
    final actions = <_QuickAction>[
      _QuickAction('Khoản chi', 'Phân bón, nhân công, vật tư',
          Icons.receipt_long_rounded, (_) => const ExpenseFormScreen()),
      _QuickAction('Thu hoạch', 'Ghi đầy đủ đợt hái, đơn giá và hệ số K',
          Icons.agriculture_rounded, (_) => const HarvestFormScreen()),
      _QuickAction('Sản lượng', 'Cân nhanh cà tươi và đo ẩm ngay tại vườn',
          Icons.scale_rounded, (_) => const YieldScreen()),
    ];
    return SafeArea(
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
              'Ghi nhận nhanh',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: ink,
              ),
            ),
            const SizedBox(height: 2),
            const Text(
              'Chọn việc bà con vừa làm xong trong vườn.',
              style: TextStyle(fontSize: 13, color: muted),
            ),
            const SizedBox(height: 14),
            for (final action in actions)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: SurfaceCard(
                  padding: const EdgeInsets.all(12),
                  radius: 12,
                  onTap: () => Navigator.pop(context, action),
                  child: Row(
                    children: [
                      Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          color: claySoft,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Icon(action.icon, size: 22, color: clayDeep),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              action.label,
                              style: const TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                                color: ink,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              action.caption,
                              style:
                                  const TextStyle(fontSize: 12.5, color: muted),
                            ),
                          ],
                        ),
                      ),
                      const Icon(Icons.chevron_right_rounded,
                          size: 20, color: graphite),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
