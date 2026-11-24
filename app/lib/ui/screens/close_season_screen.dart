import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../data/app_scope.dart';
import '../../theme/app_theme.dart';
import '../../utils/money.dart';
import '../widgets/ui_kit.dart';

class CloseSeasonScreen extends StatefulWidget {
  const CloseSeasonScreen({super.key});

  @override
  State<CloseSeasonScreen> createState() => _CloseSeasonScreenState();
}

class _CloseSeasonScreenState extends State<CloseSeasonScreen> {
  late final TextEditingController year;
  final note = TextEditingController();
  late DateTime startDate;
  late DateTime endDate;

  @override
  void initState() {
    super.initState();
    final store = AppScope.read(context);
    final nextYear = store.season.nam + 1;
    year = TextEditingController(text: '$nextYear');
    startDate = DateTime(nextYear, 7, 25);
    endDate = DateTime(nextYear + 1, 7, 24);
  }

  @override
  void dispose() {
    year.dispose();
    note.dispose();
    super.dispose();
  }

  void _syncDates(int value) {
    setState(() {
      startDate = DateTime(value, 7, 25);
      endDate = DateTime(value + 1, 7, 24);
    });
  }

  Future<void> _close() async {
    final store = AppScope.read(context);
    final nam = int.tryParse(year.text.trim());
    if (nam == null || nam < 1900 || nam > 3000) {
      showAppToast(context, 'Nhập năm canh tác hợp lệ.', isError: true);
      return;
    }
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Khép vụ và mở vụ mới?'),
        content: Text(
          'Vụ ${store.season.ten} sẽ chuyển sang trạng thái đã khép. '
          'Sổ chi phí và thu hoạch vẫn được giữ để tra cứu.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Hủy'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            style: FilledButton.styleFrom(backgroundColor: clayDeep),
            child: const Text('Đóng vụ và mở vụ mới'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    store.closeSeason(
      ten: 'Vụ $nam–${nam + 1}',
      nam: nam,
      batDau: startDate,
      ketThuc: endDate,
    );
    final messenger = ScaffoldMessenger.of(context);
    Navigator.of(context).popUntil((route) => route.isFirst);
    showMessengerToast(
      messenger,
      'Đã khép vụ cũ và mở vụ $nam–${nam + 1}.',
    );
  }

  @override
  Widget build(BuildContext context) {
    final store = AppScope.of(context);
    final season = store.season;
    final revenue = store.revenue();
    final expense = store.expenseTotal();
    final profit = revenue - expense;

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            const PageHead(
              title: 'Khép một vụ, mở vụ mới',
              subtitle: 'Chốt số liệu vụ hiện tại trước khi sang năm canh tác',
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 6, 16, 28),
                children: [
            SurfaceCard(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              season.ten,
                              style: const TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                                color: ink,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              '${formatDate(season.batDau)} – ${formatDate(season.ketThuc)}',
                              style:
                                  const TextStyle(fontSize: 10, color: muted),
                            ),
                          ],
                        ),
                      ),
                      const SoftPill(label: 'Đang theo dõi'),
                    ],
                  ),
                  const SizedBox(height: 12),
                  const Divider(height: 1),
                  StatLine(label: 'Tổng chi phí', value: formatDong(expense)),
                  StatLine(label: 'Tổng thu nhập', value: formatDong(revenue)),
                  StatLine(
                    label: 'Lợi nhuận',
                    value: formatDong(profit),
                    bold: true,
                    valueColor: profit >= 0 ? olive : statusRed,
                  ),
                  StatLine(
                    label: 'Sản lượng cà nhân',
                    value: '${formatKg(store.greenWeight())} kg',
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            const SectionHeader(title: 'Thông tin vụ mùa mới'),
            SurfaceCard(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  AppField(
                    label: 'Năm canh tác',
                    controller: year,
                    keyboardType: TextInputType.number,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    onChanged: (value) {
                      final parsed = int.tryParse(value);
                      if (parsed != null && parsed >= 1900 && parsed <= 3000) {
                        _syncDates(parsed);
                      }
                    },
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: DateField(
                          label: 'Ngày bắt đầu',
                          value: startDate,
                          firstDate: DateTime(1900),
                          lastDate: DateTime(3000, 12, 31),
                          onChanged: (value) =>
                              setState(() => startDate = value),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: DateField(
                          label: 'Ngày kết thúc',
                          value: endDate,
                          firstDate: DateTime(1900),
                          lastDate: DateTime(3000, 12, 31),
                          onChanged: (value) => setState(() => endDate = value),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  AppField(
                    label: 'Ghi chú',
                    controller: note,
                    hint: 'Mục tiêu sản lượng, kế hoạch chăm sóc...',
                    maxLines: 2,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            const InlineNote(
              text:
                  'Sau khi khép, vụ cũ chỉ còn để tra cứu. Mọi khoản chi và thu hoạch mới sẽ vào vụ mới.',
              icon: Icons.lock_outline_rounded,
            ),
            const SizedBox(height: 16),
            PrimaryAction(
              label: 'Đóng vụ và mở vụ mới',
              icon: Icons.check_circle_outline_rounded,
              onPressed: _close,
            ),
            const SizedBox(height: 8),
            GhostAction(
              label: 'Hủy, giữ vụ hiện tại',
              onPressed: () => Navigator.maybePop(context),
            ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
