// Production screen: crop season overview with yield and cost breakdown.
import 'package:flutter/material.dart';

import '../../data/app_scope.dart';
import '../../data/app_store.dart';
import '../../theme/app_theme.dart';
import '../../utils/money.dart';
import '../widgets/ui_kit.dart';
import 'compare_screen.dart';
import 'expense_ledger_screen.dart';

class ProductionScreen extends StatelessWidget {
  const ProductionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final store = AppScope.of(context);
    final season = store.season;
    final byCategory = store.expenseByCategory();
    final total = store.expenseTotal();
    final sorted = byCategory.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    final maxValue = sorted.isEmpty ? 1.0 : sorted.first.value;
    final previous = store.previousSeason;
    final previousTotal =
        previous == null ? 0.0 : store.expenseTotal(previous.id);
    final delta = previousTotal == 0
        ? 0.0
        : (total - previousTotal) / previousTotal * 100;

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            PageHead(
              title: 'Theo dõi sinh trưởng vườn',
              subtitle: '${season.ten} · ${season.khuVuon}',
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 6, 16, 28),
                children: [
            SurfaceCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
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
                        child: const Icon(Icons.local_cafe_rounded,
                            size: 18, color: olive),
                      ),
                      const SizedBox(width: 10),
                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Cà phê hiện tại',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: ink,
                              ),
                            ),
                            Text(
                              'Robusta · Thu hoạch tập trung',
                              style: TextStyle(fontSize: 10, color: muted),
                            ),
                          ],
                        ),
                      ),
                      SoftPill(
                        label: season.trangThai,
                        icon: Icons.circle,
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: _Metric(
                          label: 'Cà tươi đã hái',
                          value: '${formatKg(store.freshWeight())} kg',
                        ),
                      ),
                      Expanded(
                        child: _Metric(
                          label: 'Cà nhân quy đổi',
                          value: '${formatKg(store.greenWeight())} kg',
                        ),
                      ),
                      Expanded(
                        child: _Metric(
                          label: 'Tỷ lệ K',
                          value: formatDecimal(
                            store.greenWeight() == 0
                                ? 0
                                : store.freshWeight() / store.greenWeight(),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: clayDeep,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Chi phí sản xuất',
                          style: TextStyle(
                            fontSize: 10.5,
                            color: surfaceLift.withValues(alpha: 0.7),
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          formatDong(total),
                          style: const TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w700,
                            color: surfaceLift,
                            letterSpacing: -0.4,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        '${store.expensesFor(store.seasonId).length} khoản',
                        style: TextStyle(
                          fontSize: 10,
                          color: surfaceLift.withValues(alpha: 0.7),
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        '${formatVnd(store.costPerKg())} đ/kg',
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: surfaceLift,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            SectionHeader(
              title: 'Chi phí theo hạng mục',
              actionLabel: 'Xem sổ',
              onAction: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => const ExpenseLedgerScreen(showBack: true),
                ),
              ),
            ),
            SurfaceCard(
              padding: const EdgeInsets.fromLTRB(14, 6, 14, 10),
              child: Column(
                children: [
                  for (final entry in sorted)
                    _CategoryRow(
                      label: entry.key,
                      value: entry.value,
                      ratio: entry.value / maxValue,
                      share: total == 0 ? 0 : entry.value / total,
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => ExpenseLedgerScreen(
                            showBack: true,
                            initialCategory: entry.key,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            SurfaceCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'So với mùa trước',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: ink,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Text(
                        previous == null
                            ? 'Chưa có dữ liệu'
                            : formatDong(previousTotal),
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          color: ink,
                        ),
                      ),
                      const Spacer(),
                      TrendChip(value: delta),
                    ],
                  ),
                  const SizedBox(height: 3),
                  Text(
                    previous == null
                        ? 'Mùa vụ này là mùa đầu tiên được ghi nhận.'
                        : '${delta >= 0 ? 'Cao hơn' : 'Thấp hơn'} ${formatDong((total - previousTotal).abs())} so với ${previous.ten}',
                    style: const TextStyle(fontSize: 10.5, color: muted),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            SectionHeader(
              title: 'Lịch sử vụ',
              actionLabel: 'So sánh',
              onAction: () => Navigator.of(context).push(
                MaterialPageRoute<void>(builder: (_) => const CompareScreen()),
              ),
            ),
            for (final item in store.seasons) ...[
              _SeasonCard(season: item),
              const SizedBox(height: 8),
            ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Metric extends StatelessWidget {
  const _Metric({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontSize: 9.5, color: muted)),
        const SizedBox(height: 3),
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: Text(
            value,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: ink,
            ),
          ),
        ),
      ],
    );
  }
}

class _CategoryRow extends StatelessWidget {
  const _CategoryRow({
    required this.label,
    required this.value,
    required this.ratio,
    required this.share,
    required this.onTap,
  });

  final String label;
  final double value;
  final double ratio;
  final double share;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    label,
                    style: const TextStyle(fontSize: 11.5, color: ink),
                  ),
                ),
                Text(
                  formatDong(value),
                  style: const TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w600,
                    color: ink,
                  ),
                ),
                const SizedBox(width: 8),
                SizedBox(
                  width: 32,
                  child: Text(
                    '${(share * 100).round()}%',
                    textAlign: TextAlign.right,
                    style: const TextStyle(fontSize: 10, color: muted),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            MeterBar(value: ratio, height: 4),
          ],
        ),
      ),
    );
  }
}

class _SeasonCard extends StatelessWidget {
  const _SeasonCard({required this.season});

  final VuMua season;

  @override
  Widget build(BuildContext context) {
    final store = AppScope.of(context);
    final profit = store.profit(season.id);
    return SurfaceCard(
      onTap: () => Navigator.of(context).push(
        MaterialPageRoute<void>(builder: (_) => const CompareScreen()),
      ),
      padding: const EdgeInsets.all(14),
      child: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: sandTint,
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(Icons.eco_rounded, size: 18, color: clayDeep),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  season.ten,
                  style: const TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                    color: ink,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '${formatDate(season.batDau)} – ${formatDate(season.ketThuc)} · ${season.trangThai}',
                  style: const TextStyle(fontSize: 9.5, color: muted),
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                formatDong(profit),
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: profit >= 0 ? olive : statusRed,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                formatKg(store.freshWeight(season.id)),
                style: const TextStyle(fontSize: 9.5, color: muted),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
