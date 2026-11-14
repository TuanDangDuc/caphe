import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../auth/auth_service.dart';
import '../../../services/api/api_config.dart';
import '../models/dealer.dart';
import '../models/advance_loan.dart';

class PartnerApiService {
  static String get baseUrl => ApiConfig.baseUrl;

  static String get _dealerEndpoint =>
      '$baseUrl/api/dai-ly-ky-gui';

  static String get _advanceEndpoint =>
      '$baseUrl/api/khoan-ung-truoc';

  static String get _seasonEndpoint =>
      '$baseUrl/api/mua-vu';

  static String get _consignmentEndpoint =>
      '$baseUrl/api/phieu-can-tru-dotap';

  Future<Map<String, String>> _headers() async {
    final headers = await AuthService.getAuthHeaders();

    if (!headers.containsKey('Authorization')) {
      throw Exception(
        'Bạn chưa đăng nhập. Vui lòng đăng nhập lại.',
      );
    }

    return headers;
  }

  Map<String, dynamic> _decode(http.Response response) {
    if (response.bodyBytes.isEmpty) {
      return {};
    }

    final decoded = jsonDecode(
      utf8.decode(response.bodyBytes),
    );

    if (decoded is Map<String, dynamic>) {
      return decoded;
    }

    return {};
  }

  // Chuyển JSON thành đại lý
  Dealer _dealerFromJson(Map<String, dynamic> json) {
    return Dealer(
      id: json['id']?.toString() ?? '',
      tenDaiLy: json['tenDaiLy']?.toString() ?? '',
      soDienThoai: json['soDienThoai']?.toString() ?? '',
      diaChi: '',
      tongTonKhoNguyenKg:
          double.tryParse(
            json['tongTonKhoNguyenKg']?.toString() ?? '',
          ) ??
          0,
      trangThaiSo:
          json['trangThaiSo']?.toString() ?? 'Đang hoạt động',
    );
  }

  // Chuyển JSON thành khoản ứng trước
  AdvanceLoan _advanceLoanFromJson(
    Map<String, dynamic> json,
    List<Dealer> dealers,
  ) {
    final daiLyId = json['daiLyId']?.toString() ?? '';

    final dealer = dealers.where(
      (item) => item.id == daiLyId,
    );

    final tenDaiLy = dealer.isNotEmpty
        ? dealer.first.tenDaiLy
        : 'Đại lý không xác định';

    return AdvanceLoan(
      id: json['id']?.toString() ?? '',
      daiLyId: daiLyId,
      tenDaiLy: tenDaiLy,
      loaiUng: json['loaiUng']?.toString() ?? '',
      soTienGoc:
          double.tryParse(
            json['soTienGoc']?.toString() ?? '',
          ) ??
          0,
      laiSuatThoaThuan:
          double.tryParse(
            json['laiSuatThoaThuan']?.toString() ?? '',
          ) ??
          0,
      ngayUng: DateTime.tryParse(
            json['ngayUng']?.toString() ?? '',
          ) ??
          DateTime.now(),
      duNoConLai:
          double.tryParse(
            json['duNoConLai']?.toString() ?? '',
          ) ??
          0,
      daTatToan: json['daTatToan'] == true,
    );
  }

  // =========================
  // QUẢN LÝ ĐẠI LÝ
  // =========================

  Future<List<Dealer>> getDealers() async {
    final response = await http
        .get(
Uri.parse(_dealerEndpoint),
          headers: await _headers(),
        )
        .timeout(const Duration(seconds: 20));

    if (response.statusCode == 200) {
      final decoded = jsonDecode(
        utf8.decode(response.bodyBytes),
      );

      if (decoded is! List) {
        throw Exception(
          'Dữ liệu danh sách đại lý không hợp lệ.',
        );
      }

      return decoded
          .map(
            (item) => _dealerFromJson(
              Map<String, dynamic>.from(item),
            ),
          )
          .toList();
    }

    throw Exception(
      'Không thể tải đại lý (${response.statusCode}).',
    );
  }

