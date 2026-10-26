import 'package:flutter/material.dart';

const forest = Color(0xFF414833);
const forestLight = Color(0xFFA4AC86);
const canvas = Color(0xFFFFFFFF);
const gold = Color(0xFFA68A64);
const ink = Color(0xFF333D29);
const muted = Color(0xFF656D4A);
const graphite = Color(0xFFC2C5AA);
const surfaceLift = Color(0xFFFFFFFF);
const irisGlow = Color(0xFF7F4F24);
const copper = Color(0xFF936639);
const statusGreen = Color(0xFF414833);
const statusRed = Color(0xFFB85F59);
const aqua = Color(0xFFB6AD90);
const coffee = Color(0xFF582F0E);

const kettIITable = <int, List<double?>>{
  15: [0.00, 0.10, 0.20, 0.37, 0.47, 0.57, 0.67, 0.77, 0.88, 0.99],
  16: [1.13, 1.24, 1.35, 1.46, 1.57, 1.68, 1.80, 1.92, 2.04, 2.16],
  17: [2.31, 2.44, 2.57, 2.70, 2.83, 2.96, 3.10, 3.24, 3.38, 3.52],
  18: [3.67, 3.81, 3.96, 4.11, 4.26, 4.41, 4.56, 4.71, 4.87, 5.03],
  19: [5.20, 5.37, 5.54, 5.71, 5.83, 6.05, 6.23, 6.41, 6.59, 6.77],
  20: [6.95, 7.13, 7.32, 7.51, 7.71, 7.91, 8.11, 8.31, 8.51, 8.71],
  21: [8.91, 9.12, 9.34, 9.56, 9.73, 10.00, 10.22, 10.44, 10.67, 10.90],
  22: [11.13, 11.36, 11.60, 11.85, 12.10, 12.35, 12.60, 12.85, 13.10, 13.36],
  23: [13.62, 13.88, 14.15, 14.43, 14.71, 14.99, 15.27, 15.55, 15.84, 16.13],
  24: [16.42, 16.71, 17.01, 17.31, 17.61, 17.91, 18.22, 18.53, 18.84, 19.15],
  25: [19.47, null, null, null, null, null, null, null, null, null],
};

double? kettIIDeduction(double moisture) {
  if (!moisture.isFinite || moisture < 15 || moisture > 25) return null;
  final tenths = (moisture * 10).round();
  final row = kettIITable[tenths ~/ 10];
  if (row == null) return null;
  return row[tenths % 10];
}

void main() {
  runApp(const CapheApp());
}

class CapheApp extends StatelessWidget {
  const CapheApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Cà Phê',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: canvas,
        colorScheme: ColorScheme.fromSeed(
          seedColor: forest,
          primary: forest,
          secondary: copper,
          tertiary: aqua,
          brightness: Brightness.light,
          surface: canvas,
          onSurface: ink,
          onPrimary: surfaceLift,
          onSecondary: ink,
          onTertiary: ink,
          outline: graphite,
        ),
        fontFamily: 'Inter',
        appBarTheme: const AppBarTheme(
          backgroundColor: canvas,
          foregroundColor: ink,
          elevation: 0,
          centerTitle: false,
          surfaceTintColor: Colors.transparent,
        ),
        navigationBarTheme: const NavigationBarThemeData(
          backgroundColor: surfaceLift,
          indicatorColor: forestLight,
          labelTextStyle: WidgetStatePropertyAll(
            TextStyle(color: muted, fontSize: 10),
          ),
        ),
        dialogTheme: const DialogThemeData(
          backgroundColor: surfaceLift,
          surfaceTintColor: Colors.transparent,
          titleTextStyle: TextStyle(
            color: ink,
            fontSize: 20,
            fontWeight: FontWeight.w700,
          ),
          contentTextStyle: TextStyle(color: muted, fontSize: 14),
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: Color(0xFFFAFAF7),
          labelStyle: const TextStyle(color: muted),
          hintStyle: const TextStyle(color: muted),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(6),
            borderSide: const BorderSide(color: graphite),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(6),
            borderSide: const BorderSide(color: graphite),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(6),
            borderSide: const BorderSide(color: irisGlow),
          ),
        ),
      ),
      home: const FarmShell(),
    );
  }
}

class FarmDestination {
  const FarmDestination(this.title, this.icon, this.selectedIcon, this.group);

  final String title;
  final IconData icon;
  final IconData selectedIcon;
  final String group;
}

const destinations = <FarmDestination>[
  FarmDestination('Tổng quan', Icons.grid_view_rounded, Icons.grid_view_rounded,
      'KHÔNG GIAN NÔNG TRẠI'),
  FarmDestination(
      'Mùa vụ', Icons.grass_outlined, Icons.grass_rounded, 'SẢN XUẤT'),
  FarmDestination(
      'Chi phí', Icons.receipt_long_outlined, Icons.receipt_long, 'SẢN XUẤT'),
  FarmDestination(
      'Đại lý', Icons.storefront_outlined, Icons.storefront, 'ĐỐI TÁC'),
  FarmDestination('Khoản ứng', Icons.account_balance_wallet_outlined,
      Icons.account_balance_wallet, 'ĐỐI TÁC'),
  FarmDestination('Phiếu cân', Icons.scale_outlined, Icons.scale, 'GIAO DỊCH'),
  FarmDestination(
      'Chốt giá', Icons.price_change_outlined, Icons.price_change, 'GIAO DỊCH'),
  FarmDestination(
      'Bảng Kett', Icons.tune_rounded, Icons.tune_rounded, 'THIẾT LẬP'),
  FarmDestination(
    'Công cụ cân & chốt',
    Icons.calculate_outlined,
    Icons.calculate_rounded,
    'GIAO DỊCH',
  ),
  FarmDestination(
    'Sổ ký gửi ảo',
    Icons.inventory_2_outlined,
    Icons.inventory_2_rounded,
    'GIAO DỊCH',
  ),
];

class FarmRecord {
  const FarmRecord({
    required this.title,
    required this.subtitle,
    required this.status,
    required this.value,
    required this.icon,
    this.tone = forest,
    this.year = 2025,
    this.month = 1,
    this.statistic,
  });

  final String title;
  final String subtitle;
  final String status;
  final String value;
  final IconData icon;
  final Color tone;
  final int year;
  final int month;
  final double? statistic;
}

class VirtualConsignment {
  const VirtualConsignment({
    required this.id,
    required this.dealer,
    required this.cropYear,
    required this.weightKg,
    required this.note,
  });

  final String id;
  final String dealer;
  final int cropYear;
  final double weightKg;
  final String note;
}

class PriceClosure {
  const PriceClosure({
    required this.consignmentId,
    required this.cropYear,
    required this.month,
    required this.weightKg,
    required this.total,
    required this.advance,
  });

  final String consignmentId;
  final int cropYear;
  final int month;
  final double weightKg;
  final double total;
  final double advance;
}

