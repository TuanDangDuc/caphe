import 'package:flutter/material.dart';

import '../../../theme/app_theme.dart';
import '../../../ui/widgets/ui_kit.dart';
import 'kett_lookup_screen.dart';
import 'real_price_closure_screen.dart';
import 'season_settlement_screen.dart';
import 'weighing_screen.dart';

/// Hub bán & chốt: phiếu cân, chốt giá thật, quyết toán, tra cứu độ ẩm.
/// [embedded] = true khi là tab trong AppShell (không có nút quay lại).
class TransactionSaleHubScreen extends StatefulWidget {
  const TransactionSaleHubScreen({super.key, this.embedded = false});

  final bool embedded;

  @override
  State<TransactionSaleHubScreen> createState() =>
      _TransactionSaleHubScreenState();
}

class _TransactionSaleHubScreenState extends State<TransactionSaleHubScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabs;

  @override
  void initState() {
    super.initState();
    _tabs = TabController(length: 4, vsync: this);
    _tabs.addListener(() {
      if (mounted && !_tabs.indexIsChanging) setState(() {});
    });
  }

  @override
  void dispose() {
    _tabs.dispose();
    super.dispose();
  }

  Widget _tabStrip() {
    return Container(
      height: 50,
      decoration: BoxDecoration(
        color: sandTint,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: hairline),
      ),
      child: TabBar(
        controller: _tabs,
        tabAlignment: TabAlignment.fill,
        indicator: BoxDecoration(
          color: clayDeep,
          borderRadius: BorderRadius.circular(10),
        ),
        indicatorSize: TabBarIndicatorSize.tab,
        labelColor: surfaceLift,
        unselectedLabelColor: ink,
        labelStyle: const TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w700,
        ),
        unselectedLabelStyle: const TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w600,
        ),
        labelPadding: const EdgeInsets.symmetric(horizontal: 4),
        dividerColor: Colors.transparent,
        tabs: const [
          Tab(child: FittedBox(fit: BoxFit.scaleDown, child: Text('Phiếu cân'))),
          Tab(child: FittedBox(fit: BoxFit.scaleDown, child: Text('Chốt giá'))),
          Tab(child: FittedBox(fit: BoxFit.scaleDown, child: Text('Quyết toán'))),
          Tab(child: FittedBox(fit: BoxFit.scaleDown, child: Text('Tra cứu ẩm'))),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final body = TabBarView(
      controller: _tabs,
      children: const [
        WeighingScreen(isWide: false),
        RealPriceClosureScreen(),
        SeasonSettlementScreen(),
        KettLookupScreen(isWide: false),
      ],
    );

    if (widget.embedded) {
      return SafeArea(
        child: Column(
          children: [
            const Padding(
              padding: EdgeInsets.fromLTRB(16, 10, 16, 0),
              child: PageHead(
                title: 'Bán & chốt cà',
                subtitle: 'Phiếu cân, chốt giá thật, quyết toán mùa',
                showBack: false,
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 10),
              child: _tabStrip(),
            ),
            Expanded(child: body),
          ],
        ),
      );
    }

    return Scaffold(
      backgroundColor: paper,
      appBar: AppBar(
        backgroundColor: canvas,
        foregroundColor: ink,
        elevation: 0,
        title: const Text(
          'Bán & chốt cà',
          style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
        ),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(52),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 0, 12, 10),
            child: _tabStrip(),
          ),
        ),
      ),
      body: body,
    );
  }
}
