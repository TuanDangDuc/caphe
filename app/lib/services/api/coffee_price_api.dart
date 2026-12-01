import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../features/auth/auth_service.dart';
import 'api_config.dart';

/// Một mức giá tham khảo của một nguồn (theo chuẩn bảng giá: giá hiện tại,
/// giá tham chiếu TC phiên trước, chênh lệch đ/kg và % biến động).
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
    this.referencePrice,
    this.changeAmount,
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
  final double? referencePrice;
  final double? changeAmount;
  final String note;

  /// Giá tham chiếu (TC) phiên trước dùng làm gốc tính % như bảng chứng khoán.
  double get effectiveReferencePrice {
    if (referencePrice != null && referencePrice! > 0) return referencePrice!;
    if (changeAmount != null) {
      final candidate = price - changeAmount!;
      if (candidate > 0) return candidate;
    }
    if (price <= 0 || changePercent.abs() < 1e-6) return price;
    final divisor = 1 + changePercent / 100;
    if (divisor <= 0) return price;
    return (price / divisor).roundToDouble();
  }

  /// Chênh lệch tuyệt đối (đ/kg) so với giá tham chiếu.
  double get effectiveChangeAmount {
    if (changeAmount != null) return changeAmount!;
    final ref = effectiveReferencePrice;
    if (ref <= 0) return 0;
    return price - ref;
  }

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
        referencePrice: json['referencePrice'] == null
            ? null
            : _toDouble(json['referencePrice']),
        changeAmount: json['changeAmount'] == null
            ? null
            : _toDouble(json['changeAmount']),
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

/// Hợp đồng API giá cà phê thật (Buôn Ma Thuột API hoặc Spring Boot backend).
abstract class CoffeePriceApi {
  Future<List<CoffeePriceSource>> fetchSources();

