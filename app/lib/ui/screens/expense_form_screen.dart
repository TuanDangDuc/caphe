import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../data/app_scope.dart';
import '../../data/app_store.dart';
import '../../theme/app_theme.dart';
import '../../utils/money.dart';
import '../widgets/ui_kit.dart';

class _DeleteRow extends StatelessWidget {
  const _DeleteRow({
    required this.label,
    required this.value,
    this.strong = false,
  });

  final String label;
  final String value;
  final bool strong;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: const TextStyle(fontSize: 11, color: muted),
            ),
          ),
          const SizedBox(width: 10),
          Text(
            value,
            style: TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w700,
              color: strong ? clayDeep : ink,
            ),
          ),
        ],
      ),
    );
  }
}

class ExpenseFormScreen extends StatefulWidget {
  const ExpenseFormScreen({super.key, this.existing});

  final KhoanChi? existing;

  @override
  State<ExpenseFormScreen> createState() => _ExpenseFormScreenState();
}

class _ExpenseFormScreenState extends State<ExpenseFormScreen> {
  late String garden;
  late String category;
  late String stage;
  late String unit;
  late DateTime date;
  late final TextEditingController quantity;
  late final TextEditingController price;
  late final TextEditingController note;

  static const _units = [
    'kg',
    'lít',
    'công',
    'bao',
    'chuyến',
    'tháng',
    'lần',
    'kWh'
  ];

  bool get _editing => widget.existing != null;

  @override
  void initState() {
    super.initState();
    final initial = widget.existing;
    garden = initial?.khuVuon ?? gardenName;
    category = initial?.loai ?? expenseCategories.first;
    stage = initial?.giaiDoan ?? AppScope.read(context).currentStage;
    unit = initial?.donVi ?? 'kg';
    date = initial?.ngay ?? DateTime.now();
    quantity = TextEditingController(
      text: initial == null ? '' : formatKg(initial.soLuong),
    );
    price = TextEditingController(
      text: initial == null ? '' : formatVnd(initial.donGia),
    );
    note = TextEditingController(text: initial?.ghiChu ?? '');
  }

  @override
  void dispose() {
    quantity.dispose();
    price.dispose();
    note.dispose();
    super.dispose();
  }

  double _parse(String value) {
    final cleaned = value.replaceAll('.', '').replaceAll(',', '.').trim();
    return double.tryParse(cleaned) ?? 0;
  }

  double get _total => _parse(quantity.text) * _parse(price.text);