  Future<Dealer> createDealer(Dealer dealer) async {
    final nongHoId = await AuthService.getNongHoId();

    if (nongHoId == null || nongHoId.isEmpty) {
      throw Exception('Không tìm thấy ID nông hộ.');
    }

    final response = await http
        .post(
          Uri.parse(_dealerEndpoint),
          headers: await _headers(),
          body: jsonEncode({
            'tenDaiLy': dealer.tenDaiLy,
            'soDienThoai': dealer.soDienThoai,
            'tongTonKhoNguyenKg': dealer.tongTonKhoNguyenKg,
            'trangThaiSo': dealer.trangThaiSo,
            'nongHoId': nongHoId,
          }),
        )
        .timeout(const Duration(seconds: 20));

    if (response.statusCode == 200 ||
        response.statusCode == 201) {
      return _dealerFromJson(_decode(response));
    }

    throw Exception(
      'Không thể thêm đại lý (${response.statusCode}).',
    );
  }

  Future<Dealer> updateDealer(Dealer dealer) async {
    final nongHoId = await AuthService.getNongHoId();

    if (nongHoId == null || nongHoId.isEmpty) {
      throw Exception('Không tìm thấy ID nông hộ.');
    }

    final response = await http
        .put(
          Uri.parse('$_dealerEndpoint/${dealer.id}'),
          headers: await _headers(),
          body: jsonEncode({
            'tenDaiLy': dealer.tenDaiLy,
            'soDienThoai': dealer.soDienThoai,
            'tongTonKhoNguyenKg': dealer.tongTonKhoNguyenKg,
            'trangThaiSo': dealer.trangThaiSo,
            'nongHoId': nongHoId,
          }),
        )
        .timeout(const Duration(seconds: 20));

    if (response.statusCode == 200) {
      return _dealerFromJson(_decode(response));
    }

    throw Exception(
      'Không thể cập nhật đại lý (${response.statusCode}).',
    );
  }

  Future<void> deleteDealer(String id) async {
    final response = await http
        .delete(
          Uri.parse('$_dealerEndpoint/$id'),
          headers: await _headers(),
        )
        .timeout(const Duration(seconds: 20));

    if (response.statusCode != 200 &&
        response.statusCode != 204) {
      throw Exception(
        'Không thể xóa đại lý (${response.statusCode}).',
      );
    }
  }
// =========================
  // QUẢN LÝ KHOẢN ỨNG TRƯỚC
  // =========================

  Future<List<AdvanceLoan>> getLoans({
    String? daiLyId,
    required List<Dealer> dealers,
  }) async {
    final response = await http
        .get(
          Uri.parse(_advanceEndpoint),
          headers: await _headers(),
        )
        .timeout(const Duration(seconds: 20));

    if (response.statusCode != 200) {
      throw Exception(
        'Không thể tải khoản ứng (${response.statusCode}).',
      );
    }

    final decoded = jsonDecode(
      utf8.decode(response.bodyBytes),
    );

    if (decoded is! List) {
      throw Exception('Dữ liệu khoản ứng không hợp lệ.');
    }

    final loans = decoded.map((item) {
      return _advanceLoanFromJson(
        Map<String, dynamic>.from(item),
        dealers,
      );
    }).toList();

    if (daiLyId == null) return loans;

    return loans
        .where((loan) => loan.daiLyId == daiLyId)
        .toList();
  }

  Future<AdvanceLoan> createLoan(
    AdvanceLoan loan, {
    required List<Dealer> dealers,
  }) async {
    final response = await http
        .post(
          Uri.parse(_advanceEndpoint),
          headers: await _headers(),
          body: jsonEncode(loan.toRequestJson()),
        )
        .timeout(const Duration(seconds: 20));

    if (response.statusCode == 200 ||
        response.statusCode == 201) {
      return _advanceLoanFromJson(
        _decode(response),
        dealers,
      );
    }

    throw Exception(
      'Không thể tạo khoản ứng (${response.statusCode}).',
    );
  }

