import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../data/app_scope.dart';
import '../../data/app_store.dart';
import '../../theme/app_theme.dart';
import '../../utils/money.dart';
import '../widgets/ui_kit.dart';

class _ModePill extends StatelessWidget {
  const _ModePill({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(8),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 8),
        decoration: BoxDecoration(
          color: selected ? surfaceLift : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
          boxShadow: selected
              ? const [
                  BoxShadow(
                    color: Color(0x14000000),
                    blurRadius: 4,
                    offset: Offset(0, 1),
                  ),
                ]
              : null,
        ),
        alignment: Alignment.center,
        child: Text(
          label,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 11.5,
            fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
            color: selected ? clayDeep : muted,
          ),
        ),
      ),
    );
  }
}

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

class _CategorySpec {
  const _CategorySpec({
    required this.units,
    required this.defaultUnit,
    required this.quantityLabel,
    required this.noteHint,
  });

  final List<String> units;
  final String defaultUnit;
  final String quantityLabel;
  final String noteHint;
}

const _defaultCategorySpec = _CategorySpec(
  units: ['món', 'cái', 'lần', 'kg', 'lít', 'công', 'bao', 'chuyến'],
  defaultUnit: 'món',
  quantityLabel: 'Số lượng',
  noteHint: 'Mô tả thêm về khoản chi...',
);

