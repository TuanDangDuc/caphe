import 'package:flutter/material.dart';
import '../../../services/weighing_calculator_service.dart';
import '../../../theme/app_theme.dart';
import '../../../utils/formatters.dart';
import '../data/transaction_repository.dart';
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

  Future<void> _openForm({WeighingTicket? existing}) async {
    final result = await showModalBottomSheet<WeighingTicket>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => WeighingForm(existing: existing),
    );
    if (result == null) return;
    if (existing == null) {
      await transactionRepo.addTicket(result);
    } else {
      await transactionRepo.updateTicket(result);
    }
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.isWide ? 32.0 : 18.0;
    return Scaffold(
      backgroundColor: paper,
      body: ListView(
        padding: EdgeInsets.fromLTRB(p, widget.isWide ? 24 : 8, p, 30),
        children: [
          if (widget.isWide) ...[
            const Text('GIAO DỊCH',
                style: TextStyle(color: muted, fontSize: 9, fontWeight: FontWeight.w700, letterSpacing: 1.1)),
            const SizedBox(height: 6),
            const Text('Phiếu cân',
                style: TextStyle(color: forest, fontSize: 24, fontWeight: FontWeight.w800)),
            const SizedBox(height: 4),
            const Text('Ghi nhận khối lượng cà phê cân nhận, tự động trừ bì và tra Barem Kett II.',
                style: TextStyle(color: muted, fontSize: 11)),
            const SizedBox(height: 16),
          ],
          Align(
            alignment: Alignment.centerRight,
            child: FilledButton.icon(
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
          ),
          const SizedBox(height: 16),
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
                onEdit: () => _openForm(existing: ticket),
                onDelete: () async {
                  await transactionRepo.deleteTicket(ticket.id);
                  if (mounted) setState(() {});
                },
              ),
              const SizedBox(height: 10),
            ],
        ],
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

class _TicketCard extends StatefulWidget {
  const _TicketCard({
    required this.ticket,
    required this.onEdit,
    required this.onDelete,
  });
  final WeighingTicket ticket;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  State<_TicketCard> createState() => _TicketCardState();
}

class _TicketCardState extends State<_TicketCard> {
  bool _open = false;

  WeighingTicket get ticket => widget.ticket;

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
                  color: forestLight.withValues(alpha: .2),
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
              IconButton(
                tooltip: 'Sửa phiếu',
                onPressed: widget.onEdit,
                icon: const Icon(Icons.edit_outlined, size: 18, color: forest),
                visualDensity: VisualDensity.compact,
              ),
              IconButton(
                tooltip: 'Xóa phiếu',
                onPressed: widget.onDelete,
                icon: const Icon(Icons.close_rounded, size: 18, color: muted),
                visualDensity: VisualDensity.compact,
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
                Expanded(
                  child: Text(
                    '${formatCurrency(ticket.thanhTien)} đ  ·  Đơn giá: ${formatCurrency(ticket.donGiaGiaoDich)} đ/kg',
                    style: const TextStyle(color: forest, fontSize: 11, fontWeight: FontWeight.w700),
                  ),
                ),
              ],
            ),
          ),
          TextButton(
            onPressed: () => setState(() => _open = !_open),
            child: Text(
              _open ? 'Ẩn chi tiết tính' : 'Xem chi tiết tính',
              style: const TextStyle(fontSize: 11),
            ),
          ),
          if (_open) _detail(),
        ],
      ),
    );
  }

  Widget _detail() {
    final r = WeighingCalculatorService().calculateWeighing(
      tongSoCanKg: ticket.tongSoCanKg,
      coTruBi: ticket.coTruBi,
      soLuongBao: ticket.soLuongBao,
      trongLuongVoBao: ticket.trongLuongVoBao,
      doAmDoDuoc: ticket.doAmDoDuoc,
      doTapDoDuoc: ticket.doTapDoDuoc,
      overrideActualDeductionKg:
          ticket.coDuDiTruChuan ? ticket.soKyTruThucTe : null,
      donGiaGiaoDich: ticket.donGiaGiaoDich,
    );
    return Padding(
      padding: const EdgeInsets.only(top: 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Tịnh = tổng cân − bì. Thực nhận = tịnh − kg trừ. Thành tiền = thực nhận × đơn giá.',
            style: TextStyle(fontSize: 10, color: muted, height: 1.35),
          ),
          const SizedBox(height: 8),
          _stat('Tịnh', '${r.khoiLuongTinhKg.toStringAsFixed(1)} kg'),
          if (r.tyLeTruAmChuanPhanTram != null)
            _stat(
              'Trừ ẩm Kett',
              '−${r.soKyTruAmChuanKg.toStringAsFixed(1)} kg (${r.tyLeTruAmChuanPhanTram!.toStringAsFixed(2)}%)',
            ),
          if (r.tyLeTruTapChuanPhanTram > 0)
            _stat(
              'Trừ tạp',
              '−${r.soKyTruTapChuanKg.toStringAsFixed(1)} kg',
            ),
          _stat('Kg trừ thực tế', '${r.soKyTruThucTe.toStringAsFixed(1)} kg'),
          _stat(
            'Thành tiền',
            '${r.khoiLuongThucNhanKg.toStringAsFixed(1)} kg × ${formatCurrency(r.donGiaGiaoDich)} = ${formatCurrency(r.thanhTien)} đ',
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