final demoRecords = <int, List<FarmRecord>>{
  1: const [
    FarmRecord(
      title: 'Mùa thu hoạch 2025–2026',
      subtitle: 'Nông hộ Nguyễn Văn Minh · Đắk Lắk',
      status: 'Đang thu hoạch',
      value: '12.480 kg',
      icon: Icons.grass_rounded,
      year: 2025,
      month: 11,
      statistic: 12480,
    ),
    FarmRecord(
      title: 'Mùa vụ 2024–2025',
      subtitle: 'Nông hộ Trần Thị Hạnh · Gia Lai',
      status: 'Đã kết thúc',
      value: '9.760 kg',
      icon: Icons.grass_rounded,
      tone: muted,
      year: 2024,
      month: 11,
      statistic: 9760,
    ),
    FarmRecord(
      title: 'Mùa vụ 2024–2025',
      subtitle: 'Nông hộ Nguyễn Văn Minh · Đắk Lắk',
      status: 'Đã kết thúc',
      value: '11.220 kg',
      icon: Icons.grass_rounded,
      tone: muted,
      year: 2024,
      month: 12,
      statistic: 11220,
    ),
  ],
  2: const [
    FarmRecord(
      title: 'Phân bón đợt 2',
      subtitle: 'Mùa thu hoạch 2025–2026 · 18 thg 10, 2025',
      status: 'Đã ghi nhận',
      value: '8.500.000 đ',
      icon: Icons.shopping_bag_outlined,
      tone: gold,
      year: 2025,
      month: 10,
      statistic: 8500000,
    ),
    FarmRecord(
      title: 'Nhân công tỉa cành',
      subtitle: 'Mùa thu hoạch 2025–2026 · 12 thg 10, 2025',
      status: 'Đã ghi nhận',
      value: '3.200.000 đ',
      icon: Icons.groups_outlined,
      tone: aqua,
      year: 2025,
      month: 10,
      statistic: 3200000,
    ),
    FarmRecord(
      title: 'Thuốc bảo vệ thực vật',
      subtitle: 'Mùa thu hoạch 2025–2026 · 06 thg 10, 2025',
      status: 'Đã ghi nhận',
      value: '1.750.000 đ',
      icon: Icons.spa_outlined,
      tone: forestLight,
      year: 2025,
      month: 10,
      statistic: 1750000,
    ),
  ],
  3: const [
    FarmRecord(
      title: 'Đại lý Minh Phát',
      subtitle: 'Nông hộ Nguyễn Văn Minh · 0903 456 789',
      status: 'Đang hoạt động',
      value: '3.250 kg',
      icon: Icons.storefront_rounded,
    ),
    FarmRecord(
      title: 'Đại lý Cường Thịnh',
      subtitle: 'Nông hộ Trần Thị Hạnh · 0912 345 678',
      status: 'Đang hoạt động',
      value: '1.820 kg',
      icon: Icons.storefront_rounded,
    ),
  ],
  4: const [
    FarmRecord(
      title: 'Ứng chăm sóc đầu vụ',
      subtitle: 'Đại lý Minh Phát · 05 thg 09, 2025',
      status: 'Còn dư nợ',
      value: '12.000.000 đ',
      icon: Icons.account_balance_wallet_rounded,
      tone: gold,
      year: 2025,
      month: 9,
      statistic: 12000000,
    ),
    FarmRecord(
      title: 'Ứng phân bón',
      subtitle: 'Đại lý Cường Thịnh · 22 thg 08, 2025',
      status: 'Còn dư nợ',
      value: '6.500.000 đ',
      icon: Icons.account_balance_wallet_rounded,
      tone: gold,
      year: 2025,
      month: 8,
      statistic: 6500000,
    ),
  ],
  5: const [
    FarmRecord(
      title: 'Phiếu cân #PC-0248',
      subtitle: 'Cà nhân · Đại lý Minh Phát · Hôm nay',
      status: 'Đã cân',
      value: '1.240 kg',
      icon: Icons.scale_rounded,
      year: 2025,
      month: 10,
      statistic: 1240,
    ),
    FarmRecord(
      title: 'Phiếu cân #PC-0247',
      subtitle: 'Cà tươi · Đại lý Cường Thịnh · Hôm qua',
      status: 'Đã cân',
      value: '2.680 kg',
      icon: Icons.scale_rounded,
      year: 2025,
      month: 10,
      statistic: 2680,
    ),
  ],
  6: const [
    FarmRecord(
      title: 'Phiếu chốt #CG-0152',
      subtitle: 'Mùa thu hoạch 2025–2026 · Hôm nay',
      status: 'Đã chốt',
      value: '42.160.000 đ',
      icon: Icons.price_change_rounded,
      year: 2025,
      month: 10,
      statistic: 42160000,
    ),
    FarmRecord(
      title: 'Phiếu chốt #CG-0151',
      subtitle: 'Mùa thu hoạch 2025–2026 · Hôm qua',
      status: 'Đã chốt',
      value: '28.740.000 đ',
      icon: Icons.price_change_rounded,
      year: 2025,
      month: 10,
      statistic: 28740000,
    ),
  ],
  7: const [
    FarmRecord(
      title: 'Barem độ ẩm 12%',
      subtitle: 'Phần lẻ 0,5 · Cập nhật 15 thg 09, 2025',
      status: 'Đang áp dụng',
      value: 'Trừ 1,5%',
      icon: Icons.tune_rounded,
    ),
    FarmRecord(
      title: 'Barem độ ẩm 13%',
      subtitle: 'Phần lẻ 0,0 · Cập nhật 15 thg 09, 2025',
      status: 'Đang áp dụng',
      value: 'Trừ 2,0%',
      icon: Icons.tune_rounded,
    ),
  ],
};

class FarmShell extends StatefulWidget {
  const FarmShell({super.key});

  @override
  State<FarmShell> createState() => _FarmShellState();
}

class _FarmShellState extends State<FarmShell> {
  int selectedIndex = 0;
  int selectedYear = DateTime.now().year;
  int monthlyMetricPage = 1;
  String? activeConsignmentId;
  final searchController = TextEditingController();
  String searchText = '';
  final virtualConsignments = <VirtualConsignment>[];
  final pageRecords = <int, List<FarmRecord>>{
    for (final entry in demoRecords.entries) entry.key: [...entry.value],
  };

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  List<FarmRecord> get records {
    final visible = pageRecords[selectedIndex] ?? <FarmRecord>[];
    if (searchText.trim().isEmpty) return visible;
    final query = searchText.toLowerCase();
    return visible
        .where((record) =>
            record.title.toLowerCase().contains(query) ||
            record.subtitle.toLowerCase().contains(query) ||
            record.status.toLowerCase().contains(query))
        .toList();
  }

  Future<void> confirmDeleteRecord(FarmRecord record) async {
    final shouldDelete = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        icon: const Icon(Icons.delete_outline_rounded, color: statusRed),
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
    setState(() => pageRecords[selectedIndex]?.remove(record));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Đã xóa ${record.title}'),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void selectPage(int index) {
    setState(() {
      selectedIndex = index;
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
      builder: (context) => _CreateRecordSheet(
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
      builder: (_) => _CropYearDialog(initialYear: selectedYear),
    );
    if (year == null || !mounted) return;
    if (year < 1 || year > 9999) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('Vui lòng nhập năm hợp lệ từ 1 đến 9999.')),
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
      selectedIndex = 8;
      searchText = '';
      searchController.clear();
    });
  }

  void finalizePrice(PriceClosure closure) {
    final index = virtualConsignments.indexWhere(
      (item) => item.id == closure.consignmentId,
    );
    if (index < 0 || closure.weightKg > virtualConsignments[index].weightKg) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('Tồn kho ảo không đủ để chốt số lượng này.')),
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
            '${_formatCurrency(availableAdvance)} đ.',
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
        final applied = balance < advanceToApply ? balance : advanceToApply;
        final newBalance = balance - applied;
        advanceToApply -= applied;
        dealerAdvances[advanceIndex] = FarmRecord(
          title: record.title,
          subtitle: record.subtitle,
          status: newBalance <= 0 ? 'Đã tất toán' : record.status,
          value: '${_formatCurrency(newBalance)} đ',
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
        (record) => record.title == 'Ký gửi ảo ${closure.consignmentId}',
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
                  'Vụ mùa ${closure.cropYear}–${closure.cropYear + 1} · ${current.dealer}',
              status: 'Đã chốt thật',
              value: '${_formatCurrency(closure.total)} đ',
              icon: Icons.price_change_rounded,
              year: closure.cropYear,
              month: closure.month,
              statistic: closure.total,
            ),
          );
    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Đã chốt thật và trừ tồn kho ký gửi ảo.')),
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
                _DesktopSidebar(
                  selectedIndex: selectedIndex,
                  onSelect: selectPage,
                ),
                Expanded(
                  child: Column(
                    children: [
                      _TopBar(onRefresh: () => setState(() {})),
                      Expanded(child: _buildPage(isWide: true)),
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
            leading: Padding(
              padding: const EdgeInsets.only(left: 16),
              child: _BrandMark(size: 35),
            ),
            title: Text(
              destinations[selectedIndex].title,
              style: const TextStyle(
                fontSize: 17,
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
              const SizedBox(width: 8),
            ],
          ),
          body: _buildPage(isWide: false),
          bottomNavigationBar: _MobileNavigation(
            selectedIndex: selectedIndex,
            onSelect: selectPage,
          ),
          floatingActionButton:
              selectedIndex == 0 || selectedIndex == 8 || selectedIndex == 9
                  ? null
                  : FloatingActionButton(
                      onPressed: showRecordForm,
                      backgroundColor: forest,
                      foregroundColor: surfaceLift,
                      shape: const CircleBorder(
                        side: BorderSide(color: graphite),
                      ),
                      child: const Icon(Icons.add_rounded),
                    ),
        );
      },
    );
  }

  Widget _buildPage({required bool isWide}) {
    if (selectedIndex == 8) {
      return _WeighingAndSettlementPage(
        isWide: isWide,
        consignments: virtualConsignments,
        initialConsignmentId: activeConsignmentId,
        advanceBalances: _advanceBalances,
        onSaveConsignment: addVirtualConsignment,
        onFinalize: finalizePrice,
      );
    }
    if (selectedIndex == 9) {
      return _VirtualConsignmentLedgerPage(
        isWide: isWide,
        consignments: virtualConsignments,
        searchController: searchController,
        searchText: searchText,
        onSearch: (value) => setState(() => searchText = value),
        onOpenSettlement: openSettlementFor,
        onOpenCalculator: () => selectPage(8),
      );
    }
    if (selectedIndex == 0) {
      return _Dashboard(
        isWide: isWide,
        selectedYear: selectedYear,
        onYearChanged: (year) => setState(() => selectedYear = year),
        availableYears: _availableYears,
        onAddYear: addCropYear,
        annualStats: _annualStats,
        monthlyStats: _monthlyStats,
        monthlyMetricPage: monthlyMetricPage,
        onMonthlyMetricChanged: (page) =>
            setState(() => monthlyMetricPage = page),
        onCreate: () {
          selectPage(1);
          WidgetsBinding.instance.addPostFrameCallback((_) => showRecordForm());
        },
        onOpenPage: selectPage,
      );
    }
    return _RecordPage(
      destination: destinations[selectedIndex],
      isWide: isWide,
      records: records,
      searchController: searchController,
      onSearch: (value) => setState(() => searchText = value),
      onCreate: () => showRecordForm(),
      onEdit: (record) => showRecordForm(record: record),
      onDelete: confirmDeleteRecord,
    );
  }

  Map<int, double> _annualTotal(int pageIndex) {
    final total = <int, double>{};
    for (final record in pageRecords[pageIndex] ?? const <FarmRecord>[]) {
      final value = record.statistic;
      if (value != null) {
        total.update(record.year, (sum) => sum + value, ifAbsent: () => value);
      }
    }
    return total;
  }

  Map<String, double> get _annualStats => {
        'Sản lượng mùa vụ': _annualTotal(1)[selectedYear] ?? 0,
        'Chi phí': _annualTotal(2)[selectedYear] ?? 0,
        'Khoản ứng': _annualTotal(4)[selectedYear] ?? 0,
        'Phiếu cân': _annualTotal(5)[selectedYear] ?? 0,
        'Đã chốt giá': _annualTotal(6)[selectedYear] ?? 0,
      };

  Map<String, double> get _advanceBalances {
    final balances = <String, double>{};
    for (final record in pageRecords[4] ?? const <FarmRecord>[]) {
      final dealer = record.subtitle.split('·').first.trim();
      final value = record.statistic ?? 0;
      if (dealer.isEmpty || value <= 0) continue;
      balances.update(dealer, (sum) => sum + value, ifAbsent: () => value);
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
      for (var month = 1; month <= 12; month++) month: 0
    };
    for (final record
        in pageRecords[monthlyMetricPage] ?? const <FarmRecord>[]) {
      if (record.year != selectedYear || record.statistic == null) continue;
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

class _BrandMark extends StatelessWidget {
  const _BrandMark({this.size = 40});

  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: surfaceLift,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: graphite),
      ),
      child: Icon(
        Icons.spa_rounded,
        size: size * .58,
        color: coffee,
      ),
    );
  }
}

