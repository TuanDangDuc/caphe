import 'package:flutter/material.dart';
import '../../../theme/app_theme.dart';
import '../../../utils/formatters.dart';
import '../data/transaction_repository.dart';
import '../models/price_settlement.dart';
import '../models/weighing_ticket.dart';

class SettlementScreen extends StatefulWidget {
  const SettlementScreen({super.key, required this.isWide});
  final bool isWide;

  @override
  State<SettlementScreen> createState() => _SettlementScreenState();
}

class _SettlementScreenState extends State<SettlementScreen> {
  List<PriceSettlement> get _settlements => transactionRepo.getSettlements();
  List<WeighingTicket> get _directSales => transactionRepo
      .getTickets()
      .where((t) => t.loaiXuLy == 'BAN_NGAY')
      .toList();

  double get totalRevenue => transactionRepo.totalRealizedRevenue();
  double get totalNet =>
      _settlements.fold(0.0, (sum, s) => sum + s.tienThucLinh) +
      _directSales.fold(0.0, (sum, t) => sum + t.thanhTien);

  @override
  void initState() {
    super.initState();
    transactionRepo.addListener(_onRepoChanged);
  }

  @override
  void dispose() {
    transactionRepo.removeListener(_onRepoChanged);
    super.dispose();
  }

  void _onRepoChanged() {
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.isWide ? 32.0 : 18.0;
    final hasRecords = _settlements.isNotEmpty || _directSales.isNotEmpty;
    return Scaffold(
      backgroundColor: const Color(0xFFF5F4EF),
      body: ListView(
        padding: EdgeInsets.fromLTRB(p, 24, p, 30),
        children: [
          if (widget.isWide) ...[
            const Text('GIAO DỊCH',
                style: TextStyle(color: muted, fontSize: 9, fontWeight: FontWeight.w700, letterSpacing: 1.1)),
            const SizedBox(height: 6),
            const Text('Phiếu chốt giá',
                style: TextStyle(color: forest, fontSize: 24, fontWeight: FontWeight.w800)),
            const SizedBox(height: 4),
            const Text('Lịch sử các phiếu chốt giá ký gửi và phiếu bán ngay đã cộng tiền.',
                style: TextStyle(color: muted, fontSize: 11)),
            const SizedBox(height: 20),
          ],
          if (hasRecords) ...[
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: irisGlow,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Tổng doanh thu đã bán & chốt', style: TextStyle(color: Colors.white70, fontSize: 10)),
                  const SizedBox(height: 4),
                  Text('${formatCurrency(totalRevenue)} đ',
                      style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w800)),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('Thực nhận (sau khấu trừ nợ)', style: TextStyle(color: Colors.white70, fontSize: 9)),
                            Text('${formatCurrency(totalNet)} đ',
                                style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w700)),
                          ],
                        ),
                      ),
                      Text('${_settlements.length + _directSales.length} giao dịch',
                          style: const TextStyle(color: Colors.white70, fontSize: 10)),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
          ],
          if (!hasRecords)
            _emptyState()
          else ...[
            for (final s in _settlements) ...[
              _SettlementCard(
                settlement: s,
                onDelete: () async {
                  await transactionRepo.deleteSettlement(s.id);
                  if (mounted) setState(() {});
                },
              ),
              const SizedBox(height: 10),
            ],
            for (final t in _directSales) ...[
              _DirectSaleCard(ticket: t),
              const SizedBox(height: 10),
            ],
          ],
          if (!widget.isWide) const SizedBox(height: 80),
        ],
      ),
    );
  }

  Widget _emptyState() => Container(
        padding: const EdgeInsets.symmetric(vertical: 48, horizontal: 20),
        decoration: BoxDecoration(
          color: surfaceLift,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: graphite),
        ),
        child: const Column(
          children: [
            Icon(Icons.price_change_outlined, size: 32, color: forestLight),
            SizedBox(height: 12),
            Text('Chưa có phiếu chốt giá nào',
                style: TextStyle(color: ink, fontSize: 13, fontWeight: FontWeight.w700)),
            SizedBox(height: 6),
            Text('Sử dụng menu "Công cụ cân & chốt" để mô phỏng và thực hiện chốt giá.',
                style: TextStyle(color: muted, fontSize: 11), textAlign: TextAlign.center),
          ],
        ),
      );
}

