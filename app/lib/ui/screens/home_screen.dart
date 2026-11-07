// Trang chủ: tóm tắt mùa vụ, lợi nhuận, thu chi và thao tác nhanh.
import 'package:flutter/material.dart';

import '../../data/app_scope.dart';
import '../../data/app_store.dart';
import '../../theme/app_theme.dart';
import '../../utils/money.dart';
import '../widgets/ui_kit.dart';
import 'expense_form_screen.dart';
import 'expense_ledger_screen.dart';
import 'harvest_form_screen.dart';
import 'prices_screen.dart';
import 'production_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key, required this.onOpenTab});

  final ValueChanged<int> onOpenTab;

  @override
  Widget build(BuildContext context) {
    final store = AppScope.of(context);
    final season = store.season;
    final expense = store.expenseTotal();
    final revenue = store.revenue();
    final profit = revenue - expense;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 28),
      children: [
        const _GreetingHeader(),
        const SizedBox(height: 14),
        Row(
          children: [
            const SeasonSwitcher(),
            const Spacer(),
            Text(
              formatDate(DateTime.now()),
              style: const TextStyle(fontSize: 10.5, color: muted),
            ),
          ],
        ),
        const SizedBox(height: 14),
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
        const SizedBox(height: 16),
        SurfaceCard(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Tóm tắt ${season.ten}',
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: ink,
                      ),
                    ),
                  ),
                  const SoftPill(
                      label: 'Cả vụ', icon: Icons.summarize_outlined),
                ],
              ),
              const SizedBox(height: 8),
              StatLine(label: 'Tổng thu', value: formatDong(revenue)),
              const Divider(height: 1),
              StatLine(label: 'Tổng chi', value: formatDong(expense)),
              const Divider(height: 1),
              StatLine(
                label: 'Lợi nhuận gộp',
                value: '${profit >= 0 ? '+' : ''}${formatDong(profit)}',
                valueColor: profit >= 0 ? olive : statusRed,
                bold: true,
              ),
              const Divider(height: 1),
              StatLine(
                label: 'Giá bán TB',
                value: '${formatVnd(store.avgSellingPrice())} đ/kg',
              ),
              StatLine(
                label: 'Giá vốn TB',
                value: '${formatVnd(store.costPerKg())} đ/kg',
              ),
              StatLine(
                label: 'Chi phí TB/kg',
                value: '${formatVnd(store.costPerKg())} đ/kg',
              ),
              StatLine(
                label: 'Sản lượng cà nhân',
                value: '${formatKg(store.greenWeight())} kg',
              ),
              StatLine(
                label: 'Cà tươi đã hái',
                value: '${formatKg(store.freshWeight())} kg',
              ),
              const SizedBox(height: 4),
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton(
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                        builder: (_) => const ProductionScreen()),
                  ),
                  style: TextButton.styleFrom(
                    foregroundColor: clay,
                    padding: EdgeInsets.zero,
                    minimumSize: const Size(0, 32),
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  child: const Text(
                    'Xem báo cáo lợi nhuận vụ này',
                    style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        const _QuickActions(),
        const SizedBox(height: 18),
        SectionHeader(
          title: 'Cà đã gán vườn',
          actionLabel: 'Chi tiết',
          onAction: () => onOpenTab(1),
        ),
        SurfaceCard(
          onTap: () => onOpenTab(1),
          child: Column(
            children: [
              Row(
                children: [
                  Container(
                    width: 34,
                    height: 34,
                    decoration: BoxDecoration(
                      color: oliveTint,
                      borderRadius: BorderRadius.circular(9),
                    ),
                    child:
                        const Icon(Icons.park_rounded, size: 18, color: olive),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          season.khuVuon,
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: ink,
                          ),
                        ),
                        Text(
                          '${formatDecimal(season.dienTichHa, decimals: 1)} ha · Robusta',
                          style: const TextStyle(fontSize: 10, color: muted),
                        ),
                      ],
                    ),
                  ),
                  const SoftPill(label: 'Đang thu hoạch'),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: _MiniStat(
                      label: 'Đã ghi nhận',
                      value: '${formatKg(store.freshWeight())} kg',
                    ),
                  ),
                  Expanded(
                    child: _MiniStat(
                      label: 'Tiền bán',
                      value: formatDong(revenue),
                    ),
                  ),
                  Expanded(
                    child: _MiniStat(
                      label: 'Giá vốn',
                      value: '${formatVnd(store.costPerKg())} đ/kg',
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        _PriceTeaser(
          price: store.prices.first,
          onTap: () => Navigator.of(context).push(
            MaterialPageRoute<void>(builder: (_) => const PricesScreen()),
          ),
        ),
      ],
    );
  }
}

class _GreetingHeader extends StatelessWidget {
  const _GreetingHeader();

