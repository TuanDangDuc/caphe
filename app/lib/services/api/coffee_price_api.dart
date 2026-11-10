import 'dart:convert';
import 'dart:math' as math;

import 'package:http/http.dart' as http;

import '../../features/auth/auth_service.dart';
import 'api_config.dart';

/// Một mức giá tham khảo của một nguồn.
class CoffeeQuote {
  const CoffeeQuote({
    required this.sourceId,
    required this.source,
    required this.region,
    required this.price,
    required this.changePercent,
    required this.updatedAt,
    this.buyPrice,
    this.sellPrice,
    this.note = '',
  });

  final String sourceId;
  final String source;
  final String region;
  final double price;
  final double changePercent;
  final DateTime updatedAt;
  final double? buyPrice;
  final double? sellPrice;
  final String note;

  factory CoffeeQuote.fromJson(Map<String, dynamic> json) => CoffeeQuote(
        sourceId: json['sourceId']?.toString() ?? '',
        source: json['source']?.toString() ?? '',
        region: json['region']?.toString() ?? 'Đắk Lắk',
        price: _toDouble(json['price']),
        changePercent: _toDouble(json['changePercent']),
        updatedAt:
            DateTime.tryParse(json['updatedAt']?.toString() ?? '') ??
                DateTime.now(),
        buyPrice: json['buyPrice'] == null ? null : _toDouble(json['buyPrice']),
        sellPrice:
            json['sellPrice'] == null ? null : _toDouble(json['sellPrice']),
        note: json['note']?.toString() ?? '',
      );
}

/// Nhóm giá của một nguồn tham khảo.
class CoffeePriceSource {
  const CoffeePriceSource({
    required this.id,
    required this.name,
    required this.description,
    required this.updatedAt,
    required this.quotes,
  });

  final String id;
  final String name;
  final String description;
  final DateTime updatedAt;
  final List<CoffeeQuote> quotes;

  CoffeeQuote? get mainQuote => quotes.isEmpty ? null : quotes.first;

  factory CoffeePriceSource.fromJson(Map<String, dynamic> json) =>
      CoffeePriceSource(
        id: json['id']?.toString() ?? '',
        name: json['name']?.toString() ?? '',
        description: json['description']?.toString() ?? '',
        updatedAt:
            DateTime.tryParse(json['updatedAt']?.toString() ?? '') ??
                DateTime.now(),
        quotes: (json['quotes'] as List? ?? const [])
            .whereType<Map>()
            .map((item) => CoffeeQuote.fromJson(Map<String, dynamic>.from(item)))
            .toList(),
      );
}

/// Điểm giá dùng cho biểu đồ chi tiết.
class PricePoint {
  const PricePoint({required this.date, required this.price});

  final DateTime date;
  final double price;
}

/// Hợp đồng API giá cà phê: có bản mock để chạy khi chưa có backend,
/// và bản gọi Spring Boot thật.
abstract class CoffeePriceApi {
  Future<List<CoffeePriceSource>> fetchSources();

  Future<List<PricePoint>> fetchHistory(
    String sourceId, {
    int days = 14,
  });
}

/// API giá mock cho một số nguồn tham khảo. Giá ổn định theo ngày nên
/// không nhảy loạn mỗi lần mở màn hình.
class MockCoffeePriceApi implements CoffeePriceApi {
  const MockCoffeePriceApi();

  static const List<Map<String, String>> _sources = [
    {
      'id': 'so-nong-nghiep',
      'name': 'Sở NN & PTNT Đắk Lắk',
      'region': 'Đắk Lắk',
      'description': 'Bản tin giá nông sản hằng ngày của tỉnh',
    },
    {
      'id': 'hiep-hoi-ca-phe',
      'name': 'Hiệp hội Cà phê Buôn Ma Thuột',
      'region': 'Đắk Lắk',
      'description': 'Giá tham chiếu từ các doanh nghiệp thành viên',
    },
    {
      'id': 'dai-ly-thu-mua',
      'name': 'Đại lý thu mua trong tỉnh',
      'region': 'Gia Lai',
      'description': 'Giá thu mua thực tế tại điểm cân',
    },
  ];

  static const List<double> _basePrices = [112400, 111800, 111200];

