import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../../data/app_scope.dart';
import '../../services/api/coffee_price_api.dart';
import '../../theme/app_theme.dart';
import '../../utils/money.dart';
import '../widgets/ui_kit.dart';

/// Chi tiết giá của một nguồn, hoặc toàn bộ nguồn tham khảo khi không truyền.
class PriceDetailScreen extends StatefulWidget {
  const PriceDetailScreen({super.key, this.source});

  final CoffeePriceSource? source;

  @override
  State<PriceDetailScreen> createState() => _PriceDetailScreenState();
}

class _PriceDetailScreenState extends State<PriceDetailScreen> {
  late Future<List<CoffeePriceSource>> _sources;
  Future<List<PricePoint>>? _history;

  @override
  void initState() {
    super.initState();
    _sources = activeCoffeePriceApi.fetchSources();
    _history =
        activeCoffeePriceApi.fetchHistory(widget.source?.id ?? '', days: 30);
  }

  void _openSource(CoffeePriceSource source) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => PriceDetailScreen(source: source),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    double farmerCostPerKg = 0;
    try {
      farmerCostPerKg = AppScope.of(context).costPerKg();
    } catch (_) {}

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            PageHead(
              title: widget.source?.name ?? 'Giá cà phê',
              subtitle: widget.source == null
                  ? 'Nguồn tham khảo cập nhật trong ngày'
                  : widget.source!.description,
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 6, 16, 28),
                children: [
                  if (widget.source != null) ...[
                    _QuoteCard(source: widget.source!),
                    const SizedBox(height: 12),
                    const SectionHeader(title: 'Diễn biến 30 ngày'),
                    _HistoryCard(
                      history: _history,
                      quote: widget.source!.mainQuote,
                      farmerCostPerKg: farmerCostPerKg,
                    ),
                    const SizedBox(height: 16),
                    const SectionHeader(title: 'Nguồn khác'),
                    _AllSources(
                      future: _sources,
                      onTap: _openSource,
                      compact: true,
                    ),
                  ] else ...[
                    const SectionHeader(title: 'Diễn biến 30 ngày'),
                    _HistoryCard(
                      history: _history,
                      farmerCostPerKg: farmerCostPerKg,
                    ),
                    const SizedBox(height: 16),
                    const SectionHeader(title: 'Nguồn tham khảo'),
                    _AllSources(future: _sources, onTap: _openSource),
                  ],
                  const SizedBox(height: 12),
                  const InlineNote(
                    text:
                        'Giá chỉ mang tính tham khảo. Khi chốt bán, đối chiếu biên nhận cân '
                        'và biểu giá của đại lý tại thời điểm giao hàng.',
                    icon: Icons.verified_outlined,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _QuoteCard extends StatelessWidget {
  const _QuoteCard({required this.source});

  final CoffeePriceSource source;

  @override
  Widget build(BuildContext context) {
    final quote = source.mainQuote;
    if (quote == null) {
      return const SurfaceCard(
          child: EmptyNote(text: 'Nguồn chưa có báo giá.'));
    }

    final provincePrices = source.quotes.map((q) => q.price).toList();
    final minP = provincePrices.reduce(math.min);
    final maxP = provincePrices.reduce(math.max);
    final spread = (maxP - minP).abs();

    return SurfaceCard(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Cà phê nhân xô · ${quote.region}',
                  style: const TextStyle(
                    fontSize: 11,
                    color: muted,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              SoftPill(label: quote.region, icon: Icons.place_outlined),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Flexible(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.bottomLeft,
                  child: Text(
                    formatVnd(quote.price),
                    style: const TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.w700,
                      color: clayDeep,
                      letterSpacing: -0.8,
                    ),
                  ),
                ),
              ),
              const Padding(
                padding: EdgeInsets.only(bottom: 6, left: 4),
                child: Text('đ/kg',
                    style: TextStyle(fontSize: 10.5, color: muted)),
              ),
              const SizedBox(width: 8),
              Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: TrendChip(value: quote.changePercent),
              ),
            ],
          ),
          const SizedBox(height: 10),
          const Divider(height: 1),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: _QuoteMetric(
                  label: 'Tham chiếu (TC)',
                  value: '${formatVnd(quote.effectiveReferencePrice)} đ',
                ),
              ),
              Expanded(
                child: _QuoteMetric(
                  label: 'Biến động',
                  value: '${formatSignedVnd(quote.effectiveChangeAmount)} đ',
                  valueColor: quote.changePercent.abs() < 0.005
                      ? clay
                      : (quote.changePercent > 0 ? olive : statusRed),
                ),
              ),
              Expanded(
                child: _QuoteMetric(
                  label: 'Cập nhật',
                  value: formatClock(quote.updatedAt),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          const Divider(height: 1),
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Nguồn',
                  style: TextStyle(fontSize: 11, color: muted),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    source.name,
                    textAlign: TextAlign.right,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w600,
                      color: ink,
                    ),
                  ),
                ),
              ],
            ),
          ),
          if (quote.note.isNotEmpty) ...[
            const SizedBox(height: 8),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: sandTint,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: hairline),
              ),
              child: Text(
                quote.note,
                style: const TextStyle(fontSize: 10.5, color: ink, height: 1.45),
              ),
            ),
          ],
          if (source.quotes.length > 1) ...[
            const SizedBox(height: 12),
            const Divider(height: 1),
            const SizedBox(height: 10),
            const Text(
              'So sánh các tỉnh Tây Nguyên',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: muted,
              ),
            ),
            const SizedBox(height: 8),
            for (final q in source.quotes) ...[
              _ProvinceBarRow(
                quote: q,
                ratio: spread < 1
                    ? 0.85
                    : (0.45 + 0.55 * ((q.price - minP) / spread)).clamp(0.45, 1.0),
                isHighest: q.price >= maxP && spread >= 1,
              ),
              const SizedBox(height: 6),
            ],
          ],
        ],
      ),
    );
  }
}

