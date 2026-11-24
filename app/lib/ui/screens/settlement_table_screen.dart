import 'package:flutter/material.dart';

import '../../data/app_scope.dart';
import '../../data/app_store.dart';
import '../../theme/app_theme.dart';
import '../../utils/money.dart';
import '../widgets/ui_kit.dart';

/// Bảng quyết toán của từng mùa: xem lại các năm, tổng thu – chi – lợi nhuận,
/// chi theo giai đoạn và so với mùa trước.
class SettlementTableScreen extends StatefulWidget {
  const SettlementTableScreen({super.key, this.initialSeasonId});

  final String? initialSeasonId;

  @override
  State<SettlementTableScreen> createState() => _SettlementTableScreenState();
}

class _SettlementTableScreenState extends State<SettlementTableScreen> {
  String? selectedId;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final store = AppScope.of(context);
    selectedId ??= widget.initialSeasonId ?? store.seasonId;
  }

  VuMua? _pick(AppStore store, String? id) {
    if (id == null) return null;
    for (final season in store.seasons) {
      if (season.id == id) return season;
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final store = AppScope.of(context);
    if (store.seasons.isEmpty) {
      return Scaffold(
        body: SafeArea(
          child: Column(
            children: [
              const PageHead(title: 'Bảng quyết toán mùa'),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(16, 6, 16, 28),
                  children: const [
                    SurfaceCard(
                      child: EmptyNote(
                        text:
                            'Chưa có mùa vụ nào để quyết toán. Hãy tạo vụ mới trước.',
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      );
    }

    final selected = _pick(store, selectedId) ?? store.season;
    final index = store.seasons.indexWhere((s) => s.id == selected.id);
    final older = index >= 0 && index + 1 < store.seasons.length
        ? store.seasons[index + 1]
        : null;

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            const PageHead(
              title: 'Bảng quyết toán mùa',
              subtitle: 'Tổng hợp từ sổ chi phí và các đợt thu hoạch đã ghi',
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 6, 16, 28),
                children: [
                  _SeasonChips(
                    seasons: store.seasons,
                    selectedId: selected.id,
                    onSelect: (id) => setState(() => selectedId = id),
                  ),
                  const SizedBox(height: 12),
                  _SeasonSummary(store: store, season: selected),
                  const SizedBox(height: 12),
                  _SettlementTable(
                      store: store, season: selected, older: older),
                  const SizedBox(height: 14),
                  const SectionHeader(title: 'Chi theo giai đoạn'),
                  _StageTable(store: store, season: selected),
                  const SizedBox(height: 14),
                  const SectionHeader(title: 'Quyết toán các năm'),
                  _YearTable(
                    store: store,
                    selectedId: selected.id,
                    onSelect: (id) => setState(() => selectedId = id),
                  ),
                  const SizedBox(height: 12),
                  const InlineNote(
                    text:
                        'Số liệu lấy trực tiếp từ các khoản chi và đợt thu hoạch đã ghi trong vụ. '
                        'Vụ đang mở có thể còn thay đổi cho tới khi khép vụ.',
                    icon: Icons.functions_rounded,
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

class _SeasonChips extends StatelessWidget {
  const _SeasonChips({
    required this.seasons,
    required this.selectedId,
    required this.onSelect,
  });

  final List<VuMua> seasons;
  final String selectedId;
  final ValueChanged<String> onSelect;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 32,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: seasons.length,
        separatorBuilder: (_, __) => const SizedBox(width: 6),
        itemBuilder: (context, index) {
          final season = seasons[index];
          final active = season.id == selectedId;
          return GestureDetector(
            onTap: () => onSelect(season.id),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: active ? clayDeep : surfaceLift,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: active ? clayDeep : hairline),
              ),
              child: Text(
                season.nhan,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: active ? FontWeight.w700 : FontWeight.w500,
                  color: active ? surfaceLift : ink,
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _SeasonSummary extends StatelessWidget {
  const _SeasonSummary({required this.store, required this.season});

  final AppStore store;
  final VuMua season;

  @override
  Widget build(BuildContext context) {
    final profit = store.profit(season.id);
    final conversion = store.greenWeight(season.id) == 0
        ? 0.0
        : store.freshWeight(season.id) / store.greenWeight(season.id);
    return SurfaceCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      season.ten,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: ink,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${formatDate(season.batDau)} – ${formatDate(season.ketThuc)} · ${season.khuVuon}',
                      style: const TextStyle(fontSize: 9.5, color: muted),
                    ),
                  ],
                ),
              ),
              SoftPill(
                label: season.id == store.seasonId ? 'Đang mở' : season.trangThai,
                color: season.daKhep ? olive : clay,
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: _BigStat(
                  label: 'Tổng thu',
                  value: formatDong(store.revenue(season.id)),
                ),
              ),
              Expanded(
                child: _BigStat(
                  label: 'Tổng chi',
                  value: formatDong(store.expenseTotal(season.id)),
                ),
              ),
              Expanded(
                child: _BigStat(
                  label: 'Lợi nhuận',
                  value: '${profit >= 0 ? '+' : ''}${formatDong(profit)}',
                  color: profit >= 0 ? olive : statusRed,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            'Cà tươi ${formatKg(store.freshWeight(season.id))} kg · '
            'cà nhân ${formatKg(store.greenWeight(season.id))} kg · '
            'quy đổi ${conversion == 0 ? '—' : '${formatDecimal(conversion)} : 1'}',
            style: const TextStyle(fontSize: 10, color: muted),
          ),
        ],
      ),
    );
  }
}

class _BigStat extends StatelessWidget {
  const _BigStat({required this.label, required this.value, this.color = ink});

  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontSize: 9.5, color: muted)),
        const SizedBox(height: 3),
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: Text(
            value,
            style: TextStyle(
              fontSize: 13.5,
              fontWeight: FontWeight.w700,
              color: color,
            ),
          ),
        ),
      ],
    );
  }
}

