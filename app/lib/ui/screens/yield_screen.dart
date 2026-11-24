import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../data/app_scope.dart';
import '../../data/app_store.dart';
import '../../theme/app_theme.dart';
import '../../utils/money.dart';
import '../widgets/ui_kit.dart';

const _yieldConversionK = 4.73;

class YieldScreen extends StatefulWidget {
  const YieldScreen({super.key});

  @override
  State<YieldScreen> createState() => _YieldScreenState();
}

class _YieldScreenState extends State<YieldScreen> {
  late String garden;
  String type = harvestTypes.first;
  final weight = TextEditingController();
  final moisture = TextEditingController(text: '24');
  bool onlyThisGarden = true;

  @override
  void initState() {
    super.initState();
    garden = AppScope.read(context).season.khuVuon;
  }

  @override
  void dispose() {
    weight.dispose();
    moisture.dispose();
    super.dispose();
  }

  void _submit() {
    final store = AppScope.read(context);
    final kg = double.tryParse(
          weight.text.replaceAll('.', '').replaceAll(',', '.'),
        ) ??
        0;
    if (kg <= 0) {
      showAppToast(context, 'Nhập sản lượng tươi lớn hơn 0.', isError: true);
      return;
    }
    final price = store.harvestsFor(store.seasonId).isEmpty
        ? 22800.0
        : store.harvestsFor(store.seasonId).first.donGia;
    store.addHarvest(
      DotThuHoach(
        id: store.generateId('th'),
        vuId: store.seasonId,
        khuVuon: garden,
        ngay: DateTime.now(),
        khoiLuongTuoiKg: kg,
        donGia: price,
        khoiLuongNhanKg: kg / _yieldConversionK,
        loai: type,
        doAm: double.tryParse(moisture.text.replaceAll(',', '.')) ?? 0,
        ghiChu: onlyThisGarden ? 'Chỉ ghi nhận cho $garden' : '',
      ),
    );
    final messenger = ScaffoldMessenger.of(context);
    Navigator.of(context).pop();
    showMessengerToast(
      messenger,
      'Đã thêm ${formatKg(kg)} kg vào sổ thu hoạch.',
    );
  }

  @override
  Widget build(BuildContext context) {
    final store = AppScope.of(context);
    final recent =
        store.harvestsFor(store.seasonId).take(5).toList().reversed.toList();
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            const PageHead(
              title: 'Ghi nhận sản lượng',
              subtitle: 'Cân tại vườn trước khi chuyển về kho',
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
                    label: 'Vườn',
                    value: garden,
                    options: {store.garden, store.season.khuVuon, garden}.toList(),
                    onChanged: (value) => setState(() => garden = value),
                  ),
                  const SizedBox(height: 12),
                  AppField(
                    label: 'Sản lượng tươi (kg)',
                    controller: weight,
                    hint: '0',
                    keyboardType:
                        const TextInputType.numberWithOptions(decimal: true),
                    inputFormatters: [
                      FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]')),
                    ],
                  ),
                  const SizedBox(height: 12),
                  PickerField(
                    label: 'Loại thu hoạch',
                    value: type,
                    options: harvestTypes,
                    onChanged: (value) => setState(() => type = value),
                  ),
                  const SizedBox(height: 12),
                  AppField(
                    label: 'Độ ẩm (%)',
                    controller: moisture,
                    keyboardType:
                        const TextInputType.numberWithOptions(decimal: true),
                    suffix: '%',
                    inputFormatters: [
                      FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]')),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            SurfaceCard(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Biểu đồ thu gần đây',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: ink,
                    ),
                  ),
                  const SizedBox(height: 12),
                  if (recent.isEmpty)
                    const EmptyNote(text: 'Chưa đủ dữ liệu để vẽ biểu đồ.')
                  else
                    MiniBars(
                      values: recent.map((b) => b.khoiLuongTuoiKg).toList(),
                      labels:
                          recent.map((b) => formatDayMonth(b.ngay)).toList(),
                      highlight: recent.length - 1,
                    ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            const InlineNote(
              text:
                  'Nên ghi sản lượng ngay khi cân xong. Cà tươi quy đổi sang cà nhân theo tỷ lệ K = 4,73.',
              icon: Icons.tips_and_updates_outlined,
            ),
            const SizedBox(height: 12),
            SurfaceCard(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 2),
              onTap: () => setState(() => onlyThisGarden = !onlyThisGarden),
              child: Row(
                children: [
                  Checkbox(
                    value: onlyThisGarden,
                    onChanged: (value) =>
                        setState(() => onlyThisGarden = value ?? false),
                    activeColor: clayDeep,
                    visualDensity: VisualDensity.compact,
                    materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  const SizedBox(width: 4),
                  const Expanded(
                    child: Text(
                      'Chỉ ghi nhận cho vườn này',
                      style: TextStyle(fontSize: 11.5, color: ink),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            PrimaryAction(
              label: 'Thêm vào thu hoạch',
              icon: Icons.add_rounded,
              onPressed: _submit,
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