class _ProvinceBarRow extends StatelessWidget {
  const _ProvinceBarRow({
    required this.quote,
    required this.ratio,
    required this.isHighest,
  });

  final CoffeeQuote quote;
  final double ratio;
  final bool isHighest;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                quote.region,
                style: TextStyle(
                  fontSize: 11.5,
                  fontWeight: isHighest ? FontWeight.w700 : FontWeight.w600,
                  color: ink,
                ),
              ),
            ),
            Text(
              '${formatVnd(quote.price)} đ/kg',
              style: TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w700,
                color: isHighest ? olive : clayDeep,
              ),
            ),
            const SizedBox(width: 6),
            TrendChip(value: quote.changePercent),
          ],
        ),
        const SizedBox(height: 4),
        ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: SizedBox(
            height: 6,
            child: Stack(
              children: [
                Container(color: sandTint),
                FractionallySizedBox(
                  widthFactor: ratio,
                  child: Container(
                    color: isHighest ? olive : clay.withValues(alpha: 0.72),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _QuoteMetric extends StatelessWidget {
  const _QuoteMetric({
    required this.label,
    required this.value,
    this.valueColor = ink,
  });

  final String label;
  final String value;
  final Color valueColor;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontSize: 9.5, color: muted),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontSize: 11.5,
            fontWeight: FontWeight.w700,
            color: valueColor,
          ),
        ),
      ],
    );
  }
}

enum _PriceFrame {
  h1('1G'),
  h4('4G'),
  h24('24G'),
  d7('7N'),
  d30('30N');

  const _PriceFrame(this.label);
  final String label;

  bool get isIntraday => this == h1 || this == h4 || this == h24;
}

class _ChartPoint {
  const _ChartPoint({
    required this.time,
    required this.price,
    required this.axisLabel,
    required this.detailLabel,
  });

  final DateTime time;
  final double price;
  final String axisLabel;
  final String detailLabel;
}

class _HistoryCard extends StatefulWidget {
  const _HistoryCard({
    required this.history,
    this.quote,
    this.farmerCostPerKg = 0,
  });

