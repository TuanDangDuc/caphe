import 'package:flutter/material.dart';
import '../../../theme/app_theme.dart';
import '../../../ui/widgets/ui_kit.dart';
import 'advance_screen.dart';
import 'dealer_screen.dart';
import 'consignment_ledger_screen.dart'; // import thêm màn hình sổ ký gửi ảo

class PartnerHubScreen extends StatefulWidget {
  const PartnerHubScreen({super.key, required this.isWide, this.initialTab = 0});
  final bool isWide;
  final int initialTab;

  @override
  State<PartnerHubScreen> createState() => _PartnerHubScreenState();
}

class _PartnerHubScreenState extends State<PartnerHubScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    // Tăng số lượng tab lên 3 để chứa thêm Sổ ký gửi ảo
    _tabController = TabController(length: 3, vsync: this, initialIndex: widget.initialTab);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: Column(
        children: [
          if (!widget.isWide)
            const PageHead(
              title: 'Đối tác & ký gửi',
              subtitle: 'Sổ ký gửi, khoản ứng trước và danh bạ đại lý',
              showBack: false,
            ),
          Container(
            color: surfaceLift,
            padding: EdgeInsets.symmetric(
                horizontal: widget.isWide ? 32 : 16, vertical: 8),
            child: Container(
              height: 48,
              decoration: BoxDecoration(
                color: const Color(0xFFF5F4EF),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: graphite),
              ),
              child: TabBar(
                controller: _tabController,
                indicator: BoxDecoration(
                  color: forest,
                  borderRadius: BorderRadius.circular(10),
                ),
                indicatorSize: TabBarIndicatorSize.tab,
                labelColor: surfaceLift,
                unselectedLabelColor: ink,
                labelPadding: const EdgeInsets.symmetric(horizontal: 4),
                labelStyle:
                    const TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
                unselectedLabelStyle:
                    const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                dividerColor: Colors.transparent,
                tabs: const [
                  Tab(
                    iconMargin: EdgeInsets.zero,
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.inventory_2_outlined, size: 18),
                          SizedBox(width: 6),
                          Text('Sổ ký gửi'),
                        ],
                      ),
                    ),
                  ),
                  Tab(
                    iconMargin: EdgeInsets.zero,
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.account_balance_wallet_rounded, size: 18),
                          SizedBox(width: 6),
                          Text('Sổ khoản ứng'),
                        ],
                      ),
                    ),
                  ),
                  Tab(
                    iconMargin: EdgeInsets.zero,
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.storefront_rounded, size: 18),
                          SizedBox(width: 6),
                          Text('Danh bạ đại lý'),
                        ],
                      ),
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
                ConsignmentLedgerScreen(isWide: widget.isWide),
                AdvanceScreen(isWide: widget.isWide),
                DealerScreen(isWide: widget.isWide),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
