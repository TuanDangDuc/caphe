import 'package:flutter/material.dart';

import '../../../models/virtual_consignment.dart';
import '../../../services/pricing_simulation_service.dart';
import '../../../theme/app_theme.dart';
import '../../../utils/formatters.dart';

class ConsignmentLedgerScreen extends StatefulWidget {
  const ConsignmentLedgerScreen({
    super.key,
    required this.isWide,
    this.onOpenSimulation,
  });

  final bool isWide;
  final ValueChanged<VirtualConsignment>? onOpenSimulation;

  @override
  State<ConsignmentLedgerScreen> createState() => _ConsignmentLedgerScreenState();
}

class _ConsignmentLedgerScreenState extends State<ConsignmentLedgerScreen> {
  final _searchController = TextEditingController();
  String _searchQuery = '';

  final List<VirtualConsignment> _consignments = [
    const VirtualConsignment(
      id: 'KG-081',
      dealer: 'Đại lý Minh Phát',
      cropYear: 2025,
      weightKg: 4500,
      note: 'Gửi cà nhân khô xô (Độ ẩm 15.0% Barem Kett)',
    ),
    const VirtualConsignment(
      id: 'KG-082',
      dealer: 'Đại lý Cường Thịnh',
      cropYear: 2025,
      weightKg: 2800,
      note: 'Gửi cà nhân xô đã trừ ẩm du di 15.5%',
    ),
    const VirtualConsignment(
      id: 'KG-083',
      dealer: 'Đại lý Hùng Cường',
      cropYear: 2025,
      weightKg: 1950,
      note: 'Gửi giữ kho chờ giá lên 120k',
    ),
  ];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }
void _showSimulationBottomSheet(VirtualConsignment item) {
    final priceController = TextEditingController(text: '115000');
    final weightController = TextEditingController(text: item.weightKg.toStringAsFixed(0));
    PriceSimulationResult? simulationResult;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: surfaceLift,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Padding(
              padding: EdgeInsets.only(
                left: 20,
                right: 20,
                top: 20,
                bottom: MediaQuery.of(context).viewInsets.bottom + 20,
              ),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'CHỐT GIÁ THỬ',
                              style: TextStyle(
                                color: forest,
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 0.5,
                              ),
                            ),
                            Text(
                              item.dealer,
                              style: const TextStyle(
                                color: ink,
                                fontSize: 18,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ],
                        ),
                        IconButton(
                          onPressed: () => Navigator.pop(context),
                          icon: const Icon(Icons.close_rounded, color: muted),
                        ),
                      ],
                    ),
                    const Divider(height: 24, color: graphite),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: weightController,
                            keyboardType: TextInputType.number,
                            decoration: InputDecoration(
                              labelText: 'Khối lượng chốt (kg)',
                              filled: true,
                              fillColor: canvas,
border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: TextField(
                            controller: priceController,
                            keyboardType: TextInputType.number,
                            decoration: InputDecoration(
                              labelText: 'Đơn giá chốt (đ/kg)',
                              filled: true,
                              fillColor: canvas,
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton.icon(
                        onPressed: () {
                          final w = double.tryParse(weightController.text) ?? 0.0;
                          final p = double.tryParse(priceController.text) ?? 0.0;
                          const service = PricingSimulationService();
                          setModalState(() {
                            simulationResult = service.simulatePriceClosure(
                              khoiLuongTonHienTaiKg: item.weightKg,
                              khoiLuongChotKg: w,
                              donGiaDaiLyChot: p,
                            );
                          });
                        },
                        icon: const Icon(Icons.calculate_rounded),
                        label: const Text(
                          'Tính Toán Mô Phỏng',
                          style: TextStyle(fontWeight: FontWeight.w700),
                        ),
                        style: FilledButton.styleFrom(
                          backgroundColor: forest,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                      ),
                    ),
                    if (simulationResult != null) ...[
                      const SizedBox(height: 20),
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFBF8F2),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: gold.withOpacity(0.5)),
                        ),
child: Column(
                          children: [
                            _resultRow(
                              'Tổng tiền bán cà phê:',
                              '${formatCurrency(simulationResult!.tongTienBan)} đ',
                              isBold: true,
                            ),
                            const SizedBox(height: 6),
                            _resultRow(
                              'Khối lượng còn tồn kho:',
                              '${formatQuantity(simulationResult!.khoiLuongTonConLaiKg)} kg',
                            ),
                            const Divider(height: 16, color: graphite),
                            _resultRow(
                              'DỰ KIẾN THỰC LĨNH:',
                              '${formatCurrency(simulationResult!.tienThucLinh)} đ',
                              color: forest,
                              isBold: true,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _resultRow(String label, String value, {Color? color, bool isBold = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            color: color ?? ink,
            fontSize: 13,
            fontWeight: isBold ? FontWeight.w700 : FontWeight.w500,
          ),
        ),
        Text(
          value,
          style: TextStyle(
            color: color ?? ink,
            fontSize: isBold ? 15 : 13,
            fontWeight: isBold ? FontWeight.w800 : FontWeight.w600,
          ),
        ),
      ],
    );
  }
@override
  Widget build(BuildContext context) {
    final padding = widget.isWide ? 32.0 : 16.0;
    final filtered = _consignments.where((c) {
      final q = _searchQuery.toLowerCase();
      return c.id.toLowerCase().contains(q) ||
          c.dealer.toLowerCase().contains(q) ||
          c.note.toLowerCase().contains(q);
    }).toList();

    final totalKg = _consignments.fold<double>(0, (sum, c) => sum + c.weightKg);
    final dealerCount = _consignments.map((c) => c.dealer).toSet().length;

    return ListView(
      padding: EdgeInsets.fromLTRB(padding, 20, padding, 32),
      children: [
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: forest.withOpacity(0.08),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: const Text(
                      'QUẢN LÝ MỘT CHIỀU · NÔNG HỘ KHÔNG KHO',
                      style: TextStyle(
                        color: forest,
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.6,
                      ),
                    ),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'Sổ Ký Gửi Ảo',
                    style: TextStyle(
                      color: forest,
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'Tự theo dõi lượng cà phê nhân gửi tại kho đại lý theo khối lượng thực nhận (W_thực_nhận)',
                    style: TextStyle(color: muted, fontSize: 13),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 18),
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            _summaryCard(
              label: 'TỔNG TỒN GỬI KHO',
              value: '${formatQuantity(totalKg)} kg',
              subtitle: 'Cà nhân chờ chốt bán',
              icon: Icons.inventory_2_outlined,
              color: forest,
              width: widget.isWide ? 240 : double.infinity,
            ),
            _summaryCard(
              label: 'PHIẾU GỬI ĐANG MỞ',
              value: '${_consignments.length} lô',
              subtitle: 'Đang lưu giữ an toàn',
              icon: Icons.receipt_long_outlined,
              color: gold,
              width: widget.isWide ? 210 : double.infinity,
            ),
            _summaryCard(
label: 'ĐẠI LÝ ĐANG GỬI',
              value: '$dealerCount đại lý',
              subtitle: 'Điểm gửi quen thuộc',
              icon: Icons.storefront_outlined,
              color: irisGlow,
              width: widget.isWide ? 210 : double.infinity,
            ),
          ],
        ),
        const SizedBox(height: 20),
        TextField(
          controller: _searchController,
          onChanged: (val) => setState(() => _searchQuery = val.trim()),
          style: const TextStyle(fontSize: 14),
          decoration: InputDecoration(
            hintText: 'Tìm theo mã lô (KG-081), tên đại lý hoặc ghi chú...',
            prefixIcon: const Icon(Icons.search_rounded, color: forest),
            suffixIcon: _searchQuery.isNotEmpty
                ? IconButton(
                    icon: const Icon(Icons.clear_rounded, size: 20),
                    onPressed: () => setState(() {
                      _searchController.clear();
                      _searchQuery = '';
                    }),
                  )
                : null,
            filled: true,
            fillColor: surfaceLift,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: graphite),
            ),
          ),
        ),
        const SizedBox(height: 16),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Danh sách lô cà gửi kho (${filtered.length})',
              style: const TextStyle(
                color: ink,
                fontSize: 16,
                fontWeight: FontWeight.w700,
              ),
            ),
            const Text(
              'Đã trừ ẩm Kett II chuẩn',
              style: TextStyle(color: muted, fontSize: 12),
            ),
          ],
        ),
        const SizedBox(height: 10),
        if (filtered.isEmpty)
          Container(
            padding: const EdgeInsets.all(32),
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: surfaceLift,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: graphite),
            ),
            child: const Column(
              children: [
                Icon(Icons.inventory_2_outlined, size: 40, color: muted),
                SizedBox(height: 10),
                Text(
                  'Không tìm thấy lô cà nào trong sổ ký gửi',
                  style: TextStyle(color: muted, fontSize: 14),
                ),
              ],
            ),
          )
        else
          ...filtered.map((item) => _consignmentCard(item)),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: const Color(0xFFFBF8F2),
            borderRadius: BorderRadius.circular(12),