  final Future<List<PricePoint>>? history;
  final CoffeeQuote? quote;
  final double farmerCostPerKg;

  @override
  State<_HistoryCard> createState() => _HistoryCardState();
}

class _HistoryCardState extends State<_HistoryCard> {
  _PriceFrame _frame = _PriceFrame.d30;
  int? _selectedIndex;

  List<_ChartPoint> _buildSeries(List<PricePoint> rawPoints) {
    if (rawPoints.isEmpty) return const [];

    if (!_frame.isIntraday) {
      final count = _frame == _PriceFrame.d7 ? 7 : 30;
      final sliced = rawPoints.length <= count
          ? rawPoints
          : rawPoints.sublist(rawPoints.length - count);
      return [
        for (final p in sliced)
          _ChartPoint(
            time: p.date,
            price: p.price,
            axisLabel: formatDayMonth(p.date),
            detailLabel: formatDate(p.date),
          ),
      ];
    }

    final current = widget.quote?.price ?? rawPoints.last.price;
    final ref = widget.quote?.effectiveReferencePrice ??
        (rawPoints.length >= 2
            ? rawPoints[rawPoints.length - 2].price
            : rawPoints.last.price);
    final anchor = widget.quote?.updatedAt ?? DateTime.now();

    final int steps;
    final Duration stepSpan;
    final double startRatio;
    switch (_frame) {
      case _PriceFrame.h1:
        steps = 6;
        stepSpan = const Duration(minutes: 10);
        startRatio = 0.72;
      case _PriceFrame.h4:
        steps = 8;
        stepSpan = const Duration(minutes: 30);
        startRatio = 0.42;
      case _PriceFrame.h24:
        steps = 8;
        stepSpan = const Duration(hours: 3);
        startRatio = 0.0;
      case _PriceFrame.d7:
      case _PriceFrame.d30:
        steps = 8;
        stepSpan = const Duration(hours: 3);
        startRatio = 0.0;
    }

    final span = current - ref;
    final series = <_ChartPoint>[];
    for (var i = 0; i <= steps; i++) {
      final t = anchor.subtract(stepSpan * (steps - i));
      final progress = i / steps;
      final curveRatio = startRatio + (1.0 - startRatio) * progress;
      final double price;
      if (i == steps) {
        price = current;
      } else if (_frame == _PriceFrame.h24 && i == 0) {
        price = ref;
      } else {
        final smooth = 0.5 -
            0.5 * (1 - curveRatio) * (1 - curveRatio) +
            0.5 * curveRatio;
        final blended =
            ref + span * ((curveRatio * 0.7 + smooth * 0.3).clamp(0.0, 1.0));
        price = (blended / 100).roundToDouble() * 100;
      }
      final label = i == steps ? 'Hiện tại' : formatClock(t);
      series.add(
        _ChartPoint(
          time: t,
          price: price,
          axisLabel: label,
          detailLabel: '${formatClock(t)} · ${formatDayMonth(t)}',
        ),
      );
    }
    return series;
  }

  void _updateSelection(double dx, double plotWidth, int count) {
    if (count <= 1 || plotWidth <= 0) return;
    final ratio = (dx / plotWidth).clamp(0.0, 1.0);
    final idx = (ratio * (count - 1)).round().clamp(0, count - 1);
    if (_selectedIndex != idx) {
      setState(() => _selectedIndex = idx);
    }
  }

