import 'package:flutter/material.dart';

import '../../data/app_store.dart';
import '../../theme/app_theme.dart';
import '../../utils/money.dart';
import '../widgets/ui_kit.dart';

class HarvestDoneScreen extends StatefulWidget {
  const HarvestDoneScreen({super.key, required this.batch});

  final DotThuHoach batch;

  @override
  State<HarvestDoneScreen> createState() => _HarvestDoneScreenState();
}

class _HarvestDoneScreenState extends State<HarvestDoneScreen> {
  bool checked = false;

  @override
  Widget build(BuildContext context) {
    final batch = widget.batch;
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            PageHead(
              title: 'Hoàn thành thu hoạch',
              subtitle: formatDate(batch.ngay),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
                children: [
            SurfaceCard(
              padding: const EdgeInsets.symmetric(vertical: 22),
              child: Column(
                children: [
                  Container(
                    width: 54,
                    height: 54,
                    decoration: const BoxDecoration(
                      color: softGreen,
                      shape: BoxShape.circle,
                    ),
                    child:
                        const Icon(Icons.check_rounded, size: 28, color: olive),
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'Đã ghi nhận đợt thu hoạch',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: ink,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${batch.khuVuon} · ${batch.loai}',
                    style: const TextStyle(fontSize: 11, color: muted),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    formatDong(batch.thanhTien),
                    style: const TextStyle(
                      fontSize: 27,
                      fontWeight: FontWeight.w700,
                      color: clayDeep,
                      letterSpacing: -0.6,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            SurfaceCard(
              padding: const EdgeInsets.symmetric(horizontal: 14),
              child: Column(
                children: [
                  StatLine(
                    label: 'Cà tươi đã hái',
                    value: '${formatKg(batch.khoiLuongTuoiKg)} kg',
                  ),
                  const Divider(height: 1),
                  StatLine(
                    label: 'Cà nhân quy đổi',
                    value: '${formatKg(batch.khoiLuongNhanKg)} kg',
                  ),
                  const Divider(height: 1),
                  StatLine(
                    label: 'Đơn giá',
                    value: '${formatVnd(batch.donGia)} đ/kg',
                  ),
                  const Divider(height: 1),
                  StatLine(
                    label: 'Thành tiền',
                    value: formatDong(batch.thanhTien),
                    bold: true,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            SurfaceCard(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 2),
              onTap: () => setState(() => checked = !checked),
              child: Row(
                children: [
                  Checkbox(
                    value: checked,
                    onChanged: (value) =>
                        setState(() => checked = value ?? false),
                    activeColor: clayDeep,
                    visualDensity: VisualDensity.compact,
                    materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  const SizedBox(width: 4),
                  const Expanded(
                    child: Text(
                      'Tôi đã kiểm tra lại số liệu cân và đơn giá',
                      style: TextStyle(fontSize: 11.5, color: ink),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            PrimaryAction(
              label: 'Về trang chủ',
              onPressed: checked
                  ? () =>
                      Navigator.of(context).popUntil((route) => route.isFirst)
                  : null,
            ),
            if (!checked) ...[
              const SizedBox(height: 8),
              const Center(
                child: Text(
                  'Đánh dấu xác nhận để hoàn tất',
                  style: TextStyle(fontSize: 10, color: graphite),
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
