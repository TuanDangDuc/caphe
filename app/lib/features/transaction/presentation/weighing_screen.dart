import 'package:flutter/material.dart';
import '../../../theme/app_theme.dart';
import '../../../utils/formatters.dart';
import '../data/transaction_mock_repository.dart';
import '../models/weighing_ticket.dart';
import 'weighing_form.dart';

class WeighingScreen extends StatefulWidget {
  const WeighingScreen({super.key, required this.isWide});
  final bool isWide;

  @override
  State<WeighingScreen> createState() => _WeighingScreenState();
}

class _WeighingScreenState extends State<WeighingScreen> {
  List<WeighingTicket> get _tickets => transactionRepo.getTickets();

  double get totalKg => _tickets.fold(0.0, (sum, t) => sum + t.khoiLuongThucNhanKg);
  double get totalRevenue => _tickets.fold(0.0, (sum, t) => sum + t.thanhTien);

  Future<void> _openForm() async {
    final result = await showModalBottomSheet<WeighingTicket>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const WeighingForm(),
    );
    if (result != null) {
      setState(() => transactionRepo.addTicket(result));
    }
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
            const Text('GIAO DỊCH',
                style: TextStyle(color: muted, fontSize: 9, fontWeight: FontWeight.w700, letterSpacing: 1.1)),
            const SizedBox(height: 6),
            Row(
              children: [
                const Expanded(
                  child: Text('Phiếu cân',
                      style: TextStyle(color: forest, fontSize: 24, fontWeight: FontWeight.w800)),
                ),
                FilledButton.icon(
                  onPressed: _openForm,
                  icon: const Icon(Icons.add_rounded, size: 18),
                  label: const Text('Tạo phiếu cân'),
                  style: FilledButton.styleFrom(
                    backgroundColor: forest,
                    foregroundColor: surfaceLift,
                    side: const BorderSide(color: graphite),
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            const Text('Ghi nhận khối lượng cà phê cân nhận, tự động trừ bì và tra Barem Kett II.',
                style: TextStyle(color: muted, fontSize: 11)),
            const SizedBox(height: 20),
          ],
          if (_tickets.isNotEmpty) ...[
            Row(
              children: [
                Expanded(
                  child: _summaryBox(
                    'Tổng thực nhận',
                    '${totalKg.toStringAsFixed(0)} kg',
                    Icons.scale_outlined,
                    forest,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _summaryBox(
                    'Tổng tiền hàng',
                    '${formatCurrency(totalRevenue)} đ',
                    Icons.payments_outlined,
                    irisGlow,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
          ],
          if (_tickets.isEmpty)
            _emptyState()
          else
            for (final ticket in _tickets) ...[
              _TicketCard(
                ticket: ticket,
                onDelete: () => setState(() => transactionRepo.deleteTicket(ticket.id)),
              ),
              const SizedBox(height: 10),
            ],
          if (!widget.isWide) const SizedBox(height: 80),
        ],
      ),
      floatingActionButton: widget.isWide
          ? null
          : FloatingActionButton(
              onPressed: _openForm,
              backgroundColor: forest,
              foregroundColor: surfaceLift,
              shape: const CircleBorder(side: BorderSide(color: graphite)),
              child: const Icon(Icons.add_rounded),
            ),
    );
  }

  Widget _summaryBox(String label, String value, IconData icon, Color color) => Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: surfaceLift,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: graphite),
        ),
        child: Row(
          children: [
            Icon(icon, color: color, size: 20),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label, style: const TextStyle(color: muted, fontSize: 9)),
                  const SizedBox(height: 2),
                  Text(value, style: TextStyle(color: color, fontSize: 14, fontWeight: FontWeight.w800)),
                ],
              ),
            ),
          ],
        ),
      );

  Widget _emptyState() => Container(
        padding: const EdgeInsets.symmetric(vertical: 48, horizontal: 20),
        decoration: BoxDecoration(
          color: surfaceLift,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: graphite),
        ),
        child: Column(
          children: [
            const Icon(Icons.scale_outlined, size: 32, color: forestLight),
            const SizedBox(height: 12),
            const Text('Chưa có phiếu cân nào',
                style: TextStyle(color: ink, fontSize: 13, fontWeight: FontWeight.w700)),
            const SizedBox(height: 6),
            const Text('Tạo phiếu cân để ghi nhận khối lượng thực nhận sau khi trừ bì và tra độ ẩm.',
                style: TextStyle(color: muted, fontSize: 11), textAlign: TextAlign.center),
            const SizedBox(height: 14),
            TextButton.icon(
              onPressed: _openForm,
              icon: const Icon(Icons.add_rounded, size: 15),
              label: const Text('Tạo phiếu cân'),
            ),
          ],
        ),
      );
}

class _TicketCard extends StatelessWidget {
  const _TicketCard({required this.ticket, required this.onDelete});
  final WeighingTicket ticket;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final d = ticket.ngayCan;
    final dateStr = '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year}';
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: surfaceLift,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: graphite),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: forestLight.withOpacity(.2),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(Icons.scale_rounded, color: forest, size: 20),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('#${ticket.id.toUpperCase()}',
                        style: const TextStyle(color: ink, fontSize: 12, fontWeight: FontWeight.w700)),
                    const SizedBox(height: 2),
                    Text('${ticket.tenDaiLy} · ${ticket.loaiXuLy} · $dateStr',
                        style: const TextStyle(color: muted, fontSize: 10)),
                  ],
                ),
              ),
              GestureDetector(
                onTap: onDelete,
                child: const Icon(Icons.close_rounded, size: 18, color: muted),
              ),
            ],
          ),
          const SizedBox(height: 14),
          const Divider(color: graphite, height: 1),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(child: _stat('Cân tổng', '${ticket.tongSoCanKg.toStringAsFixed(0)} kg')),
              Expanded(child: _stat('Độ ẩm', '${ticket.doAmDoDuoc}%')),
              Expanded(child: _stat('Thực nhận', '${ticket.khoiLuongThucNhanKg.toStringAsFixed(1)} kg')),
            ],
          ),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: const Color(0xFFE8F5E9),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Row(
              children: [
                const Icon(Icons.payments_rounded, color: forest, size: 15),
                const SizedBox(width: 8),
                Text(
                  '${formatCurrency(ticket.thanhTien)} đ  ·  Đơn giá: ${formatCurrency(ticket.donGiaGiaoDich)} đ/kg',
                  style: const TextStyle(color: forest, fontSize: 11, fontWeight: FontWeight.w700),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _stat(String label, String value) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: const TextStyle(color: muted, fontSize: 9)),
          const SizedBox(height: 2),
          Text(value, style: const TextStyle(color: ink, fontSize: 12, fontWeight: FontWeight.w700)),
        ],
      );
}