const Map<String, _CategorySpec> _categorySpecs = {
  'Phân bón': _CategorySpec(
    units: ['kg', 'bao', 'tạ', 'tấn', 'lít', 'gói'],
    defaultUnit: 'kg',
    quantityLabel: 'Số lượng phân bón',
    noteHint: 'VD: NPK 16-16-8, phân lân, phân chuồng, vi lượng...',
  ),
  'Phun thuốc': _CategorySpec(
    units: ['chai', 'lít', 'gói', 'bình', 'phi', 'kg', 'lần'],
    defaultUnit: 'chai',
    quantityLabel: 'Số lượng thuốc',
    noteHint: 'VD: Thuốc trừ nấm hồng, rệp sáp, sâu đục thân...',
  ),
  'Tưới nước': _CategorySpec(
    units: ['kWh', 'giờ', 'lít dầu', 'ca', 'đợt', 'lần'],
    defaultUnit: 'kWh',
    quantityLabel: 'Số lượng tưới',
    noteHint: 'VD: Tiền điện bơm tưới đợt 1, dầu chạy máy nổ...',
  ),
  'Nhân công': _CategorySpec(
    units: ['công', 'ngày', 'kg tươi', 'tạ', 'bao', 'người'],
    defaultUnit: 'công',
    quantityLabel: 'Số công / lượng',
    noteHint: 'VD: Công tỉa cành, làm cỏ, bỏ phân, hái khoán...',
  ),
  'Thuê đất': _CategorySpec(
    units: ['năm', 'tháng', 'vụ', 'ha', 'sào'],
    defaultUnit: 'năm',
    quantityLabel: 'Thời lượng thuê',
    noteHint: 'VD: Tiền thuê đất canh tác theo năm hoặc vụ...',
  ),
  'Đóng gói': _CategorySpec(
    units: ['bao', 'cái', 'cuộn', 'bộ', 'kg'],
    defaultUnit: 'bao',
    quantityLabel: 'Số bao / vật tư',
    noteHint: 'VD: Bao tải dứa, chỉ khâu bao, bạt phơi...',
  ),
  'Vận chuyển': _CategorySpec(
    units: ['chuyến', 'tấn', 'tạ', 'bao', 'km', 'lần'],
    defaultUnit: 'chuyến',
    quantityLabel: 'Số chuyến chở',
    noteHint: 'VD: Xe công nông chở cà từ rẫy về sân phơi...',
  ),
  'Sửa chữa': _CategorySpec(
    units: ['lần', 'món', 'bộ', 'cái', 'công'],
    defaultUnit: 'lần',
    quantityLabel: 'Số lần / món sửa',
    noteHint: 'VD: Sửa máy bơm, thay ống tưới, bảo dưỡng máy cắt cỏ...',
  ),
  'Vật tư khác': _CategorySpec(
    units: ['món', 'cái', 'cuộn', 'bộ', 'mét', 'kg', 'lần'],
    defaultUnit: 'món',
    quantityLabel: 'Số lượng vật tư',
    noteHint: 'VD: Kéo cắt cành, cưa, bạt hái cà, ống nước...',
  ),
};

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
  late bool _isLumpSum;
  late DateTime date;
  late final TextEditingController quantity;
  late final TextEditingController price;
  late final TextEditingController note;

  bool get _editing => widget.existing != null;

  _CategorySpec _specFor(String cat) =>
      _categorySpecs[cat] ?? _defaultCategorySpec;

  @override
  void initState() {
    super.initState();
    final initial = widget.existing;
    final store = AppScope.read(context);
    garden = initial?.khuVuon ?? store.season.khuVuon;
    category = initial?.loai ?? expenseCategories.first;
    stage = initial?.giaiDoan ?? store.currentStage;
    _isLumpSum = initial?.donVi == 'trọn gói';
    final spec = _specFor(category);
    unit = (initial == null || initial.donVi == 'trọn gói')
        ? spec.defaultUnit
        : initial.donVi;
    date = initial?.ngay ?? DateTime.now();
    quantity = TextEditingController(
      text: (initial == null || _isLumpSum) ? '' : formatKg(initial.soLuong),
    );
    price = TextEditingController(
      text: initial == null
          ? ''
          : formatVnd(_isLumpSum ? initial.soTien : initial.donGia),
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

  void _onCategoryChanged(String value) {
    setState(() {
      category = value;
      unit = _specFor(value).defaultUnit;
    });
  }

  double _parse(String value) {
    final cleaned = value.replaceAll('.', '').replaceAll(',', '.').trim();
    return double.tryParse(cleaned) ?? 0;
  }

  double get _total => _isLumpSum
      ? _parse(price.text)
      : _parse(quantity.text) * _parse(price.text);

  Future<void> _save() async {
    final store = AppScope.read(context);
    final spec = _specFor(category);
    final totalOrPrice = _parse(price.text);
    final soLuong = _isLumpSum ? 1.0 : _parse(quantity.text);
    if (_isLumpSum) {
      if (totalOrPrice <= 0) {
        showAppToast(
          context,
          'Vui lòng nhập tổng số tiền chi lớn hơn 0.',
          isError: true,
        );
        return;
      }
    } else if (soLuong <= 0 || totalOrPrice <= 0) {
      showAppToast(
        context,
        'Vui lòng nhập ${spec.quantityLabel.toLowerCase()} và đơn giá lớn hơn 0.',
        isError: true,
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
      donGia: totalOrPrice,
      donVi: _isLumpSum ? 'trọn gói' : unit,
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
    showMessengerToast(
      messenger,
      _editing ? 'Đã cập nhật khoản chi.' : 'Đã thêm khoản chi.',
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
    showMessengerToast(messenger, 'Đã xóa khoản chi.');
  }

  @override
  Widget build(BuildContext context) {
    final store = AppScope.of(context);
    final spec = _specFor(category);
    final unitOptions = {...spec.units, unit}.toList();
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            PageHead(
              eyebrow: _editing ? 'Điều chỉnh sổ chi' : 'Ghi nhận sổ chi',
              title: _editing ? 'Sửa khoản chi' : 'Thêm khoản chi',
              subtitle: _editing
                  ? '${widget.existing!.id.toUpperCase()} · Bản ghi ngày ${formatDate(date)}'
                  : '${store.season.ten} · ${formatDate(date)}',
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 6, 16, 28),
                children: [
            SurfaceCard(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  PickerField(
                    label: 'Khu vườn',
                    value: garden,
                    options: {store.garden, store.season.khuVuon, garden}.toList(),
                    onChanged: (value) => setState(() => garden = value),
                  ),
                  const SizedBox(height: 12),
                  PickerField(
                    label: 'Hạng mục chi phí',
                    value: category,
                    options: expenseCategories,
                    onChanged: _onCategoryChanged,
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
                  const FormLabel('Cách nhập chi phí'),
                  Container(
                    padding: const EdgeInsets.all(3),
                    decoration: BoxDecoration(
                      color: sandTint,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: hairline),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: _ModePill(
                            label: 'Theo số lượng',
                            selected: !_isLumpSum,
                            onTap: () => setState(() => _isLumpSum = false),
                          ),
                        ),
                        const SizedBox(width: 4),
                        Expanded(
                          child: _ModePill(
                            label: 'Nhập thẳng tổng tiền',
                            selected: _isLumpSum,
                            onTap: () => setState(() => _isLumpSum = true),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  if (!_isLumpSum) ...[
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: AppField(
                            label: spec.quantityLabel,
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
                            options: unitOptions,
                            onChanged: (value) => setState(() => unit = value),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: [
                        for (final u in unitOptions)
                          InkWell(
                            borderRadius: BorderRadius.circular(16),
                            onTap: () => setState(() => unit = u),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 5,
                              ),
                              decoration: BoxDecoration(
                                color: unit == u ? clayDeep : sandTint,
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(
                                  color: unit == u ? clayDeep : hairline,
                                ),
                              ),
                              child: Text(
                                u,
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: unit == u
                                      ? FontWeight.w600
                                      : FontWeight.w500,
                                  color: unit == u ? surfaceLift : ink,
                                ),
                              ),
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
                  ] else ...[
                    AppField(
                      label: 'Tổng số tiền chi (đồng)',
                      controller: price,
                      hint: '0',
                      keyboardType: TextInputType.number,
                      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                      onChanged: (_) => setState(() {}),
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      'Phù hợp khi trả trọn gói một đợt hoặc không cần tách đơn giá.',
                      style: TextStyle(fontSize: 11, color: muted),
                    ),
                  ],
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
                    hint: spec.noteHint,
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
          ],
        ),
      ),
    );
  }
}
