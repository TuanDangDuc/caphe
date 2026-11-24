import 'dart:convert';

import 'package:caphe_app/data/app_scope.dart';
import 'package:caphe_app/data/app_store.dart';
import 'package:caphe_app/features/transaction/data/transaction_repository.dart';
import 'package:caphe_app/features/transaction/models/weighing_ticket.dart';
import 'package:caphe_app/features/transaction/presentation/real_price_closure_screen.dart';
import 'package:caphe_app/features/transaction/presentation/season_settlement_screen.dart';
import 'package:caphe_app/features/transaction/presentation/settlement_form.dart';
import 'package:caphe_app/features/transaction/presentation/weighing_form.dart';
import 'package:caphe_app/models/virtual_consignment.dart';
import 'package:caphe_app/screens/weighing_and_settlement_screen.dart';
import 'package:caphe_app/services/api/coffee_price_api.dart';
import 'package:caphe_app/theme/app_theme.dart';
import 'package:caphe_app/ui/screens/price_detail_screen.dart';
import 'package:caphe_app/ui/screens/prices_screen.dart';
import 'package:caphe_app/ui/widgets/price_board.dart';
import 'package:caphe_app/ui/widgets/ui_kit.dart';
import 'package:caphe_app/utils/money.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

class _TestPriceApi implements CoffeePriceApi {
  _TestPriceApi({
    required this.sources,
    this.historyPoints = const [],
  });

  final List<CoffeePriceSource> sources;
  final List<PricePoint> historyPoints;

  @override
  Future<List<CoffeePriceSource>> fetchSources() async => sources;

  @override
  Future<List<PricePoint>> fetchHistory(String sourceId, {int days = 14}) async {
    return historyPoints;
  }
}

List<PricePoint> _generate30DayPoints({double startPrice = 80000, double step = 200}) {
  final now = DateTime.now();
  return List.generate(30, (i) {
    final date = now.subtract(Duration(days: 29 - i));
    final price = startPrice + (i * step);
    return PricePoint(date: date, price: price);
  });
}

