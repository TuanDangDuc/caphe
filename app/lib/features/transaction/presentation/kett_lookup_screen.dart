import 'package:flutter/material.dart';
import '../../../data/kett_table.dart';
import '../../../theme/app_theme.dart';

class KettLookupScreen extends StatefulWidget {
  const KettLookupScreen({super.key, required this.isWide});
  final bool isWide;

  @override
  State<KettLookupScreen> createState() => _KettLookupScreenState();
}

class _KettLookupScreenState extends State<KettLookupScreen> {
  final doAmController = TextEditingController(text: '18.0');
  double? _deduction;
  String? _errorMsg;

  @override
  void initState() {
    super.initState();
    _lookup();
  }

  void _lookup() {
    final val = double.tryParse(doAmController.text.trim().replaceAll(',', '.'));
    if (val == null) {
      setState(() {
        _deduction = null;
        _errorMsg = 'Nhập độ ẩm hợp lệ (ví dụ: 18.5)';
      });
      return;
    }
    final result = kettIIDeduction(val);
    setState(() {
      _deduction = result;
      _errorMsg = result == null ? 'Độ ẩm ngoài phạm vi bảng tra (13.0% – 22.9%)' : null;
    });
  }

  @override
  void dispose() {
    doAmController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.isWide ? 32.0 : 18.0;
    return Scaffold(
      backgroundColor: const Color(0xFFF5F4EF),
      body: ListView(
        padding: EdgeInsets.fromLTRB(p, 24, p, 30),
        children: [
          if (widget.isWide) ...[
            const Text('THIẾT LẬP',
                style: TextStyle(color: muted, fontSize: 9, fontWeight: FontWeight.w700, letterSpacing: 1.1)),
            const SizedBox(height: 6),
            const Text('Bảng Barem Kett II',
                style: TextStyle(color: forest, fontSize: 24, fontWeight: FontWeight.w800)),
            const SizedBox(height: 4),
            const Text('Tra cứu nhanh tỷ lệ trừ chuẩn theo độ ẩm đo được của máy Kett II.',
                style: TextStyle(color: muted, fontSize: 11)),
            const SizedBox(height: 24),
          ],
          // Quick lookup card
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: surfaceLift,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: graphite),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('TRA CỨU NHANH ĐỘ ẨM',
                    style: TextStyle(color: muted, fontSize: 9, fontWeight: FontWeight.w700, letterSpacing: 1)),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: doAmController,
                        keyboardType: const TextInputType.numberWithOptions(decimal: true),
                        onChanged: (_) => _lookup(),
                        onSubmitted: (_) => _lookup(),
                        decoration: InputDecoration(
                          labelText: 'Độ ẩm đo được (%)',
                          hintText: '18.0',
                          filled: true,
                          fillColor: const Color(0xFFF5F4EF),
                          contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: graphite)),
                          enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: graphite)),
                          focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: irisGlow)),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    FilledButton.icon(
                      onPressed: _lookup,
                      icon: const Icon(Icons.search_rounded, size: 18),
                      label: const Text('Tra cứu'),
                      style: FilledButton.styleFrom(
                        backgroundColor: forest,
                        foregroundColor: surfaceLift,
                        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
                      ),
                    ),
                  ],
                ),
                if (_deduction != null) ...[
                  const SizedBox(height: 14),
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: const Color(0xFFE8F5E9),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: forestLight.withValues(alpha: .5)),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.check_circle_rounded, color: statusGreen, size: 24),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Độ ẩm: ${doAmController.text.trim()}%',
                                  style: const TextStyle(color: ink, fontSize: 12, fontWeight: FontWeight.w600)),
                              const SizedBox(height: 2),
                              Text('Tỷ lệ trừ lùi tiêu chuẩn: −${_deduction!.toStringAsFixed(2)}%',
                                  style: const TextStyle(color: statusGreen, fontSize: 15, fontWeight: FontWeight.w800)),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ] else if (_errorMsg != null) ...[
                  const SizedBox(height: 14),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: statusRed.withValues(alpha: .08),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: statusRed.withValues(alpha: .3)),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.info_outline_rounded, color: statusRed, size: 18),
                        const SizedBox(width: 8),
                        Text(_errorMsg!, style: const TextStyle(color: statusRed, fontSize: 11)),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 16),
          // Complete Barem Matrix Table
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: surfaceLift,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: graphite),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('MA TRẬN TRA CỨU BAREM KETT II ĐẦY ĐỦ',
                    style: TextStyle(color: muted, fontSize: 9, fontWeight: FontWeight.w700, letterSpacing: 1)),
                const SizedBox(height: 4),
                const Text('Hàng ngang: độ ẩm nguyên (13% - 22%). Cột dọc: số lẻ từ ,0 đến ,9',
                    style: TextStyle(color: muted, fontSize: 10)),
                const SizedBox(height: 14),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: DataTable(
                    headingRowColor: WidgetStatePropertyAll(forestLight.withValues(alpha: .35)),
                    columnSpacing: 14,
                    dataRowMinHeight: 34,
                    dataRowMaxHeight: 34,
                    headingTextStyle: const TextStyle(color: ink, fontSize: 11, fontWeight: FontWeight.w700),
                    dataTextStyle: const TextStyle(color: ink, fontSize: 10),
                    columns: const [
                      DataColumn(label: Text('Độ ẩm')),
                      DataColumn(label: Text(',0')),
                      DataColumn(label: Text(',1')),
                      DataColumn(label: Text(',2')),
                      DataColumn(label: Text(',3')),
                      DataColumn(label: Text(',4')),
                      DataColumn(label: Text(',5')),
                      DataColumn(label: Text(',6')),
                      DataColumn(label: Text(',7')),
                      DataColumn(label: Text(',8')),
                      DataColumn(label: Text(',9')),
                    ],
                    rows: kettIITable.entries.map((entry) {
                      final isSelectedRow =
                          entry.key.toString() == doAmController.text.trim().split('.').first;
                      return DataRow(
                        color: WidgetStatePropertyAll(
                          isSelectedRow ? forestLight.withValues(alpha: .2) : Colors.transparent,
                        ),
                        cells: [
                          DataCell(Text('${entry.key}%',
                              style: TextStyle(
                                fontWeight: FontWeight.w700,
                                color: isSelectedRow ? forest : ink,
                              ))),
                          ...entry.value.map(
                            (v) => DataCell(Text(
                              v != null ? v.toStringAsFixed(2) : '—',
                              style: TextStyle(
                                color: v != null ? ink : muted,
                                fontWeight: isSelectedRow ? FontWeight.w600 : FontWeight.w400,
                              ),
                            )),
                          ),
                        ],
                      );
                    }).toList(),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}