class _SettlementTable extends StatelessWidget {
  const _SettlementTable({
    required this.store,
    required this.season,
    required this.older,
  });

  final AppStore store;
  final VuMua season;
  final VuMua? older;

  @override
  Widget build(BuildContext context) {
    final rows = <_RowData>[
      _RowData(
        label: 'Doanh thu',
        value: formatDong(store.revenue(season.id)),
        older: older == null ? null : formatDong(store.revenue(older!.id)),
      ),
      _RowData(
        label: 'Chi phí',
        value: formatDong(store.expenseTotal(season.id)),
        older: older == null ? null : formatDong(store.expenseTotal(older!.id)),
      ),
      _RowData(
        label: 'Lợi nhuận',
        value: formatDong(store.profit(season.id)),
        older: older == null ? null : formatDong(store.profit(older!.id)),
      ),
      _RowData(
        label: 'Cà tươi (kg)',
        value: formatKg(store.freshWeight(season.id)),
        older: older == null ? null : formatKg(store.freshWeight(older!.id)),
      ),
      _RowData(
        label: 'Cà nhân (kg)',
        value: formatKg(store.greenWeight(season.id)),
        older: older == null ? null : formatKg(store.greenWeight(older!.id)),
      ),
      _RowData(
        label: 'Giá bán TB',
        value: '${formatVnd(store.avgSellingPrice(season.id))} đ',
        older: older == null
            ? null
            : '${formatVnd(store.avgSellingPrice(older!.id))} đ',
      ),
      _RowData(
        label: 'Giá vốn/kg',
        value: '${formatVnd(store.costPerKg(season.id))} đ',
        older: older == null ? null : '${formatVnd(store.costPerKg(older!.id))} đ',
      ),
    ];

    return SurfaceCard(
      padding: const EdgeInsets.fromLTRB(14, 10, 14, 6),
      child: Column(
        children: [
          Row(
            children: [
              const Expanded(
                flex: 5,
                child: Text('Khoản mục',
                    style: TextStyle(fontSize: 10.5, color: muted)),
              ),
              Expanded(
                flex: 4,
                child: Text(
                  season.nhan,
                  textAlign: TextAlign.right,
                  style: const TextStyle(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w700,
                    color: clay,
                  ),
                ),
              ),
              Expanded(
                flex: 4,
                child: Text(
                  older?.nhan ?? '—',
                  textAlign: TextAlign.right,
                  style: const TextStyle(fontSize: 10.5, color: muted),
                ),
              ),
            ],
          ),
          const Divider(height: 14),
          for (final row in rows) ...[
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 7),
              child: Row(
                children: [
                  Expanded(
                    flex: 5,
                    child: Text(
                      row.label,
                      style: const TextStyle(fontSize: 11.5, color: ink),
                    ),
                  ),
                  Expanded(
                    flex: 4,
                    child: Text(
                      row.value,
                      textAlign: TextAlign.right,
                      style: const TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                        color: ink,
                      ),
                    ),
                  ),
                  Expanded(
                    flex: 4,
                    child: Text(
                      row.older ?? '—',
                      textAlign: TextAlign.right,
                      style: const TextStyle(fontSize: 10.5, color: muted),
                    ),
                  ),
                ],
              ),
            ),
            if (row != rows.last) const Divider(height: 1),
          ],
        ],
      ),
    );
  }
}

