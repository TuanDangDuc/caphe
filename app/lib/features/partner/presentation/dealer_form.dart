import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../theme/app_theme.dart';
import '../../../ui/widgets/ui_kit.dart';
import '../models/dealer.dart';

class DealerForm extends StatefulWidget {
  const DealerForm({
    super.key,
    this.initial,
  });

  final Dealer? initial;

  @override
  State<DealerForm> createState() => _DealerFormState();
}

class _DealerFormState extends State<DealerForm> {
  late final TextEditingController tenController;
  late final TextEditingController sdtController;
  late final TextEditingController tonKhoController;

  late String trangThai;

  static const trangThaiOptions = [
    'Đang hoạt động',
    'Tạm ngưng',
    'Ngưng hợp tác',
  ];

  bool get isEditing => widget.initial != null;

  @override
  void initState() {
    super.initState();

    tenController = TextEditingController(
      text: widget.initial?.tenDaiLy ?? '',
    );

    sdtController = TextEditingController(
      text: widget.initial?.soDienThoai ?? '',
    );

    final stock = widget.initial?.tongTonKhoNguyenKg ?? 0;
    tonKhoController = TextEditingController(
      text: stock > 0
          ? (stock == stock.roundToDouble()
              ? stock.round().toString()
              : stock.toString())
          : '',
    );

    trangThai =
        widget.initial?.trangThaiSo ?? 'Đang hoạt động';
  }

  @override
  void dispose() {
    tenController.dispose();
    sdtController.dispose();
    tonKhoController.dispose();
    super.dispose();
  }

  void _save() {
    final ten = tenController.text.trim();
    final sdt = sdtController.text.trim();
    final rawTonKho = tonKhoController.text.trim().replaceAll(',', '.');
    final tonKho = rawTonKho.isEmpty ? 0.0 : (double.tryParse(rawTonKho) ?? -1);

    if (ten.isEmpty || sdt.isEmpty) {
      showAppToast(
        context,
        'Vui lòng nhập tên đại lý và số điện thoại.',
        isError: true,
      );
      return;
    }

    if (tonKho < 0) {
      showAppToast(context, 'Tồn kho ký gửi không hợp lệ.', isError: true);
      return;
    }

    Navigator.pop(
      context,
      Dealer(
        id: widget.initial?.id ?? '',
        tenDaiLy: ten,
        soDienThoai: sdt,
        trangThaiSo: trangThai,
        tongTonKhoNguyenKg: tonKho,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.viewInsetsOf(context).bottom;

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
            padding: const EdgeInsets.fromLTRB(
              20,
              10,
              20,
              20,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 36,
                    height: 4,
                    margin: const EdgeInsets.only(
                      bottom: 14,
                    ),
                    decoration: BoxDecoration(
                      color: graphite,
                      borderRadius: BorderRadius.circular(6),
                    ),
                  ),
                ),

                Row(
                  children: [
                    Expanded(
                      child: Text(
                        isEditing ? 'Cập nhật đại lý' : 'Thêm đại lý',
                        style: const TextStyle(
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

                Text(
                  isEditing
                      ? 'Cập nhật thông tin liên hệ và trạng thái hợp tác.'
                      : 'Ghi nhận thông tin liên hệ và trạng thái hợp tác.',
                  style: const TextStyle(
                    color: muted,
                    fontSize: 10,
                  ),
                ),

                const SizedBox(height: 20),

                _label('Tên đại lý *'),

                TextField(
                  controller: tenController,
                  autofocus: true,
                  autocorrect: false,
                  smartDashesType: SmartDashesType.disabled,
                  smartQuotesType: SmartQuotesType.disabled,
                  decoration: _dec(
                    'Ví dụ: Đại lý Minh Phát',
                  ),
                ),

                const SizedBox(height: 14),

                _label('Số điện thoại *'),

                TextField(
                  controller: sdtController,
                  keyboardType: TextInputType.phone,
                  decoration: _dec(
                    'Ví dụ: 0903 456 789',
                  ),
                ),

                const SizedBox(height: 14),

                _label('Tồn kho ký gửi hiện có (kg)'),

                TextField(
                  controller: tonKhoController,
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                  inputFormatters: [
                    FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]')),
                  ],
                  decoration: _dec(
                    'Ví dụ: 1500 (để trống nếu chưa có)',
                    suffix: 'kg',
                  ),
                ),

                const SizedBox(height: 14),

                _label('Trạng thái'),
DropdownButtonFormField<String>(
  initialValue: trangThai,
                  decoration: _dec(''),
                  items: trangThaiOptions
                      .map(
                        (s) => DropdownMenuItem<String>(
                          value: s,
                          child: Text(s),
                        ),
                      )
                      .toList(),
                  onChanged: (v) {
                    if (v != null) {
                      setState(() {
                        trangThai = v;
                      });
                    }
                  },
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
                    child: Text(
                      isEditing ? 'Cập nhật đại lý' : 'Lưu đại lý',
                    ),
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

  InputDecoration _dec(String hint, {String? suffix}) {
    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(
        color: muted,
        fontSize: 11,
      ),
      suffixText: suffix,
      suffixStyle: const TextStyle(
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