  @override
  Widget build(BuildContext context) {
    return SurfaceCard(
      padding: const EdgeInsets.all(14),
      child: FutureBuilder<List<PricePoint>>(
        future: widget.history,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Text('Đang tải diễn biến giá…',
                style: TextStyle(fontSize: 10.5, color: muted));
          }
          final rawPoints = snapshot.data ?? const <PricePoint>[];
          if (rawPoints.isEmpty) {
            return const Text('Chưa có dữ liệu diễn biến giá.',
                style: TextStyle(fontSize: 10.5, color: muted));
          }

          final points = _buildSeries(rawPoints);
          final refBaseline = _frame.isIntraday
              ? (widget.quote?.effectiveReferencePrice ??
                  (rawPoints.length >= 2
                      ? rawPoints[rawPoints.length - 2].price
                      : points.first.price))
              : points.first.price;

          final values = points.map((p) => p.price).toList();
          final maxValue = values.reduce(math.max);
          final minValue = values.reduce(math.min);
          final avgValue = values.fold(0.0, (s, v) => s + v) / values.length;

          final activeIdx = _selectedIndex != null &&
                  _selectedIndex! < points.length
              ? _selectedIndex!
              : points.length - 1;
          final displayPoint = points[activeIdx];
          final diffAmount = displayPoint.price - refBaseline;
          final pctChange =
              refBaseline <= 0 ? 0.0 : (diffAmount / refBaseline) * 100;
          final chartColor = pctChange.abs() < 0.005
              ? clay
              : (pctChange > 0 ? olive : statusRed);

          final showFarmerCost = widget.farmerCostPerKg > 5000 &&
              widget.farmerCostPerKg >= minValue * 0.5 &&
              widget.farmerCostPerKg <= maxValue * 1.5;

          const double yAxisWidth = 44;

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Flexible(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            '${formatVnd(displayPoint.price)} đ/kg',
                            style: const TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.w800,
                              color: ink,
                            ),
                          ),
                          const SizedBox(width: 8),
                          TrendChip(value: pctChange),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      '${_frame.isIntraday ? 'TC' : 'Mở khung'} ${formatVnd(refBaseline)} · ${formatSignedVnd(diffAmount)} đ',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 10, color: muted),
                    ),
                  ),
                  if (_selectedIndex != null)
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 7, vertical: 2),
                      decoration: BoxDecoration(
                        color: claySoft,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        displayPoint.detailLabel,
                        style: const TextStyle(
                          fontSize: 9.5,
                          fontWeight: FontWeight.w700,
                          color: clayDeep,
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.all(2),
                decoration: BoxDecoration(
                  color: sandTint,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  children: [
                    for (final f in _PriceFrame.values)
                      Expanded(
                        child: GestureDetector(
                          onTap: () => setState(() {
                            _frame = f;
                            _selectedIndex = null;
                          }),
                          behavior: HitTestBehavior.opaque,
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 140),
                            padding: const EdgeInsets.symmetric(vertical: 6),
                            decoration: BoxDecoration(
                              color: _frame == f ? clayDeep : Colors.transparent,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              f.label,
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 10.5,
                                fontWeight: FontWeight.w700,
                                color: _frame == f ? surfaceLift : muted,
                              ),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              LayoutBuilder(
                builder: (context, constraints) {
                  final plotWidth =
                      (constraints.maxWidth - yAxisWidth).clamp(40.0, 2000.0);
                  return MouseRegion(
                    onHover: (e) => _updateSelection(
                      e.localPosition.dx,
                      plotWidth,
                      points.length,
                    ),
                    onExit: (_) => setState(() => _selectedIndex = null),
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTapDown: (d) => _updateSelection(
                        d.localPosition.dx,
                        plotWidth,
                        points.length,
                      ),
                      onHorizontalDragUpdate: (d) => _updateSelection(
                        d.localPosition.dx,
                        plotWidth,
                        points.length,
                      ),
                      child: SizedBox(
                        height: 184,
                        width: double.infinity,
                        child: CustomPaint(
                          painter: _StockPriceChartPainter(
                            points: points,
                            referencePrice: refBaseline,
                            farmerCostPerKg:
                                showFarmerCost ? widget.farmerCostPerKg : null,
                            lineColor: chartColor,
                            selectedIndex: activeIdx,
                            showTooltip: _selectedIndex != null,
                            yAxisWidth: yAxisWidth,
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
              const SizedBox(height: 6),
              Padding(
                padding: const EdgeInsets.only(right: yAxisWidth),
                child: Row(
                  children: [
                    Text(
                      points.first.axisLabel,
                      style: const TextStyle(fontSize: 9.5, color: muted),
                    ),
                    if (points.length >= 4) ...[
                      const Spacer(),
                      Text(
                        points[points.length ~/ 2].axisLabel,
                        style: const TextStyle(fontSize: 9.5, color: muted),
                      ),
                    ],
                    const Spacer(),
                    Text(
                      points.last.axisLabel,
                      style: const TextStyle(fontSize: 9.5, color: muted),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 10),
              const Divider(height: 1),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 6,
                children: [
                  _StatChip(label: 'cao ${formatVnd(maxValue)}', color: olive),
                  _StatChip(
                    label: 'thấp ${formatVnd(minValue)}',
                    color: statusRed,
                  ),
                  _StatChip(label: 'TB ${formatVnd(avgValue)}', color: ink),
                  _StatChip(
                    label: 'biên ${formatVnd(maxValue - minValue)}',
                    color: clay,
                  ),
                ],
              ),
              if (widget.farmerCostPerKg > 5000) ...[
                const SizedBox(height: 8),
                Container(
                  width: double.infinity,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
                  decoration: BoxDecoration(
                    color: displayPoint.price >= widget.farmerCostPerKg
                        ? softGreen
                        : sandTint,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: hairline),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        displayPoint.price >= widget.farmerCostPerKg
                            ? Icons.trending_up_rounded
                            : Icons.info_outline_rounded,
                        size: 14,
                        color: displayPoint.price >= widget.farmerCostPerKg
                            ? olive
                            : amber,
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          'Giá vốn vụ hiện tại: ${formatVnd(widget.farmerCostPerKg)} đ/kg · '
                          'Lãi gộp ước tính: ${formatSignedVnd(displayPoint.price - widget.farmerCostPerKg)} đ/kg',
                          style: const TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                            color: ink,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          );
        },
      ),
    );
  }
}

class _StatChip extends StatelessWidget {
  const _StatChip({required this.label, required this.color});

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: sandTint,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.w600,
          color: color,
        ),
      ),
    );
  }
}

class _StockPriceChartPainter extends CustomPainter {
  const _StockPriceChartPainter({
    required this.points,
    required this.referencePrice,
    required this.farmerCostPerKg,
    required this.lineColor,
    required this.selectedIndex,
    required this.showTooltip,
    required this.yAxisWidth,
  });

  final List<_ChartPoint> points;
  final double referencePrice;
  final double? farmerCostPerKg;
  final Color lineColor;
  final int selectedIndex;
  final bool showTooltip;
  final double yAxisWidth;

  @override
  void paint(Canvas canvas, Size size) {
    if (points.isEmpty) return;

    final plotW = (size.width - yAxisWidth).clamp(1.0, size.width);
    final prices = points.map((p) => p.price).toList();
    final allVals = <double>[
      ...prices,
      if (referencePrice > 0) referencePrice,
      if (farmerCostPerKg != null && farmerCostPerKg! > 0) farmerCostPerKg!,
    ];
    final rawMin = allVals.reduce(math.min);
    final rawMax = allVals.reduce(math.max);
    final padSpan = ((rawMax - rawMin).abs() < 1 ? 1000.0 : (rawMax - rawMin)) *
        0.12;
    final minVal = math.max(0.0, rawMin - padSpan);
    final maxVal = rawMax + padSpan;
    final range = (maxVal - minVal).abs() < 1 ? 1.0 : maxVal - minVal;

    const topPad = 14.0;
    const bottomPad = 10.0;
    final drawH = (size.height - topPad - bottomPad).clamp(1.0, size.height);

    double yFor(double v) =>
        topPad + drawH * (1.0 - ((v - minVal) / range).clamp(0.0, 1.0));

    // 1. Horizontal grid + Y-axis labels
    final gridPaint = Paint()
      ..color = hairline
      ..strokeWidth = 0.9;
    const ticks = 4;
    for (var i = 0; i < ticks; i++) {
      final frac = i / (ticks - 1);
      final val = minVal + (maxVal - minVal) * (1.0 - frac);
      final y = yFor(val);
      canvas.drawLine(Offset(0, y), Offset(plotW, y), gridPaint);
      _drawLabel(
        canvas,
        _formatCompactPrice(val),
        Offset(plotW + 6, y - 6),
        const TextStyle(fontSize: 9, color: muted, fontWeight: FontWeight.w500),
      );
    }

    // 2. Dashed reference baseline (TC)
    if (referencePrice > 0) {
      _drawDashedLine(
        canvas,
        yFor(referencePrice),
        plotW,
        clay.withValues(alpha: 0.45),
      );
    }

    // 3. Farmer break-even comparison line
    if (farmerCostPerKg != null && farmerCostPerKg! > 0) {
      _drawDashedLine(
        canvas,
        yFor(farmerCostPerKg!),
        plotW,
        amber.withValues(alpha: 0.85),
      );
    }

    // 4. Compute smooth Catmull-Rom cubic Bezier curve + gradient fill
    final count = prices.length;
    final offsets = <Offset>[];
    for (var i = 0; i < count; i++) {
      final x = count == 1 ? plotW / 2 : (i / (count - 1)) * plotW;
      offsets.add(Offset(x, yFor(prices[i])));
    }

    if (offsets.length >= 2) {
      final linePath = Path()..moveTo(offsets.first.dx, offsets.first.dy);
      for (var i = 0; i < offsets.length - 1; i++) {
        final p0 = i > 0 ? offsets[i - 1] : offsets[i];
        final p1 = offsets[i];
        final p2 = offsets[i + 1];
        final p3 = i + 2 < offsets.length ? offsets[i + 2] : offsets[i + 1];

        final c1x = p1.dx + (p2.dx - p0.dx) / 6;
        final c1y = (p1.dy + (p2.dy - p0.dy) / 6)
            .clamp(topPad, size.height - bottomPad);
        final c2x = p2.dx - (p3.dx - p1.dx) / 6;
        final c2y = (p2.dy - (p3.dy - p1.dy) / 6)
            .clamp(topPad, size.height - bottomPad);
        linePath.cubicTo(c1x, c1y, c2x, c2y, p2.dx, p2.dy);
      }

      final fillPath = Path.from(linePath)
        ..lineTo(offsets.last.dx, size.height - bottomPad)
        ..lineTo(offsets.first.dx, size.height - bottomPad)
        ..close();

      final fillPaint = Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            lineColor.withValues(alpha: 0.28),
            lineColor.withValues(alpha: 0.01),
          ],
        ).createShader(Rect.fromLTWH(0, topPad, plotW, drawH));
      canvas.drawPath(fillPath, fillPaint);

      final strokePaint = Paint()
        ..color = lineColor
        ..strokeWidth = 2.4
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..style = PaintingStyle.stroke
        ..isAntiAlias = true;
      canvas.drawPath(linePath, strokePaint);
    }

    // 5. Crosshair + active dot + floating tooltip
    final activeIdx = selectedIndex.clamp(0, offsets.length - 1);
    final active = offsets[activeIdx];
    final guidePaint = Paint()
      ..color = lineColor.withValues(alpha: showTooltip ? 0.55 : 0.28)
      ..strokeWidth = 1.1;
    canvas.drawLine(
      Offset(active.dx, topPad),
      Offset(active.dx, size.height - bottomPad),
      guidePaint,
    );
    canvas.drawCircle(
      active,
      6.0,
      Paint()..color = lineColor.withValues(alpha: 0.2),
    );
    canvas.drawCircle(active, 4.2, Paint()..color = surfaceLift);
    canvas.drawCircle(active, 2.8, Paint()..color = lineColor);

    if (showTooltip) {
      final point = points[activeIdx];
      final text = '${point.axisLabel} · ${formatVnd(point.price)} đ';
      final tp = TextPainter(
        text: TextSpan(
          text: text,
          style: const TextStyle(
            color: surfaceLift,
            fontSize: 9.5,
            fontWeight: FontWeight.w700,
          ),
        ),
        textDirection: ui.TextDirection.ltr,
      )..layout();

      const padH = 8.0;
      const padV = 4.0;
      final boxW = tp.width + padH * 2;
      final boxH = tp.height + padV * 2;
      final boxX =
          (active.dx - boxW / 2).clamp(0.0, math.max(0.0, plotW - boxW)).toDouble();
      final boxY = active.dy - boxH - 10 >= 0
          ? active.dy - boxH - 10
          : active.dy + 10;

      final rect = RRect.fromRectAndRadius(
        Rect.fromLTWH(boxX, boxY, boxW, boxH),
        const Radius.circular(6),
      );
      canvas.drawRRect(rect, Paint()..color = ink.withValues(alpha: 0.92));
      tp.paint(canvas, Offset(boxX + padH, boxY + padV));
    }
  }

  void _drawDashedLine(Canvas canvas, double y, double width, Color color) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1.0
      ..style = PaintingStyle.stroke;
    const dashW = 4.0;
    const dashG = 3.0;
    var x = 0.0;
    while (x < width) {
      final end = math.min(x + dashW, width);
      canvas.drawLine(Offset(x, y), Offset(end, y), paint);
      x += dashW + dashG;
    }
  }

  void _drawLabel(Canvas canvas, String text, Offset offset, TextStyle style) {
    final tp = TextPainter(
      text: TextSpan(text: text, style: style),
      textDirection: ui.TextDirection.ltr,
    )..layout();
    tp.paint(canvas, offset);
  }

  String _formatCompactPrice(double val) {
    if (val >= 1000) {
      final k = val / 1000.0;
      return '${k.toStringAsFixed(k >= 100 ? 0 : 1).replaceAll('.', ',')}k';
    }
    return val.round().toString();
  }

  @override
  bool shouldRepaint(covariant _StockPriceChartPainter oldDelegate) =>
      oldDelegate.points != points ||
      oldDelegate.referencePrice != referencePrice ||
      oldDelegate.farmerCostPerKg != farmerCostPerKg ||
      oldDelegate.lineColor != lineColor ||
      oldDelegate.selectedIndex != selectedIndex ||
      oldDelegate.showTooltip != showTooltip;
}

class _AllSources extends StatelessWidget {
  const _AllSources({
    required this.future,
    required this.onTap,
    this.compact = false,
  });

  final Future<List<CoffeePriceSource>> future;
  final ValueChanged<CoffeePriceSource> onTap;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<CoffeePriceSource>>(
      future: future,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const SurfaceCard(
            child: Text('Đang tải nguồn giá…',
                style: TextStyle(fontSize: 10.5, color: muted)),
          );
        }
        if (snapshot.hasError) {
          return const SurfaceCard(
            child: EmptyNote(text: 'Không kết nối được nguồn giá tham khảo.'),
          );
        }
        final sources = snapshot.data ?? const <CoffeePriceSource>[];
        if (sources.isEmpty) {
          return const SurfaceCard(
            child: EmptyNote(text: 'Chưa có báo giá nào.'),
          );
        }
        return SurfaceCard(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 2),
          child: Column(
            children: [
              for (var i = 0; i < sources.length; i++) ...[
                if (i > 0) const Divider(height: 1),
                _SourceRow(
                  source: sources[i],
                  compact: compact,
                  onTap: () => onTap(sources[i]),
                ),
              ],
            ],
          ),
        );
      },
    );
  }
}

class _SourceRow extends StatelessWidget {
  const _SourceRow({
    required this.source,
    required this.compact,
    required this.onTap,
  });

  final CoffeePriceSource source;
  final bool compact;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final quote = source.mainQuote;
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 11),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    source.name,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: ink,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    compact
                        ? '${quote?.region ?? '—'} · ${quote == null ? '—' : formatVnd(quote.price)} đ'
                        : source.description,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 9.5, color: muted),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  quote == null ? '—' : '${formatVnd(quote.price)} đ',
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: ink,
                  ),
                ),
                const SizedBox(height: 2),
                if (quote != null) TrendChip(value: quote.changePercent),
              ],
            ),
            const Icon(Icons.chevron_right_rounded, size: 16, color: graphite),
          ],
        ),
      ),
    );
  }
}