  Future<void> _save() async {
    final store = AppScope.read(context);
    final soLuong = _parse(quantity.text);
    final donGia = _parse(price.text);
    if (soLuong <= 0 || donGia <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('Vui lòng nhập số lượng và đơn giá lớn hơn 0.')),
      );
      return;
    }
    final entry = KhoanChi(
      id: widget.existing?.id ?? store.generateId('cp'),
      vuId: store.seasonId,
      khuVuon: garden,
      loai: category,
      giaiDoan: stage,
      ngay: date,
      soLuong: soLuong,
      donGia: donGia,
      donVi: unit,
      ghiChu: note.text.trim(),
    );
    if (_editing) {
      store.updateExpense(entry);
    } else {
      store.addExpense(entry);
    }
    if (!mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    Navigator.of(context).pop();
    messenger.showSnackBar(
      SnackBar(
        content:
            Text(_editing ? 'Đã cập nhật khoản chi.' : 'Đã thêm khoản chi.'),
      ),
    );
  }

  Future<void> _delete() async {
    final store = AppScope.read(context);
    final entry = widget.existing!;
    final seasonExpenses = store.expensesFor(store.seasonId);
    final categoryTotal = seasonExpenses
        .where((e) => e.loai == entry.loai)
        .fold<double>(0, (sum, e) => sum + e.soTien);
    final stageTotal = seasonExpenses
        .where((e) => e.giaiDoan == entry.giaiDoan)
        .fold<double>(0, (sum, e) => sum + e.soTien);
    final seasonTotal = store.expenseTotal();
    final confirmed = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: surfaceLift,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (context) => SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 10, 20, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 36,
                  height: 4,
                  decoration: BoxDecoration(
                    color: hairline,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ),
              const SizedBox(height: 18),
              Text(
                'Xóa khoản ${entry.loai.toLowerCase()} này?',
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  color: ink,
                  letterSpacing: -0.3,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Khoản ${formatDong(entry.soTien)} ngày ${formatDate(entry.ngay)} '
                'sẽ bị xóa khỏi giai đoạn ${entry.giaiDoan}. '
                'Thao tác này không thể hoàn tác.',
                style: const TextStyle(
                  fontSize: 11,
                  color: muted,
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 14),
              SurfaceCard(
                color: sandTint,
                borderColor: sandTint,
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                child: Column(
                  children: [
                    _DeleteRow(
                      label: 'Tổng ${entry.loai} sau xóa',
                      value: formatDong((categoryTotal - entry.soTien)
                          .clamp(0, double.infinity)),
                    ),
                    const Divider(height: 1),
                    _DeleteRow(
                      label: 'Chi phí ${entry.giaiDoan} sau xóa',
                      value: formatDong((stageTotal - entry.soTien)
                          .clamp(0, double.infinity)),
                    ),
                    const Divider(height: 1),
                    _DeleteRow(
                      label: 'Tổng cả vụ sau xóa',
                      value: formatDong((seasonTotal - entry.soTien)
                          .clamp(0, double.infinity)),
                      strong: true,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              PrimaryAction(
                label: 'Xóa vĩnh viễn khoản chi',
                icon: Icons.delete_outline_rounded,
                onPressed: () => Navigator.pop(context, true),
              ),
              const SizedBox(height: 8),
              GhostAction(
                label: 'Không xóa · Giữ bản ghi',
                onPressed: () => Navigator.pop(context, false),
              ),
            ],
          ),
        ),
      ),
    );
    if (confirmed != true || !mounted) return;
    store.removeExpense(entry.id);
    final messenger = ScaffoldMessenger.of(context);
    Navigator.of(context).pop();
    messenger.showSnackBar(
      const SnackBar(content: Text('Đã xóa khoản chi.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final store = AppScope.of(context);
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
          children: [
            PageHead(
              eyebrow: _editing ? 'Điều chỉnh sổ chi' : 'Ghi nhận sổ chi',
              title: _editing ? 'Sửa khoản chi' : 'Thêm khoản chi',
              subtitle: _editing
                  ? '${widget.existing!.id.toUpperCase()} · Bản ghi ngày ${formatDate(date)}'
                  : '${store.season.ten} · ${formatDate(date)}',
            ),
            const SizedBox(height: 10),
            SurfaceCard(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  PickerField(
                    label: 'Khu vườn',
                    value: garden,
                    options: [gardenName, store.season.khuVuon],
                    onChanged: (value) => setState(() => garden = value),
                  ),
                  const SizedBox(height: 12),
                  PickerField(
                    label: 'Hạng mục chi phí',
                    value: category,
                    options: expenseCategories,
                    onChanged: (value) => setState(() => category = value),
                  ),
                  const SizedBox(height: 12),
                  PickerField(
                    label: 'Giai đoạn sinh trưởng',
                    value: stage,
                    options: growthStages,
                    onChanged: (value) => setState(() => stage = value),
                  ),
                  const SizedBox(height: 12),
                  DateField(
                    label: 'Ngày ghi nhận',
                    value: date,
                    onChanged: (value) => setState(() => date = value),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            SurfaceCard(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: AppField(
                          label: 'Số lượng',
                          controller: quantity,
                          hint: '0',
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                          inputFormatters: [
                            FilteringTextInputFormatter.allow(
                              RegExp(r'[0-9.,]'),
                            ),
                          ],
                          onChanged: (_) => setState(() {}),
                        ),
                      ),
                      const SizedBox(width: 10),
                      SizedBox(
                        width: 108,
                        child: PickerField(
                          label: 'Đơn vị',
                          value: unit,
                          options: _units,
                          onChanged: (value) => setState(() => unit = value),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  AppField(
                    label: 'Đơn giá (đồng / $unit)',
                    controller: price,
                    hint: '0',
                    keyboardType: TextInputType.number,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    onChanged: (_) => setState(() {}),
                  ),
                  const SizedBox(height: 12),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: sandTint,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Row(
                      children: [
                        const Text(
                          'Thành tiền',
                          style: TextStyle(fontSize: 11, color: muted),
                        ),
                        const Spacer(),
                        Text(
                          formatDong(_total),
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: clayDeep,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  AppField(
                    label: 'Ghi chú',
                    controller: note,
                    hint: 'Mô tả thêm về khoản chi...',
                    maxLines: 3,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            const InlineNote(
              text:
                  'Khoản chi lớn hơn 1.000.000 đ nên kèm hóa đơn hoặc ghi chú rõ để đối chiếu khi khép vụ.',
            ),
            const SizedBox(height: 16),
            PrimaryAction(
              label: _editing ? 'Lưu thay đổi' : 'Lưu khoản chi',
              onPressed: _save,
            ),
            if (_editing) ...[
              const SizedBox(height: 6),
              Center(
                child: TextButton(
                  onPressed: _delete,
                  style: TextButton.styleFrom(foregroundColor: statusRed),
                  child: const Text(
                    'Xóa khoản chi này',
                    style:
                        TextStyle(fontSize: 11.5, fontWeight: FontWeight.w600),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
