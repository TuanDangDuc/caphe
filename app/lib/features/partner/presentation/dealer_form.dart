import 'package:flutter/material.dart';
import '../../../theme/app_theme.dart';
import '../data/partner_mock_repository.dart';
import '../models/dealer.dart';

class DealerForm extends StatefulWidget {
  const DealerForm({super.key, this.initial});
  final Dealer? initial;

  @override
  State<DealerForm> createState() => _DealerFormState();
}

class _DealerFormState extends State<DealerForm> {
  late final tenController = TextEditingController(text: widget.initial?.tenDaiLy);
  late final sdtController = TextEditingController(text: widget.initial?.soDienThoai);
  late final diaChiController = TextEditingController(text: widget.initial?.diaChi);
  late String trangThai = widget.initial?.trangThaiSo ?? 'Đang hoạt động';

  static const trangThaiOptions = ['Đang hoạt động', 'Tạm ngưng', 'Ngưng hợp tác'];

  @override
  void dispose() {
    tenController.dispose();
    sdtController.dispose();
    diaChiController.dispose();
    super.dispose();
  }

  void _save() {
    final ten = tenController.text.trim();
    final sdt = sdtController.text.trim();
    if (ten.isEmpty || sdt.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Vui lòng nhập tên đại lý và số điện thoại.')),
      );
      return;
    }
    Navigator.pop(
      context,
      Dealer(
        id: widget.initial?.id ?? partnerRepo.generateId(),
        tenDaiLy: ten,
        soDienThoai: sdt,
        diaChi: diaChiController.text.trim(),
        tongTonKhoNguyenKg: widget.initial?.tongTonKhoNguyenKg ?? 0,
        trangThaiSo: trangThai,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.viewInsetsOf(context).bottom;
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
                const Text('Thêm đại lý',
                    style: TextStyle(color: forest, fontSize: 18, fontWeight: FontWeight.w800)),
                const SizedBox(height: 4),
                const Text('Ghi nhận thông tin liên hệ và trạng thái hợp tác.',
                    style: TextStyle(color: muted, fontSize: 10)),
                const SizedBox(height: 20),
                _label('Tên đại lý *'),
                TextField(
                  controller: tenController,
                  autofocus: true,
                  textCapitalization: TextCapitalization.words,
                  decoration: _dec('Ví dụ: Đại lý Minh Phát'),
                ),
                const SizedBox(height: 14),
                _label('Số điện thoại *'),
                TextField(
                  controller: sdtController,
                  keyboardType: TextInputType.phone,
                  decoration: _dec('Ví dụ: 0903 456 789'),
                ),
                const SizedBox(height: 14),
                _label('Địa chỉ'),
                TextField(
                  controller: diaChiController,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: _dec('Ví dụ: 128 Quốc lộ 14, Buôn Ma Thuột'),
                ),
                const SizedBox(height: 14),
                _label('Trạng thái'),
                DropdownButtonFormField<String>(
                  value: trangThai,
                  decoration: _dec(''),
                  items: trangThaiOptions.map((s) => DropdownMenuItem(value: s, child: Text(s))).toList(),
                  onChanged: (v) { if (v != null) setState(() => trangThai = v); },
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
                    child: const Text('Lưu đại lý'),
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
