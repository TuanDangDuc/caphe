// Prices screen: giá cà phê tham khảo lấy từ API (mock hoặc Spring Boot),
// kèm màn xem chi tiết từng nguồn.
import 'package:flutter/material.dart';

import '../../services/api/coffee_price_api.dart';
import '../../theme/app_theme.dart';
import '../../utils/money.dart';
import '../widgets/ui_kit.dart';
import 'price_detail_screen.dart';

class PricesScreen extends StatefulWidget {
  const PricesScreen({super.key});

  @override
  State<PricesScreen> createState() => _PricesScreenState();
}

class _PricesScreenState extends State<PricesScreen> {
  late Future<List<CoffeePriceSource>> future;

  @override
  void initState() {
    super.initState();
    future = activeCoffeePriceApi.fetchSources();
  }

  void _reload() {
    setState(() => future = activeCoffeePriceApi.fetchSources());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: FutureBuilder<List<CoffeePriceSource>>(
          future: future,
          builder: (context, snapshot) {
            final loading = snapshot.connectionState != ConnectionState.done;
            final sources = snapshot.data ?? const <CoffeePriceSource>[];
            return Column(
              children: [
                PageHead(
                  title: 'Giá cà phê',
                  subtitle: loading
                      ? 'Đang cập nhật từ nguồn tham khảo…'
                      : 'Cập nhật ${formatClock(sources.isEmpty ? DateTime.now() : sources.first.updatedAt)} · ${sources.length} nguồn tham khảo',
                ),
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(16, 6, 16, 28),
                    children: [
                      if (loading)
                        const SurfaceCard(
                          child: Text(
                            'Đang tải bảng giá…',
                            style: TextStyle(fontSize: 11, color: muted),
                          ),
                        )
                      else if (snapshot.hasError)
                        SurfaceCard(
                          child: Column(
                            children: [
                              const EmptyNote(
                                text: 'Không kết nối được nguồn giá tham khảo.',
                              ),
                              const SizedBox(height: 8),
                              GhostAction(
                                  label: 'Thử lại', onPressed: _reload),
                            ],
                          ),
                        )
                      else
                        for (final source in sources) ...[
                          _SourceCard(source: source),
                          const SizedBox(height: 10),
                        ],
                      const SizedBox(height: 4),
                      const InlineNote(
                        text:
                            'Giá chỉ mang tính tham khảo, tổng hợp từ nguồn công khai. '
                            'Chạm vào một nguồn để xem chi tiết và diễn biến 14 ngày.',
                        icon: Icons.verified_outlined,
                      ),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _SourceCard extends StatelessWidget {
  const _SourceCard({required this.source});

  final CoffeePriceSource source;

  @override
  Widget build(BuildContext context) {
    final quote = source.mainQuote;
    return SurfaceCard(
      onTap: () => Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => PriceDetailScreen(source: source),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  source.name,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: ink,
                  ),
                ),
              ),
              SoftPill(
                label: quote?.region ?? '—',
                icon: Icons.place_outlined,
              ),
            ],
          ),
          const SizedBox(height: 3),
          Text(
            source.description,
            style: const TextStyle(fontSize: 10, color: muted),
          ),
          const SizedBox(height: 9),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Flexible(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.bottomLeft,
                        child: Text(
                          quote == null ? '—' : formatVnd(quote.price),
                          style: const TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.w700,
                            color: clayDeep,
                            letterSpacing: -0.6,
                          ),
                        ),
                      ),
                    ),
                    const Padding(
                      padding: EdgeInsets.only(bottom: 5, left: 3),
                      child: Text('đ/kg',
                          style: TextStyle(fontSize: 10, color: muted)),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              if (quote != null) ...[
                Padding(
                  padding: const EdgeInsets.only(bottom: 4),
                  child: PriceSparkline(changePercent: quote.changePercent),
                ),
                const SizedBox(width: 6),
                Padding(
                  padding: const EdgeInsets.only(bottom: 4),
                  child: TrendChip(value: quote.changePercent),
                ),
                const SizedBox(width: 4),
              ],
              const Padding(
                padding: EdgeInsets.only(bottom: 4),
                child: Icon(Icons.chevron_right_rounded, size: 18, color: graphite),
              ),
            ],
          ),
          const SizedBox(height: 9),
          const Divider(height: 1),
          const SizedBox(height: 9),
          Row(
            children: [
              Expanded(
                child: _PriceMini(
                  label: 'Tham chiếu (TC)',
                  value: quote == null
                      ? '—'
                      : '${formatVnd(quote.effectiveReferencePrice)} đ',
                ),
              ),
              Expanded(
                child: _PriceMini(
                  label: 'Biến động',
                  value: quote == null
                      ? '—'
                      : '${formatSignedVnd(quote.effectiveChangeAmount)} đ',
                ),
              ),
              Expanded(
                child: _PriceMini(
                  label: 'Cập nhật',
                  value: formatClock(source.updatedAt),
                ),
              ),
            ],
          ),
          if (source.quotes.length > 1) ...[
            const SizedBox(height: 10),
            const Divider(height: 1),
            const SizedBox(height: 8),
            const Text(
              'Giá theo tỉnh thành',
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w700,
                color: muted,
              ),
            ),
            const SizedBox(height: 4),
            for (final q in source.quotes)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 3),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        q.region,
                        style: const TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w600,
                          color: ink,
                        ),
                      ),
                    ),
                    Text(
                      '${formatVnd(q.price)} đ/kg',
                      style: const TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                        color: clayDeep,
                      ),
                    ),
                    const SizedBox(width: 6),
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

class _PriceMini extends StatelessWidget {
  const _PriceMini({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontSize: 9.5, color: muted)),
        const SizedBox(height: 2),
        Text(
          value,
          style: const TextStyle(
            fontSize: 11.5,
            fontWeight: FontWeight.w700,
            color: ink,
          ),
        ),
      ],
    );
  }
}