  double _dailyPrice(int index, DateTime day, int offsetDays) {
    final seed = day.difference(DateTime(2024, 1, 1)).inDays + offsetDays;
    final wave = math.sin(seed / 6 + index) * 620 + math.cos(seed / 3.1) * 180;
    final raw = _basePrices[index] + wave;
    return (raw / 100).roundToDouble() * 100;
  }

  @override
  Future<List<CoffeePriceSource>> fetchSources() async {
    await Future<void>.delayed(const Duration(milliseconds: 260));
    final now = DateTime.now();
    final day = DateTime(now.year, now.month, now.day);
    return [
      for (var i = 0; i < _sources.length; i++)
        CoffeePriceSource(
          id: _sources[i]['id']!,
          name: _sources[i]['name']!,
          description: _sources[i]['description']!,
          updatedAt: DateTime(now.year, now.month, now.day, 7, 30 + i * 20),
          quotes: [
            CoffeeQuote(
              sourceId: _sources[i]['id']!,
              source: _sources[i]['name']!,
              region: _sources[i]['region']!,
              price: _dailyPrice(i, day, 0),
              changePercent: _change(i, day),
              updatedAt: DateTime(now.year, now.month, now.day, 7, 30 + i * 20),
              buyPrice: _dailyPrice(i, day, 0) - 200,
              sellPrice: _dailyPrice(i, day, 0) + 200,
              note: 'Giá tham khảo cà phê nhân xô, quy đổi độ ẩm 12,5%.',
            ),
          ],
        ),
    ];
  }

  double _change(int index, DateTime day) {
    final current = _dailyPrice(index, day, 0);
    final previous = _dailyPrice(index, day, -1);
    if (previous == 0) return 0;
    return (current - previous) / previous * 100;
  }

  @override
  Future<List<PricePoint>> fetchHistory(
    String sourceId, {
    int days = 14,
  }) async {
    final index = _sources.indexWhere((source) => source['id'] == sourceId);
    if (index < 0) return const [];
    await Future<void>.delayed(const Duration(milliseconds: 160));
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    return [
      for (var d = days - 1; d >= 0; d--)
        PricePoint(
          date: today.subtract(Duration(days: d)),
          price: _dailyPrice(index, today, -d),
        ),
    ];
  }
}

/// Gọi API giá thật của backend Spring Boot: `GET {baseUrl}/api/prices`.
class SpringCoffeePriceApi implements CoffeePriceApi {
  const SpringCoffeePriceApi({this.baseUrl});

  final String? baseUrl;

  String get _base => baseUrl ?? ApiConfig.baseUrl;

  @override
  Future<List<CoffeePriceSource>> fetchSources() async {
    final response = await http.get(
      Uri.parse('$_base/api/prices'),
      headers: await AuthService.getAuthHeaders(),
    ).timeout(const Duration(seconds: 15));
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw http.ClientException('Máy chủ trả về ${response.statusCode}.');
    }
    final decoded = jsonDecode(utf8.decode(response.bodyBytes));
    final raw = decoded is Map ? decoded['sources'] : decoded;
    if (raw is! List) return const [];
    return raw
        .whereType<Map>()
        .map((item) => CoffeePriceSource.fromJson(Map<String, dynamic>.from(item)))
        .toList();
  }

  @override
  Future<List<PricePoint>> fetchHistory(
    String sourceId, {
    int days = 14,
  }) async {
    final response = await http.get(
      Uri.parse('$_base/api/prices/$sourceId/history?days=$days'),
      headers: await AuthService.getAuthHeaders(),
    ).timeout(const Duration(seconds: 15));
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw http.ClientException('Máy chủ trả về ${response.statusCode}.');
    }
    final raw = jsonDecode(utf8.decode(response.bodyBytes));
    if (raw is! List) return const [];
    return [
      for (final item in raw.whereType<Map>())
        PricePoint(
          date: DateTime.tryParse(item['date']?.toString() ?? '') ??
              DateTime.now(),
          price: _toDouble(item['price']),
        ),
    ];
  }
}

/// API giá đang dùng trong app (được gắn khi khởi động).
CoffeePriceApi activeCoffeePriceApi = const MockCoffeePriceApi();

double _toDouble(dynamic value, [double fallback = 0]) {
  if (value is num) return value.toDouble();
  return double.tryParse(value?.toString() ?? '') ?? fallback;
}