class _DesktopSidebar extends StatelessWidget {
  const _DesktopSidebar({
    required this.selectedIndex,
    required this.onSelect,
  });

  final int selectedIndex;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    final groups = <String, List<int>>{
      'KHÔNG GIAN NÔNG TRẠI': [0],
      'SẢN XUẤT': [1, 2],
      'ĐỐI TÁC': [3, 4],
      'GIAO DỊCH': [5, 6, 8, 9],
      'THIẾT LẬP': [7],
    };
    return Container(
      width: 248,
      color: canvas,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(22, 25, 16, 30),
            child: Row(
              children: [
                _BrandMark(),
                const SizedBox(width: 11),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Cà Phê',
                        style: TextStyle(
                          color: ink,
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      SizedBox(height: 2),
                      Text(
                        'QUẢN LÝ NÔNG TRẠI',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: muted,
                          fontSize: 9,
                          letterSpacing: 1.1,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              children: [
                for (final group in groups.entries) ...[
                  Padding(
                    padding: const EdgeInsets.fromLTRB(10, 13, 8, 7),
                    child: Text(
                      group.key,
                      style: const TextStyle(
                        color: muted,
                        fontSize: 9,
                        letterSpacing: 1,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  for (final index in group.value)
                    _SidebarItem(
                      destination: destinations[index],
                      selected: selectedIndex == index,
                      onTap: () => onSelect(index),
                    ),
                ],
              ],
            ),
          ),
          Container(
            margin: const EdgeInsets.all(14),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: surfaceLift,
              borderRadius: BorderRadius.circular(13),
              border: Border.all(color: graphite),
            ),
            child: const Row(
              children: [
                CircleAvatar(
                  radius: 17,
                  backgroundColor: graphite,
                  child: Text(
                    'CF',
                    style: TextStyle(
                      color: irisGlow,
                      fontSize: 10,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Nông trại của tôi',
                        style: TextStyle(
                          color: ink,
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      SizedBox(height: 3),
                      Text(
                        'Không gian làm việc',
                        style: TextStyle(
                          color: muted,
                          fontSize: 10,
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(Icons.more_horiz_rounded, color: muted, size: 19),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SidebarItem extends StatelessWidget {
  const _SidebarItem({
    required this.destination,
    required this.selected,
    required this.onTap,
  });

  final FarmDestination destination;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 3),
      child: Material(
        color:
            selected ? forestLight.withValues(alpha: .45) : Colors.transparent,
        borderRadius: BorderRadius.circular(9),
        child: InkWell(
          borderRadius: BorderRadius.circular(9),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
            child: Row(
              children: [
                Icon(
                  selected ? destination.selectedIcon : destination.icon,
                  size: 18,
                  color: selected ? irisGlow : muted,
                ),
                const SizedBox(width: 11),
                Expanded(
                  child: Text(
                    destination.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: selected ? forest : muted,
                      fontSize: 12,
                      fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _TopBar extends StatelessWidget {
  const _TopBar({required this.onRefresh});

  final VoidCallback onRefresh;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 65,
      padding: const EdgeInsets.symmetric(horizontal: 30),
      decoration: const BoxDecoration(
        color: canvas,
        border: Border(bottom: BorderSide(color: graphite)),
      ),
      child: Row(
        children: [
          const Text(
            'Nông trại của tôi',
            style: TextStyle(color: muted, fontSize: 12),
          ),
          const Spacer(),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
            decoration: BoxDecoration(
              color: surfaceLift,
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Row(
              children: [
                Icon(Icons.circle, size: 7, color: statusGreen),
                SizedBox(width: 7),
                Text(
                  'Dữ liệu mẫu',
                  style: TextStyle(color: muted, fontSize: 10),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          IconButton(
            tooltip: 'Làm mới',
            onPressed: onRefresh,
            icon: const Icon(Icons.refresh_rounded, size: 19),
          ),
          const SizedBox(width: 8),
          const Text(
            'Thứ Hai, 26 tháng 10',
            style: TextStyle(color: muted, fontSize: 11),
          ),
        ],
      ),
    );
  }
}

class _MobileNavigation extends StatelessWidget {
  const _MobileNavigation({
    required this.selectedIndex,
    required this.onSelect,
  });

  final int selectedIndex;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    const primaryPages = [0, 1, 5, 6];
    final selectedBottom = primaryPages.contains(selectedIndex)
        ? primaryPages.indexOf(selectedIndex)
        : 4;
    return NavigationBar(
      height: 67,
      selectedIndex: selectedBottom,
      backgroundColor: surfaceLift,
      indicatorColor: forestLight,
      onDestinationSelected: (index) {
        if (index < primaryPages.length) {
          onSelect(primaryPages[index]);
          return;
        }
        showModalBottomSheet<void>(
          context: context,
          backgroundColor: surfaceLift,
          showDragHandle: true,
          builder: (context) => SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  for (final page in [2, 3, 4, 7, 8, 9])
                    ListTile(
                      leading: Icon(destinations[page].icon, color: irisGlow),
                      title: Text(destinations[page].title),
                      onTap: () {
                        Navigator.pop(context);
                        onSelect(page);
                      },
                    ),
                ],
              ),
            ),
          ),
        );
      },
      destinations: const [
        NavigationDestination(
          icon: Icon(Icons.grid_view_outlined),
          selectedIcon: Icon(Icons.grid_view_rounded),
          label: 'Tổng quan',
        ),
        NavigationDestination(
          icon: Icon(Icons.grass_outlined),
          selectedIcon: Icon(Icons.grass_rounded),
          label: 'Mùa vụ',
        ),
        NavigationDestination(
          icon: Icon(Icons.scale_outlined),
          selectedIcon: Icon(Icons.scale_rounded),
          label: 'Phiếu cân',
        ),
        NavigationDestination(
          icon: Icon(Icons.price_change_outlined),
          selectedIcon: Icon(Icons.price_change_rounded),
          label: 'Chốt giá',
        ),
        NavigationDestination(
          icon: Icon(Icons.menu_rounded),
          selectedIcon: Icon(Icons.menu_open_rounded),
          label: 'Thêm',
        ),
      ],
    );
  }
}

class _YearPicker extends StatelessWidget {
  const _YearPicker({
    required this.selectedYear,
    required this.availableYears,
    required this.onChanged,
    required this.onAddYear,
  });

  final int selectedYear;
  final List<int> availableYears;
  final ValueChanged<int> onChanged;
  final VoidCallback onAddYear;

  @override
  Widget build(BuildContext context) {
    final years = {...availableYears, selectedYear}.toList()
      ..sort((a, b) => b.compareTo(a));
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        DropdownButton<int>(
          value: selectedYear,
          dropdownColor: surfaceLift,
          underline: const SizedBox.shrink(),
          items: years
              .map((year) => DropdownMenuItem(
                    value: year,
                    child: Text('Vụ mùa $year–${year + 1}'),
                  ))
              .toList(),
          onChanged: (year) {
            if (year != null) onChanged(year);
          },
        ),
        IconButton(
          tooltip: 'Thêm năm vụ mùa',
          onPressed: onAddYear,
          icon: const Icon(Icons.add_circle_outline_rounded),
        ),
      ],
    );
  }
}

class _CropYearDialog extends StatefulWidget {
  const _CropYearDialog({required this.initialYear});

  final int initialYear;

  @override
  State<_CropYearDialog> createState() => _CropYearDialogState();
}

class _CropYearDialogState extends State<_CropYearDialog> {
  late final controller = TextEditingController(text: '${widget.initialYear}');

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  void submit() => Navigator.pop(context, int.tryParse(controller.text.trim()));

  @override
  Widget build(BuildContext context) => AlertDialog(
        title: const Text('Chọn năm vụ mùa'),
        content: TextField(
          controller: controller,
          autofocus: true,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(
            labelText: 'Năm bắt đầu vụ mùa',
            hintText: 'Ví dụ: 2032',
          ),
          onSubmitted: (_) => submit(),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Hủy'),
          ),
          FilledButton(
            onPressed: submit,
            child: const Text('Chọn năm'),
          ),
        ],
      );
}

class _Dashboard extends StatelessWidget {
  const _Dashboard({
    required this.isWide,
    required this.selectedYear,
    required this.onYearChanged,
    required this.availableYears,
    required this.onAddYear,
    required this.annualStats,
    required this.monthlyStats,
    required this.monthlyMetricPage,
    required this.onMonthlyMetricChanged,
    required this.onCreate,
    required this.onOpenPage,
  });

  final bool isWide;
  final int selectedYear;
  final ValueChanged<int> onYearChanged;
  final List<int> availableYears;
  final VoidCallback onAddYear;
  final Map<String, double> annualStats;
  final Map<int, double> monthlyStats;
  final int monthlyMetricPage;
  final ValueChanged<int> onMonthlyMetricChanged;
  final VoidCallback onCreate;
  final ValueChanged<int> onOpenPage;

  @override
  Widget build(BuildContext context) {
    final horizontalPadding = isWide ? 32.0 : 18.0;
    return ListView(
      padding:
          EdgeInsets.fromLTRB(horizontalPadding, 24, horizontalPadding, 30),
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'TỔNG KẾT NĂM $selectedYear',
                    style: const TextStyle(
                      color: muted,
                      fontSize: 9,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1.1,
                    ),
                  ),
                  const SizedBox(height: 7),
                  const Text(
                    'Sổ ghi chép nông trại',
                    style: TextStyle(
                      color: forest,
                      fontSize: 24,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -.5,
                    ),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'Theo dõi số liệu và hoạt động trong năm.',
                    style: TextStyle(color: muted, fontSize: 12),
                  ),
                ],
              ),
            ),
            if (isWide) ...[
              _YearPicker(
                selectedYear: selectedYear,
                availableYears: availableYears,
                onChanged: onYearChanged,
                onAddYear: onAddYear,
              ),
              const SizedBox(width: 12),
              FilledButton.icon(
                onPressed: onCreate,
                icon: const Icon(Icons.add_rounded, size: 18),
                label: const Text('Thêm mùa vụ'),
                style: FilledButton.styleFrom(
                  backgroundColor: forest,
                  foregroundColor: surfaceLift,
                  side: const BorderSide(color: graphite),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 13,
                  ),
                ),
              ),
            ],
          ],
        ),
        if (!isWide) ...[
          const SizedBox(height: 15),
          Align(
            alignment: Alignment.centerLeft,
            child: _YearPicker(
              selectedYear: selectedYear,
              availableYears: availableYears,
              onChanged: onYearChanged,
              onAddYear: onAddYear,
            ),
          ),
        ],
        const SizedBox(height: 22),
        _MetricsGrid(isWide: isWide, annualStats: annualStats),
        const SizedBox(height: 18),
        if (isWide)
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                flex: 6,
                child: _MonthlyStatsCard(
                  year: selectedYear,
                  values: monthlyStats,
                  selectedPage: monthlyMetricPage,
                  onMetricChanged: onMonthlyMetricChanged,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                flex: 4,
                child: _FeaturedSeasonCard(onTap: () => onOpenPage(1)),
              ),
            ],
          )
        else ...[
          const _FeaturedSeasonCard(),
          const SizedBox(height: 14),
          _MonthlyStatsCard(
            year: selectedYear,
            values: monthlyStats,
            selectedPage: monthlyMetricPage,
            onMetricChanged: onMonthlyMetricChanged,
          ),
        ],
        const SizedBox(height: 18),
        _RecentActivity(onOpenPage: onOpenPage),
        const SizedBox(height: 14),
        if (!isWide) _QuickActions(onTap: onOpenPage),
      ],
    );
  }
}

class _MetricsGrid extends StatelessWidget {
  const _MetricsGrid({
    required this.isWide,
    required this.annualStats,
  });

  final bool isWide;
  final Map<String, double> annualStats;

  @override
  Widget build(BuildContext context) {
    final metrics = [
      _Metric(
        'Sản lượng mùa vụ',
        _formatQuantity(annualStats['Sản lượng mùa vụ'] ?? 0),
        'kg',
        'Tổng mùa vụ trong năm',
        Icons.spa_rounded,
        forest,
      ),
      _Metric(
        'Chi phí',
        _formatCurrency(annualStats['Chi phí'] ?? 0),
        'đ',
        'Tổng chi phí đã ghi',
        Icons.account_balance_wallet_rounded,
        irisGlow,
      ),
      _Metric(
        'Khoản ứng',
        _formatCurrency(annualStats['Khoản ứng'] ?? 0),
        'đ',
        'Tổng khoản ứng đã ghi',
        Icons.receipt_long_rounded,
        gold,
      ),
      _Metric(
        'Phiếu cân',
        _formatQuantity(annualStats['Phiếu cân'] ?? 0),
        'kg',
        'Khối lượng phiếu cân',
        Icons.scale_rounded,
        forestLight,
      ),
      _Metric(
        'Đã chốt giá',
        _formatCurrency(annualStats['Đã chốt giá'] ?? 0),
        'đ',
        'Tổng giao dịch đã chốt',
        Icons.show_chart_rounded,
        irisGlow,
      ),
    ];
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: metrics.length,
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: isWide ? 4 : 2,
        crossAxisSpacing: 11,
        mainAxisSpacing: 11,
        mainAxisExtent: isWide ? 132 : 123,
      ),
      itemBuilder: (context, index) => _MetricCard(metric: metrics[index]),
    );
  }
}

String _formatQuantity(double value) => value.round().toString();

String _formatCurrency(double value) {
  if (value >= 1000000000) {
    return '${(value / 1000000000).toStringAsFixed(1)} tỷ';
  }
  if (value >= 1000000) {
    return '${(value / 1000000).toStringAsFixed(1)} tr';
  }
  return value.round().toString();
}

class _Metric {
  const _Metric(
    this.label,
    this.value,
    this.unit,
    this.note,
    this.icon,
    this.tone,
  );

  final String label;
  final String value;
  final String unit;
  final String note;
  final IconData icon;
  final Color tone;
}

class _MetricCard extends StatelessWidget {
  const _MetricCard({required this.metric});

  final _Metric metric;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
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
              Expanded(
                child: Text(
                  metric.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: muted, fontSize: 10),
                ),
              ),
              Container(
                width: 30,
                height: 30,
                decoration: BoxDecoration(
                  color: graphite,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Icon(metric.icon, size: 16, color: metric.tone),
              ),
            ],
          ),
          const Spacer(),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: RichText(
              text: TextSpan(
                style: const TextStyle(
                  color: ink,
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -.7,
                ),
                children: [
                  TextSpan(text: metric.value),
                  TextSpan(
                    text: ' ${metric.unit}',
                    style: const TextStyle(
                      color: muted,
                      fontSize: 10,
                      fontWeight: FontWeight.w500,
                      letterSpacing: 0,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 3),
          Text(
            metric.note,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(color: muted, fontSize: 9),
          ),
        ],
      ),
    );
  }
}

class _FeaturedSeasonCard extends StatelessWidget {
  const _FeaturedSeasonCard({this.onTap});

  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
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
              const Expanded(
                child: Text(
                  'MÙA VỤ NỔI BẬT',
                  style: TextStyle(
                    color: muted,
                    fontSize: 9,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
                decoration: BoxDecoration(
                  color: surfaceLift,
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(color: graphite),
                ),
                child: const Text(
                  'ĐANG THU HOẠCH',
                  style: TextStyle(
                    color: statusGreen,
                    fontSize: 8,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 15),
          const Text(
            'Mùa thu hoạch 2025–2026',
            style: TextStyle(
              color: ink,
              fontSize: 17,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 4),
          const Text(
            'Nguyễn Văn Minh  ·  Đắk Lắk',
            style: TextStyle(color: muted, fontSize: 10),
          ),
          const SizedBox(height: 17),
          const Row(
            children: [
              Expanded(
                child: _SeasonValue(label: 'CÀ NHÂN', value: '12.480 kg'),
              ),
              Expanded(
                child: _SeasonValue(label: 'HẠO HỤT', value: '18,4%'),
              ),
              Expanded(
                child: _SeasonValue(label: 'LỢI NHUẬN', value: '46,2 tr'),
              ),
            ],
          ),
          if (onTap != null) ...[
            const SizedBox(height: 15),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed: onTap,
                style: TextButton.styleFrom(
                  foregroundColor: irisGlow,
                  padding: EdgeInsets.zero,
                ),
                child: const Text('Xem mùa vụ  →'),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _SeasonValue extends StatelessWidget {
  const _SeasonValue({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            color: muted,
            fontSize: 8,
            letterSpacing: .8,
          ),
        ),
        const SizedBox(height: 5),
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: Text(
            value,
            style: const TextStyle(
              color: ink,
              fontSize: 13,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ],
    );
  }
}

class _MonthlyStatsCard extends StatelessWidget {
  const _MonthlyStatsCard({
    required this.year,
    required this.values,
    required this.selectedPage,
    required this.onMetricChanged,
  });

  final int year;
  final Map<int, double> values;
  final int selectedPage;
  final ValueChanged<int> onMetricChanged;

  @override
  Widget build(BuildContext context) {
    final metric = switch (selectedPage) {
      2 => 'Chi phí',
      4 => 'Khoản ứng',
      5 => 'Phiếu cân',
      6 => 'Chốt giá',
      _ => 'Sản lượng mùa vụ',
    };
    final total = values.values.fold<double>(0, (sum, value) => sum + value);
    final totalLabel = selectedPage == 1 || selectedPage == 5
        ? '${_formatQuantity(total)} kg'
        : '${_formatCurrency(total)} đ';
    return Container(
      padding: const EdgeInsets.fromLTRB(17, 16, 17, 13),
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
              const Expanded(
                child: Text(
                  'Thống kê theo tháng',
                  style: TextStyle(
                    color: ink,
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              DropdownButton<int>(
                value: selectedPage,
                isDense: true,
                underline: const SizedBox.shrink(),
                items: const [
                  DropdownMenuItem(value: 1, child: Text('Sản lượng')),
                  DropdownMenuItem(value: 2, child: Text('Chi phí')),
                  DropdownMenuItem(value: 4, child: Text('Khoản ứng')),
                  DropdownMenuItem(value: 5, child: Text('Phiếu cân')),
                  DropdownMenuItem(value: 6, child: Text('Chốt giá')),
                ],
                onChanged: (page) {
                  if (page != null) onMetricChanged(page);
                },
              ),
            ],
          ),
          Text(
            '$metric · vụ mùa $year–${year + 1} · Tổng $totalLabel',
            style: const TextStyle(color: muted, fontSize: 10),
          ),
          const SizedBox(height: 17),
          SizedBox(
            height: 145,
            width: double.infinity,
            child: CustomPaint(
              painter: _MonthlyStatsPainter(values),
            ),
          ),
        ],
      ),
    );
  }
}

class _MonthlyStatsPainter extends CustomPainter {
  _MonthlyStatsPainter(this.values);

  final Map<int, double> values;

  @override
  void paint(Canvas canvas, Size size) {
    const months = [
      'T1',
      'T2',
      'T3',
      'T4',
      'T5',
      'T6',
      'T7',
      'T8',
      'T9',
      'T10',
      'T11',
      'T12'
    ];
    final maxValue = values.values
        .fold<double>(0, (max, value) => value > max ? value : max);
    final chartHeight = size.height - 22;
    final labelStyle = TextStyle(
      color: muted,
      fontSize: 9,
      fontFamily: ThemeData().textTheme.bodyMedium?.fontFamily,
    );
    final gridPaint = Paint()
      ..color = graphite
      ..strokeWidth = 1;
    for (var row = 0; row < 4; row++) {
      final y = row * chartHeight / 3;
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }
    final slotWidth = size.width / months.length;
    for (var index = 0; index < months.length; index++) {
      final barWidth = slotWidth * .48;
      final left = index * slotWidth + (slotWidth - barWidth) / 2;
      final value = values[index + 1] ?? 0;
      final barHeight =
          maxValue == 0 ? 0.0 : value / maxValue * (chartHeight - 8);
      if (barHeight > 0) {
        final bar = RRect.fromRectAndRadius(
          Rect.fromLTWH(left, chartHeight - barHeight, barWidth, barHeight),
          const Radius.circular(4),
        );
        canvas.drawRRect(bar, Paint()..color = irisGlow);
      }
      final text = TextPainter(
        text: TextSpan(text: months[index], style: labelStyle),
        textDirection: TextDirection.ltr,
      )..layout();
      text.paint(
        canvas,
        Offset(
            index * slotWidth + (slotWidth - text.width) / 2, size.height - 13),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _MonthlyStatsPainter oldDelegate) =>
      oldDelegate.values != values;
}

class _RecentActivity extends StatelessWidget {
  const _RecentActivity({required this.onOpenPage});

  final ValueChanged<int> onOpenPage;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 15, 16, 7),
      decoration: BoxDecoration(
        color: surfaceLift,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: graphite),
      ),
      child: Column(
        children: [
          Row(
            children: [
              const Expanded(
                child: Text(
                  'Hoạt động gần đây',
                  style: TextStyle(
                    color: ink,
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              TextButton(
                onPressed: () => onOpenPage(6),
                child: const Text(
                  'Xem tất cả',
                  style: TextStyle(fontSize: 10),
                ),
              ),
            ],
          ),
          _ActivityRow(
            icon: Icons.price_change_rounded,
            title: 'Chốt giá 1.200 kg cà nhân',
            subtitle: 'Đại lý Minh Phát · 09:32 hôm nay',
            amount: '+42.160.000 đ',
            tone: forest,
            onTap: () => onOpenPage(6),
          ),
          _ActivityRow(
            icon: Icons.scale_rounded,
            title: 'Phiếu cân #PC-0248',
            subtitle: 'Cà nhân · 08:15 hôm nay',
            amount: '1.240 kg',
            tone: forestLight,
            onTap: () => onOpenPage(5),
          ),
          _ActivityRow(
            icon: Icons.shopping_bag_outlined,
            title: 'Đã ghi chi phí phân bón',
            subtitle: '18 thg 10, 2025',
            amount: '−8.500.000 đ',
            tone: irisGlow,
            onTap: () => onOpenPage(2),
            isLast: true,
          ),
        ],
      ),
    );
  }
}

class _ActivityRow extends StatelessWidget {
  const _ActivityRow({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.amount,
    required this.tone,
    required this.onTap,
    this.isLast = false,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final String amount;
  final Color tone;
  final VoidCallback onTap;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 11),
        decoration: BoxDecoration(
          border:
              isLast ? null : const Border(bottom: BorderSide(color: graphite)),
        ),
        child: Row(
          children: [
            Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                color: tone.withValues(alpha: .09),
                borderRadius: BorderRadius.circular(6),
              ),
              child: Icon(icon, size: 16, color: tone),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: ink,
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(color: muted, fontSize: 9),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 7),
            Text(
              amount,
              style: TextStyle(
                color: amount.startsWith('−') ? muted : forest,
                fontSize: 10,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _QuickActions extends StatelessWidget {
  const _QuickActions({required this.onTap});

  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _QuickAction(
            icon: Icons.receipt_long_rounded,
            label: 'Ghi chi phí',
            onTap: () => onTap(2),
          ),
        ),
        const SizedBox(width: 9),
        Expanded(
          child: _QuickAction(
            icon: Icons.storefront_rounded,
            label: 'Đại lý',
            onTap: () => onTap(3),
          ),
        ),
        const SizedBox(width: 9),
        Expanded(
          child: _QuickAction(
            icon: Icons.account_balance_wallet_rounded,
            label: 'Khoản ứng',
            onTap: () => onTap(4),
          ),
        ),
      ],
    );
  }
}

class _QuickAction extends StatelessWidget {
  const _QuickAction({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return OutlinedButton.icon(
      onPressed: onTap,
      icon: Icon(icon, size: 15),
      label: Text(
        label,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: const TextStyle(fontSize: 9),
      ),
      style: OutlinedButton.styleFrom(
        foregroundColor: forest,
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 7),
        side: const BorderSide(color: graphite),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
      ),
    );
  }
}

class _VirtualConsignmentLedgerPage extends StatelessWidget {
  const _VirtualConsignmentLedgerPage({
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

class _WeighingAndSettlementPage extends StatefulWidget {
  const _WeighingAndSettlementPage({
    required this.isWide,
    required this.consignments,
    required this.initialConsignmentId,
    required this.advanceBalances,
    required this.onSaveConsignment,
    required this.onFinalize,
  });

  final bool isWide;
  final List<VirtualConsignment> consignments;
  final String? initialConsignmentId;
  final Map<String, double> advanceBalances;
  final ValueChanged<VirtualConsignment> onSaveConsignment;
  final ValueChanged<PriceClosure> onFinalize;

  @override
  State<_WeighingAndSettlementPage> createState() =>
      _WeighingAndSettlementPageState();
}

class _WeighingAndSettlementPageState
    extends State<_WeighingAndSettlementPage> {
  final grossController = TextEditingController();
  final tareController = TextEditingController(text: '0');
  final moistureController = TextEditingController(text: '18.0');
  final priceController = TextEditingController();
  final advanceController = TextEditingController(text: '0');
  final dealerController = TextEditingController();
  final cropYearController =
      TextEditingController(text: '${DateTime.now().year}');
  final noteController = TextEditingController();
  final closeWeightController = TextEditingController();
  bool subtractTare = false;
  String? selectedConsignmentId;
  bool showTable = false;

  @override
  void initState() {
    super.initState();
    selectedConsignmentId = widget.initialConsignmentId;
  }

  @override
  void dispose() {
    grossController.dispose();
    tareController.dispose();
    moistureController.dispose();
    priceController.dispose();
    advanceController.dispose();
    dealerController.dispose();
    cropYearController.dispose();
    noteController.dispose();
    closeWeightController.dispose();
    super.dispose();
  }

  double? _number(TextEditingController controller) {
    final cleaned = controller.text
        .trim()
        .replaceAll(' ', '')
        .replaceAll(',', '.')
        .replaceAll(RegExp(r'[^0-9.\-]'), '');
    return double.tryParse(cleaned);
  }

  double get gross => _number(grossController) ?? 0;
  double get tare => subtractTare ? (_number(tareController) ?? 0) : 0;
  double get netWeight => (gross - tare).clamp(0, double.infinity).toDouble();
  double get moisture => _number(moistureController) ?? -1;
  double? get deduction => kettIIDeduction(moisture);
  double get standardizedWeight =>
      deduction == null ? 0 : netWeight * (1 - deduction! / 100);
  double get price => _number(priceController) ?? 0;
  double get advance => _number(advanceController) ?? 0;
  double get outstandingAdvance {
    final dealer = selectedConsignment?.dealer;
    return dealer == null ? 0 : widget.advanceBalances[dealer] ?? 0;
  }

  VirtualConsignment? get selectedConsignment {
    for (final item in widget.consignments) {
      if (item.id == selectedConsignmentId) return item;
    }
    return widget.consignments.isEmpty ? null : widget.consignments.first;
  }

  @override
  Widget build(BuildContext context) {
    final padding = widget.isWide ? 32.0 : 18.0;
    final bar = deduction;
    return ListView(
      padding: EdgeInsets.fromLTRB(padding, 22, padding, 36),
      children: [
        const Text(
          'GIAO DỊCH · CÂN, KÝ GỬI VÀ CHỐT GIÁ',
          style: TextStyle(
            color: muted,
            fontSize: 9,
            fontWeight: FontWeight.w700,
            letterSpacing: 1.1,
          ),
        ),
        const SizedBox(height: 6),
        const Text(
          'Công cụ tính quy chuẩn',
          style: TextStyle(
            color: forest,
            fontSize: 24,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 5),
        const Text(
          'Cân tịnh → tra Barem Kett II → ký gửi ảo → mô phỏng hoặc chốt giá thật.',
          style: TextStyle(color: muted, fontSize: 11),
        ),
        const SizedBox(height: 18),
        _calculatorCard(
          title: '01 · Khối lượng & quy chuẩn Kett II',
          children: [
            _responsiveFields([
              _input(
                grossController,
                'Tổng khối lượng cân (kg)',
                onChanged: (_) => setState(() {}),
              ),
              _input(
                moistureController,
                'Độ ẩm đo được (%)',
                onChanged: (_) => setState(() {}),
              ),
            ]),
            Material(
              color: surfaceLift,
              child: SwitchListTile(
                contentPadding: EdgeInsets.zero,
                value: subtractTare,
                activeColor: forest,
                title: const Text('Trừ bì trước khi tra Barem'),
                subtitle:
                    const Text('Tắt nếu khối lượng cân đã là khối lượng tịnh.'),
                onChanged: (enabled) => setState(() => subtractTare = enabled),
              ),
            ),
            if (subtractTare)
              _input(
                tareController,
                'Tổng bì cần trừ (kg)',
                onChanged: (_) => setState(() {}),
              ),
            const SizedBox(height: 10),
            _calculationResult(
              'KẾT QUẢ CÂN',
              [
                ('Khối lượng tịnh', '${netWeight.toStringAsFixed(2)} kg'),
                (
                  'Barem Kett II',
                  bar == null
                      ? 'Ngoài phạm vi bảng'
                      : 'Trừ ${bar.toStringAsFixed(2)}%',
                ),
                (
                  'Khối lượng thực chuẩn',
                  bar == null
                      ? '—'
                      : '${standardizedWeight.toStringAsFixed(2)} kg',
                ),
              ],
            ),
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton.icon(
                onPressed: () => setState(() => showTable = !showTable),
                icon: Icon(showTable ? Icons.expand_less : Icons.table_chart),
                label: Text(
                  showTable
                      ? 'Ẩn bảng Barem Kett II'
                      : 'Tra bảng Barem Kett II',
                ),
              ),
            ),
            if (showTable) _kettTable(),
          ],
        ),
        const SizedBox(height: 14),
        _calculatorCard(
          title: '02 · Tạo phiếu ký gửi ảo',
          children: [
            _responsiveFields([
              _input(
                dealerController,
                'Đại lý nhận ký gửi',
                keyboardType: TextInputType.text,
                onChanged: (_) => setState(() {}),
              ),
              _input(
                cropYearController,
                'Năm bắt đầu vụ mùa',
                keyboardType: TextInputType.number,
                onChanged: (_) => setState(() {}),
              ),
              _input(noteController, 'Ghi chú'),
            ]),
            const SizedBox(height: 10),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: _canCreateConsignment ? _createConsignment : null,
                icon: const Icon(Icons.inventory_2_outlined),
                label: const Text('Ghi vào tồn kho ký gửi ảo'),
              ),
            ),
            if (widget.consignments.isNotEmpty) ...[
              const SizedBox(height: 12),
              const Text(
                'TỒN KHO KÝ GỬI ẢO',
                style: TextStyle(
                  color: muted,
                  fontSize: 9,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1,
                ),
              ),
              const SizedBox(height: 6),
              for (final item in widget.consignments)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Row(
                    children: [
                      const Icon(Icons.inventory_2_outlined, color: forest),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('${item.dealer} · ${item.id}'),
                            Text(
                              'Vụ ${item.cropYear}–${item.cropYear + 1} · ${item.note}',
                              style:
                                  const TextStyle(color: muted, fontSize: 10),
                            ),
                          ],
                        ),
                      ),
                      Text('${item.weightKg.toStringAsFixed(2)} kg'),
                    ],
                  ),
                ),
            ],
          ],
        ),
        const SizedBox(height: 14),
        _calculatorCard(
          title: '03 · Mô phỏng / chốt giá',
          children: [
            if (widget.consignments.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 8),
                child: Text(
                  'Tạo phiếu ký gửi ảo trước để bắt đầu mô phỏng hoặc chốt giá.',
                  style: TextStyle(color: muted, fontSize: 11),
                ),
              )
            else ...[
              DropdownButtonFormField<String>(
                initialValue: selectedConsignment?.id,
                decoration:
                    const InputDecoration(labelText: 'Chọn tồn kho ký gửi'),
                items: widget.consignments
                    .map((item) => DropdownMenuItem(
                          value: item.id,
                          child: Text(
                            '${item.dealer} · ${item.weightKg.toStringAsFixed(2)} kg',
                            overflow: TextOverflow.ellipsis,
                          ),
                        ))
                    .toList(),
                onChanged: (id) => setState(() {
                  selectedConsignmentId = id;
                  final item = selectedConsignment;
                  closeWeightController.text =
                      item?.weightKg.toStringAsFixed(2) ?? '';
                  advanceController.text = item == null
                      ? '0'
                      : '${widget.advanceBalances[item.dealer] ?? 0}';
                }),
              ),
              const SizedBox(height: 10),
              _responsiveFields([
                _input(
                  closeWeightController,
                  'Khối lượng chốt (kg)',
                  onChanged: (_) => setState(() {}),
                ),
                _input(
                  priceController,
                  'Giá đại lý thỏa thuận (đ/kg)',
                  onChanged: (_) => setState(() {}),
                ),
                _input(
                  advanceController,
                  'Khoản ứng khấu trừ (đ)',
                  onChanged: (_) => setState(() {}),
                ),
              ]),
              const SizedBox(height: 10),
              _calculationResult('CHI TIẾT THANH TOÁN', [
                (
                  'Khoản ứng còn lại',
                  '${_formatCurrency(outstandingAdvance)} đ',
                ),
                (
                  'Thành tiền giao dịch',
                  '${_formatCurrency(_closeAmount)} đ',
                ),
                ('Trừ khoản ứng', '${_formatCurrency(advance)} đ'),
                (
                  'Còn phải thanh toán',
                  '${_formatCurrency(_closeAmount - advance)} đ',
                ),
                if (selectedConsignment != null)
                  (
                    'Tồn còn lại sau chốt',
                    '${(selectedConsignment!.weightKg - _closeWeight).toStringAsFixed(2)} kg',
                  ),
              ]),
              const SizedBox(height: 10),
              Wrap(
                spacing: 10,
                runSpacing: 8,
                children: [
                  OutlinedButton.icon(
                    onPressed: _canClose ? _simulateClose : null,
                    icon: const Icon(Icons.preview_outlined),
                    label: const Text('Chốt giá ảo'),
                  ),
                  FilledButton.icon(
                    onPressed: _canClose ? _finalizeClose : null,
                    icon: const Icon(Icons.check_circle_outline),
                    label: const Text('Chốt giá thật'),
                    style: FilledButton.styleFrom(
                      backgroundColor: forest,
                      foregroundColor: surfaceLift,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              const Text(
                'Chốt thử không thay đổi tồn kho. Chốt thật sẽ trừ khối lượng khỏi tồn kho ảo và ghi phiếu chốt trong phiên app.',
                style: TextStyle(color: muted, fontSize: 10),
              ),
            ],
          ],
        ),
      ],
    );
  }

  bool get _canCreateConsignment =>
      gross > 0 &&
      deduction != null &&
      standardizedWeight > 0 &&
      dealerController.text.trim().isNotEmpty &&
      (int.tryParse(cropYearController.text.trim()) ?? 0) > 0 &&
      (int.tryParse(cropYearController.text.trim()) ?? 10000) <= 9999;

  double get _closeWeight => _number(closeWeightController) ?? 0;
  double get _closeAmount => _closeWeight * price;

  bool get _canClose {
    final item = selectedConsignment;
    return item != null &&
        _closeWeight > 0 &&
        _closeWeight <= item.weightKg &&
        price > 0 &&
        advance >= 0 &&
        advance <= outstandingAdvance;
  }

  Widget _input(
    TextEditingController controller,
    String label, {
    TextInputType? keyboardType,
    ValueChanged<String>? onChanged,
  }) =>
      TextField(
        controller: controller,
        keyboardType: keyboardType ??
            const TextInputType.numberWithOptions(decimal: true),
        onChanged: onChanged,
        decoration: InputDecoration(
          labelText: label,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
        ),
      );

  Widget _responsiveFields(List<Widget> fields) {
    if (!widget.isWide) {
      return Column(
        children: [
          for (var index = 0; index < fields.length; index++) ...[
            fields[index],
            if (index < fields.length - 1) const SizedBox(height: 10),
          ],
        ],
      );
    }
    return Wrap(
      spacing: 12,
      runSpacing: 10,
      children:
          fields.map((field) => SizedBox(width: 260, child: field)).toList(),
    );
  }

  Widget _calculatorCard({
    required String title,
    required List<Widget> children,
  }) =>
      Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: surfaceLift,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: graphite),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(
                color: ink,
                fontSize: 13,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 13),
            ...children,
          ],
        ),
      );

  Widget _calculationResult(
    String heading,
    List<(String, String)> rows,
  ) =>
      Container(
        padding: const EdgeInsets.all(13),
        decoration: BoxDecoration(
          color: canvas,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Column(
          children: [
            Align(
              alignment: Alignment.centerLeft,
              child: Text(
                heading,
                style: const TextStyle(
                  color: forest,
                  fontSize: 9,
                  fontWeight: FontWeight.w700,
                  letterSpacing: .8,
                ),
              ),
            ),
            const SizedBox(height: 4),
            for (final row in rows)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        row.$1,
                        style: const TextStyle(color: muted, fontSize: 11),
                      ),
                    ),
                    Text(
                      row.$2,
                      style: const TextStyle(
                        color: ink,
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      );

  Widget _kettTable() => SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: DataTable(
          headingRowColor:
              WidgetStatePropertyAll(forestLight.withValues(alpha: .35)),
          columns: [
            const DataColumn(label: Text('Ẩm')),
            for (var tenth = 0; tenth <= 9; tenth++)
              DataColumn(label: Text(',$tenth')),
          ],
          rows: kettIITable.entries
              .map(
                (entry) => DataRow(
                  cells: [
                    DataCell(Text('${entry.key}')),
                    for (final value in entry.value)
                      DataCell(Text(value?.toStringAsFixed(2) ?? '—')),
                  ],
                ),
              )
              .toList(),
        ),
      );

  void _createConsignment() {
    final year = int.tryParse(cropYearController.text.trim());
    if (!_canCreateConsignment || year == null) return;
    final id = 'KV-${DateTime.now().microsecondsSinceEpoch % 1000000}';
    widget.onSaveConsignment(
      VirtualConsignment(
        id: id,
        dealer: dealerController.text.trim(),
        cropYear: year,
        weightKg: standardizedWeight,
        note: noteController.text.trim().isEmpty
            ? 'Ẩm ${moisture.toStringAsFixed(1)}% · Kett trừ ${deduction!.toStringAsFixed(2)}%'
            : noteController.text.trim(),
      ),
    );
    setState(() {
      selectedConsignmentId = id;
      closeWeightController.text = standardizedWeight.toStringAsFixed(2);
      advanceController.text =
          '${widget.advanceBalances[dealerController.text.trim()] ?? 0}';
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Đã ghi ký gửi ảo $id vào tồn kho phiên này.')),
    );
  }

  void _simulateClose() {
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Kết quả chốt giá ảo'),
        content: Text(
          'Khối lượng: ${_closeWeight.toStringAsFixed(2)} kg\n'
          'Giá thỏa thuận: ${_formatCurrency(price)} đ/kg\n'
          'Thành tiền: ${_formatCurrency(_closeAmount)} đ\n'
          'Trừ khoản ứng: ${_formatCurrency(advance)} đ\n'
          'Còn thanh toán: ${_formatCurrency(_closeAmount - advance)} đ\n\n'
          'Đây là mô phỏng, tồn kho chưa thay đổi.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Đóng'),
          ),
        ],
      ),
    );
  }

  Future<void> _finalizeClose() async {
    final item = selectedConsignment;
    if (item == null || !_canClose) return;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Xác nhận chốt giá thật?'),
        content: Text(
          'Thao tác sẽ trừ ${_closeWeight.toStringAsFixed(2)} kg khỏi tồn kho ảo '
          '${item.id} và ghi phiếu chốt trong phiên app.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Kiểm tra lại'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Xác nhận chốt'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    widget.onFinalize(
      PriceClosure(
        consignmentId: item.id,
        cropYear: item.cropYear,
        month: DateTime.now().month,
        weightKg: _closeWeight,
        total: _closeAmount,
        advance: advance,
      ),
    );
    setState(() {
      final remaining = item.weightKg - _closeWeight;
      if (remaining <= 0.01) {
        selectedConsignmentId = null;
        closeWeightController.clear();
      } else {
        closeWeightController.text = remaining.toStringAsFixed(2);
      }
    });
  }
}

class _RecordPage extends StatelessWidget {
  const _RecordPage({
    required this.destination,
    required this.isWide,
    required this.records,
    required this.searchController,
    required this.onSearch,
    required this.onCreate,
    required this.onEdit,
    required this.onDelete,
  });

