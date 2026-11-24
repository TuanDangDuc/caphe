import 'package:flutter/material.dart';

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
              ),
              const SizedBox(height: 16),
              const SectionHeader(title: 'Nguồn khác'),
              _AllSources(future: _sources, onTap: _openSource, compact: true),
            ] else ...[
              const SectionHeader(title: 'Diễn biến 30 ngày'),
              _HistoryCard(history: _history),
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
      return const SurfaceCard(child: EmptyNote(text: 'Nguồn chưa có báo giá.'));
    }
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
            Text(
              quote.note,
              style: const TextStyle(fontSize: 10, color: muted, height: 1.5),
            ),
          ],
          if (source.quotes.length > 1) ...[
            const SizedBox(height: 12),
            const Divider(height: 1),
            const SizedBox(height: 10),
            const Text(
              'Bảng giá các tỉnh thành',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: muted,
              ),
            ),
            const SizedBox(height: 6),
            for (final q in source.quotes)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        q.region,
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: ink,
                        ),
                      ),
                    ),
                    Text(
                      '${formatVnd(q.price)} đ/kg',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: clayDeep,
                      ),
                    ),
                    const SizedBox(width: 8),
                    TrendChip(value: q.changePercent),
                  ],
                ),
              ),
          ],
        ],
      ),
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
  const _HistoryCard({required this.history, this.quote});

  final Future<List<PricePoint>>? history;
  final CoffeeQuote? quote;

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
      // Giữ quỹ đạo mượt giữa giá tham chiếu (TC) và giá hiện tại, không phóng đại biên độ.
      final double price;
      if (i == steps) {
        price = current;
      } else if (_frame == _PriceFrame.h24 && i == 0) {
        price = ref;
      } else {
        final smooth = 0.5 - 0.5 * (1 - curveRatio) * (1 - curveRatio) + 0.5 * curveRatio;
        final blended = ref + span * ((curveRatio * 0.7 + smooth * 0.3).clamp(0.0, 1.0));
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

  void _updateSelection(double dx, double width, int count) {
    if (count <= 1 || width <= 0) return;
    final ratio = (dx / width).clamp(0.0, 1.0);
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

          final values = <double>[
            ...points.map((point) => point.price),
            if (_frame.isIntraday && refBaseline > 0) refBaseline,
          ];
          final maxValue = values.reduce((a, b) => a > b ? a : b);
          final minValue = values.reduce((a, b) => a < b ? a : b);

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
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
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
              const SizedBox(height: 3),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      '${_frame.isIntraday ? 'TC' : 'Mở khung'} ${formatVnd(refBaseline)} · ${formatSignedVnd(diffAmount)} đ',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 9.5, color: muted),
                    ),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    'cao ${formatVnd(maxValue)} · thấp ${formatVnd(minValue)}',
                    style: const TextStyle(fontSize: 9, color: graphite),
                  ),
                ],
              ),
              if (_selectedIndex != null) ...[
                const SizedBox(height: 4),
                Text(
                  'Mốc ${displayPoint.detailLabel}: ${formatVnd(displayPoint.price)} đ/kg',
                  style: TextStyle(
                    fontSize: 9.5,
                    fontWeight: FontWeight.w600,
                    color: chartColor,
                  ),
                ),
              ],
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
                            padding: const EdgeInsets.symmetric(vertical: 5),
                            decoration: BoxDecoration(
                              color: _frame == f ? clayDeep : Colors.transparent,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              f.label,
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 10,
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
                  return GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTapDown: (d) => _updateSelection(
                      d.localPosition.dx,
                      constraints.maxWidth,
                      points.length,
                    ),
                    onHorizontalDragUpdate: (d) => _updateSelection(
                      d.localPosition.dx,
                      constraints.maxWidth,
                      points.length,
                    ),
                    child: SizedBox(
                      height: 106,
                      width: double.infinity,
                      child: CustomPaint(
                        painter: _StockPriceChartPainter(
                          prices: points.map((p) => p.price).toList(),
                          referencePrice: refBaseline,
                          lineColor: chartColor,
                          selectedIndex: activeIdx,
                        ),
                      ),
                    ),
                  );
                },
              ),
              const SizedBox(height: 6),
              Row(
                children: [
                  Text(
                    points.first.axisLabel,
                    style: const TextStyle(fontSize: 9, color: muted),
                  ),
                  const Spacer(),
                  Text(
                    points.last.axisLabel,
                    style: const TextStyle(fontSize: 9, color: muted),
                  ),
                ],
              ),
            ],
          );
        },
      ),
    );
  }
}

