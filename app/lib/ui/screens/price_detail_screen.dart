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
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
          children: [
            PageHead(
              title: widget.source?.name ?? 'Giá cà phê',
              subtitle: widget.source == null
                  ? 'Nguồn tham khảo cập nhật trong ngày'
                  : widget.source!.description,
            ),
            const SizedBox(height: 10),
            if (widget.source != null) ...[
              _QuoteCard(source: widget.source!),
              const SizedBox(height: 12),
              const SectionHeader(title: 'Diễn biến 30 ngày'),
              _HistoryCard(history: _history),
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
      padding: const EdgeInsets.all(16),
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
          const SizedBox(height: 12),
          const Divider(height: 1),
          StatLine(
            label: 'Giá thu mua',
            value: quote.buyPrice == null ? '—' : '${formatVnd(quote.buyPrice!)} đ',
          ),
          StatLine(
            label: 'Giá bán ra',
            value: quote.sellPrice == null ? '—' : '${formatVnd(quote.sellPrice!)} đ',
          ),
          StatLine(
            label: 'Cập nhật lúc',
            value: formatClock(quote.updatedAt),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Nguồn',
                  style: TextStyle(fontSize: 12, color: muted),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    source.name,
                    textAlign: TextAlign.right,
                    style: const TextStyle(
                      fontSize: 12,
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
        ],
      ),
    );
  }
}

class _HistoryCard extends StatelessWidget {
  const _HistoryCard({required this.history});

  final Future<List<PricePoint>>? history;

  @override
  Widget build(BuildContext context) {
    return SurfaceCard(
      padding: const EdgeInsets.all(14),
      child: FutureBuilder<List<PricePoint>>(
        future: history,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Text('Đang tải diễn biến giá…',
                style: TextStyle(fontSize: 10.5, color: muted));
          }
          final points = snapshot.data ?? const <PricePoint>[];
          if (points.isEmpty) {
            return const Text('Chưa có dữ liệu diễn biến giá.',
                style: TextStyle(fontSize: 10.5, color: muted));
          }
          final values = points.map((point) => point.price).toList();
          final maxValue = values.reduce((a, b) => a > b ? a : b);
          final minValue = values.reduce((a, b) => a < b ? a : b);
          final range = (maxValue - minValue).abs() < 1 ? 1.0 : maxValue - minValue;
          final first = points.first.price;
          final last = points.last.price;
          final delta = first == 0 ? 0.0 : (last - first) / first * 100;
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
                            '${formatVnd(last)} đ/kg',
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              color: ink,
                            ),
                          ),
                          const SizedBox(width: 8),
                          TrendChip(value: delta),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 3),
              Text(
                'cao ${formatVnd(maxValue)} · thấp ${formatVnd(minValue)}',
                style: const TextStyle(fontSize: 9, color: graphite),
              ),
              const SizedBox(height: 12),
              SizedBox(
                height: 88,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    for (final point in points)
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 1),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: [
                              Container(
                                height: 8 +
                                    64 *
                                        ((point.price - minValue) / range)
                                            .clamp(0.0, 1.0),
                                decoration: BoxDecoration(
                                  color: point == points.last
                                      ? clayDeep
                                      : clay.withValues(alpha: 0.32),
                                  borderRadius: const BorderRadius.vertical(
                                    top: Radius.circular(2),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 6),
              Row(
                children: [
                  Text(
                    formatDayMonth(points.first.date),
                    style: const TextStyle(fontSize: 9, color: muted),
                  ),
                  const Spacer(),
                  Text(
                    formatDayMonth(points.last.date),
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
