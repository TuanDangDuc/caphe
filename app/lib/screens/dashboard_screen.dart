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
  final void Function(int pageIndex, [int? subTabIndex]) onOpenPage;

  @override
  Widget build(BuildContext context) {
    final horizontalPadding = isWide ? 32.0 : 16.0;

    final revenue = annualStats['Đã chốt giá'] ?? 0;
    final expense = annualStats['Chi phí'] ?? 0;
    final netProfit = revenue - expense;

    return ListView(
      padding: EdgeInsets.fromLTRB(horizontalPadding, 20, horizontalPadding, 32),
      children: [
        // 1. Header & Season Picker
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: forest.withValues(alpha: 0.08),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      'MÙA VỤ CANH TÁC $selectedYear–${selectedYear + 1}',
                      style: const TextStyle(
                        color: forest,
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Sổ tay Nông Hộ Cà Phê',
                    style: TextStyle(
                      color: forest,
                      fontSize: 24,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.5,
                    ),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'Quản lý sản lượng, chi phí phân thuốc & giao dịch đại lý',
                    style: TextStyle(color: muted, fontSize: 13),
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
                onPressed: () => onOpenPage(1, 1),
                icon: const Icon(Icons.add_rounded, size: 20),
                label: const Text(
                  'Thêm mùa vụ',
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
                ),
                style: FilledButton.styleFrom(
                  backgroundColor: forest,
                  foregroundColor: surfaceLift,
                  padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                ),
              ),
            ],
          ],
        ),
        if (!isWide) ...[
          const SizedBox(height: 14),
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

        const SizedBox(height: 20),

        // 2. Hero Financial Metric Banners (To, rõ, dễ nhìn cho nông dân)
        _HeroFinancialCards(
          isWide: isWide,
          annualStats: annualStats,
          netProfit: netProfit,
        ),

        const SizedBox(height: 20),

        // 3. Nút Thao Tác Nhanh (Bà con bấm 1 chạm để thực hiện ngay việc cần)
        _QuickActionGrid(
          isWide: isWide,
          onOpenPage: onOpenPage,
        ),

        const SizedBox(height: 22),

        // 4. Mùa vụ canh tác & Biểu đồ thống kê theo tháng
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
                child: _FeaturedSeasonCard(
                  onTap: () => onOpenPage(1, 1),
                ),
              ),
            ],
          )
        else ...[
          _FeaturedSeasonCard(
            onTap: () => onOpenPage(1, 1),
          ),
          const SizedBox(height: 16),
          _MonthlyStatsCard(
            year: selectedYear,
            values: monthlyStats,
            selectedPage: monthlyMetricPage,
            onMetricChanged: onMonthlyMetricChanged,
          ),
        ],

        const SizedBox(height: 22),

        // 5. Nhật ký hoạt động gần đây
        _RecentActivity(onOpenPage: onOpenPage),
      ],
    );
  }
}

/// 3 Thẻ tài chính trọng tâm: Doanh thu - Chi phí - Cà gửi kho
class _HeroFinancialCards extends StatelessWidget {
  const _HeroFinancialCards({
    required this.isWide,
    required this.annualStats,
    required this.netProfit,
  });

  final bool isWide;
  final Map<String, double> annualStats;
  final double netProfit;

