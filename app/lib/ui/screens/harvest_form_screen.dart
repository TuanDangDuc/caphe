import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../data/app_scope.dart';
import '../../data/app_store.dart';
import '../../theme/app_theme.dart';
import '../../utils/money.dart';
import '../widgets/ui_kit.dart';
import 'harvest_done_screen.dart';

const _kPresets = <(double, String)>[
  (4.5, '4,5 · Chín rộ'),
  (4.73, '4,73 · Tiêu chuẩn'),
  (5.0, '5,0 · Đầu/cuối vụ'),
];

class HarvestFormScreen extends StatefulWidget {
  const HarvestFormScreen({super.key, this.existing});

  final DotThuHoach? existing;

  @override
  State<HarvestFormScreen> createState() => _HarvestFormScreenState();
}

class _HarvestFormScreenState extends State<HarvestFormScreen> {
  late String garden;
  late String harvestType;
  late double conversionK;
  late DateTime date;
  late final TextEditingController fresh;
  late final TextEditingController price;
  late final TextEditingController note;

  bool get _editing => widget.existing != null;

  @override
  void initState() {
    super.initState();
    final store = AppScope.read(context);
    final initial = widget.existing;
    garden = initial?.khuVuon ?? store.season.khuVuon;
    harvestType = initial?.loai ?? harvestTypes.first;
    date = initial?.ngay ?? DateTime.now();
    if (initial != null && initial.khoiLuongNhanKg > 0) {
      final ratio = initial.khoiLuongTuoiKg / initial.khoiLuongNhanKg;
      double? matched;
      for (final preset in _kPresets) {
        if ((ratio - preset.$1).abs() < 0.03) {
          matched = preset.$1;
          break;
        }
      }
      conversionK = matched ?? double.parse(ratio.toStringAsFixed(2));
    } else {
      conversionK = 4.73;
    }
    fresh = TextEditingController(
      text: initial == null ? '' : _fmtInput(initial.khoiLuongTuoiKg),
    );
    price = TextEditingController(
      text: initial == null ? '22800' : initial.donGia.round().toString(),
    );
    note = TextEditingController(text: initial?.ghiChu ?? '');
  }

  String _fmtInput(double v) {
    if ((v - v.roundToDouble()).abs() < 0.01) return v.round().toString();
    return v.toStringAsFixed(1).replaceAll('.', ',');
  }

  String _fmtK(double k) {
    if ((k - 4.73).abs() < 0.005) return '4,73';
    if ((k - k.roundToDouble()).abs() < 0.01) return '${k.round()},0';
    return k.toStringAsFixed(1).replaceAll('.', ',');
  }

  @override
  void dispose() {
    fresh.dispose();
    price.dispose();
    note.dispose();
    super.dispose();
  }

  double _parse(String value) =>
      double.tryParse(value.replaceAll('.', '').replaceAll(',', '.')) ?? 0;

  double get _freshKg => _parse(fresh.text);
  double get _pricePerKg => _parse(price.text);
  double get _greenKg => conversionK <= 0 ? 0 : _freshKg / conversionK;
  double get _total => _freshKg * _pricePerKg;

