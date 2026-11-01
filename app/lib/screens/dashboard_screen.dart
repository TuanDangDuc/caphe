import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import '../utils/formatters.dart';
import '../widgets/year_picker.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({
    super.key,
    required this.isWide,
    required this.selectedYear,
    required this.onYearChanged,
    required this.availableYears,
    required this.onAddYear,
    required this.annualStats,
    required this.monthlyStats,
    required this.monthlyMetricPage,
    required this.onMonthlyMetricChanged,
    required this.onCreate,
    required this.onOpenPage,
  });

  final bool isWide;
  final int selectedYear;
  final ValueChanged<int> onYearChanged;
  final List<int> availableYears;
  final VoidCallback onAddYear;
  final Map<String, double> annualStats;
  final Map<int, double> monthlyStats;
  final int monthlyMetricPage;
  final ValueChanged<int> onMonthlyMetricChanged;
  final VoidCallback onCreate;
  final ValueChanged<int> onOpenPage;

  @override
  Widget build(BuildContext context) {
    final horizontalPadding = isWide ? 32.0 : 18.0;
    return ListView(
      padding:
          EdgeInsets.fromLTRB(horizontalPadding, 24, horizontalPadding, 30),
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'TỔNG KẾT NĂM $selectedYear',
                    style: const TextStyle(
                      color: muted,
                      fontSize: 9,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1.1,
                    ),
                  ),
                  const SizedBox(height: 7),
                  const Text(
                    'Sổ ghi chép nông trại',
                    style: TextStyle(
                      color: forest,
                      fontSize: 24,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -.5,
                    ),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'Theo dõi số liệu và hoạt động trong năm.',
                    style: TextStyle(color: muted, fontSize: 12),
                  ),
                ],
              ),
            ),
            if (isWide) ...[
              CropYearPicker(
                selectedYear: selectedYear,
                availableYears: availableYears,
                onChanged: onYearChanged,
                onAddYear: onAddYear,
              ),
              const SizedBox(width: 12),
              FilledButton.icon(
                onPressed: onCreate,
                icon: const Icon(Icons.add_rounded, size: 18),
                label: const Text('Thêm mùa vụ'),
                style: FilledButton.styleFrom(
                  backgroundColor: forest,
                  foregroundColor: surfaceLift,
                  side: const BorderSide(color: graphite),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 13,
                  ),
                ),
              ),
            ],
          ],
        ),
        if (!isWide) ...[
          const SizedBox(height: 15),
          Align(
            alignment: Alignment.centerLeft,
            child: CropYearPicker(
              selectedYear: selectedYear,
              availableYears: availableYears,
              onChanged: onYearChanged,
              onAddYear: onAddYear,
            ),
          ),
        ],
        const SizedBox(height: 22),
        _MetricsGrid(isWide: isWide, annualStats: annualStats),
        const SizedBox(height: 18),
        if (isWide)
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                flex: 6,
                child: _MonthlyStatsCard(
                  year: selectedYear,
                  values: monthlyStats,
                  selectedPage: monthlyMetricPage,
                  onMetricChanged: onMonthlyMetricChanged,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                flex: 4,
                child: _FeaturedSeasonCard(onTap: () => onOpenPage(1)),
              ),
            ],
          )
        else ...[
          const _FeaturedSeasonCard(),
          const SizedBox(height: 14),
          _MonthlyStatsCard(
            year: selectedYear,
            values: monthlyStats,
            selectedPage: monthlyMetricPage,
            onMetricChanged: onMonthlyMetricChanged,
          ),
        ],
        const SizedBox(height: 18),
        _RecentActivity(onOpenPage: onOpenPage),
        const SizedBox(height: 14),
        if (!isWide) _QuickActions(onTap: onOpenPage),
      ],
    );
  }
}

class _MetricsGrid extends StatelessWidget {
  const _MetricsGrid({
    required this.isWide,
    required this.annualStats,
  });

  final bool isWide;
  final Map<String, double> annualStats;

