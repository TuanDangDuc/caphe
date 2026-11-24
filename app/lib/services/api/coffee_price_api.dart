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

/// Gọi API giá cà phê thực tế từ Buon Ma Thuot Coffee API
/// (`https://buonmathuotcoffee.com/api/v1/coffee-price`) kết hợp bảng giá
/// từng tỉnh thành Tây Nguyên (`giacaphe.com`, fallback `chogia.vn`).
class BuonMaThuotCoffeePriceApi implements CoffeePriceApi {
  const BuonMaThuotCoffeePriceApi({
    this.endpoint = 'https://buonmathuotcoffee.com/api/v1/coffee-price',
    this.provincialEndpoints = const [
      'https://giacaphe.com/gia-ca-phe-noi-dia/',
      'https://chogia.vn/gia-ca-phe/',
    ],
    this.client,
    this.provincialClient,
  });

  final String endpoint;
  final List<String> provincialEndpoints;
  final http.Client? client;
  final http.Client? provincialClient;

  static const Map<String, String> _htmlHeaders = {
    'User-Agent':
        'Mozilla/5.0 (Linux; Android 14) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/126.0 Mobile Safari/537.36',
    'Accept': 'text/html,application/xhtml+xml,application/xml;q=0.9,*/*;q=0.8',
  };

  @override
  Future<List<CoffeePriceSource>> fetchSources() async {
    final fetchProvinces = provincialClient != null || client == null;
    if (!fetchProvinces) {
      return _fetchPrimarySources();
    }

    final provincialFuture = _fetchProvincialFeed();
    List<CoffeePriceSource> primarySources = const [];
    Object? primaryError;
    try {
      primarySources = await _fetchPrimarySources();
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

    // Strict HTTP error propagation if caller passed a mocked primary client
    // that failed, except when primary succeeded or wasn't configured to fail.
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

  Future<List<CoffeePriceSource>> _fetchPrimarySources() async {
    final uri = Uri.parse(endpoint);
    final response = client != null
        ? await client!.get(uri).timeout(const Duration(seconds: 10))
        : await http.get(uri).timeout(const Duration(seconds: 10));

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw http.ClientException('Lỗi tải giá: ${response.statusCode}');
    }

    final decoded = jsonDecode(utf8.decode(response.bodyBytes));
    if (decoded is! Map) return const [];
    final data = Map<String, dynamic>.from(decoded);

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