  Future<void> _delete() async {
    final existing = widget.existing;
    if (existing == null) return;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Xóa đợt thu hoạch?'),
        content: Text(
          'Đợt thu hoạch ${formatKg(existing.khoiLuongTuoiKg)} kg ngày '
          '${formatDate(existing.ngay)} sẽ bị xóa khỏi sổ. '
          'Thao tác này không thể hoàn tác.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Hủy'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            style: FilledButton.styleFrom(backgroundColor: statusRed),
            child: const Text('Xóa đợt này'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    AppScope.read(context).removeHarvest(existing.id);
    final messenger = ScaffoldMessenger.of(context);
    Navigator.of(context).pop();
    showMessengerToast(messenger, 'Đã xóa đợt thu hoạch.');
  }

  void _save({required bool complete}) {
    final store = AppScope.read(context);
    if (_freshKg <= 0 || _pricePerKg <= 0) {
      showAppToast(
        context,
        'Nhập số lượng cà tươi và đơn giá hợp lệ.',
        isError: true,
      );
      return;
    }
    final existing = widget.existing;
    final batch = DotThuHoach(
      id: existing?.id ?? store.generateId('th'),
      vuId: existing?.vuId ?? store.seasonId,
      khuVuon: garden,
      ngay: date,
      khoiLuongTuoiKg: _freshKg,
      donGia: _pricePerKg,
      khoiLuongNhanKg: _greenKg,
      loai: harvestType,
      doAm: existing?.doAm ?? 24,
      ghiChu: note.text.trim(),
      daPhoi: existing?.daPhoi ?? false,
    );
    if (_editing) {
      store.updateHarvest(batch);
      final messenger = ScaffoldMessenger.of(context);
      Navigator.of(context).pop();
      showMessengerToast(messenger, 'Đã cập nhật đợt thu hoạch.');
      return;
    }
    store.addHarvest(batch);
    if (!complete) {
      final messenger = ScaffoldMessenger.of(context);
      Navigator.of(context).pop();
      showMessengerToast(messenger, 'Đã lưu nháp đợt thu hoạch.');
      return;
    }
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(
        builder: (_) => HarvestDoneScreen(batch: batch),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final store = AppScope.of(context);
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            PageHead(
              title: _editing ? 'Sửa đợt thu hoạch' : 'Thu hoạch',
              subtitle: '${store.season.ten} · ${formatDate(date)}',
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 6, 16, 28),
                children: [
                  SurfaceCard(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        PickerField(
                          label: 'Vườn đang chọn',
                          value: garden,
                          options:
                              {store.garden, store.season.khuVuon, garden}.toList(),
                          onChanged: (value) => setState(() => garden = value),
                        ),
                        const SizedBox(height: 12),
                        PickerField(
                          label: 'Loại thu hoạch',
                          value: harvestType,
                          options: harvestTypes,
                          onChanged: (value) =>
                              setState(() => harvestType = value),
                        ),
                        const SizedBox(height: 12),
                        DateField(
                          label: 'Ngày thu hoạch',
                          value: date,
                          onChanged: (value) => setState(() => date = value),
                        ),
                        const SizedBox(height: 12),
                        AppField(
                          label: 'Số lượng cà tươi (kg)',
                          controller: fresh,
                          hint: '0',
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                          inputFormatters: [
                            FilteringTextInputFormatter.allow(
                                RegExp(r'[0-9.,]')),
                          ],
                          onChanged: (_) => setState(() {}),
                        ),
                        const SizedBox(height: 12),
                        AppField(
                          label: 'Đơn giá (đ/kg)',
                          controller: price,
                          hint: '0',
                          keyboardType: TextInputType.number,
                          inputFormatters: [
                            FilteringTextInputFormatter.digitsOnly
                          ],
                          onChanged: (_) => setState(() {}),
                        ),
                        const SizedBox(height: 12),
                        AppField(
                          label: 'Ghi chú',
                          controller: note,
                          hint: 'Ví dụ: hái buổi sáng, đợt 1...',
                          maxLines: 2,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  SurfaceCard(
                    color: claySoft,
                    borderColor: claySoft,
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Tỷ lệ quy đổi tươi → nhân (K)',
                          style: TextStyle(
                            fontSize: 10.5,
                            fontWeight: FontWeight.w600,
                            color: muted,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 6,
                          runSpacing: 6,
                          children: [
                            for (final preset in _kPresets)
                              InkWell(
                                borderRadius: BorderRadius.circular(16),
                                onTap: () =>
                                    setState(() => conversionK = preset.$1),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 5,
                                  ),
                                  decoration: BoxDecoration(
                                    color:
                                        (conversionK - preset.$1).abs() < 0.01
                                            ? clayDeep
                                            : surfaceLift,
                                    borderRadius: BorderRadius.circular(16),
                                    border: Border.all(
                                      color:
                                          (conversionK - preset.$1).abs() < 0.01
                                              ? clayDeep
                                              : hairline,
                                    ),
                                  ),
                                  child: Text(
                                    preset.$2,
                                    style: TextStyle(
                                      fontSize: 10.5,
                                      fontWeight: FontWeight.w600,
                                      color: (conversionK - preset.$1).abs() <
                                              0.01
                                          ? surfaceLift
                                          : ink,
                                    ),
                                  ),
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        const Divider(height: 1, color: hairline),
                        StatLine(
                          label: 'Cà nhân quy đổi (K = ${_fmtK(conversionK)})',
                          value: '${formatKg(_greenKg)} kg',
                        ),
                        const Divider(height: 1, color: hairline),
                        StatLine(
                          label: 'Thành tiền',
                          value: formatDong(_total),
                          bold: true,
                          valueColor: clayDeep,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  if (_editing) ...[
                    PrimaryAction(
                      label: 'Lưu thay đổi',
                      onPressed: () => _save(complete: true),
                    ),
                    const SizedBox(height: 6),
                    Center(
                      child: TextButton(
                        onPressed: _delete,
                        style: TextButton.styleFrom(foregroundColor: statusRed),
                        child: const Text(
                          'Xóa đợt thu hoạch này',
                          style: TextStyle(
                              fontSize: 11.5, fontWeight: FontWeight.w600),
                        ),
                      ),
                    ),
                  ] else ...[
                    PrimaryAction(
                      label: 'Hoàn thành thu hoạch',
                      onPressed: () => _save(complete: true),
                    ),
                    const SizedBox(height: 8),
                    GhostAction(
                      label: 'Lưu nháp',
                      icon: Icons.save_outlined,
                      onPressed: () => _save(complete: false),
                    ),
                  ],
                  const SizedBox(height: 12),
                  const InlineNote(
                    text:
                        'Số liệu thu hoạch được cộng dồn vào vụ mùa và dùng để tính giá vốn, lợi nhuận.',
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
