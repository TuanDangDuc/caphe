import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../data/kett_table.dart';
import '../../../theme/app_theme.dart';
import '../../../utils/formatters.dart';
import '../data/transaction_mock_repository.dart';
import '../models/weighing_ticket.dart';

class WeighingForm extends StatefulWidget {
  const WeighingForm({super.key});

  @override
  State<WeighingForm> createState() => _WeighingFormState();
}

class _WeighingFormState extends State<WeighingForm> {
  final tongCanController = TextEditingController();
  final soLuongBaoController = TextEditingController(text: '0');
  final trongLuongBaoController = TextEditingController(text: '0.5');
  final doAmController = TextEditingController(text: '18.0');
  final donGiaController = TextEditingController();
  final tenDaiLyController = TextEditingController(text: 'Đại lý Minh Phát');
  bool coTruBi = false;
  String loaiXuLy = 'Cà nhân';

  static const loaiOptions = ['Cà nhân', 'Cà tươi', 'Cà xô'];

  double get tongCan =>
      double.tryParse(tongCanController.text.trim().replaceAll(',', '.')) ?? 0;
  double get soLuongBao =>
      double.tryParse(soLuongBaoController.text.trim()) ?? 0;
  double get trongLuongBao =>
      double.tryParse(trongLuongBaoController.text.trim().replaceAll(',', '.')) ??
      0;
  double get doAm =>
      double.tryParse(doAmController.text.trim().replaceAll(',', '.')) ?? 18.0;
  double get donGia =>
      double.tryParse(donGiaController.text.trim().replaceAll(',', '').replaceAll('.', '')) ??
      0;

  double get tongBi => coTruBi ? soLuongBao * trongLuongBao : 0;
  double get khoiLuongTinh => (tongCan - tongBi).clamp(0, double.infinity);
  double? get tyLeTru => kettIIDeduction(doAm);
  double get khoiLuongThucNhan =>
      tyLeTru == null ? khoiLuongTinh : khoiLuongTinh * (1 - tyLeTru! / 100);
  double get thanhTien => khoiLuongThucNhan * donGia;

  @override
  void dispose() {
    tongCanController.dispose();
    soLuongBaoController.dispose();
    trongLuongBaoController.dispose();
    doAmController.dispose();
    donGiaController.dispose();
    tenDaiLyController.dispose();
    super.dispose();
  }

