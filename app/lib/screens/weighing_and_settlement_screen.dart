import 'package:flutter/material.dart';

import '../data/kett_table.dart';
import '../models/price_closure.dart';
import '../models/virtual_consignment.dart';
import '../theme/app_theme.dart';
import '../ui/widgets/price_board.dart';
import '../utils/formatters.dart';

class WeighingAndSettlementScreen extends StatefulWidget {
  const WeighingAndSettlementScreen({
    super.key,
    required this.isWide,
    required this.consignments,
    required this.initialConsignmentId,
    required this.advanceBalances,
    required this.onSaveConsignment,
    required this.onFinalize,
  });

  final bool isWide;
  final List<VirtualConsignment> consignments;
  final String? initialConsignmentId;
  final Map<String, double> advanceBalances;
  final ValueChanged<VirtualConsignment> onSaveConsignment;
  final ValueChanged<PriceClosure> onFinalize;

  @override
  State<WeighingAndSettlementScreen> createState() =>
      _WeighingAndSettlementScreenState();
}

class _WeighingAndSettlementScreenState
    extends State<WeighingAndSettlementScreen> {
  final grossController = TextEditingController();
  final tareController = TextEditingController(text: '0');
  final moistureController = TextEditingController(text: '18.0');
  final priceController = TextEditingController();
  final advanceController = TextEditingController(text: '0');
  final dealerController = TextEditingController();
  final cropYearController =
      TextEditingController(text: '${DateTime.now().year}');
  final noteController = TextEditingController();
  final closeWeightController = TextEditingController();
  bool subtractTare = false;
  String? selectedConsignmentId;
  bool showTable = false;

  @override
  void initState() {
    super.initState();
    selectedConsignmentId = widget.initialConsignmentId;
  }

  @override
  void dispose() {
    grossController.dispose();
    tareController.dispose();
    moistureController.dispose();
    priceController.dispose();
    advanceController.dispose();
    dealerController.dispose();
    cropYearController.dispose();
    noteController.dispose();
    closeWeightController.dispose();
    super.dispose();
  }

  double? _number(TextEditingController controller) {
    final cleaned = controller.text
        .trim()
        .replaceAll(' ', '')
        .replaceAll(',', '.')
        .replaceAll(RegExp(r'[^0-9.\-]'), '');
    return double.tryParse(cleaned);
  }

  double get gross => _number(grossController) ?? 0;
  double get tare => subtractTare ? (_number(tareController) ?? 0) : 0;
  double get netWeight => (gross - tare).clamp(0, double.infinity).toDouble();
  double get moisture => _number(moistureController) ?? -1;
  double? get deduction => kettIIDeduction(moisture);
  double get standardizedWeight =>
      deduction == null ? 0 : netWeight * (1 - deduction! / 100);
  double get price => _number(priceController) ?? 0;
  double get advance => _number(advanceController) ?? 0;
  double get outstandingAdvance {
    final dealer = selectedConsignment?.dealer;
    return dealer == null ? 0 : widget.advanceBalances[dealer] ?? 0;
  }

  VirtualConsignment? get selectedConsignment {
    for (final item in widget.consignments) {
      if (item.id == selectedConsignmentId) return item;
    }
    return widget.consignments.isEmpty ? null : widget.consignments.first;
  }

  @override
  Widget build(BuildContext context) {
    final padding = widget.isWide ? 32.0 : 18.0;
    final bar = deduction;
    return ListView(
      padding: EdgeInsets.fromLTRB(padding, 22, padding, 36),
      children: [
        const Text(
          'GIAO DỊCH · CÂN, KÝ GỬI VÀ CHỐT GIÁ',
          style: TextStyle(
            color: muted,
            fontSize: 9,
            fontWeight: FontWeight.w700,
            letterSpacing: 1.1,
          ),
        ),
        const SizedBox(height: 6),
        const Text(
          'Công cụ tính quy chuẩn',
          style: TextStyle(
            color: forest,
            fontSize: 24,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 5),
        const Text(
          'Cân tịnh → tra Barem Kett II → ký gửi ảo → mô phỏng hoặc chốt giá thật.',
          style: TextStyle(color: muted, fontSize: 11),
        ),
        const SizedBox(height: 18),
        _calculatorCard(
          title: '01 · Khối lượng & quy chuẩn Kett II',
          children: [
            _responsiveFields([
              _input(
                grossController,
                'Tổng khối lượng cân (kg)',
                onChanged: (_) => setState(() {}),
              ),
              _input(
                moistureController,
                'Độ ẩm đo được (%)',
                onChanged: (_) => setState(() {}),
              ),
            ]),
            Material(
              color: surfaceLift,
              child: SwitchListTile(
                contentPadding: EdgeInsets.zero,
                value: subtractTare,
                activeThumbColor: forest,
                title: const Text('Trừ bì trước khi tra Barem'),
                subtitle:
                    const Text('Tắt nếu khối lượng cân đã là khối lượng tịnh.'),
                onChanged: (enabled) => setState(() => subtractTare = enabled),
              ),
            ),
            if (subtractTare)
              _input(
                tareController,
                'Tổng bì cần trừ (kg)',
                onChanged: (_) => setState(() {}),
              ),
            const SizedBox(height: 10),
            _calculationResult(
              'KẾT QUẢ CÂN',
              [
                ('Khối lượng tịnh', '${netWeight.toStringAsFixed(2)} kg'),
                (
                  'Barem Kett II',
                  bar == null
                      ? 'Ngoài phạm vi bảng'
                      : 'Trừ ${bar.toStringAsFixed(2)}%',
                ),
                (
                  'Khối lượng thực chuẩn',
                  bar == null
                      ? '—'
                      : '${standardizedWeight.toStringAsFixed(2)} kg',
                ),
              ],
            ),
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton.icon(
                onPressed: () => setState(() => showTable = !showTable),
                icon: Icon(showTable ? Icons.expand_less : Icons.table_chart),
                label: Text(
                  showTable
                      ? 'Ẩn bảng Barem Kett II'
                      : 'Tra bảng Barem Kett II',
                ),
              ),
            ),
            if (showTable) _kettTable(),
          ],
        ),
        const SizedBox(height: 14),
        _calculatorCard(
          title: '02 · Tạo phiếu ký gửi ảo',
          children: [
            _responsiveFields([
              _input(
                dealerController,
                'Đại lý nhận ký gửi',
                keyboardType: TextInputType.text,
                onChanged: (_) => setState(() {}),
              ),
              _input(
                cropYearController,
                'Năm bắt đầu vụ mùa',
                keyboardType: TextInputType.number,
                onChanged: (_) => setState(() {}),
              ),
              _input(noteController, 'Ghi chú'),
            ]),
            const SizedBox(height: 10),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: _canCreateConsignment ? _createConsignment : null,
                icon: const Icon(Icons.inventory_2_outlined),
                label: const Text('Ghi vào tồn kho ký gửi ảo'),
              ),
            ),
            if (widget.consignments.isNotEmpty) ...[
              const SizedBox(height: 12),
              const Text(
                'TỒN KHO KÝ GỬI ẢO',
                style: TextStyle(
                  color: muted,
                  fontSize: 9,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1,
                ),
              ),
              const SizedBox(height: 6),
              for (final item in widget.consignments)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Row(
                    children: [
                      const Icon(Icons.inventory_2_outlined, color: forest),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('${item.dealer} · ${item.id}'),
                            Text(
                              'Vụ ${item.cropYear}–${item.cropYear + 1} · ${item.note}',
                              style:
                                  const TextStyle(color: muted, fontSize: 10),
                            ),
                          ],
                        ),
                      ),
                      Text('${item.weightKg.toStringAsFixed(2)} kg'),
                    ],
                  ),
                ),
            ],
          ],
        ),
        const SizedBox(height: 14),
        _calculatorCard(
          title: '03 · Mô phỏng / chốt giá',
          children: [
            PriceBoard(
              title: 'Giá tham khảo',
              showOpenAll: true,
              onPickPrice: (price) {
                setState(() {
                  priceController.text = price.round().toString();
                });
              },
            ),
            const SizedBox(height: 12),
            if (widget.consignments.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 8),
                child: Text(
                  'Tạo phiếu ký gửi ảo trước để bắt đầu mô phỏng hoặc chốt giá.',
                  style: TextStyle(color: muted, fontSize: 11),
                ),
              )
            else ...[
              DropdownButtonFormField<String>(
                isExpanded: true,
                initialValue: selectedConsignment?.id,
                decoration:
                    const InputDecoration(labelText: 'Chọn tồn kho ký gửi'),
                items: widget.consignments
                    .map((item) => DropdownMenuItem(value: item.id,
                          child: Text(
                            '${item.dealer} · ${item.weightKg.toStringAsFixed(2)} kg',
                            overflow: TextOverflow.ellipsis,
                          ),
                        ))
                    .toList(),
                onChanged: (id) => setState(() {
                  selectedConsignmentId = id;
                  final item = selectedConsignment;
                  closeWeightController.text =
                      item?.weightKg.toStringAsFixed(2) ?? '';
                  advanceController.text = item == null
                      ? '0'
                      : '${widget.advanceBalances[item.dealer] ?? 0}';
                }),
              ),
              const SizedBox(height: 10),
              _responsiveFields([
                _input(
                  closeWeightController,
                  'Khối lượng chốt (kg)',
                  onChanged: (_) => setState(() {}),
                ),
                _input(
                  priceController,
                  'Giá đại lý thỏa thuận (đ/kg)',
                  onChanged: (_) => setState(() {}),
                ),
                _input(
                  advanceController,
                  'Khoản ứng khấu trừ (đ)',
                  onChanged: (_) => setState(() {}),
                ),
              ]),
              const SizedBox(height: 10),
              _calculationResult('CHI TIẾT THANH TOÁN', [
                (
                  'Khoản ứng còn lại',
                  '${formatCurrency(outstandingAdvance)} đ',
                ),
                (
                  'Thành tiền giao dịch',
                  '${formatCurrency(_closeAmount)} đ',
                ),
                ('Trừ khoản ứng', '${formatCurrency(advance)} đ'),
                (
                  'Còn phải thanh toán',
                  '${formatCurrency(_closeAmount - advance)} đ',
                ),
                if (selectedConsignment != null)
                  (
                    'Tồn còn lại sau chốt',
                    '${(selectedConsignment!.weightKg - _closeWeight).toStringAsFixed(2)} kg',
                  ),
              ]),
              const SizedBox(height: 10),
              Wrap(
                spacing: 10,
                runSpacing: 8,
                children: [
                  OutlinedButton.icon(
                    onPressed: _canClose ? _simulateClose : null,
                    icon: const Icon(Icons.preview_outlined),
                    label: const Text('Chốt giá ảo'),
                  ),
                  FilledButton.icon(
                    onPressed: _canClose ? _finalizeClose : null,
                    icon: const Icon(Icons.check_circle_outline),
                    label: const Text('Chốt giá thật'),
                    style: FilledButton.styleFrom(
                      backgroundColor: forest,
                      foregroundColor: surfaceLift,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              const Text(
                'Chốt thử không thay đổi tồn kho. Chốt thật sẽ trừ khối lượng khỏi tồn kho ảo và ghi phiếu chốt trong phiên app.',
                style: TextStyle(color: muted, fontSize: 10),
              ),
            ],
          ],
        ),
      ],
    );
  }

  bool get _canCreateConsignment =>
      gross > 0 &&
      deduction != null &&
      standardizedWeight > 0 &&
      dealerController.text.trim().isNotEmpty &&
      (int.tryParse(cropYearController.text.trim()) ?? 0) > 0 &&
      (int.tryParse(cropYearController.text.trim()) ?? 10000) <= 9999;

  double get _closeWeight => _number(closeWeightController) ?? 0;
  double get _closeAmount => _closeWeight * price;

  bool get _canClose {
    final item = selectedConsignment;
    return item != null &&
        _closeWeight > 0 &&
        _closeWeight <= item.weightKg &&
        price > 0 &&
        advance >= 0 &&
        advance <= outstandingAdvance;
  }

  Widget _input(
    TextEditingController controller,
    String label, {
    TextInputType? keyboardType,
    ValueChanged<String>? onChanged,
  }) =>
      TextField(
        controller: controller,
        keyboardType: keyboardType ??
            const TextInputType.numberWithOptions(decimal: true),
        onChanged: onChanged,
        decoration: InputDecoration(
          labelText: label,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
        ),
      );

  Widget _responsiveFields(List<Widget> fields) {
    if (!widget.isWide) {
      return Column(
        children: [
          for (var index = 0; index < fields.length; index++) ...[
            fields[index],
            if (index < fields.length - 1) const SizedBox(height: 10),
          ],
        ],
      );
    }
    return Wrap(
      spacing: 12,
      runSpacing: 10,
      children:
          fields.map((field) => SizedBox(width: 260, child: field)).toList(),
    );
  }

  Widget _calculatorCard({
    required String title,
    required List<Widget> children,
  }) =>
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
            Text(
              title,
              style: const TextStyle(
                color: ink,
                fontSize: 13,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 13),
            ...children,
          ],
        ),
      );

  Widget _calculationResult(
    String heading,
    List<(String, String)> rows,
  ) =>
      Container(
        padding: const EdgeInsets.all(13),
        decoration: BoxDecoration(
          color: canvas,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Column(
          children: [
            Align(
              alignment: Alignment.centerLeft,
              child: Text(
                heading,
                style: const TextStyle(
                  color: forest,
                  fontSize: 9,
                  fontWeight: FontWeight.w700,
                  letterSpacing: .8,
                ),
              ),
            ),
            const SizedBox(height: 4),
            for (final row in rows)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        row.$1,
                        style: const TextStyle(color: muted, fontSize: 11),
                      ),
                    ),
                    Text(
                      row.$2,
                      style: const TextStyle(
                        color: ink,
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      );

  Widget _kettTable() => SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: DataTable(
          headingRowColor:
              WidgetStatePropertyAll(forestLight.withValues(alpha: .35)),
          columns: [
            const DataColumn(label: Text('Ẩm')),
            for (var tenth = 0; tenth <= 9; tenth++)
              DataColumn(label: Text(',$tenth')),
          ],
          rows: kettIITable.entries
              .map(
                (entry) => DataRow(
                  cells: [
                    DataCell(Text('${entry.key}')),
                    for (final value in entry.value)
                      DataCell(Text(value?.toStringAsFixed(2) ?? '—')),
                  ],
                ),
              )
              .toList(),
        ),
      );

  void _createConsignment() {
    final year = int.tryParse(cropYearController.text.trim());
    if (!_canCreateConsignment || year == null) return;
    final id = 'KV-${DateTime.now().microsecondsSinceEpoch % 1000000}';
    widget.onSaveConsignment(
      VirtualConsignment(
        id: id,
        dealer: dealerController.text.trim(),
        cropYear: year,
        weightKg: standardizedWeight,
        note: noteController.text.trim().isEmpty
            ? 'Ẩm ${moisture.toStringAsFixed(1)}% · Kett trừ ${deduction!.toStringAsFixed(2)}%'
            : noteController.text.trim(),
      ),
    );
    setState(() {
      selectedConsignmentId = id;
      closeWeightController.text = standardizedWeight.toStringAsFixed(2);
      advanceController.text =
          '${widget.advanceBalances[dealerController.text.trim()] ?? 0}';
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Đã ghi ký gửi ảo $id vào tồn kho phiên này.')),
    );
  }

  void _simulateClose() {
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Kết quả chốt giá ảo'),
        content: Text(
          'Khối lượng: ${_closeWeight.toStringAsFixed(2)} kg\n'
          'Giá thỏa thuận: ${formatCurrency(price)} đ/kg\n'
          'Thành tiền: ${formatCurrency(_closeAmount)} đ\n'
          'Trừ khoản ứng: ${formatCurrency(advance)} đ\n'
          'Còn thanh toán: ${formatCurrency(_closeAmount - advance)} đ\n\n'
          'Đây là mô phỏng, tồn kho chưa thay đổi.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Đóng'),
          ),
        ],
      ),
    );
  }

  Future<void> _finalizeClose() async {
    final item = selectedConsignment;
    if (item == null || !_canClose) return;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Xác nhận chốt giá thật?'),
        content: Text(
          'Thao tác sẽ trừ ${_closeWeight.toStringAsFixed(2)} kg khỏi tồn kho ảo '
          '${item.id} và ghi phiếu chốt trong phiên app.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Kiểm tra lại'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Xác nhận chốt'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    widget.onFinalize(
      PriceClosure(
        consignmentId: item.id,
        cropYear: item.cropYear,
        month: DateTime.now().month,
        weightKg: _closeWeight,
        total: _closeAmount,
        advance: advance,
      ),
    );
    setState(() {
      final remaining = item.weightKg - _closeWeight;
      if (remaining <= 0.01) {
        selectedConsignmentId = null;
        closeWeightController.clear();
      } else {
        closeWeightController.text = remaining.toStringAsFixed(2);
      }
    });
  }
}