  Future<void> deleteLoan(String id) async {
    final response = await http
        .delete(
          Uri.parse('$_advanceEndpoint/$id'),
          headers: await _headers(),
        )
        .timeout(const Duration(seconds: 20));

    if (response.statusCode != 200 &&
        response.statusCode != 204) {
      throw Exception(
        'Không thể xóa khoản ứng (${response.statusCode}).',
      );
    }
  }

  // =========================
  // QUẢN LÝ MÙA VỤ
  // =========================

  Future<List<Map<String, dynamic>>> getSeasons() async {
    final response = await http
        .get(
          Uri.parse(_seasonEndpoint),
          headers: await _headers(),
        )
        .timeout(const Duration(seconds: 20));

    if (response.statusCode != 200) {
      throw Exception(
        'Không thể tải mùa vụ (${response.statusCode}).',
      );
    }

    final decoded = jsonDecode(
      utf8.decode(response.bodyBytes),
    );

    if (decoded is! List) {
      throw Exception('Dữ liệu mùa vụ không hợp lệ.');
    }

    return decoded
        .map(
          (item) => Map<String, dynamic>.from(item),
        )
        .toList();
  }

  // =========================
  // QUẢN LÝ PHIẾU CÂN TRỪ ĐỢT TẬP
  // =========================

  Future<List<Map<String, dynamic>>> getConsignments() async {
final response = await http
        .get(
          Uri.parse(_consignmentEndpoint),
          headers: await _headers(),
        )
        .timeout(const Duration(seconds: 20));

    if (response.statusCode != 200) {
      throw Exception(
        'Không thể tải phiếu cân (${response.statusCode}).',
      );
    }

    final decoded = jsonDecode(
      utf8.decode(response.bodyBytes),
    );

    if (decoded is! List) {
      throw Exception('Dữ liệu phiếu cân không hợp lệ.');
    }

    return decoded
        .map(
          (item) => Map<String, dynamic>.from(item),
        )
        .toList();
  }

  Future<Map<String, dynamic>> getConsignmentById(
    String id,
  ) async {
    final response = await http
        .get(
          Uri.parse('$_consignmentEndpoint/$id'),
          headers: await _headers(),
        )
        .timeout(const Duration(seconds: 20));

    if (response.statusCode == 200) {
      return _decode(response);
    }

    throw Exception(
      'Không thể tải chi tiết phiếu cân (${response.statusCode}).',
    );
  }

  Future<Map<String, dynamic>> createConsignment(
    Map<String, dynamic> request,
  ) async {
    final response = await http
        .post(
          Uri.parse(_consignmentEndpoint),
          headers: await _headers(),
          body: jsonEncode(request),
        )
        .timeout(const Duration(seconds: 20));

    if (response.statusCode == 200 ||
        response.statusCode == 201) {
      return _decode(response);
    }

    throw Exception(
      'Không thể tạo phiếu cân (${response.statusCode}): '
      '${utf8.decode(response.bodyBytes)}',
    );
  }

  Future<Map<String, dynamic>> updateConsignment(
    String id,
    Map<String, dynamic> request,
  ) async {
    final response = await http
        .put(
          Uri.parse('$_consignmentEndpoint/$id'),
          headers: await _headers(),
          body: jsonEncode(request),
        )
        .timeout(const Duration(seconds: 20));

    if (response.statusCode == 200) {
      return _decode(response);
    }

    throw Exception(
      'Không thể cập nhật phiếu cân (${response.statusCode}).',
    );
  }

  Future<void> deleteConsignment(String id) async {
    final response = await http
        .delete(
          Uri.parse('$_consignmentEndpoint/$id'),
          headers: await _headers(),
        )
        .timeout(const Duration(seconds: 20));

    if (response.statusCode != 200 &&
        response.statusCode != 204) {
      throw Exception(
        'Không thể xóa phiếu cân (${response.statusCode}).',
      );
    }
  }
}