  @override
  Widget build(BuildContext context) {
    final store = AppScope.of(context);
    return Row(
      children: [
        Container(
          width: 42,
          height: 42,
          decoration: BoxDecoration(
            color: claySoft,
            borderRadius: BorderRadius.circular(13),
            border: Border.all(color: hairline),
          ),
          alignment: Alignment.center,
          child: Text(
            store.farmerInitials,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: clayDeep,
            ),
          ),
        ),
        const SizedBox(width: 11),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Xin chào,',
                style: TextStyle(fontSize: 10.5, color: muted),
              ),
              Text(
                store.farmer,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: ink,
                  letterSpacing: -0.3,
                ),
              ),
            ],
          ),
        ),
        IconButton(
          tooltip: 'Thông báo',
          onPressed: () {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Hôm nay chưa có thông báo mới.')),
            );
          },
          icon: const Icon(Icons.notifications_none_rounded,
              size: 21, color: ink),
        ),
      ],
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
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: surfaceLift.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.circle, size: 6, color: Color(0xFFB7C68B)),
                    const SizedBox(width: 5),
                    Text(
                      season.trangThai.toUpperCase(),
                      style: const TextStyle(
                        fontSize: 9,
                        letterSpacing: 0.6,
                        fontWeight: FontWeight.w700,
                        color: surfaceLift,
                      ),
                    ),
                  ],
                ),
              ),
              const Spacer(),
              Text(
                formatDate(season.batDau),
                style: TextStyle(
                  fontSize: 10,
                  color: surfaceLift.withValues(alpha: 0.6),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            season.khuVuon,
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w700,
              color: surfaceLift,
              letterSpacing: -0.4,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            '${formatDecimal(season.dienTichHa, decimals: 1)} ha · Cà phê Robusta · ${season.ten}',
            style: TextStyle(
              fontSize: 11,
              color: surfaceLift.withValues(alpha: 0.72),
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
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: surfaceLift,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                'Mục tiêu ${formatKg(season.mucTieuTuoiKg)} kg',
                style: TextStyle(
                  fontSize: 10,
                  color: surfaceLift.withValues(alpha: 0.65),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 6,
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
                  height: 40,
                  child: FilledButton(
                    onPressed: onHarvest,
                    style: FilledButton.styleFrom(
                      backgroundColor: surfaceLift,
                      foregroundColor: clayDeep,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    child: const Text(
                      'Ghi nhận thu hoạch',
                      style: TextStyle(
                          fontSize: 11.5, fontWeight: FontWeight.w700),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                flex: 2,
                child: SizedBox(
                  height: 40,
                  child: TextButton(
                    onPressed: onDetail,
                    style: TextButton.styleFrom(
                      foregroundColor: surfaceLift.withValues(alpha: 0.9),
                    ),
                    child: const Text(
                      'Xem chi tiết vụ',
                      style:
                          TextStyle(fontSize: 11, fontWeight: FontWeight.w600),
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

class _MiniStat extends StatelessWidget {
  const _MiniStat({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontSize: 9.5, color: muted)),
        const SizedBox(height: 3),
        Text(
          value,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w700,
            color: ink,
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
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionHeader(title: 'Thao tác thường dùng'),
        SurfaceCard(
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 6),
          child: Row(
            children: [
              for (final action in actions)
                Expanded(
                  child: InkWell(
                    onTap: action.onTap,
                    borderRadius: BorderRadius.circular(12),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      child: Column(
                        children: [
                          Container(
                            width: 38,
                            height: 38,
                            decoration: BoxDecoration(
                              color: sandTint,
                              borderRadius: BorderRadius.circular(11),
                            ),
                            child: Icon(action.icon, size: 18, color: clayDeep),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            action.label,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontSize: 9.5,
                              fontWeight: FontWeight.w600,
                              color: ink,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class _QuickEntry {
  const _QuickEntry(this.label, this.icon, this.onTap);

  final String label;
  final IconData icon;
  final VoidCallback onTap;
}

class _PriceTeaser extends StatelessWidget {
  const _PriceTeaser({required this.price, required this.onTap});

  final BangGia price;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return SurfaceCard(
      onTap: onTap,
      child: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: claySoft,
              borderRadius: BorderRadius.circular(10),
            ),
            child:
                const Icon(Icons.local_cafe_rounded, size: 19, color: clayDeep),
          ),
          const SizedBox(width: 11),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Giá ${price.ten.toLowerCase()} hôm nay',
                  style: const TextStyle(fontSize: 11.5, color: muted),
                ),
                const SizedBox(height: 2),
                Row(
                  children: [
                    Text(
                      '${formatVnd(price.gia)} đ/kg',
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: ink,
                      ),
                    ),
                    const SizedBox(width: 7),
                    TrendChip(value: price.thayDoi),
                  ],
                ),
              ],
            ),
          ),
          const Icon(Icons.chevron_right_rounded, size: 18, color: graphite),
        ],
      ),
    );
  }
}