  final FarmDestination destination;
  final bool isWide;
  final List<FarmRecord> records;
  final TextEditingController searchController;
  final ValueChanged<String> onSearch;
  final VoidCallback onCreate;
  final ValueChanged<FarmRecord> onEdit;
  final ValueChanged<FarmRecord> onDelete;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: EdgeInsets.fromLTRB(isWide ? 32 : 18, 21, isWide ? 32 : 18, 28),
      children: [
        if (isWide) ...[
          const Text(
            'QUẢN LÝ NÔNG TRẠI',
            style: TextStyle(
              color: muted,
              fontSize: 9,
              fontWeight: FontWeight.w700,
              letterSpacing: 1.1,
            ),
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              Expanded(
                child: Text(
                  destination.title,
                  style: const TextStyle(
                    color: forest,
                    fontSize: 24,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              FilledButton.icon(
                onPressed: onCreate,
                icon: const Icon(Icons.add_rounded, size: 18),
                label: Text('Thêm ${destination.title.toLowerCase()}'),
                style: FilledButton.styleFrom(
                  backgroundColor: forest,
                  foregroundColor: surfaceLift,
                  side: const BorderSide(color: graphite),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 12,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 5),
          Text(
            'Theo dõi và cập nhật ${destination.title.toLowerCase()} của nông trại.',
            style: const TextStyle(color: muted, fontSize: 11),
          ),
          const SizedBox(height: 21),
        ] else ...[
          Text(
            'Quản lý ${destination.title.toLowerCase()} và theo dõi tiến độ nông trại.',
            style: const TextStyle(color: muted, fontSize: 11),
          ),
          const SizedBox(height: 15),
        ],
        TextField(
          controller: searchController,
          onChanged: onSearch,
          decoration: InputDecoration(
            hintText: 'Tìm ${destination.title.toLowerCase()}...',
            hintStyle: const TextStyle(color: muted, fontSize: 11),
            prefixIcon: const Icon(Icons.search_rounded, size: 18),
            filled: true,
            fillColor: surfaceLift,
            contentPadding: const EdgeInsets.symmetric(vertical: 11),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(6),
              borderSide: const BorderSide(color: graphite),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(6),
              borderSide: const BorderSide(color: graphite),
            ),
          ),
        ),
        const SizedBox(height: 13),
        Row(
          children: [
            Text(
              '${records.length} ${destination.title.toLowerCase()}',
              style: const TextStyle(
                color: ink,
                fontSize: 12,
                fontWeight: FontWeight.w700,
              ),
            ),
            const Spacer(),
            const Icon(Icons.filter_list_rounded, color: muted, size: 17),
            const SizedBox(width: 4),
            const Text('Gần đây', style: TextStyle(color: muted, fontSize: 10)),
          ],
        ),
        const SizedBox(height: 9),
        if (records.isEmpty)
          _EmptyRecords(
            title: searchController.text.isEmpty
                ? 'Chưa có dữ liệu'
                : 'Không tìm thấy kết quả',
            onCreate: searchController.text.isEmpty ? onCreate : null,
          )
        else
          for (final record in records)
            _RecordTile(
              record: record,
              isWide: isWide,
              onEdit: () => onEdit(record),
              onDelete: () => onDelete(record),
            ),
        const SizedBox(height: 12),
        if (isWide)
          const Align(
            alignment: Alignment.centerLeft,
            child: Text(
              'Prototype · Dữ liệu minh họa',
              style: TextStyle(color: muted, fontSize: 9),
            ),
          ),
      ],
    );
  }
}

class _RecordTile extends StatelessWidget {
  const _RecordTile({
    required this.record,
    required this.isWide,
    required this.onEdit,
    required this.onDelete,
  });

  final FarmRecord record;
  final bool isWide;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final statusTone = record.status.contains('Kết thúc')
        ? muted
        : record.status.contains('Còn')
            ? forest
            : statusGreen;
    return Container(
      margin: const EdgeInsets.only(bottom: 9),
      padding: EdgeInsets.all(isWide ? 14 : 12),
      decoration: BoxDecoration(
        color: surfaceLift,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: graphite),
      ),
      child: Row(
        children: [
          Container(
            width: 39,
            height: 39,
            decoration: BoxDecoration(
              color: graphite,
              borderRadius: BorderRadius.circular(6),
            ),
            child: Icon(record.icon, size: 19, color: record.tone),
          ),
          const SizedBox(width: 11),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  record.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: ink,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  record.subtitle,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: muted, fontSize: 9),
                ),
                if (!isWide) ...[
                  const SizedBox(height: 6),
                  _StatusPill(label: record.status, color: statusTone),
                ],
              ],
            ),
          ),
          if (isWide) ...[
            const SizedBox(width: 12),
            _StatusPill(label: record.status, color: statusTone),
          ],
          const SizedBox(width: 8),
          Text(
            record.value,
            style: const TextStyle(
              color: forest,
              fontSize: 10,
              fontWeight: FontWeight.w700,
            ),
          ),
          if (isWide) ...[
            const SizedBox(width: 8),
            OutlinedButton.icon(
              onPressed: onEdit,
              icon: const Icon(Icons.edit_outlined, size: 15),
              label: const Text('Sửa'),
              style: OutlinedButton.styleFrom(
                foregroundColor: ink,
                side: const BorderSide(color: graphite),
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
                textStyle: const TextStyle(fontSize: 10),
              ),
            ),
            const SizedBox(width: 6),
            OutlinedButton.icon(
              onPressed: onDelete,
              icon: const Icon(Icons.delete_outline_rounded, size: 15),
              label: const Text('Xóa'),
              style: OutlinedButton.styleFrom(
                foregroundColor: statusRed,
                side: const BorderSide(color: graphite),
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
                textStyle: const TextStyle(fontSize: 10),
              ),
            ),
          ] else
            PopupMenuButton<String>(
              tooltip: 'Tùy chọn bản ghi',
              color: surfaceLift,
              onSelected: (action) {
                if (action == 'edit') onEdit();
                if (action == 'delete') onDelete();
              },
              itemBuilder: (context) => const [
                PopupMenuItem(
                  value: 'edit',
                  child: Text('Sửa bản ghi'),
                ),
                PopupMenuItem(
                  value: 'delete',
                  child: Text('Xóa bản ghi'),
                ),
              ],
              icon: const Icon(Icons.more_vert_rounded, color: muted),
            ),
          const SizedBox(width: 2),
        ],
      ),
    );
  }
}