border: Border.all(color: gold.withOpacity(0.4)),
          ),
          child: const Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.info_outline_rounded, color: gold, size: 20),
              SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Lưu ý nông hộ: Khối lượng trong sổ là số kg thực nhận (W_thực_nhận) đại lý đã chốt sau khi đo độ ẩm Kett II. Bạn dùng "Chốt giá thử" để giả lập tính tiền trước khi quyết định bán thật.',
                  style: TextStyle(color: ink, fontSize: 12, height: 1.4),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
Widget _summaryCard({
    required String label,
    required String value,
    required String subtitle,
    required IconData icon,
    required Color color,
    required double width,
  }) {
    return Container(
      width: width,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: surfaceLift,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: graphite),
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: color.withOpacity(0.12),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: color, size: 24),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    color: muted,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.5,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  value,
                  style: const TextStyle(
                    color: ink,
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: const TextStyle(color: muted, fontSize: 11),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _consignmentCard(VirtualConsignment item) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: surfaceLift,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: graphite),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                decoration: BoxDecoration(
                  color: forest.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  item.id,
                  style: const TextStyle(
                    color: forest,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  item.dealer,
                  style: const TextStyle(
                    color: ink,
fontSize: 15,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: statusGreen.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: const Text(
                  'ĐANG GỬI KHO',
                  style: TextStyle(
                    color: statusGreen,
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Khối lượng thực nhận (W_thực_nhận):',
                      style: TextStyle(color: muted, fontSize: 12),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${formatQuantity(item.weightKg)} kg',
                      style: const TextStyle(
                        color: forest,
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              ),
              FilledButton.icon(
                onPressed: () {
                  if (widget.onOpenSimulation != null) {
                    widget.onOpenSimulation!(item);
                  } else {
                    _showSimulationBottomSheet(item);
                  }
                },
                icon: const Icon(Icons.calculate_outlined, size: 18),
                label: const Text(
                  'Chốt giá thử',
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
                ),
                style: FilledButton.styleFrom(
                  backgroundColor: forest,
                  foregroundColor: surfaceLift,
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                ),
              ),
            ],
          ),
          if (item.note.isNotEmpty) ...[
            const SizedBox(height: 10),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: canvas,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                'Ghi chú: ${item.note}',
                style: const TextStyle(color: muted, fontSize: 12),
),
            ),
          ],
        ],
      ),
    );
  }
}
