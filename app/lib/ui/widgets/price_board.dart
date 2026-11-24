import 'package:flutter/material.dart';

import '../../services/api/coffee_price_api.dart';
import '../../theme/app_theme.dart';
import '../../utils/money.dart';
import 'ui_kit.dart';
import '../screens/price_detail_screen.dart';

/// Khối giá cà phê tham khảo lấy từ API (Vanh).
/// Dùng chung trang chủ, so sánh, phiếu cân và chốt giá.
class PriceBoard extends StatefulWidget {
  const PriceBoard({
    super.key,
    this.title = 'Giá cà phê hôm nay',
    this.limit = 6,
    this.showOpenAll = true,
    this.onPickPrice,
  });

  final String title;
  final int limit;
  final bool showOpenAll;
  /// Nếu có: bấm một nguồn gợi ý đơn giá. Không tự ghi đè khi chưa bấm.
  final ValueChanged<double>? onPickPrice;

  @override
  State<PriceBoard> createState() => _PriceBoardState();
}

class _PriceBoardState extends State<PriceBoard> {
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
    return FutureBuilder<List<CoffeePriceSource>>(
      future: future,
      builder: (context, snapshot) {
        final sources = snapshot.data ?? const <CoffeePriceSource>[];
        final loading = snapshot.connectionState != ConnectionState.done;
        final failed = snapshot.hasError;
        return SurfaceCard(
          padding: const EdgeInsets.fromLTRB(14, 12, 14, 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      widget.title,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: ink,
                      ),
                    ),
                  ),
                  if (widget.showOpenAll)
                    GestureDetector(
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => const PriceDetailScreen(),
                        ),
                      ),
                      behavior: HitTestBehavior.opaque,
                      child: const Row(
                        children: [
                          Text(
                            'Chi tiết',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: clay,
                            ),
                          ),
                          Icon(Icons.chevron_right_rounded,
                              size: 15, color: clay),
                        ],
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 6),
              if (loading)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 12),
                  child: Text(
                    'Đang tải giá tham khảo…',
                    style: TextStyle(fontSize: 10.5, color: muted),
                  ),
                )
              else if (failed || sources.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          failed
                              ? 'Chưa lấy được giá từ nguồn tham khảo.'
                              : 'Chưa có dữ liệu giá tham khảo.',
                          style: const TextStyle(fontSize: 10.5, color: muted),
                        ),
                      ),
                      TextButton(
                        onPressed: _reload,
                        style: TextButton.styleFrom(
                          foregroundColor: clay,
                          minimumSize: const Size(0, 30),
                          padding: const EdgeInsets.symmetric(horizontal: 8),
                        ),
                        child: const Text('Thử lại',
                            style: TextStyle(fontSize: 11)),
                      ),
                    ],
                  ),
                )
              else
                for (var i = 0;
                    i < sources.length && i < widget.limit;
                    i++) ...[
                  if (i > 0) const Divider(height: 1),
                  _QuoteRow(
                    source: sources[i],
                    onPickPrice: widget.onPickPrice,
                  ),
                ],
              const SizedBox(height: 4),
              Text(
                widget.onPickPrice == null
                    ? 'Giá tham khảo từ nguồn công khai, không phải giá chốt của vườn.'
                    : 'Bấm một nguồn để gợi ý đơn giá. Không tự ghi đè giá đang nhập.',
                style: const TextStyle(fontSize: 9, color: graphite),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _QuoteRow extends StatelessWidget {
  const _QuoteRow({required this.source, this.onPickPrice});

  final CoffeePriceSource source;
  final ValueChanged<double>? onPickPrice;

  @override
  Widget build(BuildContext context) {
    final quote = source.mainQuote;
    final price = quote?.price ?? 0;
    return InkWell(
      borderRadius: BorderRadius.circular(8),
      onTap: () {
        if (onPickPrice != null && price > 0) {
          onPickPrice!(price);
          return;
        }
        Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => PriceDetailScreen(source: source),
          ),
        );
      },
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 9),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    source.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w600,
                      color: ink,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    quote == null
                        ? 'Đắk Lắk · cập nhật ${formatClock(source.updatedAt)}'
                        : '${quote.region} · TC ${formatVnd(quote.effectiveReferencePrice)} · ${formatSignedVnd(quote.effectiveChangeAmount)} đ',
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
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                    color: ink,
                  ),
                ),
                const SizedBox(height: 3),
                if (quote != null)
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      PriceSparkline(changePercent: quote.changePercent),
                      const SizedBox(width: 6),
                      TrendChip(value: quote.changePercent),
                    ],
                  ),
              ],
            ),
            const Icon(Icons.chevron_right_rounded, size: 16, color: graphite),
          ],
        ),
      ),
    );
  }
}
