import 'package:flutter/material.dart';

import '../data/demo_records.dart';
import '../data/destinations.dart';
import '../features/auth/auth_screen.dart';
import '../features/auth/auth_service.dart';
import '../features/partner/data/partner_mock_repository.dart';
import '../features/partner/partner.dart';
import '../features/production/data/production_mock_repository.dart';
import '../features/production/production.dart';
import '../features/transaction/data/transaction_mock_repository.dart';
import '../features/transaction/transaction.dart';
import '../models/farm_record.dart';
import '../models/price_closure.dart';
import '../models/virtual_consignment.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';
import '../widgets/brand_mark.dart';
import '../widgets/create_record_sheet.dart';
import '../widgets/desktop_sidebar.dart';
import '../widgets/mobile_navigation.dart';
import '../widgets/top_bar.dart';
import '../widgets/year_picker.dart';
import 'dashboard_screen.dart';

class FarmShell extends StatefulWidget {
  const FarmShell({super.key});

  @override
  State<FarmShell> createState() => _FarmShellState();
}

class _FarmShellState extends State<FarmShell> {
  int selectedIndex = 0;
  int? subTabIndex;
  int selectedYear = DateTime.now().year;
  int monthlyMetricPage = 2;
  String? activeConsignmentId;

  final searchController = TextEditingController();
  String searchText = '';

  final virtualConsignments = <VirtualConsignment>[
    const VirtualConsignment(
      id: 'KG-081',
      dealer: 'Đại lý Minh Phát',
      cropYear: 2025,
      weightKg: 4500,
      note: 'Gửi cà nhân xô 15 độ ẩm',
    ),
    const VirtualConsignment(
      id: 'KG-082',
      dealer: 'Đại lý Cường Thịnh',
      cropYear: 2025,
      weightKg: 2800,
      note: 'Gửi cà tươi chín 95%',
    ),
  ];

  final pageRecords = <int, List<FarmRecord>>{
    for (final entry in demoRecords.entries)
      entry.key: [...entry.value],
  };

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  // Đăng xuất khỏi ứng dụng.
  Future<void> _logout() async {
    final shouldLogout = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          icon: const Icon(Icons.logout_rounded),
          title: const Text('Xác nhận đăng xuất'),
          content: const Text(
            'Bạn có chắc chắn muốn đăng xuất khỏi ứng dụng không?',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, false);
              },
              child: const Text('Hủy'),
            ),
            FilledButton(
              onPressed: () {
                Navigator.pop(dialogContext, true);
              },
              child: const Text('Đăng xuất'),
            ),
          ],
        );
      },
    );