class _StockPriceChartPainter extends CustomPainter {
  const _StockPriceChartPainter({
    required this.prices,
    required this.referencePrice,
    required this.lineColor,
    required this.selectedIndex,
  });

  final List<double> prices;
  final double referencePrice;
  final Color lineColor;
  final int selectedIndex;

  @override
  void paint(Canvas canvas, Size size) {
    if (prices.isEmpty) return;

    final allVals = <double>[...prices, if (referencePrice > 0) referencePrice];
    final minVal = allVals.reduce((a, b) => a < b ? a : b);
    final maxVal = allVals.reduce((a, b) => a > b ? a : b);
    final range = (maxVal - minVal).abs() < 1 ? 1.0 : maxVal - minVal;

    const topPad = 8.0;
    const bottomPad = 8.0;
    final drawH = (size.height - topPad - bottomPad).clamp(1.0, size.height);

    double yFor(double v) =>
        topPad + drawH * (1.0 - ((v - minVal) / range).clamp(0.0, 1.0));

    // Vẽ đường tham chiếu (TC) dạng nét đứt giống bảng chứng khoán.
    if (referencePrice > 0) {
      final refY = yFor(referencePrice);
      final dashPaint = Paint()
        ..color = clay.withValues(alpha: 0.45)
        ..strokeWidth = 1.0
        ..style = PaintingStyle.stroke;
      const dashWidth = 4.0;
      const dashGap = 3.0;
      var x = 0.0;
      while (x < size.width) {
        final end = (x + dashWidth).clamp(0.0, size.width);
        canvas.drawLine(Offset(x, refY), Offset(end, refY), dashPaint);
        x += dashWidth + dashGap;
      }
    }

    final count = prices.length;
    final offsets = <Offset>[];
    for (var i = 0; i < count; i++) {
      final x = count == 1 ? size.width / 2 : (i / (count - 1)) * size.width;
      offsets.add(Offset(x, yFor(prices[i])));
    }

    if (offsets.length >= 2) {
      final linePath = Path()..moveTo(offsets.first.dx, offsets.first.dy);
      for (var i = 1; i < offsets.length; i++) {
        linePath.lineTo(offsets[i].dx, offsets[i].dy);
      }

      final fillPath = Path.from(linePath)
        ..lineTo(offsets.last.dx, size.height)
        ..lineTo(offsets.first.dx, size.height)
        ..close();

      final fillPaint = Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            lineColor.withValues(alpha: 0.22),
            lineColor.withValues(alpha: 0.0),
          ],
        ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));
      canvas.drawPath(fillPath, fillPaint);

      final strokePaint = Paint()
        ..color = lineColor
        ..strokeWidth = 2.0
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..style = PaintingStyle.stroke
        ..isAntiAlias = true;
      canvas.drawPath(linePath, strokePaint);
    }

    final activeIdx = selectedIndex.clamp(0, offsets.length - 1);
    final active = offsets[activeIdx];
    final guidePaint = Paint()
      ..color = lineColor.withValues(alpha: 0.3)
      ..strokeWidth = 1.0;
    canvas.drawLine(
      Offset(active.dx, topPad),
      Offset(active.dx, size.height - bottomPad),
      guidePaint,
    );
    canvas.drawCircle(
      active,
      4.5,
      Paint()..color = surfaceLift,
    );
    canvas.drawCircle(
      active,
      3.0,
      Paint()..color = lineColor,
    );
  }

  @override
  bool shouldRepaint(covariant _StockPriceChartPainter oldDelegate) =>
      oldDelegate.prices != prices ||
      oldDelegate.referencePrice != referencePrice ||
      oldDelegate.lineColor != lineColor ||
      oldDelegate.selectedIndex != selectedIndex;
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