class _SettlementCard extends StatelessWidget {
  const _SettlementCard({required this.settlement, required this.onDelete});
  final PriceSettlement settlement;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final d = settlement.ngayChot;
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
                  color: irisGlow.withValues(alpha: .12),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(Icons.price_change_rounded, color: irisGlow, size: 20),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('#${settlement.id.toUpperCase()}',
                        style: const TextStyle(color: ink, fontSize: 12, fontWeight: FontWeight.w700)),
                    const SizedBox(height: 2),
                    Text('${settlement.tenDaiLy} · $dateStr',
                        style: const TextStyle(color: muted, fontSize: 10)),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFFE8F5E9),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Text('Đã chốt thật',
                    style: TextStyle(color: statusGreen, fontSize: 9, fontWeight: FontWeight.w700)),
              ),
              const SizedBox(width: 8),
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
              Expanded(child: _stat('Khối lượng', '${settlement.khoiLuongChotKg.toStringAsFixed(0)} kg')),
              Expanded(child: _stat('Đơn giá', '${formatCurrency(settlement.donGiaDaiLyChot)} đ/kg')),
              Expanded(child: _stat('Tổng tiền bán', '${formatCurrency(settlement.tongTienBan)} đ')),
            ],
          ),
          if (settlement.tienGocCanTru > 0) ...[
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                color: const Color(0xFFFFF3E0),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Row(
                children: [
                  const Icon(Icons.remove_circle_outline_rounded, color: gold, size: 15),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Khấu trừ nợ gốc: ${formatCurrency(settlement.tienGocCanTru)} đ  ·  Lãi: ${formatCurrency(settlement.tienLaiPhatSinh)} đ',
                      style: const TextStyle(color: irisGlow, fontSize: 10, fontWeight: FontWeight.w600),
                    ),
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Tiền thực lĩnh', style: TextStyle(color: ink, fontSize: 13, fontWeight: FontWeight.w700)),
              Text('${formatCurrency(settlement.tienThucLinh)} đ',
                  style: const TextStyle(color: forest, fontSize: 15, fontWeight: FontWeight.w800)),
            ],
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

class _DirectSaleCard extends StatelessWidget {
  const _DirectSaleCard({required this.ticket});
  final WeighingTicket ticket;

  @override
  Widget build(BuildContext context) {
    final d = ticket.ngayCan;
    final dateStr =
        '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year}';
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
                  color: softGreen,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(Icons.payments_rounded, color: olive, size: 20),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('#${ticket.id.toUpperCase()}',
                        style: const TextStyle(
                            color: ink, fontSize: 12, fontWeight: FontWeight.w700)),
                    const SizedBox(height: 2),
                    Text(
                        '${ticket.tenDaiLy.isEmpty ? 'Bán tại vườn / đại lý' : ticket.tenDaiLy} · $dateStr',
                        style: const TextStyle(color: muted, fontSize: 10)),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFFE8F5E9),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Text('Bán ngay · đã cộng tiền',
                    style: TextStyle(
                        color: statusGreen, fontSize: 9, fontWeight: FontWeight.w700)),
              ),
            ],
          ),
          const SizedBox(height: 12),
          const Divider(color: graphite, height: 1),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _metric('Thực nhận',
                    '${ticket.khoiLuongThucNhanKg.toStringAsFixed(1)} kg'),
              ),
              Expanded(
                child: _metric('Đơn giá',
                    '${formatCurrency(ticket.donGiaGiaoDich)} đ/kg'),
              ),
              Expanded(
                child: _metric('Thành tiền',
                    '${formatCurrency(ticket.thanhTien)} đ'),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _metric(String label, String value) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: const TextStyle(color: muted, fontSize: 9)),
          const SizedBox(height: 2),
          Text(value,
              style: const TextStyle(
                  color: ink, fontSize: 12, fontWeight: FontWeight.w700)),
        ],
      );
}


