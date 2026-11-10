import 'package:flutter/material.dart';

import '../models/virtual_consignment.dart';
import '../theme/app_theme.dart';

class VirtualConsignmentLedgerScreen extends StatelessWidget {
  const VirtualConsignmentLedgerScreen({
    super.key,
    required this.isWide,
    required this.consignments,
    required this.searchController,
    required this.searchText,
    required this.onSearch,
    required this.onOpenSettlement,
    required this.onOpenCalculator,
  });

  final bool isWide;
  final List<VirtualConsignment> consignments;
  final TextEditingController searchController;
  final String searchText;
  final ValueChanged<String> onSearch;
  final ValueChanged<VirtualConsignment> onOpenSettlement;
  final VoidCallback onOpenCalculator;

  @override
  Widget build(BuildContext context) {
    final query = searchText.trim().toLowerCase();
    final visibleConsignments = consignments
        .where(
          (item) =>
              item.dealer.toLowerCase().contains(query) ||
              item.id.toLowerCase().contains(query) ||
              item.note.toLowerCase().contains(query),
        )
        .toList();
    final totalWeight = consignments.fold<double>(
      0,
      (total, item) => total + item.weightKg,
    );
    final dealers = consignments.map((item) => item.dealer).toSet().length;
    final padding = isWide ? 32.0 : 18.0;

    return ListView(
      padding: EdgeInsets.fromLTRB(padding, 22, padding, 36),
      children: [
        const Text(
          'GIAO DỊCH · SỔ THEO DÕI',
          style: TextStyle(
            color: muted,
            fontSize: 9,
            fontWeight: FontWeight.w700,
            letterSpacing: 1.1,
          ),
        ),
        const SizedBox(height: 6),
        const Text(
          'Sổ ký gửi ảo',
          style: TextStyle(
            color: forest,
            fontSize: 24,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 5),
        const Text(
          'Theo dõi lượng cà phê đang chờ chốt và mở công cụ tính giá theo từng phiếu.',
          style: TextStyle(color: muted, fontSize: 11),
        ),
        const SizedBox(height: 18),
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            _ledgerSummaryCard(
              label: 'TỔNG TỒN KÝ GỬI',
              value: '${totalWeight.toStringAsFixed(2)} kg',
              icon: Icons.inventory_2_outlined,
              width: isWide ? 220 : double.infinity,
            ),
            _ledgerSummaryCard(
              label: 'PHIẾU ĐANG MỞ',
              value: '${consignments.length}',
              icon: Icons.receipt_long_outlined,
              width: isWide ? 190 : double.infinity,
            ),
            _ledgerSummaryCard(
              label: 'ĐẠI LÝ',
              value: '$dealers',
              icon: Icons.storefront_outlined,
              width: isWide ? 160 : double.infinity,
            ),
          ],
        ),
        const SizedBox(height: 18),
        TextField(
          controller: searchController,
          onChanged: onSearch,
          decoration: const InputDecoration(
            labelText: 'Tìm theo mã phiếu, đại lý hoặc ghi chú',
            prefixIcon: Icon(Icons.search_rounded),
          ),
        ),
        const SizedBox(height: 14),
        Row(
          children: [
            const Expanded(
              child: Text(
                'PHIẾU KÝ GỬI ĐANG MỞ',
                style: TextStyle(
                  color: muted,
                  fontSize: 9,
                  fontWeight: FontWeight.w700,
                  letterSpacing: .9,
                ),
              ),
            ),
            TextButton.icon(
              onPressed: onOpenCalculator,
              icon: const Icon(Icons.calculate_outlined, size: 17),
              label: const Text('Công cụ quy chuẩn'),
            ),
          ],
        ),
        const SizedBox(height: 4),
        if (visibleConsignments.isEmpty)
          _ledgerEmptyState(
            hasSearch: query.isNotEmpty,
            onOpenCalculator: onOpenCalculator,
          )
        else
          for (final consignment in visibleConsignments)
            _consignmentCard(consignment),
        const SizedBox(height: 12),
        const Text(
          'Sổ này đang lưu dữ liệu trong phiên hiện tại. Chốt ảo chỉ xem trước giá; chốt thật mới trừ lượng tồn ký gửi.',
          style: TextStyle(color: muted, fontSize: 10),
        ),
      ],
    );
  }

  Widget _ledgerSummaryCard({
    required String label,
    required String value,
    required IconData icon,
    required double width,
  }) =>
      Container(
        width: width,
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: surfaceLift,
          border: Border.all(color: graphite),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Row(
          children: [
            Icon(icon, color: copper, size: 21),
            const SizedBox(width: 11),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: const TextStyle(
                      color: muted,
                      fontSize: 8,
                      fontWeight: FontWeight.w700,
                      letterSpacing: .6,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    value,
                    style: const TextStyle(
                      color: ink,
                      fontSize: 17,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      );

  Widget _consignmentCard(VirtualConsignment consignment) => Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: surfaceLift,
          border: Border.all(color: graphite),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: forestLight.withValues(alpha: .25),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(
                    Icons.inventory_2_outlined,
                    color: forest,
                    size: 19,
                  ),
                ),
                const SizedBox(width: 11),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        consignment.dealer,
                        style: const TextStyle(
                          color: ink,
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        '${consignment.id} · Vụ ${consignment.cropYear}–${consignment.cropYear + 1}',
                        style: const TextStyle(color: muted, fontSize: 10),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  '${consignment.weightKg.toStringAsFixed(2)} kg',
                  style: const TextStyle(
                    color: forest,
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
            if (consignment.note.trim().isNotEmpty) ...[
              const SizedBox(height: 10),
              Text(
                consignment.note,
                style: const TextStyle(color: muted, fontSize: 10),
              ),
            ],
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: () => onOpenSettlement(consignment),
                icon: const Icon(Icons.price_change_outlined),
                label: const Text('Tính giá / chốt phiếu này'),
                style: FilledButton.styleFrom(
                  backgroundColor: forest,
                  foregroundColor: surfaceLift,
                ),
              ),
            ),
          ],
        ),
      );

  Widget _ledgerEmptyState({
    required bool hasSearch,
    required VoidCallback onOpenCalculator,
  }) =>
      Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: surfaceLift,
          border: Border.all(color: graphite),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Column(
          children: [
            const Icon(
              Icons.inventory_2_outlined,
              size: 32,
              color: muted,
            ),
            const SizedBox(height: 9),
            Text(
              hasSearch
                  ? 'Không tìm thấy phiếu phù hợp'
                  : 'Chưa có phiếu ký gửi',
              style: const TextStyle(
                color: ink,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              hasSearch
                  ? 'Thử tìm bằng mã phiếu hoặc tên đại lý khác.'
                  : 'Tạo phiếu từ công cụ cân và tính quy chuẩn.',
              textAlign: TextAlign.center,
              style: const TextStyle(color: muted, fontSize: 10),
            ),
            if (!hasSearch) ...[
              const SizedBox(height: 12),
              OutlinedButton.icon(
                onPressed: onOpenCalculator,
                icon: const Icon(Icons.calculate_outlined),
                label: const Text('Mở công cụ quy chuẩn'),
              ),
            ],
          ],
        ),
      );
}


