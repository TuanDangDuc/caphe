// Prices screen: regional coffee price reference updated daily.
import 'package:flutter/material.dart';

import '../../data/app_scope.dart';
import '../../data/app_store.dart';
import '../../theme/app_theme.dart';
import '../../utils/money.dart';
import '../widgets/ui_kit.dart';

class PricesScreen extends StatefulWidget {
  const PricesScreen({super.key});

  @override
  State<PricesScreen> createState() => _PricesScreenState();
}

class _PricesScreenState extends State<PricesScreen> {
  int tab = 0;
  static const _groups = ['Cà nhân', 'Quả khô', 'Cà tươi'];

  @override
  Widget build(BuildContext context) {
    final store = AppScope.of(context);
    final filtered = store.prices.where((p) => p.nhom == _groups[tab]).toList();

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
          children: [
            const PageHead(
              title: 'Giá cà phê',
              subtitle: 'Cập nhật 08:30 hôm nay · Nguồn đại lý trong tỉnh',
            ),
            const SizedBox(height: 10),
            PillTabs(
              tabs: _groups,
              index: tab,
              onChanged: (value) => setState(() => tab = value),
            ),
            const SizedBox(height: 14),
            if (filtered.isEmpty)
              const SurfaceCard(
                child: EmptyNote(text: 'Chưa có báo giá cho nhóm này.'),
              )
            else
              for (final price in filtered) ...[
                _PriceCard(price: price),
                const SizedBox(height: 10),
              ],
            const SizedBox(height: 4),
            const SectionHeader(title: 'Bảng giá tham khảo theo vùng'),
            SurfaceCard(
              padding: const EdgeInsets.symmetric(horizontal: 14),
              child: Column(
                children: [
                  for (var i = 0; i < store.prices.length; i++) ...[
                    if (i > 0) const Divider(height: 1),
                    _RegionRow(price: store.prices[i]),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 12),
            const InlineNote(
              text:
                  'Giá chỉ mang tính tham khảo. Khi chốt bán, nên đối chiếu biên nhận cân và biểu giá của đại lý tại thời điểm giao hàng.',
              icon: Icons.verified_outlined,
            ),
          ],
        ),
      ),
    );
  }
}

class _PriceCard extends StatelessWidget {
  const _PriceCard({required this.price});

  final BangGia price;

  @override
  Widget build(BuildContext context) {
    return SurfaceCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  price.ten,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: ink,
                  ),
                ),
              ),
              SoftPill(label: price.vung, icon: Icons.place_outlined),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                formatVnd(price.gia),
                style: const TextStyle(
                  fontSize: 25,
                  fontWeight: FontWeight.w700,
                  color: clayDeep,
                  letterSpacing: -0.6,
                ),
              ),
              const Padding(
                padding: EdgeInsets.only(bottom: 5, left: 3),
                child:
                    Text('đ/kg', style: TextStyle(fontSize: 10, color: muted)),
              ),
              const SizedBox(width: 8),
              Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: TrendChip(value: price.thayDoi),
              ),
            ],
          ),
          const SizedBox(height: 10),
          const Divider(height: 1),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: _PriceMini(
                  label: 'Mua vào',
                  value: price.muaVao == null ? '—' : formatVnd(price.muaVao!),
                ),
              ),
              Expanded(
                child: _PriceMini(
                  label: 'Bán ra',
                  value: price.banRa == null ? '—' : formatVnd(price.banRa!),
                ),
              ),
              Expanded(
                child: _PriceMini(
                  label: 'Cập nhật',
                  value: formatDayMonth(price.capNhat),
                ),
              ),
            ],
          ),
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

class _RegionRow extends StatelessWidget {
  const _RegionRow({required this.price});

  final BangGia price;

  @override
  Widget build(BuildContext context) {
    final up = price.thayDoi >= 0;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 11),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  price.ten,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: ink,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '${price.vung} · ${price.nhom}',
                  style: const TextStyle(fontSize: 10, color: muted),
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '${formatVnd(price.gia)} đ',
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: ink,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                '${up ? '+' : ''}${formatDecimal(price.thayDoi)}%',
                style: TextStyle(
                  fontSize: 9.5,
                  fontWeight: FontWeight.w600,
                  color: up ? olive : statusRed,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