  @override
  Widget build(BuildContext context) {
    final metrics = [
      _Metric(
        'Sản lượng mùa vụ',
        formatQuantity(annualStats['Sản lượng mùa vụ'] ?? 0),
        'kg',
        'Tổng mùa vụ trong năm',
        Icons.spa_rounded,
        forest,
      ),
      _Metric(
        'Chi phí',
        formatCurrency(annualStats['Chi phí'] ?? 0),
        'đ',
        'Tổng chi phí đã ghi',
        Icons.account_balance_wallet_rounded,
        irisGlow,
      ),
      _Metric(
        'Khoản ứng',
        formatCurrency(annualStats['Khoản ứng'] ?? 0),
        'đ',
        'Tổng khoản ứng đã ghi',
        Icons.receipt_long_rounded,
        gold,
      ),
      _Metric(
        'Phiếu cân',
        formatQuantity(annualStats['Phiếu cân'] ?? 0),
        'kg',
        'Khối lượng phiếu cân',
        Icons.scale_rounded,
        forestLight,
      ),
      _Metric(
        'Đã chốt giá',
        formatCurrency(annualStats['Đã chốt giá'] ?? 0),
        'đ',
        'Tổng giao dịch đã chốt',
        Icons.show_chart_rounded,
        irisGlow,
      ),
    ];
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: metrics.length,
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: isWide ? 4 : 2,
        crossAxisSpacing: 11,
        mainAxisSpacing: 11,
        mainAxisExtent: isWide ? 132 : 123,
      ),
      itemBuilder: (context, index) => _MetricCard(metric: metrics[index]),
    );
  }
}

class _Metric {
  const _Metric(
    this.label,
    this.value,
    this.unit,
    this.note,
    this.icon,
    this.tone,
  );

  final String label;
  final String value;
  final String unit;
  final String note;
  final IconData icon;
  final Color tone;
}

class _MetricCard extends StatelessWidget {
  const _MetricCard({required this.metric});

  final _Metric metric;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: surfaceLift,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: graphite),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  metric.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: muted, fontSize: 10),
                ),
              ),
              Container(
                width: 30,
                height: 30,
                decoration: BoxDecoration(
                  color: graphite,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Icon(metric.icon, size: 16, color: metric.tone),
              ),
            ],
          ),
          const Spacer(),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: RichText(
              text: TextSpan(
                style: const TextStyle(
                  color: ink,
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -.7,
                ),
                children: [
                  TextSpan(text: metric.value),
                  TextSpan(
                    text: ' ${metric.unit}',
                    style: const TextStyle(
                      color: muted,
                      fontSize: 10,
                      fontWeight: FontWeight.w500,
                      letterSpacing: 0,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 3),
          Text(
            metric.note,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(color: muted, fontSize: 9),
          ),
        ],
      ),
    );
  }
}

