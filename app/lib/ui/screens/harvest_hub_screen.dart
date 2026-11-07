// Harvest hub screen: manage harvest batches, drying and green bean conversion.
import 'package:flutter/material.dart';

import '../../data/app_scope.dart';
import '../../data/app_store.dart';
import '../../theme/app_theme.dart';
import '../../utils/money.dart';
import '../widgets/ui_kit.dart';
import '../../features/transaction/presentation/transaction_sale_hub_screen.dart';
import 'harvest_form_screen.dart';
import 'yield_screen.dart';

class HarvestHubScreen extends StatelessWidget {
  const HarvestHubScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final store = AppScope.of(context);
    final batches = store.harvestsFor(store.seasonId);
    final driedKg = batches
        .where((b) => b.daPhoi)
        .fold<double>(0, (sum, b) => sum + b.khoiLuongNhanKg);

    final grouped = <String, List<DotThuHoach>>{};
    for (final batch in batches) {
      grouped.putIfAbsent(formatMonthYear(batch.ngay), () => []).add(batch);
    }

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 28),
      children: [
        const Text(
          'Thu hoạch & phơi sấy',
          style: TextStyle(
            fontSize: 21,
            fontWeight: FontWeight.w700,
            color: ink,
            letterSpacing: -0.3,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          '${store.season.ten} · ${store.season.khuVuon}',
          style: const TextStyle(fontSize: 11, color: muted),
        ),
        const SizedBox(height: 10),
        const SeasonSwitcher(),
        const SizedBox(height: 14),
        Row(
          children: [
            Expanded(
              child: _HarvestTile(
                label: 'Thu hoạch',
                value: '${formatKg(store.freshWeight())} kg',
                caption: formatDong(store.revenue()),
                icon: Icons.agriculture_rounded,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _HarvestTile(
                label: 'Phơi sấy',
                value: '${formatKg(driedKg)} kg',
                caption: '${batches.where((b) => b.daPhoi).length} đợt đã sấy',
                icon: Icons.wb_sunny_rounded,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        SurfaceCard(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
          onTap: store.togglePhoiSayConfirmed,
          child: Row(
            children: [
              Checkbox(
                value: store.phoiSayConfirmed,
                onChanged: (_) => store.togglePhoiSayConfirmed(),
                activeColor: clayDeep,
                visualDensity: VisualDensity.compact,
                materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              const SizedBox(width: 2),
              const Expanded(
                child: Text(
                  'Đã nhận đủ hàng và chốt số liệu phơi sấy',
                  style: TextStyle(fontSize: 11.5, color: ink),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        SurfaceCard(
          onTap: () => Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) => const TransactionSaleHubScreen(),
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: claySoft,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(Icons.scale_rounded, color: clayDeep, size: 22),
              ),
              const SizedBox(width: 12),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Bán & chốt cà',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: ink,
                      ),
                    ),
                    SizedBox(height: 2),
                    Text(
                      'Phiếu cân, chốt giá thật, tra bảng trừ ẩm',
                      style: TextStyle(fontSize: 10, color: muted),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right_rounded, color: muted, size: 22),
            ],
          ),
        ),
        const SizedBox(height: 16),
        const SectionHeader(title: 'Các đợt thu hoạch'),
        if (batches.isEmpty)
          const SurfaceCard(
            child: EmptyNote(text: 'Chưa có đợt thu hoạch nào trong vụ này.'),
          )
        else
          for (final group in grouped.entries) ...[
            Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Text(
                group.key,
                style: const TextStyle(
                  fontSize: 10.5,
                  fontWeight: FontWeight.w700,
                  color: muted,
                ),
              ),
            ),
            SurfaceCard(
              padding: const EdgeInsets.symmetric(horizontal: 14),
              child: Column(
                children: [
                  for (var i = 0; i < group.value.length; i++) ...[
                    if (i > 0) const Divider(height: 1),
                    _BatchRow(batch: group.value[i]),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 10),
          ],
        const SizedBox(height: 8),
        PrimaryAction(
          label: 'Ghi nhận thu hoạch',
          icon: Icons.add_rounded,
          onPressed: () => Navigator.of(context).push(
            MaterialPageRoute<void>(builder: (_) => const HarvestFormScreen()),
          ),
        ),
        const SizedBox(height: 8),
        GhostAction(
          label: 'Ghi nhận sản lượng',
          icon: Icons.scale_outlined,
          onPressed: () => Navigator.of(context).push(
            MaterialPageRoute<void>(builder: (_) => const YieldScreen()),
          ),
        ),
      ],
    );
  }
}

class _HarvestTile extends StatelessWidget {
  const _HarvestTile({
    required this.label,
    required this.value,
    required this.caption,
    required this.icon,
  });

  final String label;
  final String value;
  final String caption;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return SurfaceCard(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 16, color: clay),
              const SizedBox(width: 6),
              Text(
                label,
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: muted,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              value,
              style: const TextStyle(
                fontSize: 19,
                fontWeight: FontWeight.w700,
                color: ink,
                letterSpacing: -0.4,
              ),
            ),
          ),
          const SizedBox(height: 3),
          Text(
            caption,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 10, color: muted),
          ),
        ],
      ),
    );
  }
}

class _BatchRow extends StatelessWidget {
  const _BatchRow({required this.batch});

  final DotThuHoach batch;

  @override
  Widget build(BuildContext context) {
    final store = AppScope.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: sandTint,
              borderRadius: BorderRadius.circular(10),
            ),
            alignment: Alignment.center,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  formatDayMonth(batch.ngay).split('/').first,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: clayDeep,
                    height: 1,
                  ),
                ),
                Text(
                  'Th ${formatDayMonth(batch.ngay).split('/').last}',
                  style:
                      const TextStyle(fontSize: 8.5, color: muted, height: 1.4),
                ),
              ],
            ),
          ),
          const SizedBox(width: 11),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  batch.loai,
                  style: const TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                    color: ink,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '${formatKg(batch.khoiLuongTuoiKg)} kg tươi · ${formatKg(batch.khoiLuongNhanKg)} kg nhân',
                  style: const TextStyle(fontSize: 10, color: muted),
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                formatDong(batch.thanhTien),
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: ink,
                ),
              ),
              const SizedBox(height: 3),
              GestureDetector(
                onTap: () => store.toggleDried(batch.id),
                child: SoftPill(
                  label: batch.daPhoi ? 'Đã sấy' : 'Ghi nhận',
                  icon: batch.daPhoi
                      ? Icons.check_circle_rounded
                      : Icons.add_circle_outline_rounded,
                  color: batch.daPhoi ? olive : clay,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