if (shouldLogout != true || !mounted) return;

    await AuthService.logout();

    if (!mounted) return;

    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(
        builder: (_) => const AuthScreen(),
      ),
      (route) => false,
    );
  }

  List<FarmRecord> get records {
    final visible = pageRecords[selectedIndex] ?? <FarmRecord>[];

    if (searchText.trim().isEmpty) return visible;

    final query = searchText.toLowerCase();

    return visible
        .where(
          (record) =>
              record.title.toLowerCase().contains(query) ||
              record.subtitle.toLowerCase().contains(query) ||
              record.status.toLowerCase().contains(query),
        )
        .toList();
  }

  Future<void> confirmDeleteRecord(FarmRecord record) async {
    final shouldDelete = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        icon: const Icon(
          Icons.delete_outline_rounded,
          color: statusRed,
        ),
        title: const Text('Xóa bản ghi?'),
        content: Text(
          'Bạn có chắc muốn xóa “${record.title}” khỏi sổ ghi chép?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Hủy'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            style: FilledButton.styleFrom(
              backgroundColor: statusRed,
              foregroundColor: surfaceLift,
            ),
            child: const Text('Xóa bản ghi'),
          ),
        ],
      ),
    );

    if (shouldDelete != true || !mounted) return;

    setState(() {
      pageRecords[selectedIndex]?.remove(record);
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Đã xóa ${record.title}'),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void selectPage(int index, {int? subTab}) {
    setState(() {
      selectedIndex = index.clamp(0, destinations.length - 1);
      subTabIndex = subTab;
      searchText = '';
      searchController.clear();
    });
  }

  Future<void> showRecordForm({FarmRecord? record}) async {
    final destination = destinations[selectedIndex];

    final result = await showModalBottomSheet<FarmRecord>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => CreateRecordSheet(
        initialRecord: record,
        pageTitle: destination.title,
        pageIndex: selectedIndex,
      ),
    );

    if (result == null || !mounted) return;

    setState(() {
      final page = pageRecords.putIfAbsent(selectedIndex, () => []);

      if (record == null) {
        page.insert(0, result);
      } else {
        final index = page.indexOf(record);
        if (index != -1) page[index] = result;
      }
    });

    ScaffoldMessenger.of(context).showSnackBar(
SnackBar(
        content: Text(
          record == null
              ? 'Đã thêm ${destination.title.toLowerCase()}'
              : 'Đã cập nhật ${destination.title.toLowerCase()}',
        ),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }
  Future<void> addCropYear() async {
    final year = await showDialog<int>(
      context: context,
      builder: (_) => CropYearDialog(initialYear: selectedYear),
    );

    if (year == null || !mounted) return;

    if (year < 1 || year > 9999) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Vui lòng nhập năm hợp lệ từ 1 đến 9999.'),
        ),
      );
      return;
    }

    setState(() => selectedYear = year);
  }

  void addVirtualConsignment(VirtualConsignment consignment) {
    setState(() {
      activeConsignmentId = consignment.id;
      virtualConsignments.insert(0, consignment);

      pageRecords.putIfAbsent(5, () => []).insert(
        0,
        FarmRecord(
          title: 'Ký gửi ảo ${consignment.id}',
          subtitle: '${consignment.dealer} · ${consignment.note}',
          status: 'Tồn kho ảo',
          value: '${consignment.weightKg.toStringAsFixed(2)} kg',
          icon: Icons.inventory_2_outlined,
          year: consignment.cropYear,
          month: DateTime.now().month,
          statistic: consignment.weightKg,
        ),
      );
    });
  }

  void openSettlementFor(VirtualConsignment consignment) {
    setState(() {
      activeConsignmentId = consignment.id;
      selectedIndex = 2;
      subTabIndex = 1;
      searchText = '';
      searchController.clear();
    });
  }

  void finalizePrice(PriceClosure closure) {
    final index = virtualConsignments.indexWhere(
      (item) => item.id == closure.consignmentId,
    );

    if (index < 0 ||
        closure.weightKg > virtualConsignments[index].weightKg) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Tồn kho ảo không đủ để chốt số lượng này.'),
        ),
      );
      return;
    }

    final current = virtualConsignments[index];
    final availableAdvance = _advanceBalances[current.dealer] ?? 0;

    if (closure.advance > availableAdvance) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Khoản ứng còn lại của ${current.dealer} là '
            '${formatCurrency(availableAdvance)} đ.',
          ),
        ),
      );
      return;
    }

    final remaining = current.weightKg - closure.weightKg;

    setState(() {
      var advanceToApply = closure.advance;
      final dealerAdvances = pageRecords[4] ?? <FarmRecord>[];

      for (var advanceIndex = 0;
          advanceIndex < dealerAdvances.length && advanceToApply > 0;
          advanceIndex++) {
        final record = dealerAdvances[advanceIndex];

        if (!record.subtitle
            .toLowerCase()
            .contains(current.dealer.toLowerCase())) {
          continue;
        }

        final balance = record.statistic ?? 0;
        if (balance <= 0) continue;

        final applied =
            balance < advanceToApply ? balance : advanceToApply;
final newBalance = balance - applied;
        advanceToApply -= applied;

        dealerAdvances[advanceIndex] = FarmRecord(
          title: record.title,
          subtitle: record.subtitle,
          status: newBalance <= 0 ? 'Đã tất toán' : record.status,
          value: '${formatCurrency(newBalance)} đ',
          icon: record.icon,
          tone: record.tone,
          year: record.year,
          month: record.month,
          statistic: newBalance,
        );
      }

      if (remaining < 0.01) {
        virtualConsignments.removeAt(index);
      } else {
        virtualConsignments[index] = VirtualConsignment(
          id: current.id,
          dealer: current.dealer,
          cropYear: current.cropYear,
          weightKg: remaining,
          note: current.note,
        );
      }

      final consignmentRecordIndex = pageRecords[5]!.indexWhere(
        (record) =>
            record.title == 'Ký gửi ảo ${closure.consignmentId}',
      );

      if (consignmentRecordIndex != -1) {
        if (remaining < 0.01) {
          pageRecords[5]!.removeAt(consignmentRecordIndex);
        } else {
          final record = pageRecords[5]![consignmentRecordIndex];

          pageRecords[5]![consignmentRecordIndex] = FarmRecord(
            title: record.title,
            subtitle: record.subtitle,
            status: record.status,
            value: '${remaining.toStringAsFixed(2)} kg',
            icon: record.icon,
            year: record.year,
            month: record.month,
            statistic: remaining,
          );
        }
      }

      pageRecords.putIfAbsent(6, () => []).insert(
        0,
        FarmRecord(
          title: 'Chốt thật · ${closure.consignmentId}',
          subtitle:
              'Vụ mùa ${closure.cropYear}–${closure.cropYear + 1} · '
              '${current.dealer}',
          status: 'Đã chốt thật',
          value: '${formatCurrency(closure.total)} đ',
          icon: Icons.price_change_rounded,
          year: closure.cropYear,
          month: closure.month,
          statistic: closure.total,
        ),
      );
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Đã chốt thật và trừ tồn kho ký gửi ảo.'),
      ),
    );
  }
  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isWide = constraints.maxWidth >= 900;

        if (isWide) {
          return Scaffold(
            body: Row(
              children: [
                DesktopSidebar(
  selectedIndex: selectedIndex,
  onSelect: selectPage,
  onLogout: _logout,
),
                Expanded(
                  child: Column(
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: TopBar(
                              onRefresh: () => setState(() {}),
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.only(right: 20),
                            child: OutlinedButton.icon(
                              onPressed: _logout,
                              icon: const Icon(Icons.logout_rounded),
                              label: const Text('Đăng xuất'),
                            ),
                          ),
                        ],
                      ),
                      Expanded(
                        child: _buildPage(isWide: true),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        }

        return Scaffold(
          appBar: AppBar(
            leadingWidth: 55,
            leading: const Padding(
              padding: EdgeInsets.only(left: 16),
              child: BrandMark(size: 35),
            ),
            title: Text(
              destinations[
                selectedIndex.clamp(0, destinations.length - 1)
              ].title,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: forest,
              ),
            ),
            actions: [
              IconButton(
                tooltip: 'Thông báo',
                onPressed: () => _showNotice(context),
                icon: const Icon(Icons.notifications_none_rounded),
              ),
              IconButton(
                tooltip: 'Đăng xuất',
                onPressed: _logout,
                icon: const Icon(Icons.logout_rounded),
              ),
              const SizedBox(width: 8),
            ],
          ),
          body: _buildPage(isWide: false),
          bottomNavigationBar: MobileNavigation(
            selectedIndex: selectedIndex,
            onSelect: selectPage,
          ),
          floatingActionButton: null,
        );
      },
    );
  }

  Widget _buildPage({required bool isWide}) {
    switch (selectedIndex) {
      case 0:
        return DashboardScreen(
          isWide: isWide,
          selectedYear: selectedYear,
          onYearChanged: (year) {
            setState(() => selectedYear = year);
},
          availableYears: _availableYears,
          onAddYear: addCropYear,
          annualStats: _annualStats,
          monthlyStats: _monthlyStats,
          monthlyMetricPage: monthlyMetricPage,
          onMonthlyMetricChanged: (page) {
            setState(() => monthlyMetricPage = page);
          },
          onCreate: () => selectPage(1, subTab: 1),
          onOpenPage: (page, [subTab]) {
            selectPage(page, subTab: subTab);
          },
        );

      case 1:
        return ProductionHubScreen(
          key: ValueKey('prod_${selectedYear}_$subTabIndex'),
          isWide: isWide,
          initialTab: subTabIndex ?? 0,
        );

      case 2:
        return TransactionHubScreen(
          key: ValueKey('trans_${selectedYear}_$subTabIndex'),
          isWide: isWide,
          initialTab: subTabIndex ?? 0,
          consignments: virtualConsignments,
          initialConsignmentId: activeConsignmentId,
          advanceBalances: _advanceBalances,
          onSaveConsignment: addVirtualConsignment,
          onFinalize: finalizePrice,
        );

      case 3:
        return PartnerHubScreen(
          key: ValueKey('part_${selectedYear}_$subTabIndex'),
          isWide: isWide,
          initialTab: subTabIndex ?? 0,
        );

      default:
        return DashboardScreen(
          isWide: isWide,
          selectedYear: selectedYear,
          onYearChanged: (year) {
            setState(() => selectedYear = year);
          },
          availableYears: _availableYears,
          onAddYear: addCropYear,
          annualStats: _annualStats,
          monthlyStats: _monthlyStats,
          monthlyMetricPage: monthlyMetricPage,
          onMonthlyMetricChanged: (page) {
            setState(() => monthlyMetricPage = page);
          },
          onCreate: () => selectPage(1, subTab: 1),
          onOpenPage: (page, [subTab]) {
            selectPage(page, subTab: subTab);
          },
        );
    }
  }