  @override
  Widget build(BuildContext context) {
    final revenue = annualStats['Đã chốt giá'] ?? 0;
    final expense = annualStats['Chi phí'] ?? 0;
    final ticketKg = annualStats['Phiếu cân'] ?? 0;

    return Container(
      decoration: BoxDecoration(
        color: surfaceLift,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: graphite),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: LayoutBuilder(
              builder: (context, constraints) {
                if (isWide) {
                  return Row(
                    children: [
                      Expanded(
                        child: _FinancialItem(
                          title: 'Doanh thu đã bán',
                          amount: '${formatCurrency(revenue)} đ',
                          subtitle: 'Tiền đã chốt với đại lý',
                          icon: Icons.payments_rounded,
                          accentColor: forest,
                        ),
                      ),
                      Container(width: 1, height: 65, color: graphite),
                      Expanded(
                        child: _FinancialItem(
                          title: 'Tổng chi phí canh tác',
                          amount: '${formatCurrency(expense)} đ',
                          subtitle: 'Phân bón, nhân công, tưới tiêu',
                          icon: Icons.account_balance_wallet_rounded,
                          accentColor: irisGlow,
                        ),
                      ),
                      Container(width: 1, height: 65, color: graphite),
                      Expanded(
                        child: _FinancialItem(
                          title: 'Cà đã cân giao kho',
                          amount: '${formatQuantity(ticketKg)} kg',
                          subtitle: 'Khối lượng thực nhận sau trừ ẩm',
                          icon: Icons.scale_rounded,
                          accentColor: gold,
                        ),
                      ),
                    ],
                  );
                }

                return Column(
                  children: [
                    _FinancialItem(
                      title: 'Doanh thu đã bán',
                      amount: '${formatCurrency(revenue)} đ',
                      subtitle: 'Tiền đã chốt với đại lý',
                      icon: Icons.payments_rounded,
                      accentColor: forest,
                    ),
                    const Divider(color: graphite, height: 24),
                    _FinancialItem(
                      title: 'Tổng chi phí canh tác',
                      amount: '${formatCurrency(expense)} đ',
                      subtitle: 'Phân bón, nhân công, tưới tiêu',
                      icon: Icons.account_balance_wallet_rounded,
                      accentColor: irisGlow,
                    ),
                    const Divider(color: graphite, height: 24),
                    _FinancialItem(
                      title: 'Cà đã cân giao kho',
                      amount: '${formatQuantity(ticketKg)} kg',
                      subtitle: 'Khối lượng thực nhận sau trừ ẩm',
                      icon: Icons.scale_rounded,
                      accentColor: gold,
                    ),
                  ],
                );
              },
            ),
          ),

          // Thanh hiển thị lợi nhuận ước tính (Doanh thu - Chi phí)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
            decoration: BoxDecoration(
              color: netProfit >= 0
                  ? forest.withValues(alpha: 0.07)
                  : statusRed.withValues(alpha: 0.07),
              borderRadius: const BorderRadius.only(
                bottomLeft: Radius.circular(15),
                bottomRight: Radius.circular(15),
              ),
              border: const Border(top: BorderSide(color: graphite)),
            ),
            child: Row(
              children: [
                Icon(
                  netProfit >= 0
                      ? Icons.trending_up_rounded
                      : Icons.trending_down_rounded,
                  color: netProfit >= 0 ? forest : statusRed,
                  size: 22,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Lợi nhuận ước tính (Doanh thu − Chi phí):',
                    style: TextStyle(
                      color: netProfit >= 0 ? forest : statusRed,
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                Text(
                  '${netProfit >= 0 ? '+' : ''}${formatCurrency(netProfit)} đ',
                  style: TextStyle(
                    color: netProfit >= 0 ? forest : statusRed,
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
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

class _FinancialItem extends StatelessWidget {
  const _FinancialItem({
    required this.title,
    required this.amount,
    required this.subtitle,
    required this.icon,
    required this.accentColor,
  });

  final String title;
  final String amount;
  final String subtitle;
  final IconData icon;
  final Color accentColor;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: accentColor.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: accentColor, size: 24),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: muted,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 3),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    amount,
                    style: const TextStyle(
                      color: ink,
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.5,
                    ),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: muted, fontSize: 12),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// 4 Nút thao tác nhanh lớn, trực quan, dễ bấm cho nông dân
class _QuickActionGrid extends StatelessWidget {
  const _QuickActionGrid({
    required this.isWide,
    required this.onOpenPage,
  });

  final bool isWide;
  final void Function(int pageIndex, [int? subTabIndex]) onOpenPage;

  @override
  Widget build(BuildContext context) {
    final actions = [
      _ActionData(
        title: '+ Ghi chi phí',
        desc: 'Phân bón, nhân công, tưới',
        icon: Icons.receipt_long_rounded,
        color: forest,
        bgColor: const Color(0xFFF2F7F2),
        onTap: () => onOpenPage(1, 0),
      ),
      _ActionData(
        title: '+ Cân cà phê',
        desc: 'Cân giao kho & trừ độ ẩm',
        icon: Icons.scale_rounded,
        color: const Color(0xFFB87333), // Coffee bronze
        bgColor: const Color(0xFFFAF5EE),
        onTap: () => onOpenPage(2, 0),
      ),
      _ActionData(
        title: '+ Chốt bán cà',
        desc: 'Tính tiền theo barem Kett',
        icon: Icons.calculate_rounded,
        color: const Color(0xFF2E7D32),
        bgColor: const Color(0xFFF1F8F1),
        onTap: () => onOpenPage(2, 1),
      ),
      _ActionData(
        title: 'Sổ ký gửi ảo',
        desc: 'Tồn kho gửi đại lý & chốt thử',
        icon: Icons.inventory_2_outlined,
        color: irisGlow,
        bgColor: const Color(0xFFF4F3FA),
        onTap: () => onOpenPage(3, 0),
      ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Thao tác thường dùng',
          style: TextStyle(
            color: ink,
            fontSize: 16,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 10),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: actions.length,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: isWide ? 4 : 2,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            mainAxisExtent: 82,
          ),
          itemBuilder: (context, index) {
            final action = actions[index];
            return Material(
              color: action.bgColor,
              borderRadius: BorderRadius.circular(12),
              child: InkWell(
                onTap: action.onTap,
                borderRadius: BorderRadius.circular(12),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: action.color.withValues(alpha: 0.25)),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: action.color.withValues(alpha: 0.15),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(action.icon, color: action.color, size: 22),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              action.title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: action.color,
                                fontSize: 14,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              action.desc,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: muted,
                                fontSize: 11,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ],
    );
  }
}

class _ActionData {
  const _ActionData({
    required this.title,
    required this.desc,
    required this.icon,
    required this.color,
    required this.bgColor,
    required this.onTap,
  });

  final String title;
  final String desc;
  final IconData icon;
  final Color color;
  final Color bgColor;
  final VoidCallback onTap;
}

/// Thẻ tóm tắt vụ mùa đang canh tác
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
                  'VỤ MÙA HIỆN TẠI',
                  style: TextStyle(
                    color: muted,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.8,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: forest.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(color: forest.withValues(alpha: 0.3)),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.circle, size: 8, color: statusGreen),
                    SizedBox(width: 5),
                    Text(
                      'ĐANG THU HOẠCH',
                      style: TextStyle(
                        color: forest,
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          const Text(
            'Mùa vụ thu hoạch 2025–2026',
            style: TextStyle(
              color: ink,
              fontSize: 18,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 4),
          const Text(
            'Vườn Robusta sẻ · Cư M\'gar, Đắk Lắk · Diện tích 2,5 ha',
            style: TextStyle(color: muted, fontSize: 13),
          ),
          const SizedBox(height: 16),
          const Row(
            children: [
              Expanded(
                child: _SeasonStat(
                  label: 'CÀ TƯƠI ĐÃ HÁI',
                  value: '12.480 kg',
                  color: forest,
                ),
              ),
              Expanded(
                child: _SeasonStat(
                  label: 'CÀ NHÂN QUY ĐỔI',
                  value: '2.780 kg',
                  color: ink,
                ),
              ),
              Expanded(
                child: _SeasonStat(
                  label: 'TỶ LỆ HAO HỤT',
                  value: '4,5 %',
                  color: muted,
                ),
              ),
            ],
          ),
          if (onTap != null) ...[
            const SizedBox(height: 14),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton.icon(
                onPressed: onTap,
                icon: const Icon(Icons.arrow_forward_rounded, size: 16),
                label: const Text(
                  'Xem chi tiết mùa vụ',
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
                ),
                style: TextButton.styleFrom(
                  foregroundColor: forest,
                  padding: EdgeInsets.zero,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _SeasonStat extends StatelessWidget {
  const _SeasonStat({
    required this.label,
    required this.value,
    required this.color,
  });

  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            color: muted,
            fontSize: 11,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.5,
          ),
        ),
        const SizedBox(height: 4),
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: Text(
            value,
            style: TextStyle(
              color: color,
              fontSize: 16,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
      ],
    );
  }
}

/// Thống kê theo tháng với biểu đồ cột trực quan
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
    final metricName = switch (selectedPage) {
      2 => 'Chi phí canh tác',
      4 => 'Tiền tạm ứng',
      5 => 'Phiếu cân kho',
      6 => 'Chốt giá bán',
      _ => 'Chi phí canh tác',
    };

    final total = values.values.fold<double>(0, (sum, value) => sum + value);
    final totalLabel = selectedPage == 1 || selectedPage == 5
        ? '${formatQuantity(total)} kg'
        : '${formatCurrency(total)} đ';

    return Container(
      padding: const EdgeInsets.fromLTRB(18, 16, 18, 16),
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
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Thống kê theo từng tháng',
                      style: TextStyle(
                        color: ink,
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '$metricName năm $year · Tổng: $totalLabel',
                      style: const TextStyle(color: muted, fontSize: 13),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
                decoration: BoxDecoration(
                  color: canvas,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: graphite),
                ),
                child: DropdownButton<int>(
                  value: selectedPage == 1 ? 2 : selectedPage,
                  isDense: true,
                  underline: const SizedBox.shrink(),
                  style: const TextStyle(
                    color: ink,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                  items: const [
                    DropdownMenuItem(value: 2, child: Text('Chi phí')),
                    DropdownMenuItem(value: 5, child: Text('Phiếu cân (kg)')),
                    DropdownMenuItem(value: 6, child: Text('Chốt bán (đ)')),
                    DropdownMenuItem(value: 4, child: Text('Khoản ứng')),
                  ],
                  onChanged: (page) {
                    if (page != null) onMetricChanged(page);
                  },
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          SizedBox(
            height: 155,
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
      'T1', 'T2', 'T3', 'T4', 'T5', 'T6',
      'T7', 'T8', 'T9', 'T10', 'T11', 'T12'
    ];
    final maxValue = values.values.fold<double>(0, (max, value) => value > max ? value : max);
    final chartHeight = size.height - 24;

    const labelStyle = TextStyle(
      color: muted,
      fontSize: 11,
      fontWeight: FontWeight.w600,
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
      final barWidth = slotWidth * 0.52;
      final left = index * slotWidth + (slotWidth - barWidth) / 2;
      final value = values[index + 1] ?? 0;
      final barHeight = maxValue == 0 ? 0.0 : value / maxValue * (chartHeight - 6);

      if (barHeight > 0) {
        final bar = RRect.fromRectAndCorners(
          Rect.fromLTWH(left, chartHeight - barHeight, barWidth, barHeight),
          topLeft: const Radius.circular(4),
          topRight: const Radius.circular(4),
        );
        canvas.drawRRect(bar, Paint()..color = forest);
      }

      final text = TextPainter(
        text: TextSpan(text: months[index], style: labelStyle),
        textDirection: TextDirection.ltr,
      )..layout();

      text.paint(
        canvas,
        Offset(index * slotWidth + (slotWidth - text.width) / 2, size.height - 15),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _MonthlyStatsPainter oldDelegate) =>
      oldDelegate.values != values;
}

/// Danh sách hoạt động gần đây (phiếu cân, chốt bán, ghi chi phí)
class _RecentActivity extends StatelessWidget {
  const _RecentActivity({required this.onOpenPage});

  final void Function(int pageIndex, [int? subTabIndex]) onOpenPage;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(18, 16, 18, 10),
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
                  'Hoạt động giao dịch gần đây',
                  style: TextStyle(
                    color: ink,
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              TextButton(
                onPressed: () => onOpenPage(2, 2),
                child: const Text(
                  'Xem tất cả →',
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: forest),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          _ActivityRow(
            icon: Icons.price_change_rounded,
            title: 'Chốt giá 1.100 kg cà nhân',
            subtitle: 'Đại lý Minh Phát · Đơn giá 38.500 đ/kg',
            amount: '+42.350.000 đ',
            tone: forest,
            onTap: () => onOpenPage(2, 2),
          ),
          _ActivityRow(
            icon: Icons.scale_rounded,
            title: 'Phiếu cân #pc-0248 (Cà nhân)',
            subtitle: 'Cân thực nhận 1.240 kg · Độ ẩm 18,0%',
            amount: '1.240 kg',
            tone: gold,
            onTap: () => onOpenPage(2, 0),
          ),
          _ActivityRow(
            icon: Icons.shopping_bag_outlined,
            title: 'Ghi chi phí: Phân bón đợt 2',
            subtitle: 'NPK + vi lượng nuôi trái · 18/10/2025',
            amount: '−8.500.000 đ',
            tone: irisGlow,
            onTap: () => onOpenPage(1, 0),
          ),
          _ActivityRow(
            icon: Icons.account_balance_wallet_outlined,
            title: 'Khoản ứng: Đại lý Cường Thịnh',
            subtitle: 'Tiền ứng mua phân bón đầu vụ · Lãi 0,8%/tháng',
            amount: '15.000.000 đ',
            tone: muted,
            onTap: () => onOpenPage(3, 0),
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
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          border: isLast ? null : const Border(bottom: BorderSide(color: graphite)),
        ),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: tone.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(icon, size: 20, color: tone),
            ),
            const SizedBox(width: 12),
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
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(color: muted, fontSize: 12),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 10),
            Text(
              amount,
              style: TextStyle(
                color: amount.startsWith('+')
                    ? forest
                    : amount.startsWith('−')
                        ? statusRed
                        : ink,
                fontSize: 14,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

