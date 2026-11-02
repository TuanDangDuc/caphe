import 'package:flutter/material.dart';
import '../../../models/price_closure.dart';
import '../../../models/virtual_consignment.dart';
import '../../../screens/weighing_and_settlement_screen.dart';
import '../../../theme/app_theme.dart';
import 'kett_lookup_screen.dart';
import 'settlement_screen.dart';
import 'weighing_screen.dart';

class TransactionHubScreen extends StatefulWidget {
  const TransactionHubScreen({
    super.key,
    required this.isWide,
    this.initialTab = 0,
    required this.consignments,
    required this.initialConsignmentId,
    required this.advanceBalances,
    required this.onSaveConsignment,
    required this.onFinalize,
  });

  final bool isWide;
  final int initialTab;
  final List<VirtualConsignment> consignments;
  final String? initialConsignmentId;
  final Map<String, double> advanceBalances;
  final ValueChanged<VirtualConsignment> onSaveConsignment;
  final ValueChanged<PriceClosure> onFinalize;

  @override
  State<TransactionHubScreen> createState() => _TransactionHubScreenState();
}

class _TransactionHubScreenState extends State<TransactionHubScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this, initialIndex: widget.initialTab);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          color: surfaceLift,
          padding: EdgeInsets.symmetric(horizontal: widget.isWide ? 32 : 16, vertical: 8),
          child: Container(
            height: 48,
            decoration: BoxDecoration(
              color: const Color(0xFFF5F4EF),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: graphite),
            ),
            child: TabBar(
              controller: _tabController,
              isScrollable: !widget.isWide,
              indicator: BoxDecoration(
                color: forest,
                borderRadius: BorderRadius.circular(10),
              ),
              indicatorSize: TabBarIndicatorSize.tab,
              labelColor: surfaceLift,
              unselectedLabelColor: ink,
              labelStyle: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
              unselectedLabelStyle: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
              dividerColor: Colors.transparent,
              tabs: const [
                Tab(
                  iconMargin: EdgeInsets.zero,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.scale_rounded, size: 16),
                      SizedBox(width: 6),
                      Text('Phiếu cân'),
                    ],
                  ),
                ),
                Tab(
                  iconMargin: EdgeInsets.zero,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.calculate_rounded, size: 16),
                      SizedBox(width: 6),
                      Text('Cân & Chốt bán'),
                    ],
                  ),
                ),
                Tab(
                  iconMargin: EdgeInsets.zero,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.price_change_rounded, size: 16),
                      SizedBox(width: 6),
                      Text('Đã chốt giá'),
                    ],
                  ),
                ),
                Tab(
                  iconMargin: EdgeInsets.zero,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.tune_rounded, size: 16),
                      SizedBox(width: 6),
                      Text('Bảng trừ ẩm'),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        Expanded(
          child: TabBarView(
            controller: _tabController,
            children: [
              WeighingScreen(isWide: widget.isWide),
              WeighingAndSettlementScreen(
                isWide: widget.isWide,
                consignments: widget.consignments,
                initialConsignmentId: widget.initialConsignmentId,
                advanceBalances: widget.advanceBalances,
                onSaveConsignment: widget.onSaveConsignment,
                onFinalize: widget.onFinalize,
              ),
              SettlementScreen(isWide: widget.isWide),
              KettLookupScreen(isWide: widget.isWide),
            ],
          ),
        ),
      ],
    );
  }
}

