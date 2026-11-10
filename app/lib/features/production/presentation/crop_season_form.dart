import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../theme/app_theme.dart';
import '../data/production_mock_repository.dart';
import '../models/crop_season.dart';

class CropSeasonForm extends StatefulWidget {
  const CropSeasonForm({super.key, this.initial});
  final CropSeason? initial;

  @override
  State<CropSeasonForm> createState() => _CropSeasonFormState();
}

class _CropSeasonFormState extends State<CropSeasonForm> {
  late final tenController = TextEditingController(text: widget.initial?.tenMuaVu);
  late final namController = TextEditingController(
    text: '${widget.initial?.namCanhTac ?? DateTime.now().year}',
  );
  late final tuoiController = TextEditingController(
    text: widget.initial?.tongCaTuoiKg?.toStringAsFixed(0) ?? '',
  );
  late final nhanController = TextEditingController(
    text: widget.initial?.tongCaNhanKg?.toStringAsFixed(0) ?? '',
  );
  late final giaVonController = TextEditingController(
    text: widget.initial?.giaVonHoaVon?.toStringAsFixed(0) ?? '',
  );
  late String trangThai = widget.initial?.trangThai ?? 'Đang canh tác';

  static const trangThaiOptions = ['Đang canh tác', 'Đang thu hoạch', 'Đã kết thúc', 'Tạm dừng'];

  @override
  void dispose() {
    tenController.dispose();
    namController.dispose();
    tuoiController.dispose();
    nhanController.dispose();
    giaVonController.dispose();
    super.dispose();
  }

  void _save() {
    final ten = tenController.text.trim();
    final nam = int.tryParse(namController.text.trim());
    if (ten.isEmpty || nam == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Vui lòng nhập tên mùa vụ và năm hợp lệ.')),
      );
      return;
    }
    final tuoi = double.tryParse(tuoiController.text.trim().replaceAll(',', '.'));
    final nhan = double.tryParse(nhanController.text.trim().replaceAll(',', '.'));
    final giaVon = double.tryParse(giaVonController.text.trim().replaceAll(',', '.'));
    final tyLeK = (tuoi != null && nhan != null && nhan > 0) ? tuoi / nhan : null;
    final season = CropSeason(
      id: widget.initial?.id ?? productionRepo.generateId(),
      tenMuaVu: ten,
      namCanhTac: nam,
      tongCaTuoiKg: tuoi,
      tongCaNhanKg: nhan,
      tyLeHaoHut: tyLeK,
      giaVonHoaVon: giaVon,
      trangThai: trangThai,
    );
    Navigator.pop(context, season);
  }

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.viewInsetsOf(context).bottom;
    final isEditing = widget.initial != null;
    return Padding(
      padding: EdgeInsets.only(bottom: bottom),
      child: Container(
        constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * .88),
        decoration: const BoxDecoration(
          color: surfaceLift,
          border: Border(top: BorderSide(color: graphite)),
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: SafeArea(
          top: false,
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 10, 20, 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 36, height: 4,
                    margin: const EdgeInsets.only(bottom: 18),
                    decoration: BoxDecoration(color: graphite, borderRadius: BorderRadius.circular(6)),
                  ),
                ),
                Text(
                  isEditing ? 'Sửa mùa vụ' : 'Ghi nhận mùa vụ mới',
                  style: const TextStyle(color: forest, fontSize: 18, fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 4),
                const Text('Thông tin sẽ lưu cục bộ và đồng bộ khi có mạng.',
                    style: TextStyle(color: muted, fontSize: 10)),
                const SizedBox(height: 20),
                _label('Tên mùa vụ *'),
                TextField(
                  controller: tenController,
                  autofocus: !isEditing,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: _dec('Ví dụ: Mùa vụ 2025–2026'),
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _label('Năm canh tác *'),
                          TextField(
                            controller: namController,
                            keyboardType: TextInputType.number,
                            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                            decoration: _dec('2025'),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _label('Trạng thái'),
                          DropdownButtonFormField<String>(
                            value: trangThai,
                            decoration: const InputDecoration(),
                            items: trangThaiOptions.map((s) => DropdownMenuItem(value: s, child: Text(s, style: const TextStyle(fontSize: 12)))).toList(),
                            onChanged: (v) { if (v != null) setState(() => trangThai = v); },
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF5F4EF),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('SẢN LƯỢNG',
                          style: TextStyle(color: muted, fontSize: 9, fontWeight: FontWeight.w700, letterSpacing: 1)),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                _label('Cà tươi (kg)'),
                                TextField(
                                  controller: tuoiController,
                                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                                  decoration: _dec('Ví dụ: 12500'),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                _label('Cà nhân (kg)'),
                                TextField(
                                  controller: nhanController,
                                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                                  decoration: _dec('Ví dụ: 2780'),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      _label('Giá hòa vốn ước tính (đ/kg)'),
                      TextField(
                        controller: giaVonController,
                        keyboardType: const TextInputType.numberWithOptions(decimal: true),
                        decoration: _dec('Ví dụ: 45000'),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: _save,
                    style: FilledButton.styleFrom(
                      backgroundColor: forest,
                      foregroundColor: surfaceLift,
                      side: const BorderSide(color: graphite),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                    child: Text(isEditing ? 'Lưu thay đổi' : 'Lưu mùa vụ'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _label(String text) => Padding(
        padding: const EdgeInsets.only(bottom: 5),
        child: Text(text, style: const TextStyle(color: ink, fontSize: 11, fontWeight: FontWeight.w600)),
      );

  InputDecoration _dec(String hint) => InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(color: muted, fontSize: 11),
        filled: true,
        fillColor: surfaceLift,
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: graphite)),
        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: graphite)),
        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: irisGlow)),
      );
}

