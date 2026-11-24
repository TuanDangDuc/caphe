import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../theme/app_theme.dart';
import '../../../ui/widgets/ui_kit.dart';
import '../models/advance_loan.dart';
import '../models/dealer.dart';

class AdvanceForm extends StatefulWidget {
  const AdvanceForm({super.key, required this.dealers});

  final List<Dealer> dealers;

  @override
  State<AdvanceForm> createState() => _AdvanceFormState();
}

class _AdvanceFormState extends State<AdvanceForm> {
  late String selectedDealerId = widget.dealers.first.id;
  late String selectedDealerName = widget.dealers.first.tenDaiLy;

  String loaiUng = 'Tiền mặt';

  final soTienController = TextEditingController();
  final laiSuatController = TextEditingController(text: '1.2');

  DateTime ngayUng = DateTime.now();

  static const loaiOptions = [
    'Tiền mặt',
    'Vật tư – Phân bón',
    'Vật tư – Thuốc',
    'Vật tư khác',
  ];

  @override
  void dispose() {
    soTienController.dispose();
    laiSuatController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: ngayUng,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
    );

    if (picked != null) {
      setState(() {
        ngayUng = picked;
      });
    }
  }

  void _save() {
    final soTien = double.tryParse(
      soTienController.text.trim().replaceAll(',', ''),
    );

    final laiSuat = double.tryParse(
      laiSuatController.text.trim().replaceAll(',', '.'),
    );

    if (soTien == null ||
        soTien <= 0 ||
        laiSuat == null ||
        laiSuat < 0) {
      showAppToast(
        context,
        'Vui lòng nhập số tiền và lãi suất hợp lệ.',
        isError: true,
      );
      return;
    }

    Navigator.pop(
      context,
      AdvanceLoan(
        id: '',
        daiLyId: selectedDealerId,
        tenDaiLy: selectedDealerName,
        loaiUng: loaiUng,
        soTienGoc: soTien,
        laiSuatThoaThuan: laiSuat,
        ngayUng: ngayUng,
        duNoConLai: soTien,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.viewInsetsOf(context).bottom;
    final d = ngayUng;

    final dateStr =
        '${d.day.toString().padLeft(2, '0')}/'
        '${d.month.toString().padLeft(2, '0')}/'
        '${d.year}';

    return Padding(
      padding: EdgeInsets.only(bottom: bottom),
      child: Container(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(context).height * .85,
        ),
        decoration: const BoxDecoration(
          color: surfaceLift,
          border: Border(
            top: BorderSide(color: graphite),
          ),
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(20),
          ),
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
                    margin: const EdgeInsets.only(bottom: 14),
                    decoration: BoxDecoration(
                      color: graphite,
                      borderRadius: BorderRadius.circular(6),
                    ),
                  ),
                ),

                Row(
                  children: [
                    const Expanded(
                      child: Text(
                        'Tạo khoản ứng trước',
                        style: TextStyle(
                          color: forest,
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.maybePop(context),
                      icon: const Icon(Icons.close_rounded, color: muted),
                      tooltip: 'Đóng',
                      visualDensity: VisualDensity.compact,
                    ),
                  ],
                ),

                const SizedBox(height: 4),

                const Text(
                  'Ghi nhận khoản tiền mặt hoặc vật tư đã ứng cho đại lý.',
                  style: TextStyle(
                    color: muted,
                    fontSize: 10,
                  ),
                ),

                const SizedBox(height: 20),

                _label('Đại lý *'),

                DropdownButtonFormField<String>(
                  initialValue: selectedDealerId,
                  decoration: _dec(''),
                  items: widget.dealers.map((dealer) {
                    return DropdownMenuItem<String>(
                      value: dealer.id,
                      child: Text(dealer.tenDaiLy),
                    );
                  }).toList(),
                  onChanged: (value) {
                    if (value != null) {
                      final dealer = widget.dealers.firstWhere(
                        (item) => item.id == value,
                      );

                      setState(() {
                        selectedDealerId = value;
                        selectedDealerName = dealer.tenDaiLy;
                      });
                    }
                  },
                ),

                const SizedBox(height: 14),

                _label('Loại ứng'),

                DropdownButtonFormField<String>(
                  initialValue: loaiUng,
                  decoration: _dec(''),
                  items: loaiOptions.map((item) {
                    return DropdownMenuItem<String>(
                      value: item,
                      child: Text(item),
                    );
                  }).toList(),
                  onChanged: (value) {
                    if (value != null) {
                      setState(() {
                        loaiUng = value;
                      });
                    }
                  },
                ),

                const SizedBox(height: 14),

                Row(
                  children: [
                    Expanded(
                      flex: 3,
                      child: Column(
crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _label('Số tiền (đồng) *'),
                          TextField(
                            controller: soTienController,
                            keyboardType: TextInputType.number,
                            inputFormatters: [
                              FilteringTextInputFormatter.digitsOnly,
                            ],
                            decoration: _dec('Ví dụ: 12000000'),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(width: 12),

                    Expanded(
                      flex: 2,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _label('Lãi suất (%/tháng)'),
                          TextField(
                            controller: laiSuatController,
                            keyboardType:
                                const TextInputType.numberWithOptions(
                              decimal: true,
                            ),
                            decoration: _dec('1.2'),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 14),
_label('Ngày ứng'),

                GestureDetector(
                  onTap: _pickDate,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 13,
                    ),
                    decoration: BoxDecoration(
                      color: surfaceLift,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: graphite),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.calendar_today_outlined,
                          size: 16,
                          color: muted,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          dateStr,
                          style: const TextStyle(
                            color: ink,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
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
                      padding: const EdgeInsets.symmetric(
                        vertical: 14,
                      ),
                    ),
                    child: const Text('Lưu khoản ứng'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _label(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 5),
      child: Text(
        text,
        style: const TextStyle(
          color: ink,
          fontSize: 11,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  InputDecoration _dec(String hint) {
    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(
        color: muted,
        fontSize: 11,
      ),
      filled: true,
      fillColor: surfaceLift,
      contentPadding: const EdgeInsets.symmetric(
        horizontal: 12,
        vertical: 11,
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: graphite),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: graphite),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: irisGlow),
      ),
    );
  }
}
