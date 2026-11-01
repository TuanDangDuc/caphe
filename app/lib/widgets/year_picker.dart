import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

class CropYearPicker extends StatelessWidget {
  const CropYearPicker({
    super.key,
    required this.selectedYear,
    required this.availableYears,
    required this.onChanged,
    required this.onAddYear,
  });

  final int selectedYear;
  final List<int> availableYears;
  final ValueChanged<int> onChanged;
  final VoidCallback onAddYear;

  @override
  Widget build(BuildContext context) {
    final years = {...availableYears, selectedYear}.toList()
      ..sort((a, b) => b.compareTo(a));
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        DropdownButton<int>(
          value: selectedYear,
          dropdownColor: surfaceLift,
          underline: const SizedBox.shrink(),
          items: years
              .map((year) => DropdownMenuItem(
                    value: year,
                    child: Text('Vụ mùa $year–${year + 1}'),
                  ))
              .toList(),
          onChanged: (year) {
            if (year != null) onChanged(year);
          },
        ),
        IconButton(
          tooltip: 'Thêm năm vụ mùa',
          onPressed: onAddYear,
          icon: const Icon(Icons.add_circle_outline_rounded),
        ),
      ],
    );
  }
}

class CropYearDialog extends StatefulWidget {
  const CropYearDialog({super.key, required this.initialYear});

  final int initialYear;

  @override
  State<CropYearDialog> createState() => _CropYearDialogState();
}

class _CropYearDialogState extends State<CropYearDialog> {
  late final controller = TextEditingController(text: '${widget.initialYear}');

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  void submit() => Navigator.pop(context, int.tryParse(controller.text.trim()));

  @override
  Widget build(BuildContext context) => AlertDialog(
        title: const Text('Chọn năm vụ mùa'),
        content: TextField(
          controller: controller,
          autofocus: true,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(
            labelText: 'Năm bắt đầu vụ mùa',
            hintText: 'Ví dụ: 2032',
          ),
          onSubmitted: (_) => submit(),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Hủy'),
          ),
          FilledButton(
            onPressed: submit,
            child: const Text('Chọn năm'),
          ),
        ],
      );
}

