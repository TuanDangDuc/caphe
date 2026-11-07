import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../data/app_scope.dart';
import '../../data/app_store.dart';
import '../../theme/app_theme.dart';
import '../../utils/money.dart';
import '../widgets/ui_kit.dart';
import 'harvest_done_screen.dart';

const _conversionK = 4.73;

class HarvestFormScreen extends StatefulWidget {
  const HarvestFormScreen({super.key});

  @override
  State<HarvestFormScreen> createState() => _HarvestFormScreenState();
}

class _HarvestFormScreenState extends State<HarvestFormScreen> {
  late String garden;
  late DateTime date;
  final fresh = TextEditingController();
  final price = TextEditingController(text: '22800');
  final note = TextEditingController();

  @override
  void initState() {
    super.initState();
    final store = AppScope.read(context);
    garden = store.season.khuVuon;
    date = DateTime.now();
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
  double get _greenKg => _freshKg / _conversionK;
  double get _total => _freshKg * _pricePerKg;

  void _save({required bool complete}) {
    final store = AppScope.read(context);
    if (_freshKg <= 0 || _pricePerKg <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('Nhập số lượng cà tươi và đơn giá hợp lệ.')),
      );
      return;
    }
    final batch = DotThuHoach(
      id: store.generateId('th'),
      vuId: store.seasonId,
      khuVuon: garden,
      ngay: date,
      khoiLuongTuoiKg: _freshKg,
      donGia: _pricePerKg,
      khoiLuongNhanKg: _greenKg,
      ghiChu: note.text.trim(),
    );
    store.addHarvest(batch);
    if (!complete) {
      final messenger = ScaffoldMessenger.of(context);
      Navigator.of(context).pop();
      messenger.showSnackBar(
        const SnackBar(content: Text('Đã lưu nháp đợt thu hoạch.')),
      );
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
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
          children: [
            PageHead(
              title: 'Thu hoạch',
              subtitle: '${store.season.ten} · ${formatDate(date)}',
            ),
            const SizedBox(height: 10),
            SurfaceCard(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  PickerField(
                    label: 'Vườn đang chọn',
                    value: garden,
                    options: [gardenName],
                    onChanged: (value) => setState(() => garden = value),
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
                      FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]')),
                    ],
                    onChanged: (_) => setState(() {}),
                  ),
                  const SizedBox(height: 12),
                  AppField(
                    label: 'Đơn giá (đ/kg)',
                    controller: price,
                    hint: '0',
                    keyboardType: TextInputType.number,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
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
                children: [
                  StatLine(
                    label: 'Cà nhân quy đổi (K = 4,73)',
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
            const SizedBox(height: 12),
            const InlineNote(
              text:
                  'Số liệu thu hoạch được cộng dồn vào vụ mùa và dùng để tính giá vốn, lợi nhuận.',
            ),
          ],
        ),
      ),
    );
  }
}
