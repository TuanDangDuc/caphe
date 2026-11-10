// Compare screen: side-by-side season comparison with metrics and charts.
import 'package:flutter/material.dart';

import '../../data/app_scope.dart';
import '../../data/app_store.dart';
import '../../theme/app_theme.dart';
import '../../utils/money.dart';
import '../widgets/price_board.dart';
import '../widgets/ui_kit.dart';
import 'price_detail_screen.dart';

class CompareScreen extends StatefulWidget {
  const CompareScreen({super.key, this.showBack = true});

  final bool showBack;

  @override
  State<CompareScreen> createState() => _CompareScreenState();
}

class _CompareScreenState extends State<CompareScreen> {
  String? leftId;
  String? rightId;

  @override
  void initState() {
    super.initState();
    final store = AppScope.read(context);
    if (store.seasons.isEmpty) return;
    var current = store.seasons.indexWhere((s) => s.id == store.seasonId);
    if (current < 0) current = 0;
    rightId = store.seasons[current].id;
    leftId = current + 1 < store.seasons.length
        ? store.seasons[current + 1].id
        : (current - 1 >= 0 ? store.seasons[current - 1].id : null);
  }

  VuMua? _season(AppStore store, String? id) {
    if (id == null) return null;
    for (final season in store.seasons) {
      if (season.id == id) return season;
    }
    return null;
  }

  Future<void> _pick(
    BuildContext context,
    AppStore store, {
    required bool base,
  }) async {
    if (store.seasons.length < 2) return;
    final id = await showSeasonSheet(
      context,
      store,
      selected: base ? leftId : rightId,
      excludeId: base ? rightId : leftId,
    );
    if (id == null) return;
    setState(() {
      if (base) {
        leftId = id;
      } else {
        rightId = id;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final store = AppScope.of(context);
    final left = _season(store, leftId);
    final right = _season(store, rightId);
    final ready = left != null && right != null;

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            PageHead(
              title: 'So sánh mùa vụ',
              showBack: widget.showBack,
              trailing: IconButton(
                tooltip: 'Trợ giúp',
                onPressed: () => _showHelp(context),
                icon: const Icon(Icons.help_outline_rounded,
                    size: 20, color: ink),
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
                children: [
                  CompactSelect(
                    icon: Icons.park_outlined,
                    value: store.season.khuVuon,
                    onTap: () => _pickGarden(context, store.season),
                  ),
                  const SizedBox(height: 14),
                  SectionHeader(
                    title: 'Mùa vụ đem ra so sánh',
                    actionLabel: ready ? 'Đổi chiều' : null,
                    onAction: () => setState(() {
                      final swap = leftId;
                      leftId = rightId;
                      rightId = swap;
                    }),
                  ),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: _SeasonPickerCard(
                          label: 'Mùa gốc',
                          season: left,
                          store: store,
                          onTap: () => _pick(context, store, base: true),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _SeasonPickerCard(
                          label: 'Mùa so sánh',
                          season: right,
                          store: store,
                          onTap: () => _pick(context, store, base: false),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  if (!ready)
                    const SurfaceCard(
                      child: EmptyNote(
                          text: 'Chọn hai mùa vụ để bắt đầu so sánh.'),
                    )
                  else ...[
                    _MetricTable(previous: left, current: right, store: store),
                    const SizedBox(height: 10),
                    _ConversionCallout(
                        previous: left, current: right, store: store),
                    const SizedBox(height: 14),
                    _ChangeBars(previous: left, current: right, store: store),
                    const SizedBox(height: 18),
                    const SectionHeader(title: 'Cách tính quy đổi'),
                    _FormulaCard(previous: left, current: right, store: store),
                    const SizedBox(height: 18),
                    const SectionHeader(title: 'Giá cà phê tham khảo'),
                    const PriceBoard(
                      title: 'Giá tham khảo khi quyết toán',
                      limit: 3,
                    ),
                    const SizedBox(height: 10),
                    GhostAction(
                      label: 'Xem chi tiết giá theo nguồn',
                      icon: Icons.trending_up_rounded,
                      onPressed: () => Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => const PriceDetailScreen(),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _pickGarden(BuildContext context, VuMua season) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: surfaceLift,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Padding(
              padding: EdgeInsets.fromLTRB(20, 18, 20, 6),
              child: Text(
                'Chọn vườn',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: ink,
                ),
              ),
            ),
            ListTile(
              dense: true,
              leading: const Icon(Icons.park_rounded, size: 18, color: clay),
              title: Text(
                season.khuVuon,
                style: const TextStyle(fontSize: 13, color: ink),
              ),
              trailing: const Icon(Icons.check_rounded, size: 18, color: clay),
              onTap: () => Navigator.pop(context),
            ),
            const SizedBox(height: 10),
          ],
        ),
      ),
    );
  }

  void _showHelp(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('So sánh mùa vụ'),
        content: const Text(
          'Chọn hai mùa vụ bất kỳ để so sánh: “Mùa gốc” là mốc để tính chênh lệch, '
          '“Mùa so sánh” là mùa đang xem. Quy đổi = tổng cà tươi ÷ tổng kg nhân; '
          'số càng nhỏ càng tốt.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Đóng'),
          ),
        ],
      ),
    );
  }
}

class _SeasonPickerCard extends StatelessWidget {
  const _SeasonPickerCard({
    required this.label,
    required this.season,
    required this.store,
    required this.onTap,
  });