  void _save() {
    if (tongCan <= 0 || donGia <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Vui lòng nhập khối lượng cân và đơn giá hợp lệ.')),
      );
      return;
    }
    Navigator.pop(
      context,
      WeighingTicket(
        id: transactionRepo.generateId('pc'),
        muaVuId: 'mv-001',
        daiLyId: 'dl-001',
        tenDaiLy: tenDaiLyController.text.trim(),
        tongSoCanKg: tongCan,
        coTruBi: coTruBi,
        soLuongBao: soLuongBao,
        trongLuongVoBao: trongLuongBao,
        doAmDoDuoc: doAm,
        khoiLuongThucNhanKg: double.parse(khoiLuongThucNhan.toStringAsFixed(1)),
        donGiaGiaoDich: donGia,
        thanhTien: double.parse(thanhTien.toStringAsFixed(0)),
        loaiXuLy: loaiXuLy,
        ngayCan: DateTime.now(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.viewInsetsOf(context).bottom;
    return Padding(
      padding: EdgeInsets.only(bottom: bottom),
      child: Container(
        constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * .92),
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
                    width: 36,
                    height: 4,
                    margin: const EdgeInsets.only(bottom: 18),
                    decoration: BoxDecoration(color: graphite, borderRadius: BorderRadius.circular(6)),
                  ),
                ),
                const Text('Tạo phiếu cân mới',
                    style: TextStyle(color: forest, fontSize: 18, fontWeight: FontWeight.w800)),
                const SizedBox(height: 4),
                const Text('Hệ thống tự động tra Barem Kett II và tính toán tiền.',
                    style: TextStyle(color: muted, fontSize: 10)),
                const SizedBox(height: 20),
                _label('Tên đại lý giao nhận'),
                TextField(controller: tenDaiLyController, decoration: _dec('Đại lý Minh Phát')),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _label('Loại cà phê'),
                          DropdownButtonFormField<String>(
                            value: loaiXuLy,
                            decoration: _dec(''),
                            items: loaiOptions
                                .map((s) => DropdownMenuItem(value: s, child: Text(s)))
                                .toList(),
                            onChanged: (v) {
                              if (v != null) setState(() => loaiXuLy = v);
                            },
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _label('Tổng cân (kg) *'),
                          TextField(
                            controller: tongCanController,
                            keyboardType: const TextInputType.numberWithOptions(decimal: true),
                            onChanged: (_) => setState(() {}),
                            decoration: _dec('Ví dụ: 1300'),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                // Tare toggle
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF5F4EF),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Row(
                    children: [
                      Switch(
                        value: coTruBi,
                        activeColor: forest,
                        onChanged: (v) => setState(() => coTruBi = v),
                      ),
                      const SizedBox(width: 8),
                      const Expanded(
                        child: Text(
                          'Trừ bì vỏ bao trước khi tra Barem',
                          style: TextStyle(color: ink, fontSize: 12, fontWeight: FontWeight.w600),
                        ),
                      ),
                    ],
                  ),
                ),
                if (coTruBi) ...[
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _label('Số lượng bao'),
                            TextField(
                              controller: soLuongBaoController,
                              keyboardType: TextInputType.number,
                              onChanged: (_) => setState(() {}),
                              decoration: _dec('12'),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _label('Trọng lượng vỏ/bao (kg)'),
                            TextField(
                              controller: trongLuongBaoController,
                              keyboardType: const TextInputType.numberWithOptions(decimal: true),
                              onChanged: (_) => setState(() {}),
                              decoration: _dec('0.5'),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _label('Độ ẩm đo (%) *'),
                          TextField(
                            controller: doAmController,
                            keyboardType: const TextInputType.numberWithOptions(decimal: true),
                            onChanged: (_) => setState(() {}),
                            decoration: _dec('18.0'),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _label('Đơn giá (đ/kg) *'),
                          TextField(
                            controller: donGiaController,
                            keyboardType: TextInputType.number,
                            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                            onChanged: (_) => setState(() {}),
                            decoration: _dec('38000'),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                if (tongCan > 0) ...[
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF5F4EF),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: graphite),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('KẾT QUẢ TÍNH THEO BAREM KETT II',
                            style: TextStyle(color: muted, fontSize: 9, fontWeight: FontWeight.w700, letterSpacing: 1)),
                        const SizedBox(height: 10),
                        _calcRow('Khối lượng tịnh (sau bì)', '${khoiLuongTinh.toStringAsFixed(1)} kg'),
                        if (tyLeTru != null)
                          _calcRow('Trừ lùi độ ẩm (${doAm.toStringAsFixed(1)}%)', '−${tyLeTru!.toStringAsFixed(2)}%',
                              highlight: true)
                        else
                          _calcRow('Trừ lùi độ ẩm', 'Ngoài bảng tra chuẩn', error: true),
                        const Divider(color: graphite, height: 16),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text('Khối lượng thực nhận',
                                style: TextStyle(color: ink, fontSize: 13, fontWeight: FontWeight.w700)),
                            Text('${khoiLuongThucNhan.toStringAsFixed(1)} kg',
                                style: const TextStyle(color: forest, fontSize: 16, fontWeight: FontWeight.w800)),
                          ],
                        ),
                        if (donGia > 0) ...[
                          const SizedBox(height: 6),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text('Thành tiền giao dịch',
                                  style: TextStyle(color: ink, fontSize: 12, fontWeight: FontWeight.w600)),
                              Text('${formatCurrency(thanhTien)} đ',
                                  style: const TextStyle(color: irisGlow, fontSize: 14, fontWeight: FontWeight.w800)),
                            ],
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                ],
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
                    child: const Text('Lưu phiếu cân'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _calcRow(String label, String value, {bool highlight = false, bool error = false}) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 3),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label, style: const TextStyle(color: muted, fontSize: 11)),
            Text(value,
                style: TextStyle(
                  color: error ? statusRed : highlight ? irisGlow : ink,
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                )),
          ],
        ),
      );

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