class _StatusPill extends StatelessWidget {
  const _StatusPill({required this.label, required this.color});

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(Icons.circle, size: 5, color: color),
        const SizedBox(width: 5),
        Flexible(
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: muted,
              fontFamily: 'monospace',
              fontSize: 9,
              fontWeight: FontWeight.w400,
            ),
          ),
        ),
      ],
    );
  }
}

class _EmptyRecords extends StatelessWidget {
  const _EmptyRecords({required this.title, this.onCreate});

  final String title;
  final VoidCallback? onCreate;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 38, horizontal: 20),
      decoration: BoxDecoration(
        color: surfaceLift,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: graphite),
      ),
      child: Column(
        children: [
          const Icon(Icons.spa_outlined, size: 28, color: irisGlow),
          const SizedBox(height: 10),
          Text(
            title,
            style: const TextStyle(
              color: ink,
              fontSize: 12,
              fontWeight: FontWeight.w700,
            ),
          ),
          if (onCreate != null) ...[
            const SizedBox(height: 8),
            TextButton.icon(
              onPressed: onCreate,
              icon: const Icon(Icons.add_rounded, size: 15),
              label: const Text('Thêm mục đầu tiên'),
            ),
          ],
        ],
      ),
    );
  }
}

class _CreateRecordSheet extends StatefulWidget {
  const _CreateRecordSheet({
    required this.initialRecord,
    required this.pageTitle,
    required this.pageIndex,
  });