  final String label;
  final VuMua? season;
  final AppStore store;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final status = season == null
        ? null
        : season!.id == store.seasonId
            ? 'Đang mở'
            : season!.daKhep
                ? 'Đã quyết toán'
                : season!.trangThai;

    return SurfaceCard(
      padding: const EdgeInsets.all(13),
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  label,
                  style: const TextStyle(fontSize: 10, color: muted),
                ),
              ),
              const Icon(Icons.keyboard_arrow_down_rounded,
                  size: 15, color: clay),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            season?.nhan ?? 'Chọn mùa',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: season == null ? muted : ink,
              letterSpacing: -0.3,
            ),
          ),
          const SizedBox(height: 7),
          if (status != null)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
              decoration: BoxDecoration(
                color: season!.daKhep ? softGreen : claySoft,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                status,
                style: TextStyle(
                  fontSize: 8.5,
                  fontWeight: FontWeight.w600,
                  color: season!.daKhep ? olive : clay,
                ),
              ),
            )
          else
            const Text('—', style: TextStyle(fontSize: 9, color: graphite)),
        ],
      ),
    );
  }
}

class _MetricTable extends StatelessWidget {
  const _MetricTable({
    required this.previous,
    required this.current,
    required this.store,
  });

  final VuMua previous;
  final VuMua current;
  final AppStore store;

  double _conversion(VuMua season) {
    final green = store.greenWeight(season.id);
    if (green == 0) return 0;
    return store.freshWeight(season.id) / green;
  }

  String _conversionLabel(VuMua season) {
    final value = _conversion(season);
    return value == 0 ? '—' : '${formatDecimal(value)} : 1';
  }

  @override
  Widget build(BuildContext context) {
    return SurfaceCard(
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 6),
      child: Column(
        children: [
          Row(
            children: [
              const Expanded(
                flex: 5,
                child: Text(
                  'Chỉ số',
                  style: TextStyle(fontSize: 10.5, color: muted),
                ),
              ),
              Expanded(
                flex: 4,
                child: Text(
                  previous.nhan,
                  textAlign: TextAlign.right,
                  style: const TextStyle(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w600,
                    color: muted,
                  ),
                ),
              ),
              Expanded(
                flex: 4,
                child: Text(
                  current.nhan,
                  textAlign: TextAlign.right,
                  style: const TextStyle(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w700,
                    color: clay,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          const Divider(height: 1),
          _row(
            'Tươi (kg)',
            formatKg(store.freshWeight(previous.id)),
            formatKg(store.freshWeight(current.id)),
          ),
          const Divider(height: 1),
          _row(
            'Nhân (kg)',
            formatKg(store.greenWeight(previous.id)),
            formatKg(store.greenWeight(current.id)),
          ),
          const Divider(height: 1),
          _row(
            'Quy đổi',
            _conversionLabel(previous),
            _conversionLabel(current),
          ),
        ],
      ),
    );
  }

  Widget _row(String label, String a, String b) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        children: [
          Expanded(
            flex: 5,
            child: Text(
              label,
              style: const TextStyle(fontSize: 11.5, color: ink),
            ),
          ),
          Expanded(
            flex: 4,
            child: Text(
              a,
              textAlign: TextAlign.right,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: ink,
              ),
            ),
          ),
          Expanded(
            flex: 4,
            child: Text(
              b,
              textAlign: TextAlign.right,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: clayDeep,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ConversionCallout extends StatelessWidget {
  const _ConversionCallout({
    required this.previous,
    required this.current,
    required this.store,
  });

  final VuMua previous;
  final VuMua current;
  final AppStore store;

  double _k(VuMua season) {
    final green = store.greenWeight(season.id);
    return green == 0 ? 0 : store.freshWeight(season.id) / green;
  }

  @override
  Widget build(BuildContext context) {
    final before = _k(previous);
    final after = _k(current);
    if (before == 0 || after == 0) return const SizedBox.shrink();
    final better = before - after;
    final percent = better / before * 100;
    final message = better >= 0
        ? 'Quy đổi tốt hơn ${formatDecimal(percent)}%; cần ít hơn '
            '${formatDecimal(better)} kg tươi cho 1 kg nhân so với mùa gốc.'
        : 'Quy đổi kém hơn ${formatDecimal(percent.abs())}%; cần thêm '
            '${formatDecimal(better.abs())} kg tươi cho 1 kg nhân so với mùa gốc.';

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: softGreen,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            better >= 0
                ? Icons.trending_down_rounded
                : Icons.trending_up_rounded,
            size: 15,
            color: olive,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              message,
              style: const TextStyle(
                fontSize: 10.5,
                color: olive,
                height: 1.45,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ChangeBars extends StatelessWidget {
  const _ChangeBars({
    required this.previous,
    required this.current,
    required this.store,
  });

  final VuMua previous;
  final VuMua current;
  final AppStore store;

  @override
  Widget build(BuildContext context) {
    final costBefore = store.expenseTotal(previous.id);
    final costAfter = store.expenseTotal(current.id);
    final greenBefore = store.greenWeight(previous.id);
    final greenAfter = store.greenWeight(current.id);
    final costPercent =
        costBefore == 0 ? 0.0 : (costAfter - costBefore) / costBefore * 100;
    final greenPercent =
        greenBefore == 0 ? 0.0 : (greenAfter - greenBefore) / greenBefore * 100;
    final maxCost = costBefore > costAfter ? costBefore : costAfter;
    final maxGreen = greenBefore > greenAfter ? greenBefore : greenAfter;

    return SurfaceCard(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              _legend(const Color(0xFFA9AF95), previous.nhan),
              const SizedBox(width: 12),
              _legend(clayDeep, current.nhan),
            ],
          ),
          const SizedBox(height: 14),
          _groupTitle('Chi phí', costPercent),
          const SizedBox(height: 8),
          _bar(
            formatMillion(costBefore),
            maxCost == 0 ? 0 : costBefore / maxCost,
            const Color(0xFFA9AF95),
          ),
          const SizedBox(height: 8),
          _bar(
            formatMillion(costAfter),
            maxCost == 0 ? 0 : costAfter / maxCost,
            clayDeep,
          ),
          const Divider(height: 24),
          _groupTitle('Sản lượng nhân', greenPercent),
          const SizedBox(height: 8),
          _bar(
            '${formatKg(greenBefore)} kg',
            maxGreen == 0 ? 0 : greenBefore / maxGreen,
            const Color(0xFFA9AF95),
          ),
          const SizedBox(height: 8),
          _bar(
            '${formatKg(greenAfter)} kg',
            maxGreen == 0 ? 0 : greenAfter / maxGreen,
            clayDeep,
          ),
        ],
      ),
    );
  }

  Widget _legend(Color color, String label) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(width: 5),
        Text(label, style: const TextStyle(fontSize: 9.5, color: muted)),
      ],
    );
  }

  Widget _groupTitle(String title, double percent) {
    return Row(
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w700,
            color: ink,
          ),
        ),
        const Spacer(),
        Text(
          '· ${percent >= 0 ? 'tăng' : 'giảm'} ${formatDecimal(percent.abs())}%',
          style: const TextStyle(fontSize: 10, color: muted),
        ),
      ],
    );
  }

