import 'package:flutter/material.dart';
import '../../../theme/app_theme.dart';
import 'crop_season_screen.dart';
import 'expense_screen.dart';

class ProductionHubScreen extends StatefulWidget {
  const ProductionHubScreen({super.key, required this.isWide, this.initialTab = 0});
  final bool isWide;
  final int initialTab;

  @override
  State<ProductionHubScreen> createState() => _ProductionHubScreenState();
}

class _ProductionHubScreenState extends State<ProductionHubScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this, initialIndex: widget.initialTab);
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
              indicator: BoxDecoration(
                color: forest,
                borderRadius: BorderRadius.circular(10),
              ),
              indicatorSize: TabBarIndicatorSize.tab,
              labelColor: surfaceLift,
              unselectedLabelColor: ink,
              labelStyle: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
              unselectedLabelStyle: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
              dividerColor: Colors.transparent,
              tabs: const [
                Tab(
                  iconMargin: EdgeInsets.zero,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.receipt_long_rounded, size: 18),
                      SizedBox(width: 8),
                      Text('Nhật ký chi phí'),
                    ],
                  ),
                ),
                Tab(
                  iconMargin: EdgeInsets.zero,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.grass_rounded, size: 18),
                      SizedBox(width: 8),
                      Text('Mùa vụ canh tác'),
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
              ExpenseScreen(isWide: widget.isWide),
              CropSeasonScreen(isWide: widget.isWide),
            ],
          ),
        ),
      ],
    );
  }
}

