import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../theme/app_theme.dart';
import '../data/production_mock_repository.dart';
import '../models/expense_entry.dart';

class ExpenseForm extends StatefulWidget {
  const ExpenseForm({super.key, required this.muaVuId});
  final String muaVuId;

  @override
  State<ExpenseForm> createState() => _ExpenseFormState();
}

class _ExpenseFormState extends State<ExpenseForm> {
  static const stages = [
    'Ra hoa', 'Nuôi trái', 'Thu hoạch', 'Phục hồi', 'Tỉa cành',
  ];
  static const categories = [
    'Phân bón', 'Nhân công', 'Thuốc BVTV', 'Tưới tiêu', 'Sửa chữa', 'Vật tư khác',
  ];

  String selectedStage = stages.first;
  String selectedCategory = categories.first;
  late final soTienController = TextEditingController();
  late final ghiChuController = TextEditingController();
  DateTime selectedDate = DateTime.now();

  @override
  void dispose() {
    soTienController.dispose();
    ghiChuController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
    );
    if (picked != null) setState(() => selectedDate = picked);
  }

  void _save() {
    final raw = soTienController.text.trim().replaceAll(',', '').replaceAll('.', '');
    final soTien = double.tryParse(raw);
    if (soTien == null || soTien <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Vui lòng nhập số tiền hợp lệ.')),
      );
      return;
    }
    Navigator.pop(
      context,
      ExpenseEntry(
        id: productionRepo.generateId(),
        muaVuId: widget.muaVuId,
        giaiDoanSinhTruong: selectedStage,
        hangMucChiPhi: selectedCategory,
        soTien: soTien,
        ngayGhiNhan: selectedDate,
        ghiChu: ghiChuController.text.trim(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.viewInsetsOf(context).bottom;
    final d = selectedDate;
    final dateStr = '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year}';
    return Padding(
      padding: EdgeInsets.only(bottom: bottom),
      child: Container(
        constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * .85),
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
                const Text('Ghi nhận chi phí',
                    style: TextStyle(color: forest, fontSize: 18, fontWeight: FontWeight.w800)),
                const SizedBox(height: 4),
                const Text('Phân loại theo giai đoạn sinh trưởng để phân tích chính xác.',
                    style: TextStyle(color: muted, fontSize: 10)),
                const SizedBox(height: 20),
                _label('Giai đoạn sinh trưởng'),
                DropdownButtonFormField<String>(
                  value: selectedStage,
                  decoration: _dec(''),
                  items: stages.map((s) => DropdownMenuItem(value: s, child: Text(s))).toList(),
                  onChanged: (v) { if (v != null) setState(() => selectedStage = v); },
                ),
                const SizedBox(height: 14),
                _label('Hạng mục chi phí'),
                DropdownButtonFormField<String>(
                  value: selectedCategory,
                  decoration: _dec(''),
                  items: categories.map((s) => DropdownMenuItem(value: s, child: Text(s))).toList(),
                  onChanged: (v) { if (v != null) setState(() => selectedCategory = v); },
                ),
                const SizedBox(height: 14),
                _label('Số tiền (đồng) *'),
                TextField(
                  controller: soTienController,
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  decoration: _dec('Ví dụ: 3500000'),
                ),
                const SizedBox(height: 14),
                _label('Ngày ghi nhận'),
                GestureDetector(
                  onTap: _pickDate,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 13),
                    decoration: BoxDecoration(
                      color: surfaceLift,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: graphite),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.calendar_today_outlined, size: 16, color: muted),
                        const SizedBox(width: 8),
                        Text(dateStr, style: const TextStyle(color: ink, fontSize: 12)),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                _label('Ghi chú (tuỳ chọn)'),
                TextField(
                  controller: ghiChuController,
                  textCapitalization: TextCapitalization.sentences,
                  maxLines: 2,
                  decoration: _dec('Thêm ghi chú về khoản chi này...'),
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
                    child: const Text('Lưu chi phí'),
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

