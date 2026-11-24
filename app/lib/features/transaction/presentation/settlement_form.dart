import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../theme/app_theme.dart';
import '../../../ui/widgets/price_board.dart';
import '../../../utils/money.dart';

/// Form chốt giá cà phê tích hợp bảng giá tham khảo thị trường trực tiếp.
class SettlementForm extends StatefulWidget {
  const SettlementForm({
    super.key,
    this.initialWeight,
    this.initialPrice,
    this.initialDealer,
    this.onSettled,
  });

  final double? initialWeight;
  final double? initialPrice;
  final String? initialDealer;
  final ValueChanged<Map<String, dynamic>>? onSettled;

  @override
  State<SettlementForm> createState() => _SettlementFormState();
}

class _SettlementFormState extends State<SettlementForm> {
  late final TextEditingController tenDaiLyController;
  late final TextEditingController soKgController;
  late final TextEditingController donGiaController;
  late final TextEditingController tamUngController;

  @override
  void initState() {
    super.initState();
    tenDaiLyController = TextEditingController(text: widget.initialDealer ?? '');
    soKgController = TextEditingController(
      text: widget.initialWeight != null ? widget.initialWeight!.toStringAsFixed(1) : '',
    );
    donGiaController = TextEditingController(
      text: widget.initialPrice != null ? widget.initialPrice!.round().toString() : '',
    );
    tamUngController = TextEditingController(text: '0');
  }

  @override
  void dispose() {
    tenDaiLyController.dispose();
    soKgController.dispose();
    donGiaController.dispose();
    tamUngController.dispose();
    super.dispose();
  }

  double get _soKg =>
      double.tryParse(soKgController.text.trim().replaceAll(',', '.')) ?? 0;
  double get _donGia =>
      double.tryParse(donGiaController.text.trim().replaceAll(',', '.')) ?? 0;
  double get _tamUng =>
      double.tryParse(tamUngController.text.trim().replaceAll(',', '.')) ?? 0;
  double get _thanhTien => _soKg * _donGia;
  double get _thucNhan => _thanhTien - _tamUng;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        PriceBoard(
          title: 'Giá tham khảo',
          showOpenAll: true,
          onPickPrice: (price) {
            setState(() {
              donGiaController.text = price.round().toString();
            });
          },
        ),
        const SizedBox(height: 14),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: surfaceLift,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: hairline),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Thông tin chốt giá',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: ink,
                ),
              ),
              const SizedBox(height: 12),
              _label('Đại lý / Bên mua'),
              TextField(
                controller: tenDaiLyController,
                autocorrect: false,
                smartDashesType: SmartDashesType.disabled,
                smartQuotesType: SmartQuotesType.disabled,
                decoration: _inputDecoration('Tên đại lý thu mua'),
              ),
              const SizedBox(height: 12),
              _label('Khối lượng chốt (kg)'),
              TextField(
                controller: soKgController,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                inputFormatters: [
                  FilteringTextInputFormatter.allow(RegExp(r'^\d*[\.,]?\d*')),
                ],
                decoration: _inputDecoration('0.0 kg'),
                onChanged: (_) => setState(() {}),
              ),
              const SizedBox(height: 12),
              _label('Đơn giá chốt (đ/kg)'),
              TextField(
                controller: donGiaController,
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                decoration: _inputDecoration('Chọn từ giá tham khảo hoặc nhập tay'),
                onChanged: (_) => setState(() {}),
              ),
              const SizedBox(height: 12),
              _label('Khấu trừ tạm ứng (đ)'),
              TextField(
                controller: tamUngController,
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                decoration: _inputDecoration('0 đ'),
                onChanged: (_) => setState(() {}),
              ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: sandTint,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Column(
                  children: [
                    _summaryRow('Thành tiền', '${formatVnd(_thanhTien)} đ'),
                    const SizedBox(height: 6),
                    _summaryRow('Trừ tạm ứng', '${formatVnd(_tamUng)} đ'),
                    const Divider(height: 14),
                    _summaryRow(
                      'Thực nhận',
                      '${formatVnd(_thucNhan)} đ',
                      isBold: true,
                      color: clayDeep,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                height: 46,
                child: FilledButton(
                  onPressed: _soKg > 0 && _donGia > 0
                      ? () {
                          widget.onSettled?.call({
                            'dealer': tenDaiLyController.text.trim(),
                            'weightKg': _soKg,
                            'pricePerKg': _donGia,
                            'advance': _tamUng,
                            'totalAmount': _thanhTien,
                            'netPayable': _thucNhan,
                          });
                        }
                      : null,
                  style: FilledButton.styleFrom(
                    backgroundColor: clayDeep,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  child: const Text(
                    'Xác nhận chốt giá',
                    style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _label(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 5),
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: graphite,
        ),
      ),
    );
  }

  InputDecoration _inputDecoration(String hint) {
    return InputDecoration(
      hintText: hint,
      isDense: true,
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: hairline),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: hairline),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: clay),
      ),
    );
  }

  Widget _summaryRow(String label, String value,
      {bool isBold = false, Color color = ink}) {
    return Row(
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 11.5,
            color: isBold ? ink : muted,
            fontWeight: isBold ? FontWeight.w700 : FontWeight.w500,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Align(
            alignment: Alignment.centerRight,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerRight,
              child: Text(
                value,
                style: TextStyle(
                  fontSize: isBold ? 13.5 : 12,
                  color: color,
                  fontWeight: isBold ? FontWeight.w800 : FontWeight.w600,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