  Widget _bar(String label, double ratio, Color color) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontSize: 9.5, color: muted)),
        const SizedBox(height: 4),
        SizedBox(
          width: double.infinity,
          height: 9,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(5),
            child: Stack(
              fit: StackFit.expand,
              children: [
                Container(color: sandTint),
                Align(
                  alignment: Alignment.centerLeft,
                  child: FractionallySizedBox(
                    widthFactor: ratio.clamp(0.0, 1.0),
                    heightFactor: 1,
                    child: Container(color: color),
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

class _FormulaCard extends StatelessWidget {
  const _FormulaCard({
    required this.previous,
    required this.current,
    required this.store,
  });

  final VuMua previous;
  final VuMua current;
  final AppStore store;

  @override
  Widget build(BuildContext context) {
    final fresh = store.freshWeight(current.id);
    final green = store.greenWeight(current.id);
    final beforeGreen = store.greenWeight(previous.id);
    final beforeFresh = store.freshWeight(previous.id);
    final conversion = green == 0 ? 0.0 : fresh / green;
    final share = fresh == 0 ? 0.0 : green / fresh * 100;
    final beforeShare =
        beforeFresh == 0 ? 0.0 : beforeGreen / beforeFresh * 100;
    final diff = share - beforeShare;

    return SurfaceCard(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Tổng tươi ÷ Tổng kg nhân',
            style: TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w700,
              color: ink,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            green == 0
                ? 'Chưa có khối lượng nhân để tính.'
                : '${formatKg(fresh)} ÷ ${formatKg(green)} = ${formatDecimal(conversion)}. '
                    'Nhân gồm phần đã bán, tồn nhà và ký gửi, sau khi trừ ẩm và tạp chất.',
            style: const TextStyle(fontSize: 10.5, color: muted, height: 1.55),
          ),
          const SizedBox(height: 6),
          Text(
            'Chênh lệch tươi–nhân: ${formatDecimal(share)}% so với '
            '${formatDecimal(beforeShare)}%, '
            '${diff >= 0 ? 'tăng' : 'giảm'} ${formatDecimal(diff.abs())} điểm.',
            style: const TextStyle(fontSize: 10.5, color: muted, height: 1.55),
          ),
          const SizedBox(height: 10),
          const InlineNote(
            text:
                'Mùa đang mở: số liệu còn thay đổi. Chưa chọn đủ hai mùa: “Chọn hai mùa vụ để bắt đầu so sánh”. '
                'Nhân = 0: “Chưa có khối lượng nhân để tính”.',
          ),
        ],
      ),
    );
  }
}
