class AuthService {
  static Future<dynamic> login({
    required String identifier,
    required String password,
  }) async {
    await Future.delayed(const Duration(milliseconds: 800));

    if (identifier.trim().isNotEmpty && password.isNotEmpty) {
      return {
        'success': true,
        'token': 'mock_spring_boot_jwt_token',
        'user': {
          'identifier': identifier.trim(),
        },
        'message': 'Đăng nhập thành công!',
      };
    } else {
      return {
        'success': false,
        'message': 'Vui lòng nhập đầy đủ thông tin đăng nhập!',
      };
    }
  }
}