class _FeaturedSeasonCard extends StatelessWidget {
  const _FeaturedSeasonCard({this.onTap});

  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: surfaceLift,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: graphite),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Expanded(
                child: Text(
                  'MÙA VỤ NỔI BẬT',
                  style: TextStyle(
                    color: muted,
                    fontSize: 9,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
                decoration: BoxDecoration(
                  color: surfaceLift,
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(color: graphite),
                ),
                child: const Text(
                  'ĐANG THU HOẠCH',
                  style: TextStyle(
                    color: statusGreen,
                    fontSize: 8,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 15),
          const Text(
            'Mùa thu hoạch 2025–2026',
            style: TextStyle(
              color: ink,
              fontSize: 17,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 4),
          const Text(
            'Nguyễn Văn Minh  ·  Đắk Lắk',
            style: TextStyle(color: muted, fontSize: 10),
          ),
          const SizedBox(height: 17),
          const Row(
            children: [
              Expanded(
                child: _SeasonValue(label: 'CÀ NHÂN', value: '12.480 kg'),
              ),
              Expanded(
                child: _SeasonValue(label: 'HẠO HỤT', value: '18,4%'),
              ),
              Expanded(
                child: _SeasonValue(label: 'LỢI NHUẬN', value: '46,2 tr'),
              ),
            ],
          ),
          if (onTap != null) ...[
            const SizedBox(height: 15),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed: onTap,
                style: TextButton.styleFrom(
                  foregroundColor: irisGlow,
                  padding: EdgeInsets.zero,
                ),
                child: const Text('Xem mùa vụ  →'),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _SeasonValue extends StatelessWidget {
  const _SeasonValue({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            color: muted,
            fontSize: 8,
            letterSpacing: .8,
          ),
        ),
        const SizedBox(height: 5),
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: Text(
            value,
            style: const TextStyle(
              color: ink,
              fontSize: 13,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ],
    );
  }
}

class _MonthlyStatsCard extends StatelessWidget {
  const _MonthlyStatsCard({
    required this.year,
    required this.values,
    required this.selectedPage,
    required this.onMetricChanged,
  });

  final int year;
  final Map<int, double> values;
  final int selectedPage;
  final ValueChanged<int> onMetricChanged;

  @override
  Widget build(BuildContext context) {
    final metric = switch (selectedPage) {
      2 => 'Chi phí',
      4 => 'Khoản ứng',
      5 => 'Phiếu cân',
      6 => 'Chốt giá',
      _ => 'Sản lượng mùa vụ',
    };
    final total = values.values.fold<double>(0, (sum, value) => sum + value);
    final totalLabel = selectedPage == 1 || selectedPage == 5
        ? '${formatQuantity(total)} kg'
        : '${formatCurrency(total)} đ';
    return Container(
      padding: const EdgeInsets.fromLTRB(17, 16, 17, 13),
      decoration: BoxDecoration(
        color: surfaceLift,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: graphite),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Expanded(
                child: Text(
                  'Thống kê theo tháng',
                  style: TextStyle(
                    color: ink,
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              DropdownButton<int>(
                value: selectedPage,
                isDense: true,
                underline: const SizedBox.shrink(),
                items: const [
                  DropdownMenuItem(value: 1, child: Text('Sản lượng')),
                  DropdownMenuItem(value: 2, child: Text('Chi phí')),
                  DropdownMenuItem(value: 4, child: Text('Khoản ứng')),
                  DropdownMenuItem(value: 5, child: Text('Phiếu cân')),
                  DropdownMenuItem(value: 6, child: Text('Chốt giá')),
                ],
                onChanged: (page) {
                  if (page != null) onMetricChanged(page);
                },
              ),
            ],
          ),
          Text(
            '$metric · vụ mùa $year–${year + 1} · Tổng $totalLabel',
            style: const TextStyle(color: muted, fontSize: 10),
          ),
          const SizedBox(height: 17),
          SizedBox(
            height: 145,
            width: double.infinity,
            child: CustomPaint(
              painter: _MonthlyStatsPainter(values),
            ),
          ),
        ],
      ),
    );
  }
}

class _MonthlyStatsPainter extends CustomPainter {
  _MonthlyStatsPainter(this.values);

  final Map<int, double> values;

  @override
  void paint(Canvas canvas, Size size) {
    const months = [
      'T1',
      'T2',
      'T3',
      'T4',
      'T5',
      'T6',
      'T7',
      'T8',
      'T9',
      'T10',
      'T11',
      'T12'
    ];
    final maxValue = values.values
        .fold<double>(0, (max, value) => value > max ? value : max);
    final chartHeight = size.height - 22;
    final labelStyle = TextStyle(
      color: muted,
      fontSize: 9,
      fontFamily: ThemeData().textTheme.bodyMedium?.fontFamily,
    );
    final gridPaint = Paint()
      ..color = graphite
      ..strokeWidth = 1;
    for (var row = 0; row < 4; row++) {
      final y = row * chartHeight / 3;
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }
    final slotWidth = size.width / months.length;
    for (var index = 0; index < months.length; index++) {
      final barWidth = slotWidth * .48;
      final left = index * slotWidth + (slotWidth - barWidth) / 2;
      final value = values[index + 1] ?? 0;
      final barHeight =
          maxValue == 0 ? 0.0 : value / maxValue * (chartHeight - 8);
      if (barHeight > 0) {
        final bar = RRect.fromRectAndRadius(
          Rect.fromLTWH(left, chartHeight - barHeight, barWidth, barHeight),
          const Radius.circular(4),
        );
        canvas.drawRRect(bar, Paint()..color = irisGlow);
      }
      final text = TextPainter(
        text: TextSpan(text: months[index], style: labelStyle),
        textDirection: TextDirection.ltr,
      )..layout();
      text.paint(
        canvas,
        Offset(
            index * slotWidth + (slotWidth - text.width) / 2, size.height - 13),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _MonthlyStatsPainter oldDelegate) =>
      oldDelegate.values != values;
}

class _RecentActivity extends StatelessWidget {
  const _RecentActivity({required this.onOpenPage});

  final ValueChanged<int> onOpenPage;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 15, 16, 7),
      decoration: BoxDecoration(
        color: surfaceLift,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: graphite),
      ),
      child: Column(
        children: [
          Row(
            children: [
              const Expanded(
                child: Text(
                  'Hoạt động gần đây',
                  style: TextStyle(
                    color: ink,
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              TextButton(
                onPressed: () => onOpenPage(6),
                child: const Text(
                  'Xem tất cả',
                  style: TextStyle(fontSize: 10),
                ),
              ),
            ],
          ),
          _ActivityRow(
            icon: Icons.price_change_rounded,
            title: 'Chốt giá 1.200 kg cà nhân',
            subtitle: 'Đại lý Minh Phát · 09:32 hôm nay',
            amount: '+42.160.000 đ',
            tone: forest,
            onTap: () => onOpenPage(6),
          ),
          _ActivityRow(
            icon: Icons.scale_rounded,
            title: 'Phiếu cân #PC-0248',
            subtitle: 'Cà nhân · 08:15 hôm nay',
            amount: '1.240 kg',
            tone: forestLight,
            onTap: () => onOpenPage(5),
          ),
          _ActivityRow(
            icon: Icons.shopping_bag_outlined,
            title: 'Đã ghi chi phí phân bón',
            subtitle: '18 thg 10, 2025',
            amount: '−8.500.000 đ',
            tone: irisGlow,
            onTap: () => onOpenPage(2),
            isLast: true,
          ),
        ],
      ),
    );
  }
}

class _ActivityRow extends StatelessWidget {
  const _ActivityRow({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.amount,
    required this.tone,
    required this.onTap,
    this.isLast = false,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final String amount;
  final Color tone;
  final VoidCallback onTap;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 11),
        decoration: BoxDecoration(
          border:
              isLast ? null : const Border(bottom: BorderSide(color: graphite)),
        ),
        child: Row(
          children: [
            Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                color: tone.withValues(alpha: .09),
                borderRadius: BorderRadius.circular(6),
              ),
              child: Icon(icon, size: 16, color: tone),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: ink,
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(color: muted, fontSize: 9),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 7),
            Text(
              amount,
              style: TextStyle(
                color: amount.startsWith('−') ? muted : forest,
                fontSize: 10,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _QuickActions extends StatelessWidget {
  const _QuickActions({required this.onTap});

  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _QuickAction(
            icon: Icons.receipt_long_rounded,
            label: 'Ghi chi phí',
            onTap: () => onTap(2),
          ),
        ),
        const SizedBox(width: 9),
        Expanded(
          child: _QuickAction(
            icon: Icons.storefront_rounded,
            label: 'Đại lý',
            onTap: () => onTap(3),
          ),
        ),
        const SizedBox(width: 9),
        Expanded(
          child: _QuickAction(
            icon: Icons.account_balance_wallet_rounded,
            label: 'Khoản ứng',
            onTap: () => onTap(4),
          ),
        ),
      ],
    );
  }
}

class _QuickAction extends StatelessWidget {
  const _QuickAction({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return OutlinedButton.icon(
      onPressed: onTap,
      icon: Icon(icon, size: 15),
      label: Text(
        label,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: const TextStyle(fontSize: 9),
      ),
      style: OutlinedButton.styleFrom(
        foregroundColor: forest,
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 7),
        side: const BorderSide(color: graphite),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
      ),
    );
  }
}

