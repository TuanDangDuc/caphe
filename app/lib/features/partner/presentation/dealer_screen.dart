import 'package:flutter/material.dart';
import '../../../theme/app_theme.dart';
import '../../../utils/formatters.dart';
import '../data/partner_mock_repository.dart';
import '../models/dealer.dart';
import 'dealer_form.dart';

class DealerScreen extends StatefulWidget {
  const DealerScreen({super.key, required this.isWide});
  final bool isWide;

  @override
  State<DealerScreen> createState() => _DealerScreenState();
}

class _DealerScreenState extends State<DealerScreen> {
  List<Dealer> get _dealers => partnerRepo.getDealers();

  Future<void> _openForm() async {
    final result = await showModalBottomSheet<Dealer>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const DealerForm(),
    );
    if (result != null) {
      setState(() => partnerRepo.addDealer(result));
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
            const Text('ĐỐI TÁC',
                style: TextStyle(color: muted, fontSize: 9, fontWeight: FontWeight.w700, letterSpacing: 1.1)),
            const SizedBox(height: 6),
            Row(
              children: [
                const Expanded(
                  child: Text('Danh sách đại lý',
                      style: TextStyle(color: forest, fontSize: 24, fontWeight: FontWeight.w800)),
                ),
                FilledButton.icon(
                  onPressed: _openForm,
                  icon: const Icon(Icons.add_rounded, size: 18),
                  label: const Text('Thêm đại lý'),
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
            const Text('Theo dõi đại lý thu mua, tồn kho ký gửi và dư nợ ứng trước.',
                style: TextStyle(color: muted, fontSize: 11)),
            const SizedBox(height: 24),
          ],
          if (_dealers.isEmpty)
            _emptyState()
          else
            for (final dealer in _dealers) ...[
              _DealerCard(
                dealer: dealer,
                totalDebt: partnerRepo.getTotalDebt(dealer.id),
                isWide: widget.isWide,
              ),
              const SizedBox(height: 12),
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

  Widget _emptyState() => Container(
        padding: const EdgeInsets.symmetric(vertical: 48, horizontal: 20),
        decoration: BoxDecoration(
          color: surfaceLift,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: graphite),
        ),
        child: Column(
          children: [
            const Icon(Icons.storefront_outlined, size: 32, color: forestLight),
            const SizedBox(height: 12),
            const Text('Chưa có đại lý nào',
                style: TextStyle(color: ink, fontSize: 13, fontWeight: FontWeight.w700)),
            const SizedBox(height: 6),
            const Text('Thêm đại lý thu mua để theo dõi ký gửi và dư nợ.',
                style: TextStyle(color: muted, fontSize: 11), textAlign: TextAlign.center),
            const SizedBox(height: 14),
            TextButton.icon(
              onPressed: _openForm,
              icon: const Icon(Icons.add_rounded, size: 15),
              label: const Text('Thêm đại lý'),
            ),
          ],
        ),
      );
}

class _DealerCard extends StatelessWidget {
  const _DealerCard({required this.dealer, required this.totalDebt, required this.isWide});
  final Dealer dealer;
  final double totalDebt;
  final bool isWide;

  @override
  Widget build(BuildContext context) {
    final isActive = dealer.trangThaiSo == 'Đang hoạt động';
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
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: isActive ? forestLight.withOpacity(.2) : graphite.withOpacity(.3),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(Icons.storefront_rounded,
                    color: isActive ? forest : muted, size: 22),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(dealer.tenDaiLy,
                        style: const TextStyle(color: ink, fontSize: 13, fontWeight: FontWeight.w700)),
                    const SizedBox(height: 3),
                    Row(
                      children: [
                        const Icon(Icons.phone_outlined, size: 11, color: muted),
                        const SizedBox(width: 4),
                        Text(dealer.soDienThoai,
                            style: const TextStyle(color: muted, fontSize: 10)),
                        const SizedBox(width: 8),
                        Container(
                          width: 5, height: 5,
                          decoration: BoxDecoration(
                            color: isActive ? statusGreen : muted,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 4),
                        Text(dealer.trangThaiSo,
                            style: const TextStyle(color: muted, fontSize: 10)),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (dealer.diaChi.isNotEmpty) ...[
            const SizedBox(height: 10),
            Row(
              children: [
                const Icon(Icons.location_on_outlined, size: 12, color: muted),
                const SizedBox(width: 4),
                Expanded(
                  child: Text(dealer.diaChi,
                      style: const TextStyle(color: muted, fontSize: 10)),
                ),
              ],
            ),
          ],
          const SizedBox(height: 14),
          const Divider(color: graphite, height: 1),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: _statItem(
                  'Tồn kho ký gửi',
                  dealer.tongTonKhoNguyenKg > 0
                      ? '${dealer.tongTonKhoNguyenKg.toStringAsFixed(0)} kg'
                      : '—',
                  Icons.inventory_2_outlined,
                  forestLight,
                ),
              ),
              Expanded(
                child: _statItem(
                  'Dư nợ ứng trước',
                  totalDebt > 0 ? '${formatCurrency(totalDebt)} đ' : 'Không có',
                  Icons.account_balance_wallet_outlined,
                  totalDebt > 0 ? gold : muted,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _statItem(String label, String value, IconData icon, Color color) => Row(
        children: [
          Icon(icon, size: 14, color: color),
          const SizedBox(width: 6),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: const TextStyle(color: muted, fontSize: 9)),
                const SizedBox(height: 2),
                Text(value,
                    style: const TextStyle(color: ink, fontSize: 12, fontWeight: FontWeight.w700)),
              ],
            ),
          ),
        ],
      );
}