  Future<List<PricePoint>> fetchHistory(
    String sourceId, {
    int days = 14,
  });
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
    final sanitizedId = sourceId.trim().isEmpty ? 'default' : sourceId.trim();
    final response = await http.get(
      Uri.parse('$_base/api/prices/$sanitizedId/history?days=$days'),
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

/// Gọi API giá cà phê thực tế từ ChoCaPhe API
/// (`https://api.chocaphe.vn/v1/prices`), hỗ trợ dự phòng bảng giá tỉnh
/// (`giacaphe.com`, `chogia.vn`) và tương thích schema legacy khi kiểm thử.
class BuonMaThuotCoffeePriceApi implements CoffeePriceApi {
  const BuonMaThuotCoffeePriceApi({
    this.endpoint = 'https://buonmathuotcoffee.com/api/v1/coffee-price',
    this.chocapheEndpoint = 'https://api.chocaphe.vn/v1/prices',
    this.provincialEndpoints = const [
      'https://giacaphe.com/gia-ca-phe-noi-dia/',
      'https://chogia.vn/gia-ca-phe/',
    ],
    this.client,
    this.provincialClient,
  });

  final String endpoint;
  final String chocapheEndpoint;
  final List<String> provincialEndpoints;
  final http.Client? client;
  final http.Client? provincialClient;

  static final Map<String, Map<String, dynamic>> _dailyPayloadCache = {};

  static const Map<String, String> _htmlHeaders = {
    'User-Agent':
        'Mozilla/5.0 (Linux; Android 14) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/126.0 Mobile Safari/537.36',
    'Accept': 'text/html,application/xhtml+xml,application/xml;q=0.9,*/*;q=0.8',
  };

  @override
  Future<List<CoffeePriceSource>> fetchSources() async {
    // Môi trường test truyền client hoặc provincialClient riêng: giữ đúng đường mock.
    if (client != null && provincialClient == null) {
      return _fetchPrimarySources(endpoint);
    }

    if (client == null && provincialClient == null) {
      try {
        final sources = await _fetchPrimarySources(chocapheEndpoint);
        if (sources.isNotEmpty) return sources;
      } catch (_) {}
      try {
        final backendSources = await const SpringCoffeePriceApi().fetchSources();
        if (backendSources.isNotEmpty) return backendSources;
      } catch (_) {}
      final feed = await _fetchProvincialFeed();
      if (feed.quotes.isNotEmpty || feed.floorChangePct.isNotEmpty) {
        return _mergeProvincialSources(
          const [],
          feed.quotes,
          floorChangePct: feed.floorChangePct,
        );
      }
      throw http.ClientException('Không tải được bảng giá cà phê.');
    }

    final provincialFuture = _fetchProvincialFeed();
    List<CoffeePriceSource> primarySources = const [];
    Object? primaryError;
    try {
      primarySources = await _fetchPrimarySources(
        client != null ? endpoint : chocapheEndpoint,
      );
    } catch (e) {
      primaryError = e;
    }

    final feed = await provincialFuture;
    final provincialQuotes = feed.quotes;
    if (primarySources.isEmpty && provincialQuotes.isEmpty) {
      if (primaryError != null) {
        Error.throwWithStackTrace(
          primaryError,
          primaryError is Error
              ? (primaryError.stackTrace ?? StackTrace.current)
              : StackTrace.current,
        );
      }
      return const [];
    }

    if (client != null && primaryError != null) {
      Error.throwWithStackTrace(
        primaryError,
        primaryError is Error
            ? (primaryError.stackTrace ?? StackTrace.current)
            : StackTrace.current,
      );
    }

    if (provincialQuotes.isEmpty && feed.floorChangePct.isEmpty) {
      return primarySources;
    }

    return _mergeProvincialSources(
      primarySources,
      provincialQuotes,
      floorChangePct: feed.floorChangePct,
    );
  }

  Future<List<CoffeePriceSource>> _fetchPrimarySources(String targetUrl) async {
    final uri = Uri.parse(targetUrl);
    final response = client != null
        ? await client!.get(uri).timeout(const Duration(seconds: 10))
        : await http.get(uri).timeout(const Duration(seconds: 10));

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw http.ClientException('Lỗi tải giá: ${response.statusCode}');
    }

    final decoded = jsonDecode(utf8.decode(response.bodyBytes));
    if (decoded is! Map) return const [];
    final data = Map<String, dynamic>.from(decoded);

    if (data['data'] is Map &&
        (data['data'] as Map)['domestic_price'] is Map) {
      final inner = Map<String, dynamic>.from(data['data'] as Map);
      final dateKey = inner['date']?.toString() ?? '';
      if (dateKey.isNotEmpty) {
        _dailyPayloadCache[dateKey] = inner;
      }
      return _parseChocaphePayload(inner);
    }

    final farmgate = data['vietnam_farmgate'] as Map<String, dynamic>? ?? {};
    final ice = data['ice_robusta'] as Map<String, dynamic>? ?? {};
    final arabica = data['ice_arabica'] as Map<String, dynamic>? ?? {};
    final rate = _toDouble(data['usd_vnd'], 25420);
    final updatedAt =
        DateTime.tryParse(data['timestamp']?.toString() ?? '') ??
            DateTime.now();

    final sources = <CoffeePriceSource>[];

    final farmgatePrice = _toDouble(farmgate['value']);
    final primaryRegion = farmgate['region']?.toString() ?? 'Đắk Lắk';
    final farmgateQuotes = <CoffeeQuote>[
      if (farmgatePrice > 0)
        CoffeeQuote(
          sourceId: 'bmt-farmgate',
          source: 'buonmathuotcoffee.com',
          region: primaryRegion,
          price: farmgatePrice,
          changePercent: _toDouble(farmgate['change_pct']),
          updatedAt: updatedAt,
          buyPrice: farmgatePrice,
          sellPrice: farmgatePrice,
          note:
              'Giá thu mua nhân xô. Tỷ giá: ${rate.toStringAsFixed(0)} đ/USD. FOB tương đương: \$${farmgate['usd_equivalent']}/tấn.',
        ),
    ];
    final extraProvinces = _parseProvincialQuotes(
      data['provinces'] ?? data['regional_prices'] ?? farmgate['provinces'],
      updatedAt: updatedAt,
      rate: rate,
      seenRegions: {
        if (farmgatePrice > 0) _normalizeProvinceKey(primaryRegion),
      },
    );
    farmgateQuotes.addAll(extraProvinces);
    if (farmgateQuotes.isNotEmpty) {
      sources.add(
        CoffeePriceSource(
          id: 'bmt-farmgate',
          name: 'Cà phê Tây Nguyên (Buôn Ma Thuột)',
          description: extraProvinces.isEmpty
              ? 'Giá cà phê nhân xô tại vườn Đắk Lắk (buonmathuotcoffee.com)'
              : 'Giá cà phê nhân xô các tỉnh thành (buonmathuotcoffee.com)',
          updatedAt: updatedAt,
          quotes: farmgateQuotes,
        ),
      );
    }

    final icePrice = _toDouble(ice['value']);
    if (icePrice > 0) {
      final convertedVnd = (icePrice * rate / 1000).roundToDouble();
      sources.add(
        CoffeePriceSource(
          id: 'ice-robusta',
          name: 'Sàn ICE Robusta London',
          description:
              'Giá kỳ hạn sàn ICE London (${ice['contract'] ?? 'front_month'})',
          updatedAt: updatedAt,
          quotes: [
            CoffeeQuote(
              sourceId: 'ice-robusta',
              source: 'ICE London',
              region: 'London',
              price: convertedVnd,
              changePercent: _toDouble(ice['change_pct']),
              updatedAt: updatedAt,
              buyPrice: convertedVnd,
              sellPrice: convertedVnd,
              note:
                  'Giá quốc tế: $icePrice USD/tấn. Quy đổi theo tỷ giá ${rate.toStringAsFixed(0)} đ/USD.',
            ),
          ],
        ),
      );
    }

    final arabicaPrice = _toDouble(arabica['value']);
    if (arabicaPrice > 0) {
      final convertedVnd = (arabicaPrice * 2.20462 * rate).roundToDouble();
      sources.add(
        CoffeePriceSource(
          id: 'ice-arabica',
          name: 'Sàn ICE Arabica New York',
          description:
              'Giá kỳ hạn sàn ICE New York (${arabica['contract'] ?? 'front_month'})',
          updatedAt: updatedAt,
          quotes: [
            CoffeeQuote(
              sourceId: 'ice-arabica',
              source: 'ICE New York',
              region: 'New York',
              price: convertedVnd,
              changePercent: _toDouble(arabica['change_pct']),
              updatedAt: updatedAt,
              buyPrice: convertedVnd,
              sellPrice: convertedVnd,
              note:
                  'Giá quốc tế: $arabicaPrice USD/lb. Quy đổi theo tỷ giá ${rate.toStringAsFixed(0)} đ/USD.',
            ),
          ],
        ),
      );
    }

    return sources;
  }

  List<CoffeePriceSource> _parseChocaphePayload(Map<String, dynamic> data) {
    final updatedAt = _parseChocapheUpdatedAt(data);
    final domestic = data['domestic_price'] as Map? ?? const {};
    final items = domestic['item'] as List? ?? const [];
    final intl = data['international_price'] as Map? ?? const {};
    final aiNote = data['ai_analysis']?.toString().trim() ?? '';
    final rate = _extractChocapheUsdVnd(items);

    final provinceQuotes = <CoffeeQuote>[];
    for (final raw in items) {
      if (raw is! Map) continue;
      final market = raw['market']?.toString().trim() ?? '';
      if (market.isEmpty ||
          market.contains('Tỷ giá') ||
          market.contains('Hồ tiêu')) {
        continue;
      }
      final price = _parseChocapheNumber(raw['average_price']);
      if (price <= 0) continue;
      final changeAmt = _parseChocapheSignedNumber(raw['price_change']);
      final ref = (price - changeAmt) > 0 ? (price - changeAmt) : price;
      final pct = ref > 0 ? (changeAmt / ref) * 100.0 : 0.0;
      provinceQuotes.add(
        CoffeeQuote(
          sourceId: 'bmt-farmgate',
          source: 'api.chocaphe.vn',
          region: market,
          price: price,
          changePercent: pct,
          updatedAt: updatedAt,
          buyPrice: price,
          sellPrice: price,
          referencePrice: ref,
          changeAmount: changeAmt,
          note: aiNote.isNotEmpty
              ? '$aiNote · Tỷ giá ${rate.toStringAsFixed(0)} đ/USD.'
              : 'Giá thu mua nhân xô tại $market. Tỷ giá: ${rate.toStringAsFixed(0)} đ/USD.',
        ),
      );
    }

    if (provinceQuotes.isEmpty) {
      final avgPrice = _parseChocapheNumber(domestic['average_price']);
      if (avgPrice > 0) {
        final changeAmt = _parseChocapheSignedNumber(domestic['price_change']);
        final ref = (avgPrice - changeAmt) > 0 ? (avgPrice - changeAmt) : avgPrice;
        final pct = ref > 0 ? (changeAmt / ref) * 100.0 : 0.0;
        provinceQuotes.add(
          CoffeeQuote(
            sourceId: 'bmt-farmgate',
            source: 'api.chocaphe.vn',
            region: 'Tây Nguyên',
            price: avgPrice,
            changePercent: pct,
            updatedAt: updatedAt,
            buyPrice: avgPrice,
            sellPrice: avgPrice,
            referencePrice: ref,
            changeAmount: changeAmt,
            note: aiNote,
          ),
        );
      }
    }

    final sources = <CoffeePriceSource>[];
    if (provinceQuotes.isNotEmpty) {
      sources.add(
        CoffeePriceSource(
          id: 'bmt-farmgate',
          name: 'Cà phê Tây Nguyên (Nội địa)',
          description: aiNote.isNotEmpty
              ? aiNote
              : 'Giá cà phê nhân xô các tỉnh Tây Nguyên (chocaphe.vn)',
          updatedAt: updatedAt,
          quotes: provinceQuotes,
        ),
      );
    }

    final robustaRows = intl['coffee_liffe'] as List? ?? const [];
    if (robustaRows.isNotEmpty && robustaRows.first is Map) {
      final front = Map<String, dynamic>.from(robustaRows.first as Map);
      final ask = _parseChocapheNumber(front['Ask']);
      if (ask > 0) {
        final convertedVnd = (ask * rate / 1000).roundToDouble();
        final prevAsk = _parseChocapheNumber(front['Previous']);
        final refVnd = prevAsk > 0
            ? (prevAsk * rate / 1000).roundToDouble()
            : convertedVnd;
        final pct = _parseChocapheSignedNumber(front['PtcChange']);
        final month = front['Month']?.toString() ?? 'front';
        sources.add(
          CoffeePriceSource(
            id: 'ice-robusta',
            name: 'Sàn ICE Robusta London',
            description: 'Kỳ hạn $month · Sàn ICE Europe London',
            updatedAt: updatedAt,
            quotes: [
              CoffeeQuote(
                sourceId: 'ice-robusta',
                source: 'ICE London',
                region: 'London',
                price: convertedVnd,
                changePercent: pct,
                updatedAt: updatedAt,
                buyPrice: convertedVnd,
                sellPrice: convertedVnd,
                referencePrice: refVnd,
                changeAmount: convertedVnd - refVnd,
                note:
                    'Giá khớp ${front['Ask']} USD/tấn (Mở ${front['Open']} · Cao ${front['High']} · Thấp ${front['Low']}). Tỷ giá ${rate.toStringAsFixed(0)} đ/USD.',
              ),
            ],
          ),
        );
      }
    }

    final arabicaRows = intl['coffee_ice'] as List? ?? const [];
    if (arabicaRows.isNotEmpty && arabicaRows.first is Map) {
      final front = Map<String, dynamic>.from(arabicaRows.first as Map);
      final askRaw = _parseChocapheNumber(front['Ask']);
      if (askRaw > 0) {
        final usdPerLb = askRaw > 20 ? askRaw / 100.0 : askRaw;
        final convertedVnd = (usdPerLb * 2.20462 * rate).roundToDouble();
        final prevRaw = _parseChocapheNumber(front['Previous']);
        final prevUsdPerLb = prevRaw > 20 ? prevRaw / 100.0 : prevRaw;
        final refVnd = prevUsdPerLb > 0
            ? (prevUsdPerLb * 2.20462 * rate).roundToDouble()
            : convertedVnd;
        final pct = _parseChocapheSignedNumber(front['PtcChange']);
        final month = front['Month']?.toString() ?? 'front';
        sources.add(
          CoffeePriceSource(
            id: 'ice-arabica',
            name: 'Sàn ICE Arabica New York',
            description: 'Kỳ hạn $month · Sàn ICE Futures US',
            updatedAt: updatedAt,
            quotes: [
              CoffeeQuote(
                sourceId: 'ice-arabica',
                source: 'ICE New York',
                region: 'New York',
                price: convertedVnd,
                changePercent: pct,
                updatedAt: updatedAt,
                buyPrice: convertedVnd,
                sellPrice: convertedVnd,
                referencePrice: refVnd,
                changeAmount: convertedVnd - refVnd,
                note:
                    'Giá khớp ${front['Ask']} cent/lb (Mở ${front['Open']} · Cao ${front['High']} · Thấp ${front['Low']}). Tỷ giá ${rate.toStringAsFixed(0)} đ/USD.',
              ),
            ],
          ),
        );
      }
    }

    return sources;
  }

  Future<({List<CoffeeQuote> quotes, Map<String, double> floorChangePct})>
      _fetchProvincialFeed() async {
    final activeClient = provincialClient;
    for (final rawUrl in provincialEndpoints) {
      try {
        final uri = Uri.parse(rawUrl);
        final response = activeClient != null
            ? await activeClient
                .get(uri, headers: _htmlHeaders)
                .timeout(const Duration(seconds: 8))
            : await http
                .get(uri, headers: _htmlHeaders)
                .timeout(const Duration(seconds: 8));
        if (response.statusCode < 200 || response.statusCode >= 300) {
          continue;
        }
        final html = utf8.decode(response.bodyBytes, allowMalformed: true);
        final host = uri.host.replaceFirst(RegExp(r'^www\.'), '');
        final quotes = parseProvincialHtml(
          html,
          updatedAt: DateTime.now(),
          sourceName: host.isEmpty ? 'giacaphe.com' : host,
        );
        final floorChangePct = parseFloorChangesFromHtml(html);
        if (quotes.isNotEmpty) {
          return (quotes: quotes, floorChangePct: floorChangePct);
        }
      } catch (_) {
        // Fallback to the next provincial feed.
      }
    }
    return (quotes: const <CoffeeQuote>[], floorChangePct: const <String, double>{});
  }

  List<CoffeePriceSource> _mergeProvincialSources(
    List<CoffeePriceSource> primarySources,
    List<CoffeeQuote> provincialQuotes, {
    Map<String, double> floorChangePct = const {},
  }) {
    final merged = <CoffeePriceSource>[];
    final bmtIndex =
        primarySources.indexWhere((source) => source.id == 'bmt-farmgate');
    CoffeeQuote? dakLakQuote;
    for (final q in provincialQuotes) {
      if (_normalizeProvinceKey(q.region) == 'dak lak') {
        dakLakQuote = q;
        break;
      }
    }

    if (bmtIndex >= 0) {
      final bmt = primarySources[bmtIndex];
      final combinedQuotes = <CoffeeQuote>[];
      if (bmt.quotes.isNotEmpty) {
        final first = bmt.quotes.first;
        // Đồng bộ TC và % của Đắk Lắk từ bảng giá trực tiếp nếu feed JSON chưa có biến động ngày.
        if (first.changePercent.abs() < 1e-6 && dakLakQuote != null) {
          final syncedPrice =
              dakLakQuote.price > 0 ? dakLakQuote.price : first.price;
          final syncedRef = dakLakQuote.effectiveReferencePrice;
          combinedQuotes.add(
            CoffeeQuote(
              sourceId: first.sourceId,
              source: first.source,
              region: first.region,
              price: syncedPrice,
              changePercent: dakLakQuote.changePercent,
              updatedAt: bmt.updatedAt,
              buyPrice: syncedPrice,
              sellPrice: syncedPrice,
              referencePrice: syncedRef,
              changeAmount: dakLakQuote.effectiveChangeAmount,
              note: first.note,
            ),
          );
        } else {
          combinedQuotes.add(first);
        }
        combinedQuotes.addAll(bmt.quotes.skip(1));
      }
      final seenKeys = combinedQuotes
          .map((quote) => _normalizeProvinceKey(quote.region))
          .toSet();
      for (final pq in provincialQuotes) {
        if (seenKeys.add(_normalizeProvinceKey(pq.region))) {
          combinedQuotes.add(pq);
        }
      }
      merged.add(
        CoffeePriceSource(
          id: bmt.id,
          name: bmt.name,
          description: provincialQuotes.isEmpty
              ? bmt.description
              : 'Tổng hợp giá nhân xô các tỉnh Tây Nguyên (${provincialQuotes.first.source})',
          updatedAt: bmt.updatedAt,
          quotes: combinedQuotes,
        ),
      );
    } else if (provincialQuotes.isNotEmpty) {
      final updatedAt = provincialQuotes.first.updatedAt;
      merged.add(
        CoffeePriceSource(
          id: 'bmt-farmgate',
          name: 'Cà phê Tây Nguyên (Tổng hợp các tỉnh)',
          description:
              'Giá cà phê nhân xô cập nhật từ ${provincialQuotes.first.source}',
          updatedAt: updatedAt,
          quotes: provincialQuotes,
        ),
      );
    }

    for (final pq in provincialQuotes) {
      merged.add(
        CoffeePriceSource(
          id: pq.sourceId,
          name: 'Cà phê ${pq.region}',
          description: 'Giá thu mua tại ${pq.region} (${pq.source})',
          updatedAt: pq.updatedAt,
          quotes: [pq],
        ),
      );
    }

    for (final source in primarySources) {
      if (source.id == 'bmt-farmgate') continue;
      final floorKey = source.id == 'ice-robusta'
          ? 'ice-robusta'
          : (source.id == 'ice-arabica' ? 'ice-arabica' : null);
      final livePct = floorKey != null ? floorChangePct[floorKey] : null;
      if (livePct != null &&
          source.mainQuote != null &&
          source.mainQuote!.changePercent.abs() < 1e-6) {
        final q = source.mainQuote!;
        final ref = (q.price / (1 + livePct / 100)).roundToDouble();
        merged.add(
          CoffeePriceSource(
            id: source.id,
            name: source.name,
            description: source.description,
            updatedAt: source.updatedAt,
            quotes: [
              CoffeeQuote(
                sourceId: q.sourceId,
                source: q.source,
                region: q.region,
                price: q.price,
                changePercent: livePct,
                updatedAt: q.updatedAt,
                buyPrice: q.buyPrice,
                sellPrice: q.sellPrice,
                referencePrice: ref,
                changeAmount: q.price - ref,
                note: q.note,
              ),
            ],
          ),
        );
      } else {
        merged.add(source);
      }
    }

    return merged;
  }

  /// Tách % biến động phiên của sàn ICE Robusta (London) và Arabica (New York)
  /// nếu trang tổng hợp có hiển thị để đồng bộ tham chiếu chứng khoán.
  static Map<String, double> parseFloorChangesFromHtml(String html) {
    final cssMap = _extractCssContentMap(html);
    final rowRegex = RegExp(r'<tr[^>]*>(.*?)</tr>', caseSensitive: false, dotAll: true);
    final cellRegex =
        RegExp(r'<t[dh][^>]*>(.*?)</t[dh]>', caseSensitive: false, dotAll: true);
    final result = <String, double>{};

    for (final rowMatch in rowRegex.allMatches(html)) {
      final cells = cellRegex
          .allMatches(rowMatch.group(1) ?? '')
          .map((match) => _extractCellText(match.group(1) ?? '', cssMap))
          .where((text) => text.isNotEmpty)
          .toList();
      if (cells.length < 2) continue;

      final label = cells.first.toLowerCase();
      final String? key;
      if (label.contains('london') || label.contains('robusta')) {
        key = 'ice-robusta';
      } else if (label.contains('new york') || label.contains('arabica')) {
        key = 'ice-arabica';
      } else {
        key = null;
      }
      if (key == null || result.containsKey(key)) continue;

      // Tìm cặp số: giá khớp (cell 1) và thay đổi (cell 2 hoặc trong chuỗi).
      double? parseFloorNum(String raw) {
        final cleaned = raw.replaceAll(',', '').trim();
        return double.tryParse(cleaned);
      }

      double? priceVal;
      double? deltaVal;
      if (cells.length >= 3) {
        priceVal = parseFloorNum(cells[1]);
        deltaVal = parseFloorNum(cells[2]);
      } else {
        final nums = RegExp(r'[+-]?\d+(?:[.,]\d+)?')
            .allMatches(cells.skip(1).join(' '))
            .map((m) => parseFloorNum(m.group(0)!))
            .whereType<double>()
            .toList();
        if (nums.length >= 2) {
          priceVal = nums[0];
          deltaVal = nums[1];
        }
      }
      if (priceVal == null || deltaVal == null || priceVal <= 0) continue;
      if (deltaVal.abs() >= priceVal * 0.25) continue;
      final prev = priceVal - deltaVal;
      if (prev > 0 && deltaVal != 0) {
        result[key] = deltaVal / prev * 100;
      }
    }

    return result;
  }

  /// Phân tích bảng giá cà phê theo tỉnh thành từ HTML của `giacaphe.com`
  /// (giá ẩn qua CSS `::after { content: '...' }`) hoặc bảng HTML trực tiếp
  /// (`chogia.vn`).
  static List<CoffeeQuote> parseProvincialHtml(
    String html, {
    required DateTime updatedAt,
    String sourceName = 'giacaphe.com',
  }) {
    final cssMap = _extractCssContentMap(html);
    final rowRegex = RegExp(r'<tr[^>]*>(.*?)</tr>', caseSensitive: false, dotAll: true);
    final cellRegex =
        RegExp(r'<t[dh][^>]*>(.*?)</t[dh]>', caseSensitive: false, dotAll: true);

    final quotes = <CoffeeQuote>[];
    final seenProvinces = <String>{};

    for (final rowMatch in rowRegex.allMatches(html)) {
      final cells = cellRegex
          .allMatches(rowMatch.group(1) ?? '')
          .map((match) => match.group(1) ?? '')
          .toList();
      if (cells.length < 2) continue;

      final label = _extractCellText(cells[0], cssMap);
      final canonical = _matchVietnameseProvince(label);
      if (canonical == null || !seenProvinces.add(canonical)) continue;

      final rawPrice = _extractCellText(cells[1], cssMap);
      final price = _parseVndNumber(rawPrice);
      if (price == null || price < 10000) continue;

      final rawChange =
          cells.length >= 3 ? _extractCellText(cells[2], cssMap) : '';
      final changeVnd = _parseVndNumber(rawChange) ?? 0;
      final previous = price - changeVnd;
      final changePercent =
          (previous > 0 && changeVnd != 0) ? (changeVnd / previous * 100) : 0.0;

      final changeNote = changeVnd == 0
          ? 'Đi ngang so với phiên trước.'
          : 'Thay đổi ${changeVnd > 0 ? '+' : ''}${changeVnd.round()} đ/kg so với phiên trước.';

      quotes.add(
        CoffeeQuote(
          sourceId: 'giacaphe-${_provinceSlug(canonical)}',
          source: sourceName,
          region: canonical,
          price: price,
          changePercent: changePercent,
          updatedAt: updatedAt,
          buyPrice: price,
          sellPrice: price,
          referencePrice: previous > 0 ? previous : price,
          changeAmount: changeVnd,
          note: 'Giá cà phê nhân xô tại $canonical ($sourceName). $changeNote',
        ),
      );
    }

    return quotes;
  }

  /// Phân tích lịch sử giá theo ngày từ trang chi tiết tỉnh của `giacaphe.com`.
  static List<PricePoint> parseProvincialHistoryHtml(String html) {
    final cssMap = _extractCssContentMap(html);
    final rowRegex = RegExp(r'<tr[^>]*>(.*?)</tr>', caseSensitive: false, dotAll: true);
    final cellRegex =
        RegExp(r'<t[dh][^>]*>(.*?)</t[dh]>', caseSensitive: false, dotAll: true);
    final dateRegex = RegExp(r'^(\d{1,2})/(\d{1,2})/(\d{4})$');

    final points = <PricePoint>[];
    final seenDates = <String>{};

    for (final rowMatch in rowRegex.allMatches(html)) {
      final cells = cellRegex
          .allMatches(rowMatch.group(1) ?? '')
          .map((match) => match.group(1) ?? '')
          .toList();
      if (cells.length < 2) continue;

      final rawDate = _extractCellText(cells[0], cssMap);
      final dateMatch = dateRegex.firstMatch(rawDate);
      if (dateMatch == null) continue;

      final day = int.parse(dateMatch.group(1)!);
      final month = int.parse(dateMatch.group(2)!);
      final year = int.parse(dateMatch.group(3)!);
      final dateKey = '$year-$month-$day';
      if (!seenDates.add(dateKey)) continue;

      final price = _parseVndNumber(_extractCellText(cells[1], cssMap));
      if (price == null || price < 10000) continue;

      points.add(PricePoint(date: DateTime(year, month, day), price: price));
    }

    points.sort((a, b) => a.date.compareTo(b.date));
    return points;
  }

  @override
  Future<List<PricePoint>> fetchHistory(
    String sourceId, {
    int days = 14,
  }) async {
    if (client == null && provincialClient == null) {
      final livePoints = await _fetchChocapheHistory(sourceId, days: days);
      if (livePoints.isNotEmpty) return livePoints;
      try {
        final backendPoints =
            await const SpringCoffeePriceApi().fetchHistory(sourceId, days: days);
        if (backendPoints.isNotEmpty) return backendPoints;
      } catch (_) {}
    }

    if (sourceId.startsWith('giacaphe-')) {
      final slug = sourceId.substring('giacaphe-'.length).trim();
      if (RegExp(r'^[a-z0-9-]+$').hasMatch(slug)) {
        try {
          final uri = Uri.parse('https://giacaphe.com/gia-ca-phe-$slug/');
          final activeClient = provincialClient ?? client;
          final response = activeClient != null
              ? await activeClient
                  .get(uri, headers: _htmlHeaders)
                  .timeout(const Duration(seconds: 8))
              : await http
                  .get(uri, headers: _htmlHeaders)
                  .timeout(const Duration(seconds: 8));
          if (response.statusCode >= 200 && response.statusCode < 300) {
            final html = utf8.decode(response.bodyBytes, allowMalformed: true);
            final points = parseProvincialHistoryHtml(html);
            if (points.isNotEmpty) {
              if (points.length > days) {
                return points.sublist(points.length - days);
              }
              return points;
            }
          }
        } catch (_) {
          // Fallback to primary endpoint/history below.
        }
      }
    }

    try {
      final uri = Uri.parse('$endpoint/history');
      final response = client != null
          ? await client!.get(uri).timeout(const Duration(seconds: 10))
          : await http.get(uri).timeout(const Duration(seconds: 10));

      if (response.statusCode >= 200 && response.statusCode < 300) {
        final decoded = jsonDecode(utf8.decode(response.bodyBytes));
        if (decoded is! Map) return const [];
        final list = decoded['data'] as List? ?? [];
        final points = <PricePoint>[];
        for (final item in list.reversed) {
          if (item is Map) {
            final date =
                DateTime.tryParse(item['date']?.toString() ?? '');
            if (date != null) {
              final double price;
              if (sourceId == 'ice-robusta') {
                final usdRate = _toDouble(item['usd_vnd'], 25420);
                final iceUsd = _toDouble(item['ice_robusta_usd_tonne']);
                price = (iceUsd * usdRate / 1000).roundToDouble();
              } else if (sourceId == 'ice-arabica') {
                final usdRate = _toDouble(item['usd_vnd'], 25420);
                final arabicaUsd = _toDouble(item['ice_arabica_usd_lb']);
                price = (arabicaUsd * 2.20462 * usdRate).roundToDouble();
              } else {
                price = _toDouble(item['vietnam_farmgate_vnd_kg']);
              }
              if (price > 0) {
                points.add(PricePoint(date: date, price: price));
              }
            }
          }
        }
        if (points.length > days) {
          return points.sublist(points.length - days);
        }
        return points;
      }
    } catch (_) {}
    return const [];
  }

  Future<List<PricePoint>> _fetchChocapheHistory(
    String sourceId, {
    int days = 14,
  }) async {
    final targetDays = days.clamp(2, 30);
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final dates = [
      for (var i = targetDays - 1; i >= 0; i--)
        today.subtract(Duration(days: i)),
    ];

    final results = <PricePoint>[];
    for (var start = 0; start < dates.length; start += 6) {
      final chunk = dates.skip(start).take(6).toList();
      final payloads = await Future.wait(
        chunk.map((d) => _fetchChocapheDayPayload(d, isToday: d == today)),
      );
      for (var i = 0; i < chunk.length; i++) {
        final data = payloads[i];
        if (data == null) continue;
        final price = _extractSeriesPriceFromChocaphe(data, sourceId);
        if (price > 0) {
          results.add(PricePoint(date: chunk[i], price: price));
        }
      }
    }
    return results;
  }

  Future<Map<String, dynamic>?> _fetchChocapheDayPayload(
    DateTime day, {
    bool isToday = false,
  }) async {
    final iso = '${day.year.toString().padLeft(4, '0')}-'
        '${day.month.toString().padLeft(2, '0')}-'
        '${day.day.toString().padLeft(2, '0')}';
    final cached = _dailyPayloadCache[iso];
    if (cached != null) return cached;

    try {
      final url = isToday ? chocapheEndpoint : '$chocapheEndpoint?date=$iso';
      final response =
          await http.get(Uri.parse(url)).timeout(const Duration(seconds: 8));
      if (response.statusCode < 200 || response.statusCode >= 300) {
        return null;
      }
      final decoded = jsonDecode(utf8.decode(response.bodyBytes));
      if (decoded is Map && decoded['data'] is Map) {
        final data = Map<String, dynamic>.from(decoded['data'] as Map);
        _dailyPayloadCache[iso] = data;
        return data;
      }
    } catch (_) {}
    return null;
  }

  double _extractSeriesPriceFromChocaphe(
    Map<String, dynamic> data,
    String sourceId,
  ) {
    final domestic = data['domestic_price'] as Map? ?? const {};
    final items = domestic['item'] as List? ?? const [];
    final intl = data['international_price'] as Map? ?? const {};
    final rate = _extractChocapheUsdVnd(items);

    if (sourceId == 'ice-robusta') {
      final rows = intl['coffee_liffe'] as List? ?? const [];
      if (rows.isNotEmpty && rows.first is Map) {
        final ask = _parseChocapheNumber((rows.first as Map)['Ask']);
        if (ask > 0) return (ask * rate / 1000).roundToDouble();
      }
      return 0;
    }

    if (sourceId == 'ice-arabica') {
      final rows = intl['coffee_ice'] as List? ?? const [];
      if (rows.isNotEmpty && rows.first is Map) {
        final ask = _parseChocapheNumber((rows.first as Map)['Ask']);
        if (ask > 0) {
          final usdPerLb = ask > 20 ? ask / 100.0 : ask;
          return (usdPerLb * 2.20462 * rate).roundToDouble();
        }
      }
      return 0;
    }

    final targetProvince = sourceId.startsWith('giacaphe-')
        ? sourceId.substring('giacaphe-'.length).replaceAll('-', ' ')
        : 'dak lak';
    for (final raw in items) {
      if (raw is Map) {
        final key = _normalizeProvinceKey(raw['market']?.toString() ?? '');
        if (key == targetProvince) {
          final p = _parseChocapheNumber(raw['average_price']);
          if (p > 0) return p;
        }
      }
    }
    return _parseChocapheNumber(domestic['average_price']);
  }
}

DateTime _parseChocapheUpdatedAt(Map<String, dynamic> data) {
  final rawDate = data['date']?.toString() ?? '';
  final parsedDate = DateTime.tryParse(rawDate);
  final rawUpdated = data['updated_at']?.toString() ?? '';
  final timeMatch = RegExp(r'^(\d{1,2}):(\d{2})').firstMatch(rawUpdated);
  if (parsedDate != null && timeMatch != null) {
    return DateTime(
      parsedDate.year,
      parsedDate.month,
      parsedDate.day,
      int.tryParse(timeMatch.group(1)!) ?? 12,
      int.tryParse(timeMatch.group(2)!) ?? 0,
    );
  }
  return parsedDate ?? DateTime.now();
}

double _extractChocapheUsdVnd(List<dynamic> items) {
  for (final raw in items) {
    if (raw is Map) {
      final market = raw['market']?.toString() ?? '';
      if (market.contains('Tỷ giá')) {
        final v = _parseChocapheNumber(raw['average_price']);
        if (v > 0) return v;
      }
    }
  }
  return 25660;
}

double _parseChocapheNumber(dynamic value) {
  if (value is num) return value.toDouble();
  final raw = value?.toString() ?? '';
  final cleaned = raw.replaceAll(RegExp(r'[^0-9.]'), '');
  if (cleaned.isEmpty) return 0;
  return double.tryParse(cleaned) ?? 0;
}

double _parseChocapheSignedNumber(dynamic value) {
  if (value is num) return value.toDouble();
  final raw = value?.toString() ?? '';
  final cleaned = raw.replaceAll(RegExp(r'[^0-9.+-]'), '');
  if (cleaned.isEmpty || cleaned == '+' || cleaned == '-') return 0;
  return double.tryParse(cleaned) ?? 0;
}

/// API giá đang dùng trong app (được gắn khi khởi động).
CoffeePriceApi activeCoffeePriceApi = const BuonMaThuotCoffeePriceApi();

double _toDouble(dynamic value, [double fallback = 0]) {
  if (value is num) return value.toDouble();
  return double.tryParse(value?.toString() ?? '') ?? fallback;
}

List<CoffeeQuote> _parseProvincialQuotes(
  dynamic rawProvinces, {
  required DateTime updatedAt,
  required double rate,
  required Set<String> seenRegions,
}) {
  if (rawProvinces == null) return const [];
  final quotes = <CoffeeQuote>[];

  void addQuote(String region, Map<String, dynamic> entry) {
    final trimmedRegion = region.trim();
    if (trimmedRegion.isEmpty) return;
    if (!seenRegions.add(_normalizeProvinceKey(trimmedRegion))) return;
    final price = _toDouble(entry['price'] ?? entry['value']);
    if (price <= 0) return;
    quotes.add(
      CoffeeQuote(
        sourceId: 'bmt-farmgate',
        source: entry['source']?.toString() ?? 'buonmathuotcoffee.com',
        region: trimmedRegion,
        price: price,
        changePercent:
            _toDouble(entry['change_pct'] ?? entry['changePercent']),
        updatedAt: updatedAt,
        buyPrice: _toDouble(entry['buy_price'] ?? entry['buyPrice'], price),
        sellPrice: _toDouble(entry['sell_price'] ?? entry['sellPrice'], price),
        note: entry['note']?.toString() ??
            'Giá thu mua nhân xô tại $trimmedRegion. Tỷ giá: ${rate.toStringAsFixed(0)} đ/USD.',
      ),
    );
  }

  if (rawProvinces is List) {
    for (final item in rawProvinces) {
      if (item is Map) {
        final entry = Map<String, dynamic>.from(item);
        final region =
            (entry['region'] ?? entry['province'] ?? entry['name'] ?? '')
                .toString();
        addQuote(region, entry);
      }
    }
  } else if (rawProvinces is Map) {
    rawProvinces.forEach((key, value) {
      final region = key.toString();
      if (value is num) {
        addQuote(region, {'value': value});
      } else if (value is Map) {
        addQuote(region, Map<String, dynamic>.from(value));
      }
    });
  }

  return quotes;
}

Map<String, String> _extractCssContentMap(String html) {
  final map = <String, String>{};
  final regex = RegExp(
    r"""\.([A-Za-z0-9_-]+):+after\s*\{[^}]*?content\s*:\s*['"]([^'"]*)['"]""",
  );
  for (final match in regex.allMatches(html)) {
    map[match.group(1)!] = match.group(2)!;
  }
  return map;
}

String _extractCellText(String cellHtml, Map<String, String> cssMap) {
  final stripped = cellHtml
      .replaceAll(RegExp(r'<[^>]+>'), ' ')
      .replaceAll('&nbsp;', ' ')
      .replaceAll(RegExp(r'\s+'), ' ')
      .trim();
  if (stripped.isNotEmpty) return stripped;

  final classRegex = RegExp(r"""class\s*=\s*['"]([^'"]+)['"]""");
  for (final match in classRegex.allMatches(cellHtml)) {
    final classes = match.group(1)!.split(RegExp(r'\s+'));
    for (final cls in classes) {
      final value = cssMap[cls];
      if (value != null && value.trim().isNotEmpty) {
        return value.trim();
      }
    }
  }
  return '';
}

double? _parseVndNumber(String raw) {
  final cleaned = raw.replaceAll(RegExp(r'[.,\sđvnđVNĐ]'), '').trim();
  if (cleaned.isEmpty || cleaned == '-' || cleaned == '—') return null;
  return double.tryParse(cleaned);
}

const Map<String, String> _knownCoffeeProvinces = {
  'dak lak': 'Đắk Lắk',
  'lam dong': 'Lâm Đồng',
  'gia lai': 'Gia Lai',
  'dak nong': 'Đắk Nông',
  'kon tum': 'Kon Tum',
  'binh phuoc': 'Bình Phước',
  'dong nai': 'Đồng Nai',
};

String _normalizeProvinceKey(String text) {
  const accented =
      'áàảãạăắằẳẵặâấầẩẫậđéèẻẽẹêếềểễệíìỉĩịóòỏõọôốồổỗộơớờởỡợúùủũụưứừửữựýỳỷỹỵ';
  const unaccented =
      'aaaaaaaaaaaaaaaaadeeeeeeeeeeeiiiiiooooooooooooooooouuuuuuuuuuuyyyyy';
  final lower = text.toLowerCase().trim();
  final buffer = StringBuffer();
  for (final code in lower.runes) {
    final ch = String.fromCharCode(code);
    final idx = accented.indexOf(ch);
    buffer.write(idx >= 0 ? unaccented[idx] : ch);
  }
  return buffer.toString().replaceAll(RegExp(r'\s+'), ' ').trim();
}

String? _matchVietnameseProvince(String cellText) {
  if (cellText.isEmpty || cellText.length > 40) return null;
  final key = _normalizeProvinceKey(cellText);
  return _knownCoffeeProvinces[key];
}

String _provinceSlug(String canonicalProvince) {
  return _normalizeProvinceKey(canonicalProvince).replaceAll(' ', '-');
}
