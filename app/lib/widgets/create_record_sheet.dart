import 'package:flutter/material.dart';

import '../data/destinations.dart';
import '../models/farm_record.dart';
import '../theme/app_theme.dart';

class CreateRecordSheet extends StatefulWidget {
  const CreateRecordSheet({
    super.key,
    required this.initialRecord,
    required this.pageTitle,
    required this.pageIndex,
  });

  final FarmRecord? initialRecord;
  final String pageTitle;
  final int pageIndex;

  @override
  State<CreateRecordSheet> createState() => _CreateRecordSheetState();
}

class _CreateRecordSheetState extends State<CreateRecordSheet> {
  late int selectedMonth = widget.initialRecord?.month ?? DateTime.now().month;
  late final titleController =
      TextEditingController(text: widget.initialRecord?.title);
  late final detailController =
      TextEditingController(text: widget.initialRecord?.subtitle);
  late final valueController =
      TextEditingController(text: widget.initialRecord?.value);
  late final statusController =
      TextEditingController(text: widget.initialRecord?.status ?? 'Mới ghi');
  late final yearController = TextEditingController(
    text: '${widget.initialRecord?.year ?? DateTime.now().year}',
  );

  @override
  void dispose() {
    titleController.dispose();
    detailController.dispose();
    valueController.dispose();
    statusController.dispose();
    yearController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;
    final isEditing = widget.initialRecord != null;
    return Padding(
      padding: EdgeInsets.only(bottom: bottomInset),
      child: Container(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(context).height * .85,
        ),
        decoration: const BoxDecoration(
          color: surfaceLift,
          border: Border(top: BorderSide(color: graphite)),
          borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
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
                    width: 35,
                    height: 4,
                    decoration: BoxDecoration(
                      color: graphite,
                      borderRadius: BorderRadius.circular(6),
                    ),
                  ),
                ),
                const SizedBox(height: 17),
                Text(
                  '${isEditing ? 'Sửa' : 'Ghi'} ${widget.pageTitle.toLowerCase()}',
                  style: const TextStyle(
                    color: forest,
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 5),
                const Text(
                  'Bản ghi hiện chỉ lưu trong phiên app, chưa đồng bộ máy chủ.',
                  style: TextStyle(color: muted, fontSize: 10),
                ),
                const SizedBox(height: 17),
                TextField(
                  controller: titleController,
                  autofocus: !isEditing,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: InputDecoration(
                    labelText: 'Tên ${widget.pageTitle.toLowerCase()}',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(6),
                    ),
                  ),
                ),
                const SizedBox(height: 11),
                TextField(
                  controller: detailController,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: InputDecoration(
                    labelText: 'Ghi chú / thông tin liên quan',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(6),
                    ),
                  ),
                ),
                const SizedBox(height: 11),
                TextField(
                  controller: valueController,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: InputDecoration(
                    labelText: 'Số liệu hiển thị (kg / đồng / trạng thái)',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(6),
                    ),
                  ),
                ),
                const SizedBox(height: 11),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: statusController,
                        decoration: InputDecoration(
                          labelText: 'Trạng thái',
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(6),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    SizedBox(
                      width: 105,
                      child: TextField(
                        controller: yearController,
                        keyboardType: TextInputType.number,
                        decoration: InputDecoration(
                          labelText: 'Năm',
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(6),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 11),
                DropdownButtonFormField<int>(
                  initialValue: selectedMonth,
                  decoration:
                      const InputDecoration(labelText: 'Tháng ghi nhận'),
                  items: List.generate(
                    12,
                    (index) => DropdownMenuItem(
                      value: index + 1,
                      child: Text('Tháng ${index + 1}'),
                    ),
                  ),
                  onChanged: (month) {
                    if (month != null) setState(() => selectedMonth = month);
                  },
                ),
                const SizedBox(height: 17),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: _save,
                    style: FilledButton.styleFrom(
                      backgroundColor: forest,
                      foregroundColor: surfaceLift,
                      side: const BorderSide(color: graphite),
                      padding: const EdgeInsets.symmetric(vertical: 13),
                    ),
                    child: Text(isEditing ? 'Lưu thay đổi' : 'Lưu bản ghi'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _save() {
    final title = titleController.text.trim();
    final year = int.tryParse(yearController.text.trim());
    if (title.isEmpty || year == null || year < 1 || year > 9999) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Nhập tên bản ghi và năm hợp lệ (1–9999).'),
        ),
      );
      return;
    }
    final base = widget.initialRecord;
    final metricText = valueController.text.replaceAll('.', '').replaceAll(
          RegExp(r'[^0-9-]'),
          '',
        );
    Navigator.pop(
      context,
      FarmRecord(
        title: title,
        subtitle: detailController.text.trim().isEmpty
            ? 'Không có ghi chú'
            : detailController.text.trim(),
        status: statusController.text.trim().isEmpty
            ? 'Mới ghi'
            : statusController.text.trim(),
        value: valueController.text.trim().isEmpty
            ? '—'
            : valueController.text.trim(),
        icon: base?.icon ?? _iconForPage(widget.pageIndex),
        tone: base?.tone ?? irisGlow,
        year: year,
        month: selectedMonth,
        statistic: double.tryParse(metricText),
      ),
    );
  }

  IconData _iconForPage(int pageIndex) => destinations[pageIndex].selectedIcon;
}