Map<int, double> _annualTotal(int pageIndex) {
    final total = <int, double>{};

    for (final record in pageRecords[pageIndex] ?? const <FarmRecord>[]) {
      final value = record.statistic;

      if (value != null) {
        total.update(
          record.year,
          (sum) => sum + value,
          ifAbsent: () => value,
        );
      }
    }

    return total;
  }

  Map<String, double> get _annualStats {
    final seasons = productionRepo.getSeasons();
    final expenses = productionRepo.getExpenses();
    final loans = partnerRepo.getLoans();
    final tickets = transactionRepo.getTickets();
    final settlements = transactionRepo.getSettlements();

    final totalCrop = seasons.fold(
      0.0,
      (sum, s) => sum + (s.tongCaTuoiKg ?? 0),
    );

    final totalExpense = expenses.fold(
      0.0,
      (sum, e) => sum + e.soTien,
    );

    final totalLoan = loans.fold(
      0.0,
      (sum, l) => sum + l.soTienGoc,
    );

    final totalTicket = tickets.fold(
      0.0,
      (sum, t) => sum + t.khoiLuongThucNhanKg,
    );

    final totalSettled = settlements.fold(
      0.0,
      (sum, s) => sum + s.tongTienBan,
    );

    return {
      'Sản lượng mùa vụ': totalCrop > 0
          ? totalCrop
          : (_annualTotal(1)[selectedYear] ?? 0),
      'Chi phí': totalExpense > 0
          ? totalExpense
          : (_annualTotal(2)[selectedYear] ?? 0),
      'Khoản ứng': totalLoan > 0
          ? totalLoan
          : (_annualTotal(4)[selectedYear] ?? 0),
      'Phiếu cân': totalTicket > 0
          ? totalTicket
          : (_annualTotal(5)[selectedYear] ?? 0),
      'Đã chốt giá': totalSettled > 0
          ? totalSettled
          : (_annualTotal(6)[selectedYear] ?? 0),
    };
  }

  Map<String, double> get _advanceBalances {
    final balances = <String, double>{};

    for (final loan in partnerRepo.getLoans()) {
      if (!loan.daTatToan && loan.duNoConLai > 0) {
        balances.update(
          loan.tenDaiLy,
          (sum) => sum + loan.duNoConLai,
          ifAbsent: () => loan.duNoConLai,
        );
      }
    }

    if (balances.isEmpty) {
      for (final record in pageRecords[4] ?? const <FarmRecord>[]) {
        final dealer = record.subtitle.split('·').first.trim();
        final value = record.statistic ?? 0;

        if (dealer.isEmpty || value <= 0) continue;

        balances.update(
          dealer,
          (sum) => sum + value,
          ifAbsent: () => value,
        );
      }
    }

    return balances;
  }

  List<int> get _availableYears {
    final years = <int>{DateTime.now().year, selectedYear};

    for (final page in pageRecords.values) {
      years.addAll(page.map((record) => record.year));
    }

    return years.toList()..sort((a, b) => b.compareTo(a));
  }

  Map<int, double> get _monthlyStats {
    final totals = <int, double>{
      for (var month = 1; month <= 12; month++) month: 0,
    };

    for (final record
in pageRecords[monthlyMetricPage] ?? const <FarmRecord>[]) {
      if (record.year != selectedYear || record.statistic == null) {
        continue;
      }

      totals.update(
        record.month,
        (sum) => sum + record.statistic!,
        ifAbsent: () => record.statistic!,
      );
    }

    return totals;
  }
}

void _showNotice(BuildContext context) {
  ScaffoldMessenger.of(context).showSnackBar(
    const SnackBar(
      content: Text('Bạn đã cập nhật đến dữ liệu mới nhất.'),
      behavior: SnackBarBehavior.floating,
    ),
  );
}