  final FarmRecord? initialRecord;
  final String pageTitle;
  final int pageIndex;

  @override
  State<_CreateRecordSheet> createState() => _CreateRecordSheetState();
}

class _CreateRecordSheetState extends State<_CreateRecordSheet> {
  late int selectedMonth = widget.initialRecord?.month ?? DateTime.now().month;
  late final titleController =
      TextEditingController(text: widget.initialRecord?.title);
  late final detailController =
      TextEditingController(text: widget.initialRecord?.subtitle);
  late final valueController =
      TextEditingController(text: widget.initialRecord?.value);
  late final statusController =
      TextEditingController(text: widget.initialRecord?.status ?? 'Mới ghi');
  late final yearController = TextEditingController(
    text: '${widget.initialRecord?.year ?? DateTime.now().year}',
  );

  @override
  void dispose() {
    titleController.dispose();
    detailController.dispose();
    valueController.dispose();
    statusController.dispose();
    yearController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;
    final isEditing = widget.initialRecord != null;
    return Padding(
      padding: EdgeInsets.only(bottom: bottomInset),
      child: Container(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(context).height * .85,
        ),
        decoration: const BoxDecoration(
          color: surfaceLift,
          border: Border(top: BorderSide(color: graphite)),
          borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
        ),
        child: SafeArea(
          top: false,
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 10, 20, 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 35,
                    height: 4,
                    decoration: BoxDecoration(
                      color: graphite,
                      borderRadius: BorderRadius.circular(6),
                    ),
                  ),
                ),
                const SizedBox(height: 17),
                Text(
                  '${isEditing ? 'Sửa' : 'Ghi'} ${widget.pageTitle.toLowerCase()}',
                  style: const TextStyle(
                    color: forest,
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 5),
                const Text(
                  'Bản ghi hiện chỉ lưu trong phiên app, chưa đồng bộ máy chủ.',
                  style: TextStyle(color: muted, fontSize: 10),
                ),
                const SizedBox(height: 17),
                TextField(
                  controller: titleController,
                  autofocus: !isEditing,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: InputDecoration(
                    labelText: 'Tên ${widget.pageTitle.toLowerCase()}',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(6),
                    ),
                  ),
                ),
                const SizedBox(height: 11),
                TextField(
                  controller: detailController,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: InputDecoration(
                    labelText: 'Ghi chú / thông tin liên quan',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(6),
                    ),
                  ),
                ),
                const SizedBox(height: 11),
                TextField(
                  controller: valueController,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: InputDecoration(
                    labelText: 'Số liệu hiển thị (kg / đồng / trạng thái)',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(6),
                    ),
                  ),
                ),
                const SizedBox(height: 11),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: statusController,
                        decoration: InputDecoration(
                          labelText: 'Trạng thái',
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(6),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    SizedBox(
                      width: 105,
                      child: TextField(
                        controller: yearController,
                        keyboardType: TextInputType.number,
                        decoration: InputDecoration(
                          labelText: 'Năm',
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(6),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 11),
                DropdownButtonFormField<int>(
                  initialValue: selectedMonth,
                  decoration:
                      const InputDecoration(labelText: 'Tháng ghi nhận'),
                  items: List.generate(
                    12,
                    (index) => DropdownMenuItem(
                      value: index + 1,
                      child: Text('Tháng ${index + 1}'),
                    ),
                  ),
                  onChanged: (month) {
                    if (month != null) setState(() => selectedMonth = month);
                  },
                ),
                const SizedBox(height: 17),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: _save,
                    style: FilledButton.styleFrom(
                      backgroundColor: forest,
                      foregroundColor: surfaceLift,
                      side: const BorderSide(color: graphite),
                      padding: const EdgeInsets.symmetric(vertical: 13),
                    ),
                    child: Text(isEditing ? 'Lưu thay đổi' : 'Lưu bản ghi'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _save() {
    final title = titleController.text.trim();
    final year = int.tryParse(yearController.text.trim());
    if (title.isEmpty || year == null || year < 1 || year > 9999) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Nhập tên bản ghi và năm hợp lệ (1–9999).'),
        ),
      );
      return;
    }
    final base = widget.initialRecord;
    final metricText = valueController.text.replaceAll('.', '').replaceAll(
          RegExp(r'[^0-9-]'),
          '',
        );
    Navigator.pop(
      context,
      FarmRecord(
        title: title,
        subtitle: detailController.text.trim().isEmpty
            ? 'Không có ghi chú'
            : detailController.text.trim(),
        status: statusController.text.trim().isEmpty
            ? 'Mới ghi'
            : statusController.text.trim(),
        value: valueController.text.trim().isEmpty
            ? '—'
            : valueController.text.trim(),
        icon: base?.icon ?? _iconForPage(widget.pageIndex),
        tone: base?.tone ?? irisGlow,
        year: year,
        month: selectedMonth,
        statistic: double.tryParse(metricText),
      ),
    );
  }

  IconData _iconForPage(int pageIndex) => destinations[pageIndex].selectedIcon;
}