CoffeePriceSource _createTestSource({
  String id = 'bmt-farmgate',
  String name = 'Giá cà phê Tây Nguyên (Dak Lak)',
  double price = 85000,
  double changePercent = 1.25,
}) {
  final now = DateTime.now();
  return CoffeePriceSource(
    id: id,
    name: name,
    description: 'Giá cà phê Robusta nhân xô thu mua tại vườn',
    updatedAt: now,
    quotes: [
      CoffeeQuote(
        sourceId: id,
        source: 'automated',
        region: 'Đắk Lắk',
        price: price,
        changePercent: changePercent,
        updatedAt: now,
        buyPrice: price - 500,
        sellPrice: price + 500,
        note: 'Tham khảo thị trường tự do',
      ),
    ],
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late CoffeePriceApi originalApi;

  setUp(() {
    originalApi = activeCoffeePriceApi;
  });

  tearDown(() {
    activeCoffeePriceApi = originalApi;
  });

  // =========================================================================
  // Feature 1: 30-Day Historical Price Chart on PriceDetailScreen
  // =========================================================================
  group('Feature 1: 30-Day Historical Price Chart on PriceDetailScreen', () {
    testWidgets('PriceDetailScreen with specific source renders 30-day historical price trend chart', (tester) async {
      tester.view.physicalSize = const Size(800, 1400);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final testSource = _createTestSource(price: 85000, changePercent: 2.5);
      final points30 = _generate30DayPoints(startPrice: 80000, step: 200);

      activeCoffeePriceApi = _TestPriceApi(
        sources: [testSource],
        historyPoints: points30,
      );

      await tester.pumpWidget(
        MaterialApp(
          theme: buildAppTheme(),
          home: Scaffold(
            body: PriceDetailScreen(source: testSource),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // 1. Verify QuoteCard details
      expect(find.text('Giá cà phê Tây Nguyên (Dak Lak)'), findsWidgets);
      expect(find.text('Cà phê nhân xô · Đắk Lắk'), findsOneWidget);
      expect(find.text(formatVnd(85000)), findsWidgets);
      expect(find.text('đ/kg'), findsWidgets);

      // 2. Verify Historical Chart section is rendered with 30-day header
      expect(find.text('Diễn biến 30 ngày'), findsOneWidget);
      expect(find.byType(TrendChip), findsWidgets);
      expect(find.textContaining('cao'), findsOneWidget);
      expect(find.textContaining('thấp'), findsOneWidget);

      // 3. Verify Date labels (first and last date in 30-day range)
      expect(find.text(formatDayMonth(points30.first.date)), findsOneWidget);
      expect(find.text(formatDayMonth(points30.last.date)), findsOneWidget);
    });

    testWidgets('PriceDetailScreen on mobile physical viewports (360x800 and 320x600) renders with zero overflow', (tester) async {
      for (final vp in const [Size(360, 800), Size(320, 600)]) {
        tester.view.physicalSize = vp;
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        final testSource = _createTestSource(price: 85000, changePercent: 2.5);
        final points30 = _generate30DayPoints(startPrice: 80000, step: 200);

        activeCoffeePriceApi = _TestPriceApi(
          sources: [testSource],
          historyPoints: points30,
        );

        // Test with specific source
        await tester.pumpWidget(
          MaterialApp(
            theme: buildAppTheme(),
            home: Scaffold(
              body: PriceDetailScreen(source: testSource),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        expect(find.text('Diễn biến 30 ngày'), findsOneWidget);
        expect(find.textContaining('cao'), findsOneWidget);
        expect(find.textContaining('thấp'), findsOneWidget);

        // Test with default view (source == null)
        await tester.pumpWidget(
          MaterialApp(
            theme: buildAppTheme(),
            home: const Scaffold(
              body: PriceDetailScreen(),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        expect(find.text('Diễn biến 30 ngày'), findsOneWidget);
      }
    });

    testWidgets('PriceDetailScreen default view (source == null) renders 30-day chart and all sources', (tester) async {
      tester.view.physicalSize = const Size(800, 1400);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final source1 = _createTestSource(id: 's1', name: 'Đắk Lắk Farmgate', price: 84000);
      final source2 = _createTestSource(id: 's2', name: 'ICE Robusta London', price: 92000);
      final points30 = _generate30DayPoints(startPrice: 81000, step: 120);

      activeCoffeePriceApi = _TestPriceApi(
        sources: [source1, source2],
        historyPoints: points30,
      );

      await tester.pumpWidget(
        MaterialApp(
          theme: buildAppTheme(),
          home: const Scaffold(
            body: PriceDetailScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Verify Header for default view
      expect(find.text('Giá cà phê'), findsOneWidget);
      expect(find.text('Nguồn tham khảo cập nhật trong ngày'), findsOneWidget);

      // Verify 30-day historical chart is rendered directly on default view
      expect(find.text('Diễn biến 30 ngày'), findsOneWidget);
      expect(find.textContaining('cao'), findsOneWidget);
      expect(find.textContaining('thấp'), findsOneWidget);

      // Verify reference sources section is rendered
      expect(find.text('Nguồn tham khảo'), findsOneWidget);
      expect(find.text('Đắk Lắk Farmgate'), findsOneWidget);
      expect(find.text('ICE Robusta London'), findsOneWidget);

      // Tap source1 to open historical chart for that source
      await tester.tap(find.text('Đắk Lắk Farmgate'));
      await tester.pumpAndSettle();

      // Navigated to detailed chart view
      expect(find.text('Cà phê nhân xô · Đắk Lắk'), findsOneWidget);
      expect(find.textContaining('cao'), findsOneWidget);
    });

    testWidgets('PriceDetailScreen renders empty note when historical points are empty', (tester) async {
      tester.view.physicalSize = const Size(500, 1400);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final testSource = _createTestSource();
      activeCoffeePriceApi = _TestPriceApi(
        sources: [testSource],
        historyPoints: const [],
      );

      await tester.pumpWidget(
        MaterialApp(
          theme: buildAppTheme(),
          home: Scaffold(
            body: PriceDetailScreen(source: testSource),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Chưa có dữ liệu diễn biến giá.'), findsOneWidget);
    });

    test('BuonMaThuotCoffeePriceApi.fetchHistory parses 30-day chronological history correctly', () async {
      final mockData = List.generate(30, (i) {
        final day = (i + 1).toString().padLeft(2, '0');
        return {
          'date': '2026-11-$day',
          'vietnam_farmgate_vnd_kg': 80000 + i * 250,
          'ice_robusta_usd_tonne': 4500 + i * 5,
          'usd_vnd': 25400,
        };
      });

      final mockClient = MockClient((request) async {
        if (request.url.path.contains('/history')) {
          return http.Response(
            jsonEncode({
              'period_days': 30,
              'count': 30,
              'data': mockData.reversed.toList(), // API returns descending order
            }),
            200,
            headers: {'content-type': 'application/json'},
          );
        }
        return http.Response('Not found', 404);
      });

      final api = BuonMaThuotCoffeePriceApi(client: mockClient);
      final points = await api.fetchHistory('bmt-farmgate', days: 30);

      expect(points, hasLength(30));
      // Must be parsed in chronological order (earliest first)
      expect(points.first.date.isBefore(points.last.date), isTrue);
      expect(points.first.price, equals(80000.0));
      expect(points.last.price, equals(80000.0 + 29 * 250));
    });

    test('BuonMaThuotCoffeePriceApi.fetchHistory defaults to Dak Lak farmgate when source is empty', () async {
      final mockClient = MockClient((request) async {
        return http.Response(
          jsonEncode({
            'period_days': 30,
            'count': 2,
            'data': [
              {
                'date': '2026-11-02',
                'vietnam_farmgate_vnd_kg': 82500,
                'ice_robusta_usd_tonne': 4620,
                'usd_vnd': 25400,
              },
              {
                'date': '2026-11-01',
                'vietnam_farmgate_vnd_kg': 82000,
                'ice_robusta_usd_tonne': 4600,
                'usd_vnd': 25400,
              },
            ],
          }),
          200,
          headers: {'content-type': 'application/json'},
        );
      });

      final api = BuonMaThuotCoffeePriceApi(client: mockClient);
      final points = await api.fetchHistory('', days: 30);

      expect(points, hasLength(2));
      expect(points[0].price, equals(82000.0));
      expect(points[1].price, equals(82500.0));
    });

    test('BuonMaThuotCoffeePriceApi.fetchHistory falls back to farmgate on unknown sourceId', () async {
      final mockClient = MockClient((request) async {
        return http.Response(
          jsonEncode({
            'data': [
              {
                'date': '2026-04-14',
                'vietnam_farmgate_vnd_kg': 83100,
                'ice_robusta_usd_tonne': 4300,
                'usd_vnd': 25420,
              },
              {
                'date': '2026-04-13',
                'vietnam_farmgate_vnd_kg': 82500,
                'ice_robusta_usd_tonne': 4250,
                'usd_vnd': 25420,
              },
            ],
          }),
          200,
          headers: {'content-type': 'application/json; charset=utf-8'},
        );
      });

      final api = BuonMaThuotCoffeePriceApi(client: mockClient);
      final pointsUnknown = await api.fetchHistory('unknown-source-xyz', days: 30);
      expect(pointsUnknown, hasLength(2));
      expect(pointsUnknown[0].price, equals(82500.0));
      expect(pointsUnknown[1].price, equals(83100.0));
    });

    test('BuonMaThuotCoffeePriceApi.fetchSources parses optional provincial quotes', () async {
      final mockClient = MockClient((request) async {
        return http.Response(
          jsonEncode({
            'timestamp': '2026-04-14T08:00:00Z',
            'usd_vnd': 25420,
            'vietnam_farmgate': {
              'value': 115200,
              'region': 'Đắk Lắk',
              'change_pct': 0.5,
              'usd_equivalent': 4532,
            },
            'provinces': [
              {'region': 'Đắk Lắk', 'price': 115200, 'change_pct': 0.5},
              {'region': 'Đắk Nông', 'price': 115400, 'change_pct': 0.6},
              {'region': 'Gia Lai', 'price': 115000, 'change_pct': 0.4},
              {'region': 'Lâm Đồng', 'price': 114400, 'change_pct': 0.3},
            ],
          }),
          200,
          headers: {'content-type': 'application/json; charset=utf-8'},
        );
      });

      final api = BuonMaThuotCoffeePriceApi(client: mockClient);
      final sources = await api.fetchSources();

      expect(sources, hasLength(1));
      expect(sources.first.quotes.map((q) => q.region).toList(), [
        'Đắk Lắk',
        'Đắk Nông',
        'Gia Lai',
        'Lâm Đồng',
      ]);
      expect(sources.first.quotes[1].price, equals(115400.0));
      expect(sources.first.quotes[3].price, equals(114400.0));
    });
  });

  // =========================================================================
  // Feature 2: PriceBoard Sparklines and Visual Trend Indicators
  // =========================================================================
  group('Feature 2: PriceBoard Sparklines and Visual Trend Indicators', () {
    testWidgets('PriceBoard renders reference prices with visual trend indicators and sparklines', (tester) async {
      final sourceUp = _createTestSource(id: 'up', name: 'Cà phê Đắk Lắk', price: 85000, changePercent: 1.8);
      final sourceDown = _createTestSource(id: 'down', name: 'ICE Robusta', price: 91000, changePercent: -1.2);

      activeCoffeePriceApi = _TestPriceApi(sources: [sourceUp, sourceDown]);

      await tester.pumpWidget(
        MaterialApp(
          theme: buildAppTheme(),
          home: const Scaffold(
            body: PriceBoard(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Giá cà phê hôm nay'), findsOneWidget);
      expect(find.text('Cà phê Đắk Lắk'), findsOneWidget);
      expect(find.text('ICE Robusta'), findsOneWidget);
      expect(find.text('${formatVnd(85000)} đ'), findsOneWidget);
      expect(find.text('${formatVnd(91000)} đ'), findsOneWidget);

      // Verify TrendChip and PriceSparkline visual indicators
      expect(find.byType(TrendChip), findsNWidgets(2));
      expect(find.byType(PriceSparkline), findsNWidgets(2));
    });

    testWidgets('PricesScreen renders PriceSparkline and TrendChip for quoted sources', (tester) async {
      tester.view.physicalSize = const Size(800, 1400);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final source = _createTestSource(price: 85000, changePercent: 1.5);
      activeCoffeePriceApi = _TestPriceApi(sources: [source]);

      await tester.pumpWidget(
        MaterialApp(
          theme: buildAppTheme(),
          home: const Scaffold(
            body: PricesScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(PriceSparkline), findsWidgets);
      expect(find.byType(TrendChip), findsWidgets);
    });

    testWidgets('PricesScreen on mobile physical viewports (360x800 and 320x600) renders with zero overflow', (tester) async {
      for (final vp in const [Size(360, 800), Size(320, 600)]) {
        tester.view.physicalSize = vp;
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        final source = _createTestSource(price: 85500, changePercent: 2.35);
        final largeSource = _createTestSource(
          id: 's_large',
          name: 'Đắk Nông Premium',
          price: 100000000,
          changePercent: 12.5,
        );
        activeCoffeePriceApi = _TestPriceApi(sources: [source, largeSource]);

        await tester.pumpWidget(
          MaterialApp(
            theme: buildAppTheme(),
            home: const Scaffold(
              body: PricesScreen(),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);
        expect(find.byType(PriceSparkline), findsWidgets);
        expect(find.byType(TrendChip), findsWidgets);
      }
    });

    testWidgets('PriceSparkline renders custom painted trendline curve', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: buildAppTheme(),
          home: const Scaffold(
            body: Center(
              child: PriceSparkline(changePercent: 3.2),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(PriceSparkline), findsOneWidget);
      expect(find.byType(CustomPaint), findsWidgets);
    });

    testWidgets('TrendChip displays upward arrow and positive percentage for positive change', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: buildAppTheme(),
          home: const Scaffold(
            body: Center(child: TrendChip(value: 2.35)),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byIcon(Icons.arrow_upward_rounded), findsOneWidget);
      expect(find.textContaining('2,35%'), findsOneWidget);
    });

    testWidgets('TrendChip displays downward arrow and negative percentage for negative change', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: buildAppTheme(),
          home: const Scaffold(
            body: Center(child: TrendChip(value: -1.75)),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byIcon(Icons.arrow_downward_rounded), findsOneWidget);
      expect(find.textContaining('1,75%'), findsOneWidget);
    });

    testWidgets('PriceBoard Chi tiết tap opens PriceDetailScreen', (tester) async {
      activeCoffeePriceApi = _TestPriceApi(
        sources: [_createTestSource()],
        historyPoints: _generate30DayPoints(),
      );

      await tester.pumpWidget(
        MaterialApp(
          theme: buildAppTheme(),
          home: const Scaffold(
            body: PriceBoard(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final detailLink = find.text('Chi tiết');
      expect(detailLink, findsOneWidget);
      await tester.tap(detailLink);
      await tester.pumpAndSettle();

      expect(find.byType(PriceDetailScreen), findsOneWidget);
    });

    testWidgets('PriceBoard displays error message and Thử lại button on failure', (tester) async {
      final mockClient = MockClient((request) async {
        return http.Response('Internal Server Error', 500);
      });
      activeCoffeePriceApi = BuonMaThuotCoffeePriceApi(client: mockClient);

      await tester.pumpWidget(
        MaterialApp(
          theme: buildAppTheme(),
          home: const Scaffold(
            body: PriceBoard(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Chưa lấy được giá từ nguồn tham khảo.'), findsOneWidget);
      expect(find.text('Thử lại'), findsOneWidget);
    });
  });

  // =========================================================================
  // Feature 3: Reference Market Prices in Transactions (Weighing & Settlement)
  // =========================================================================
  group('Feature 3: Reference Market Prices in Transactions (Weighing & Settlement)', () {
    testWidgets('WeighingForm renders PriceBoard and displays reference market prices', (tester) async {
      tester.view.physicalSize = const Size(500, 1600);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final refSource = _createTestSource(price: 86000);
      activeCoffeePriceApi = _TestPriceApi(sources: [refSource]);

      await tester.pumpWidget(
        MaterialApp(
          theme: buildAppTheme(),
          home: const Scaffold(
            body: SingleChildScrollView(
              child: WeighingForm(),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Verify PriceBoard is embedded in WeighingForm
      expect(find.byType(PriceBoard), findsOneWidget);
      expect(find.text('Giá tham khảo'), findsOneWidget);
      expect(find.text('${formatVnd(86000)} đ'), findsOneWidget);
    });

    testWidgets('Tapping reference price on WeighingForm auto-fills unit price field', (tester) async {
      tester.view.physicalSize = const Size(500, 1600);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final refSource = _createTestSource(price: 88500);
      activeCoffeePriceApi = _TestPriceApi(sources: [refSource]);

      await tester.pumpWidget(
        MaterialApp(
          theme: buildAppTheme(),
          home: const Scaffold(
            body: SingleChildScrollView(
              child: WeighingForm(),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Enter weight and moisture
      final textFields = find.byType(TextField);
      await tester.enterText(textFields.at(1), '1000');
      await tester.enterText(textFields.at(2), '15.0');
      await tester.pumpAndSettle();

      // Tap the quote row on the embedded PriceBoard
      await tester.tap(find.text('${formatVnd(88500)} đ'));
      await tester.pumpAndSettle();

      // Unit price field is auto-populated with 88500
      expect(find.text('88500'), findsOneWidget);

      // Verify calculation details rendered
      expect(find.text('CHI TIẾT TÍNH'), findsOneWidget);
      expect(find.textContaining('Thực nhận'), findsWidgets);
    });

    testWidgets('SettlementForm renders PriceBoard and allows picking reference market prices', (tester) async {
      tester.view.physicalSize = const Size(500, 1600);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final refSource = _createTestSource(price: 87500);
      activeCoffeePriceApi = _TestPriceApi(sources: [refSource]);

      await tester.pumpWidget(
        MaterialApp(
          theme: buildAppTheme(),
          home: const Scaffold(
            body: SingleChildScrollView(
              child: SettlementForm(initialWeight: 1500),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Verify PriceBoard embedded
      expect(find.byType(PriceBoard), findsOneWidget);
      expect(find.text('Giá tham khảo'), findsOneWidget);
      expect(find.text('${formatVnd(87500)} đ'), findsOneWidget);

      // Tap quote row to pick price into unit price field
      await tester.tap(find.text('${formatVnd(87500)} đ'));
      await tester.pumpAndSettle();

      expect(find.text('87500'), findsOneWidget);
      expect(find.text('Thành tiền'), findsOneWidget);
    });

    testWidgets('SettlementForm on mobile physical viewports (320x800 and 360x800) renders standard and large amounts with zero overflow', (tester) async {
      final testCases = [
        const {'size': Size(320, 800), 'weight': 1000.0, 'price': 85000.0},
        const {'size': Size(320, 800), 'weight': 50000.0, 'price': 100000.0},
        const {'size': Size(360, 800), 'weight': 1000.0, 'price': 85000.0},
        const {'size': Size(360, 800), 'weight': 50000.0, 'price': 100000.0},
      ];

      for (final tc in testCases) {
        tester.view.physicalSize = tc['size'] as Size;
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        await tester.pumpWidget(
          MaterialApp(
            theme: buildAppTheme(),
            home: Scaffold(
              body: SingleChildScrollView(
                child: SettlementForm(
                  initialWeight: tc['weight'] as double,
                  initialPrice: tc['price'] as double,
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);
        expect(find.text('Thành tiền'), findsOneWidget);
        expect(find.text('Thực nhận'), findsOneWidget);
      }
    });

    testWidgets('WeighingAndSettlementScreen Section 03 on mobile viewports (360x750 and 320x800) renders active consignments with zero overflow', (tester) async {
      final consignments = [
        const VirtualConsignment(
          id: 'KG-1',
          dealer: 'Đại lý Minh Phát',
          cropYear: 2026,
          weightKg: 20000,
          note: 'Robusta',
        ),
      ];

      for (final vp in const [Size(360, 750), Size(320, 800)]) {
        tester.view.physicalSize = vp;
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        await tester.pumpWidget(
          MaterialApp(
            theme: buildAppTheme(),
            home: Scaffold(
              body: WeighingAndSettlementScreen(
                isWide: false,
                consignments: consignments,
                initialConsignmentId: 'KG-1',
                advanceBalances: const {},
                onSaveConsignment: (_) {},
                onFinalize: (_) {},
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        await tester.drag(find.byType(ListView), const Offset(0, -600));
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);
        expect(find.text('03 · Mô phỏng / chốt giá'), findsOneWidget);
        expect(find.text('Chọn tồn kho ký gửi'), findsOneWidget);
      }
    });

    testWidgets('WeighingAndSettlementScreen embeds PriceBoard in section 03', (tester) async {
      tester.view.physicalSize = const Size(500, 1600);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final refSource = _createTestSource(price: 86500);
      activeCoffeePriceApi = _TestPriceApi(sources: [refSource]);

      await tester.pumpWidget(
        MaterialApp(
          theme: buildAppTheme(),
          home: Scaffold(
            body: WeighingAndSettlementScreen(
              isWide: false,
              consignments: const [],
              initialConsignmentId: null,
              advanceBalances: const {},
              onSaveConsignment: (_) {},
              onFinalize: (_) {},
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(PriceBoard), findsOneWidget);
      expect(find.text('03 · Mô phỏng / chốt giá'), findsOneWidget);
      expect(find.text('${formatVnd(86500)} đ'), findsOneWidget);
    });

    testWidgets('RealPriceClosureScreen embeds PriceBoard and allows selecting settlement price', (tester) async {
      tester.view.physicalSize = const Size(500, 1600);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final refSource = _createTestSource(price: 89000);
      activeCoffeePriceApi = _TestPriceApi(sources: [refSource]);

      await tester.pumpWidget(
        AppScope(
          store: AppStore.seeded(),
          child: MaterialApp(
            theme: buildAppTheme(),
            home: const Scaffold(
              body: RealPriceClosureScreen(),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Verify embedded PriceBoard
      expect(find.byType(PriceBoard), findsOneWidget);
      expect(find.text('Giá tham khảo'), findsOneWidget);
      expect(find.text('${formatVnd(89000)} đ'), findsOneWidget);

      // Tap reference price to pick into settlement price
      await tester.tap(find.text('${formatVnd(89000)} đ'));
      await tester.pumpAndSettle();

      expect(find.text('89000'), findsOneWidget);
    });

    testWidgets('SeasonSettlementScreen embeds PriceBoard for market valuation', (tester) async {
      tester.view.physicalSize = const Size(500, 1600);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final refSource = _createTestSource(price: 87000);
      activeCoffeePriceApi = _TestPriceApi(sources: [refSource]);

      await tester.pumpWidget(
        AppScope(
          store: AppStore.seeded(),
          child: MaterialApp(
            theme: buildAppTheme(),
            home: const Scaffold(
              body: SeasonSettlementScreen(),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Verify PriceBoard embedded in season settlement screen
      expect(find.byType(PriceBoard), findsOneWidget);
      expect(find.text('${formatVnd(87000)} đ'), findsOneWidget);
    });

    testWidgets('WeighingAndSettlementScreen calculates Kett II standardized weight and settlement balance', (tester) async {
      tester.view.physicalSize = const Size(500, 1600);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        MaterialApp(
          theme: buildAppTheme(),
          home: Scaffold(
            body: WeighingAndSettlementScreen(
              isWide: false,
              consignments: const [],
              initialConsignmentId: null,
              advanceBalances: const {'Đại lý Minh Phát': 20000000},
              onSaveConsignment: (_) {},
              onFinalize: (_) {},
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Công cụ tính quy chuẩn'), findsOneWidget);
      expect(find.text('01 · Khối lượng & quy chuẩn Kett II'), findsOneWidget);
      expect(find.text('03 · Mô phỏng / chốt giá'), findsOneWidget);
    });
  });

  group('Stock-Style Price & Intraday Multi-Timeframe Chart', () {
    test('CoffeeQuote computes consistent TC reference price and delta amount', () {
      final quote = CoffeeQuote(
        sourceId: 'giacaphe-dak-lak',
        source: 'giacaphe.com',
        region: 'Đắk Lắk',
        price: 71800,
        changePercent: -2000 / 73800 * 100,
        updatedAt: DateTime(2026, 11, 22, 15, 0),
        referencePrice: 73800,
        changeAmount: -2000,
      );
      expect(quote.effectiveReferencePrice, 73800.0);
      expect(quote.effectiveChangeAmount, -2000.0);

      final derived = CoffeeQuote(
        sourceId: 'ice-robusta',
        source: 'ICE London',
        region: 'London',
        price: 116042,
        changePercent: 1.5,
        updatedAt: DateTime(2026, 11, 22, 15, 0),
      );
      expect(derived.effectiveReferencePrice, closeTo(114327, 2));
      expect(derived.effectiveChangeAmount, closeTo(1715, 2));
    });

    testWidgets('TrendChip shows neutral flat reference pill when changePercent is 0', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: buildAppTheme(),
          home: const Scaffold(
            body: Center(child: TrendChip(value: 0)),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byIcon(Icons.remove_rounded), findsOneWidget);
      expect(find.byIcon(Icons.arrow_upward_rounded), findsNothing);
      expect(find.byIcon(Icons.arrow_downward_rounded), findsNothing);
      expect(find.textContaining('0,00%'), findsOneWidget);
    });

    testWidgets('PriceDetailScreen switches 1G, 4G, 24G, 7N, 30N timeframes with stock TC comparison on 320px viewport', (tester) async {
      tester.view.physicalSize = const Size(320, 600);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final now = DateTime(2026, 11, 22, 15, 20);
      final source = CoffeePriceSource(
        id: 'giacaphe-dak-lak',
        name: 'Cà phê Đắk Lắk',
        description: 'Giá thu mua tại Đắk Lắk (giacaphe.com)',
        updatedAt: now,
        quotes: [
          CoffeeQuote(
            sourceId: 'giacaphe-dak-lak',
            source: 'giacaphe.com',
            region: 'Đắk Lắk',
            price: 71800,
            changePercent: -2000 / 73800 * 100,
            updatedAt: now,
            referencePrice: 73800,
            changeAmount: -2000,
          ),
        ],
      );
      final points = _generate30DayPoints(startPrice: 70000, step: 150);

      activeCoffeePriceApi = _TestPriceApi(
        sources: [source],
        historyPoints: points,
      );

      await tester.pumpWidget(
        MaterialApp(
          theme: buildAppTheme(),
          home: Scaffold(
            body: PriceDetailScreen(source: source),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Tham chiếu (TC)'), findsOneWidget);
      expect(find.textContaining('-2.000 đ'), findsWidgets);

      await tester.scrollUntilVisible(find.text('1G'), 120);
      for (final tf in const ['1G', '4G', '24G', '7N', '30N']) {
        expect(find.text(tf), findsOneWidget);
      }

      for (final tf in const ['1G', '4G', '24G', '7N']) {
        await tester.ensureVisible(find.text(tf));
        await tester.tap(find.text(tf));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        if (tf != '7N') {
          expect(find.text('Hiện tại'), findsOneWidget);
          expect(find.textContaining('TC 73.800 · -2.000 đ'), findsOneWidget);
        }
      }
    });
  });

  group('Direct Sale (BAN_NGAY) vs Consignment (KY_GUI) UX', () {
    testWidgets('WeighingForm distinguishes KY_GUI optional price and BAN_NGAY auto-revenue', (tester) async {
      tester.view.physicalSize = const Size(500, 1600);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      activeCoffeePriceApi = _TestPriceApi(sources: [_createTestSource()]);

      await tester.pumpWidget(
        MaterialApp(
          theme: buildAppTheme(),
          home: const Scaffold(
            body: SingleChildScrollView(
              child: WeighingForm(),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Default is KY_GUI
      expect(
        find.text('Đơn giá tạm tính (đ/kg) — không bắt buộc'),
        findsOneWidget,
      );
      expect(find.textContaining('Ký gửi: Ghi nhận số kg gửi'), findsOneWidget);

      // Switch to BAN_NGAY
      await tester.tap(find.text('Ký gửi'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Bán ngay').last);
      await tester.pumpAndSettle();

      expect(find.text('Đơn giá bán ngay (đ/kg) *'), findsOneWidget);
      expect(
        find.textContaining('không cần qua Chốt giá'),
        findsOneWidget,
      );
    });

    testWidgets('RealPriceClosureScreen excludes BAN_NGAY tickets from pending closure and lists them as settled', (tester) async {
      tester.view.physicalSize = const Size(500, 1600);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(() => tester.runAsync(() => transactionRepo.clearLocal()));

      activeCoffeePriceApi = _TestPriceApi(sources: [_createTestSource()]);
      await tester.runAsync(() async {
        await transactionRepo.clearLocal();
        await transactionRepo.addTicket(
          WeighingTicket(
            id: 'pc-direct-ui',
            muaVuId: '',
            daiLyId: '',
            tenDaiLy: 'Đại lý Minh Phát',
            tongSoCanKg: 1000,
            doAmDoDuoc: 15,
            khoiLuongTinhKg: 1000,
            khoiLuongThucNhanKg: 1000,
            donGiaGiaoDich: 74000,
            thanhTien: 74000000,
            loaiXuLy: 'BAN_NGAY',
            ngayCan: DateTime(2026, 11, 22),
          ),
        );
      });

      final store = AppStore.empty()..attachTransactions(transactionRepo);
      expect(store.revenue(), 74000000);

      await tester.pumpWidget(
        AppScope(
          store: store,
          child: MaterialApp(
            theme: buildAppTheme(),
            home: const Scaffold(
              body: RealPriceClosureScreen(),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Chọn đại lý để chốt giá'), findsOneWidget);
      expect(
        find.textContaining('các phiếu "Bán ngay" đã tự cộng tiền'),
        findsOneWidget,
      );
      expect(find.text('Đại lý Minh Phát · Bán ngay'), findsOneWidget);
      expect(find.textContaining('Đã cộng tiền trực tiếp'), findsOneWidget);
    });

    testWidgets('RealPriceClosureScreen groups KY_GUI tickets per dealer once with expandable ticket details', (tester) async {
      tester.view.physicalSize = const Size(500, 1600);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(() => tester.runAsync(() => transactionRepo.clearLocal()));

      activeCoffeePriceApi = _TestPriceApi(sources: [_createTestSource()]);
      await tester.runAsync(() async {
        await transactionRepo.clearLocal();
        await transactionRepo.addTicket(
          WeighingTicket(
            id: 'pc-kygui-1',
            muaVuId: '',
            daiLyId: '',
            tenDaiLy: 'Đại lý Hòa Bình',
            tongSoCanKg: 600,
            doAmDoDuoc: 15,
            khoiLuongTinhKg: 600,
            khoiLuongThucNhanKg: 600,
            donGiaGiaoDich: 0,
            thanhTien: 0,
            loaiXuLy: 'KY_GUI',
            ngayCan: DateTime(2026, 11, 20),
          ),
        );
        await transactionRepo.addTicket(
          WeighingTicket(
            id: 'pc-kygui-2',
            muaVuId: '',
            daiLyId: '',
            tenDaiLy: 'Đại lý Hòa Bình',
            tongSoCanKg: 400,
            doAmDoDuoc: 15,
            khoiLuongTinhKg: 400,
            khoiLuongThucNhanKg: 400,
            donGiaGiaoDich: 0,
            thanhTien: 0,
            loaiXuLy: 'KY_GUI',
            ngayCan: DateTime(2026, 11, 21),
          ),
        );
      });

      final store = AppStore.empty()..attachTransactions(transactionRepo);
      await tester.pumpWidget(
        AppScope(
          store: store,
          child: MaterialApp(
            theme: buildAppTheme(),
            home: const Scaffold(
              body: RealPriceClosureScreen(),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Chọn đại lý để chốt giá'), findsOneWidget);
      expect(find.text('Đại lý Hòa Bình'), findsOneWidget);
      expect(find.text('Còn 1000.0 kg'), findsOneWidget);
      expect(find.text('Gồm 2 phiếu cân ký gửi tại Đại lý Hòa Bình'), findsOneWidget);

      await tester.tap(find.text('Xem 2 phiếu cân'));
      await tester.pumpAndSettle();
      expect(find.textContaining('PC-KYGUI-1'), findsOneWidget);
      expect(find.textContaining('PC-KYGUI-2'), findsOneWidget);

      // Select dealer to auto-fill closing weight
      await tester.tap(find.text('Đại lý Hòa Bình'));
      await tester.pumpAndSettle();
      expect(find.text('1000'), findsOneWidget);

      // Enable optional Kett II moisture/impurity deduction in RealPriceClosureScreen
      final switchTile = find.text('Tính thêm trừ ẩm / tạp chất / trừ bì (Barem Kett II)');
      await tester.ensureVisible(switchTile);
      await tester.tap(switchTile);
      await tester.pumpAndSettle();

      await tester.enterText(
        find.widgetWithText(TextField, 'Vd: 18 (<15% không trừ)'),
        '18',
      );
      await tester.enterText(
        find.widgetWithText(TextField, 'Vd: 2 (>1% mới trừ)'),
        '2',
      );
      await tester.enterText(
        find.widgetWithText(TextField, 'Vd: 38500'),
        '100000',
      );
      await tester.pumpAndSettle();

      expect(find.textContaining('Trừ ẩm Kett II (3.67%)'), findsOneWidget);
      expect(find.text('−36.7 kg'), findsOneWidget);
      expect(find.text('953.3 kg'), findsOneWidget);
    });
  });
}