class _RowData {
  const _RowData({required this.label, required this.value, this.older});

  final String label;
  final String value;
  final String? older;
}

class _StageTable extends StatelessWidget {
  const _StageTable({required this.store, required this.season});

  final AppStore store;
  final VuMua season;

  @override
  Widget build(BuildContext context) {
    final byStage = store.expenseByStage(season.id);
    final total = store.expenseTotal(season.id);
    final entries = byStage.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    if (entries.isEmpty) {
      return const SurfaceCard(
        child: EmptyNote(text: 'Vụ này chưa ghi khoản chi nào.'),
      );
    }
    return SurfaceCard(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
      child: Column(
        children: [
          for (var i = 0; i < entries.length; i++) ...[
            if (i > 0) const Divider(height: 1),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 10),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      entries[i].key,
                      style: const TextStyle(fontSize: 11.5, color: ink),
                    ),
                  ),
                  SizedBox(
                    width: 44,
                    child: Text(
                      total == 0
                          ? '0%'
                          : '${formatDecimal(entries[i].value / total * 100, decimals: 0)}%',
                      textAlign: TextAlign.right,
                      style: const TextStyle(fontSize: 10, color: muted),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Text(
                    formatDong(entries[i].value),
                    style: const TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w700,
                      color: ink,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _YearTable extends StatelessWidget {
  const _YearTable({
    required this.store,
    required this.selectedId,
    required this.onSelect,
  });

  final AppStore store;
  final String selectedId;
  final ValueChanged<String> onSelect;

  @override
  Widget build(BuildContext context) {
    return SurfaceCard(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
      child: Column(
        children: [
          for (var i = 0; i < store.seasons.length; i++) ...[
            if (i > 0) const Divider(height: 1),
            InkWell(
              onTap: () => onSelect(store.seasons[i].id),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 11),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            store.seasons[i].ten,
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: store.seasons[i].id == selectedId
                                  ? FontWeight.w700
                                  : FontWeight.w500,
                              color: ink,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '${formatKg(store.greenWeight(store.seasons[i].id))} kg nhân · ${store.seasons[i].trangThai}',
                            style: const TextStyle(fontSize: 9.5, color: muted),
                          ),
                        ],
                      ),
                    ),
                    Text(
                      formatDong(store.profit(store.seasons[i].id)),
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                        color: store.profit(store.seasons[i].id) >= 0
                            ? olive
                            : statusRed,
                      ),
                    ),
                    const SizedBox(width: 4),
                    const Icon(Icons.chevron_right_rounded,
                        size: 16, color: graphite),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
