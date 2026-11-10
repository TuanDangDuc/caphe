import 'package:flutter/material.dart';
import '../../../theme/app_theme.dart';
import '../../../utils/formatters.dart';
import '../data/production_mock_repository.dart';
import '../models/crop_season.dart';
import 'crop_season_form.dart';

class CropSeasonScreen extends StatefulWidget {
  const CropSeasonScreen({super.key, required this.isWide});
  final bool isWide;

  @override
  State<CropSeasonScreen> createState() => _CropSeasonScreenState();
}

class _CropSeasonScreenState extends State<CropSeasonScreen> {
  List<CropSeason> get _seasons => productionRepo.getSeasons();

  Future<void> _openForm({CropSeason? existing}) async {
    final result = await showModalBottomSheet<CropSeason>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => CropSeasonForm(initial: existing),
    );
    if (result != null) {
      setState(() => productionRepo.addSeason(result));
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.isWide ? 32.0 : 18.0;
    return Scaffold(
      backgroundColor: const Color(0xFFF5F4EF),
      body: ListView(
        padding: EdgeInsets.fromLTRB(p, 24, p, 30),
        children: [
          if (widget.isWide) ...[
            const Text('SẢN XUẤT',
                style: TextStyle(color: muted, fontSize: 9, fontWeight: FontWeight.w700, letterSpacing: 1.1)),
            const SizedBox(height: 6),
            Row(
              children: [
                const Expanded(
                  child: Text('Mùa vụ canh tác',
                      style: TextStyle(color: forest, fontSize: 24, fontWeight: FontWeight.w800)),
                ),
                FilledButton.icon(
                  onPressed: () => _openForm(),
                  icon: const Icon(Icons.add_rounded, size: 18),
                  label: const Text('Thêm mùa vụ'),
                  style: FilledButton.styleFrom(
                    backgroundColor: forest,
                    foregroundColor: surfaceLift,
                    side: const BorderSide(color: graphite),
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            const Text('Ghi nhận sản lượng, tỷ lệ hao hụt và lợi nhuận từng vụ.',
                style: TextStyle(color: muted, fontSize: 11)),
            const SizedBox(height: 24),
          ],
          if (_seasons.isEmpty)
            _emptyState()
          else
            for (final season in _seasons) ...[
              _SeasonCard(season: season, isWide: widget.isWide),
              const SizedBox(height: 12),
            ],
          if (!widget.isWide) const SizedBox(height: 80),
        ],
      ),
      floatingActionButton: widget.isWide
          ? null
          : FloatingActionButton(
              onPressed: () => _openForm(),
              backgroundColor: forest,
              foregroundColor: surfaceLift,
              shape: const CircleBorder(side: BorderSide(color: graphite)),
              child: const Icon(Icons.add_rounded),
            ),
    );
  }

  Widget _emptyState() => Container(
        padding: const EdgeInsets.symmetric(vertical: 48, horizontal: 20),
        decoration: BoxDecoration(
          color: surfaceLift,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: graphite),
        ),
        child: Column(
          children: [
            const Icon(Icons.grass_rounded, size: 32, color: forestLight),
            const SizedBox(height: 12),
            const Text('Chưa có mùa vụ nào',
                style: TextStyle(color: ink, fontSize: 13, fontWeight: FontWeight.w700)),
            const SizedBox(height: 6),
            const Text('Nhấn nút bên dưới để ghi nhận mùa vụ đầu tiên.',
                style: TextStyle(color: muted, fontSize: 11), textAlign: TextAlign.center),
            const SizedBox(height: 14),
            TextButton.icon(
              onPressed: () => _openForm(),
              icon: const Icon(Icons.add_rounded, size: 15),
              label: const Text('Thêm mùa vụ'),
            ),
          ],
        ),
      );
}

class _SeasonCard extends StatelessWidget {
  const _SeasonCard({required this.season, required this.isWide});
  final CropSeason season;
  final bool isWide;

  @override
  Widget build(BuildContext context) {
    final isDone = season.trangThai.contains('kết thúc');
    final statusColor = isDone ? muted : forest;
    return Container(
      padding: const EdgeInsets.all(16),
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
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: forestLight.withValues(alpha: .2),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(Icons.grass_rounded, color: forest, size: 20),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(season.tenMuaVu,
                        style: const TextStyle(color: ink, fontSize: 13, fontWeight: FontWeight.w700)),
                    const SizedBox(height: 2),
                    Row(
                      children: [
                        Container(
                          width: 6,
                          height: 6,
                          decoration: BoxDecoration(color: statusColor, shape: BoxShape.circle),
                        ),
                        const SizedBox(width: 5),
                        Text(season.trangThai,
                            style: const TextStyle(color: muted, fontSize: 10)),
                      ],
                    ),
                  ],
                ),
              ),
              if (season.loiNhuanRong != null)
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      '${formatCurrency(season.loiNhuanRong!)} đ',
                      style: const TextStyle(color: forest, fontSize: 14, fontWeight: FontWeight.w800),
                    ),
                    const Text('lợi nhuận ròng', style: TextStyle(color: muted, fontSize: 9)),
                  ],
                ),
            ],
          ),
          if (season.tongCaTuoiKg != null || season.tongCaNhanKg != null || season.tyLeHaoHut != null) ...[
            const SizedBox(height: 14),
            const Divider(color: graphite, height: 1),
            const SizedBox(height: 14),
            _statsRow(season),
          ],
          if (season.giaVonHoaVon != null) ...[
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: const Color(0xFFF5F4EF),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  const Icon(Icons.trending_up_rounded, color: irisGlow, size: 15),
                  const SizedBox(width: 6),
                  Text('Giá hòa vốn: ${formatCurrency(season.giaVonHoaVon!)} đ/kg',
                      style: const TextStyle(color: ink, fontSize: 11, fontWeight: FontWeight.w500)),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _statsRow(CropSeason s) => Row(
        children: [
          if (s.tongCaTuoiKg != null)
            Expanded(child: _statItem('Cà tươi', '${(s.tongCaTuoiKg! / 1000).toStringAsFixed(2)} tấn', Icons.water_drop_outlined)),
          if (s.tongCaNhanKg != null)
            Expanded(child: _statItem('Cà nhân', '${(s.tongCaNhanKg! / 1000).toStringAsFixed(2)} tấn', Icons.grain_rounded)),
          if (s.tyLeHaoHut != null)
            Expanded(child: _statItem('Tỷ lệ K', s.tyLeHaoHut!.toStringAsFixed(2), Icons.analytics_outlined)),
        ],
      );

  Widget _statItem(String label, String value, IconData icon) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            Icon(icon, size: 12, color: muted),
            const SizedBox(width: 4),
            Text(label, style: const TextStyle(color: muted, fontSize: 9)),
          ]),
          const SizedBox(height: 3),
          Text(value, style: const TextStyle(color: ink, fontSize: 13, fontWeight: FontWeight.w700)),
        ],
      );
}

