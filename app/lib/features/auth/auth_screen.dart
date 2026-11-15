import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../ui/screens/app_shell.dart';
import '../transaction/data/transaction_repository.dart';
import 'auth_service.dart';

enum LoginMethod {
  phone,
  email,
  password,
}

class AuthScreen extends StatefulWidget {
  const AuthScreen({
    super.key,
    this.transactionRepository,
    this.onSendPhoneOtp,
    this.onSendEmailOtp,
    this.onVerifyPhoneOtp,
    this.onVerifyEmailOtp,
    this.onLoginPassword,
    this.onRegister,
    this.onResetPassword,
  });

  final TransactionRepository? transactionRepository;
  final Future<Map<String, dynamic>> Function(String phone)? onSendPhoneOtp;
  final Future<Map<String, dynamic>> Function(String email)? onSendEmailOtp;
  final Future<Map<String, dynamic>> Function(String phone, String otp)?
      onVerifyPhoneOtp;
  final Future<Map<String, dynamic>> Function(String email, String otp)?
      onVerifyEmailOtp;
  final Future<Map<String, dynamic>> Function(
      String identifier, String password)? onLoginPassword;
  final Future<Map<String, dynamic>> Function(
      String hoTen, String identifier, String password, String? khuVuc)?
      onRegister;
  final Future<Map<String, dynamic>> Function(
      String identifier, String otp, String newPassword)? onResetPassword;

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final TextEditingController _phoneController =
      TextEditingController();

  final TextEditingController _emailController =
      TextEditingController();

  final TextEditingController _otpController =
      TextEditingController();

  final TextEditingController _identifierController =
      TextEditingController();

  final TextEditingController _passwordController =
      TextEditingController();

  LoginMethod _loginMethod = LoginMethod.phone;

  bool _isLoading = false;
  bool _otpSent = false;
  bool _obscurePassword = true;

  static const Color clayDeep = Color(0xFF6F4E37);
  static const Color surfaceLift = Color(0xFFFAF9F6);
  static const Color ink = Color(0xFF2C221E);
  static const Color muted = Color(0xFF8C7A70);

  String get _account {
    if (_loginMethod == LoginMethod.phone) {
      return _phoneController.text.trim();
    }
    return _emailController.text.trim().toLowerCase();
  }

  @override
  void dispose() {
    _phoneController.dispose();
    _emailController.dispose();
    _otpController.dispose();
    _identifierController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _showMessage(String message, {bool isError = false}) {
    if (!mounted) return;

    final messenger = ScaffoldMessenger.of(context);
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError
            ? Colors.red.shade700
            : clayDeep,
      ),
    );
  }

  void _changeLoginMethod(LoginMethod method) {
    setState(() {
      _loginMethod = method;
      _otpSent = false;
      _otpController.clear();
    });
  }

  Future<void> _completeAuth(
    Map<String, dynamic> result, {
    required String fallbackError,
    String? successMessage,
  }) async {
    if (!mounted) return;

    if (result['success'] != true) {
      _showMessage(
        result['message']?.toString() ?? fallbackError,
        isError: true,
      );
      return;
    }

    if (successMessage != null) {
      _showMessage(successMessage);
    }

    final repo = widget.transactionRepository ?? transactionRepo;
    await repo.syncNow();
    if (!mounted) return;

    Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (_) => const AppShell(),
      ),
    );
  }

  Future<Map<String, dynamic>> _sendOtpForAccount(
    LoginMethod method,
    String account,
  ) {
    if (method == LoginMethod.phone) {
      return widget.onSendPhoneOtp != null
          ? widget.onSendPhoneOtp!(account)
          : AuthService.sendPhoneOtp(phone: account);
    }
    return widget.onSendEmailOtp != null
        ? widget.onSendEmailOtp!(account)
        : AuthService.sendEmailOtp(email: account);
  }

  Future<void> _sendOtp() async {
    if (_account.isEmpty) {
      _showMessage(
        _loginMethod == LoginMethod.phone
            ? 'Vui lòng nhập số điện thoại.'
            : 'Vui lòng nhập địa chỉ email.',
        isError: true,
      );
      return;
    }

    if (_loginMethod == LoginMethod.email &&
        (!_account.contains('@') || !_account.contains('.'))) {
      _showMessage('Địa chỉ email không hợp lệ.', isError: true);
      return;
    }

    setState(() => _isLoading = true);

    try {
      final result = await _sendOtpForAccount(_loginMethod, _account);

      if (!mounted) return;

      if (result['success'] != true) {
        _showMessage(
          result['message']?.toString() ?? 'Không gửi được mã OTP.',
          isError: true,
        );
        return;
      }

      setState(() {
        _otpSent = true;
        _otpController.clear();
      });

      _showMessage('Mã OTP đã được gửi. Vui lòng kiểm tra.');
    } catch (e) {
      if (!mounted) return;
      _showMessage('Không gửi được mã OTP: $e', isError: true);
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  Future<void> _verifyOtp() async {
    final otp = _otpController.text.trim();

    if (otp.isEmpty) {
      _showMessage('Vui lòng nhập mã OTP.', isError: true);
      return;
    }

    setState(() => _isLoading = true);

    try {
      final Map<String, dynamic> result;
      if (_loginMethod == LoginMethod.phone) {
        result = widget.onVerifyPhoneOtp != null
            ? await widget.onVerifyPhoneOtp!(_account, otp)
            : await AuthService.verifyPhoneOtp(
                phone: _account,
                otp: otp,
              );
      } else {
        result = widget.onVerifyEmailOtp != null
            ? await widget.onVerifyEmailOtp!(_account, otp)
            : await AuthService.verifyEmailOtp(
                email: _account,
                otp: otp,
              );
      }

      await _completeAuth(result, fallbackError: 'Xác nhận OTP thất bại.');
    } catch (e) {
      if (!mounted) return;
      _showMessage('Xác nhận OTP thất bại: $e', isError: true);
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  Future<void> _loginWithPassword() async {
    final identifier = _identifierController.text.trim();
    final password = _passwordController.text;

    if (identifier.isEmpty || password.isEmpty) {
      _showMessage(
        'Vui lòng nhập đầy đủ tài khoản và mật khẩu.',
        isError: true,
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      final result = widget.onLoginPassword != null
          ? await widget.onLoginPassword!(identifier, password)
          : await AuthService.login(
              identifier: identifier,
              password: password,
            );

      await _completeAuth(
        result,
        fallbackError: 'Tài khoản hoặc mật khẩu không đúng.',
      );
    } catch (e) {
      if (!mounted) return;
      _showMessage('Đăng nhập thất bại: $e', isError: true);
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  Future<void> _showForgotPasswordDialog() async {
    final res = await showDialog<Map<String, dynamic>>(
      context: context,
      builder: (_) => _ForgotPasswordDialog(
        initialIdentifier: _identifierController.text.trim(),
        onSendOtp: _sendOtpForAccount,
        onResetPassword: widget.onResetPassword ??
            (id, otp, newPass) => AuthService.resetPassword(
                  identifier: id,
                  otp: otp,
                  newPassword: newPass,
                ),
      ),
    );
    if (res == null || !mounted) return;
    await _completeAuth(
      res,
      fallbackError: 'Không thể đặt lại mật khẩu.',
      successMessage: 'Đặt lại mật khẩu thành công!',
    );
  }

  Future<void> _showRegisterDialog() async {
    final res = await showDialog<Map<String, dynamic>>(
      context: context,
      builder: (_) => _RegisterDialog(
        onRegister: widget.onRegister ??
            (hoTen, id, pass, khuVuc) => AuthService.register(
                  hoTen: hoTen,
                  identifier: id,
                  password: pass,
                  khuVuc: khuVuc,
                ),
      ),
    );
    if (res == null || !mounted) return;
    await _completeAuth(
      res,
      fallbackError: 'Không thể đăng ký tài khoản.',
      successMessage: 'Đăng ký tài khoản thành công!',
    );
  }

  Widget _methodButton({
    required String label,
    required IconData icon,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return Expanded(
      child: OutlinedButton(
        onPressed: _isLoading ? null : onTap,
        style: OutlinedButton.styleFrom(
          foregroundColor: selected ? Colors.white : clayDeep,
          backgroundColor: selected ? clayDeep : Colors.white,
          side: const BorderSide(color: clayDeep),
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 6),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 16),
              const SizedBox(width: 4),
              Text(label, style: const TextStyle(fontSize: 13)),
            ],
          ),
        ),
      ),
    );
  }
@override
  Widget build(BuildContext context) {
    final bool isPhone = _loginMethod == LoginMethod.phone;
    final bool isPassword = _loginMethod == LoginMethod.password;

    return Scaffold(
      backgroundColor: const Color(0xFFF5EFE6),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 460),
              child: Container(
                padding: const EdgeInsets.all(28),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(22),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.brown.withValues(alpha: 0.10),
                      blurRadius: 20,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Icon(
                      Icons.coffee_rounded,
                      size: 62,
                      color: clayDeep,
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'SỔ CÀ PHÊ',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                        color: clayDeep,
                        letterSpacing: 1.5,
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Quản lý nông hộ cà phê',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 14,
                        color: muted,
                      ),
                    ),
                    const SizedBox(height: 30),

                    const Text(
                      'Chọn phương thức đăng nhập',
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        color: ink,
                      ),
                    ),
                    const SizedBox(height: 12),

                    Row(
                      children: [
                        _methodButton(
                          label: 'Điện thoại',
                          icon: Icons.phone_android,
                          selected: isPhone,
                          onTap: () =>
                              _changeLoginMethod(LoginMethod.phone),
                        ),
                        const SizedBox(width: 8),
                        _methodButton(
                          label: 'Email',
                          icon: Icons.email_outlined,
                          selected: _loginMethod == LoginMethod.email,
                          onTap: () =>
                              _changeLoginMethod(LoginMethod.email),
                        ),
                        const SizedBox(width: 8),
                        _methodButton(
                          label: 'Mật khẩu',
                          icon: Icons.lock_outline,
                          selected: isPassword,
                          onTap: () =>
                              _changeLoginMethod(LoginMethod.password),
                        ),
                      ],
                    ),

                    const SizedBox(height: 24),

                    if (isPassword) ...[
                      TextField(
                        controller: _identifierController,
                        enabled: !_isLoading,
                        decoration: InputDecoration(
                          labelText: 'Số điện thoại hoặc Email',
                          hintText: 'Nhập SĐT hoặc email đã đăng ký',
                          prefixIcon: const Icon(
                            Icons.person_outline,
                            color: clayDeep,
                          ),
                          filled: true,
                          fillColor: surfaceLift,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: const BorderSide(
                              color: clayDeep,
                              width: 1.5,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 14),
                      TextField(
                        controller: _passwordController,
                        obscureText: _obscurePassword,
                        enabled: !_isLoading,
                        decoration: InputDecoration(
                          labelText: 'Mật khẩu',
                          hintText: 'Nhập mật khẩu',
                          prefixIcon: const Icon(
                            Icons.lock_outline,
                            color: clayDeep,
                          ),
                          suffixIcon: IconButton(
                            onPressed: () => setState(
                              () => _obscurePassword = !_obscurePassword,
                            ),
                            icon: Icon(
                              _obscurePassword
                                  ? Icons.visibility_off_outlined
                                  : Icons.visibility_outlined,
                              color: muted,
                            ),
                          ),
                          filled: true,
                          fillColor: surfaceLift,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: const BorderSide(
                              color: clayDeep,
                              width: 1.5,
                            ),
                          ),
                        ),
                      ),
                      Align(
                        alignment: Alignment.centerRight,
                        child: TextButton(
                          onPressed:
                              _isLoading ? null : _showForgotPasswordDialog,
                          child: const Text(
                            'Quên mật khẩu?',
                            style: TextStyle(
                              fontSize: 12,
                              color: clayDeep,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 4),
                    ] else ...[
                      TextField(
                        controller: isPhone
                            ? _phoneController
                            : _emailController,
                        keyboardType: isPhone
                            ? TextInputType.phone
                            : TextInputType.emailAddress,
                        enabled: !_otpSent && !_isLoading,
                        decoration: InputDecoration(
                          labelText: isPhone
                              ? 'Số điện thoại'
                              : 'Địa chỉ email',
                          hintText: isPhone
                              ? 'Nhập số điện thoại'
                              : 'example@email.com',
                          prefixIcon: Icon(
                            isPhone ? Icons.phone : Icons.email,
                            color: clayDeep,
                          ),
                          filled: true,
                          fillColor: surfaceLift,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: const BorderSide(
                              color: clayDeep,
                              width: 1.5,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      if (_otpSent) ...[
                        TextField(
                          controller: _otpController,
                          keyboardType: TextInputType.number,
                          inputFormatters: [
                            FilteringTextInputFormatter.digitsOnly,
                          ],
                          decoration: InputDecoration(
                            labelText: 'Mã xác nhận OTP',
                            hintText: 'Nhập mã OTP được gửi đến bạn',
                            prefixIcon: const Icon(
                              Icons.lock_outline,
                              color: clayDeep,
                            ),
                            filled: true,
                            fillColor: surfaceLift,
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                      ],
                    ],

                    SizedBox(
                      height: 52,
                      child: ElevatedButton(
                        onPressed: _isLoading
                            ? null
                            : (isPassword
                                ? _loginWithPassword
                                : (_otpSent ? _verifyOtp : _sendOtp)),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: clayDeep,
                          foregroundColor: Colors.white,
                          disabledBackgroundColor: muted,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: _isLoading
                            ? const SizedBox(
                                width: 22,
                                height: 22,
                                child: CircularProgressIndicator(
                                  color: Colors.white,
                                  strokeWidth: 2,
                                ),
                              )
                            : Text(
                                isPassword
                                    ? 'ĐĂNG NHẬP'
                                    : (_otpSent
                                        ? 'XÁC NHẬN ĐĂNG NHẬP'
                                        : 'GỬI MÃ OTP'),
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  letterSpacing: 0.5,
                                ),
                              ),
                      ),
                    ),

                    if (!isPassword && _otpSent) ...[
                      const SizedBox(height: 12),
                      TextButton(
                        onPressed: _isLoading
                            ? null
                            : () {
                                setState(() {
                                  _otpSent = false;
                                  _otpController.clear();
                                });
                              },
                        child: const Text(
                          'Đổi số điện thoại / email',
                          style: TextStyle(color: clayDeep),
                        ),
                      ),
                      TextButton(
                        onPressed: _isLoading ? null : _sendOtp,
                        child: const Text(
                          'Gửi lại mã OTP',
                          style: TextStyle(color: clayDeep),
                        ),
                      ),
                    ],

                    const SizedBox(height: 16),
                    Wrap(
                      alignment: WrapAlignment.center,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        const Text(
                          'Chưa có tài khoản? ',
                          style: TextStyle(fontSize: 12, color: muted),
                        ),
                        GestureDetector(
                          onTap: _isLoading ? null : _showRegisterDialog,
                          child: const Text(
                            'Đăng ký ngay',
                            style: TextStyle(
                              fontSize: 12,
                              color: clayDeep,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 20),

                    const Text(
                      '© Sổ Cà Phê',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: muted,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

InputDecoration _dialogInputDecoration(String label, {String? hint}) {
  return InputDecoration(
    labelText: label,
    hintText: hint,
    labelStyle: const TextStyle(
      color: _AuthScreenState.muted,
      fontSize: 13,
    ),
    filled: true,
    fillColor: _AuthScreenState.surfaceLift,
    border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(10),
      borderSide: const BorderSide(
        color: _AuthScreenState.clayDeep,
        width: 1.5,
      ),
    ),
    contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
  );
}

class _ForgotPasswordDialog extends StatefulWidget {
  const _ForgotPasswordDialog({
    required this.initialIdentifier,
    required this.onSendOtp,
    required this.onResetPassword,
  });

  final String initialIdentifier;
  final Future<Map<String, dynamic>> Function(LoginMethod method, String account)
      onSendOtp;
  final Future<Map<String, dynamic>> Function(
      String identifier, String otp, String newPassword) onResetPassword;

  @override
  State<_ForgotPasswordDialog> createState() => _ForgotPasswordDialogState();
}

class _ForgotPasswordDialogState extends State<_ForgotPasswordDialog> {
  late final TextEditingController _idCtrl =
      TextEditingController(text: widget.initialIdentifier);
  final TextEditingController _otpCtrl = TextEditingController();
  final TextEditingController _newPassCtrl = TextEditingController();
  bool _otpSent = false;
  bool _submitting = false;
  String? _error;

  @override
  void dispose() {
    _idCtrl.dispose();
    _otpCtrl.dispose();
    _newPassCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final id = _idCtrl.text.trim();
    if (id.isEmpty) {
      setState(() => _error = 'Vui lòng nhập SĐT hoặc Email.');
      return;
    }
    if (!_otpSent) {
      setState(() {
        _submitting = true;
        _error = null;
      });
      final method = id.contains('@') ? LoginMethod.email : LoginMethod.phone;
      final res = await widget.onSendOtp(method, id);
      if (!mounted) return;
      if (res['success'] == true) {
        setState(() {
          _otpSent = true;
          _submitting = false;
        });
      } else {
        setState(() {
          _submitting = false;
          _error = res['message']?.toString() ?? 'Không gửi được mã OTP.';
        });
      }
      return;
    }

    final otp = _otpCtrl.text.trim();
    final newPass = _newPassCtrl.text;
    if (otp.isEmpty || newPass.length < 6) {
      setState(() => _error = 'Nhập mã OTP và mật khẩu mới từ 6 ký tự.');
      return;
    }

    setState(() {
      _submitting = true;
      _error = null;
    });
    final res = await widget.onResetPassword(id, otp, newPass);
    if (!mounted) return;
    if (res['success'] == true) {
      Navigator.of(context).pop(res);
    } else {
      setState(() {
        _submitting = false;
        _error = res['message']?.toString() ?? 'Không thể đặt lại mật khẩu.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      title: const Text(
        'Khôi phục mật khẩu',
        style: TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.bold,
          color: _AuthScreenState.ink,
        ),
      ),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'Nhập SĐT hoặc Email để nhận mã OTP và đặt mật khẩu mới:',
              style: TextStyle(fontSize: 13, color: _AuthScreenState.muted),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _idCtrl,
              enabled: !_otpSent && !_submitting,
              decoration: _dialogInputDecoration(
                'Số điện thoại hoặc Email',
                hint: '0912345678 hoặc example@email.com',
              ),
            ),
            if (_otpSent) ...[
              const SizedBox(height: 12),
              TextField(
                controller: _otpCtrl,
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                decoration: _dialogInputDecoration('Mã xác nhận OTP'),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _newPassCtrl,
                obscureText: true,
                decoration: _dialogInputDecoration(
                  'Mật khẩu mới (tối thiểu 6 ký tự)',
                ),
              ),
            ],
            if (_error != null) ...[
              const SizedBox(height: 10),
              Text(
                _error!,
                style: TextStyle(color: Colors.red.shade700, fontSize: 12),
              ),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: _submitting ? null : () => Navigator.of(context).pop(),
          child: const Text(
            'Hủy',
            style: TextStyle(color: _AuthScreenState.muted),
          ),
        ),
        FilledButton(
          style: FilledButton.styleFrom(
            backgroundColor: _AuthScreenState.clayDeep,
            foregroundColor: Colors.white,
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          ),
          onPressed: _submitting ? null : _submit,
          child: Text(_otpSent ? 'Đặt lại mật khẩu' : 'Gửi mã OTP'),
        ),
      ],
    );
  }
}

class _RegisterDialog extends StatefulWidget {
  const _RegisterDialog({required this.onRegister});

  final Future<Map<String, dynamic>> Function(
      String hoTen, String identifier, String password, String? khuVuc)
      onRegister;

  @override
  State<_RegisterDialog> createState() => _RegisterDialogState();
}

class _RegisterDialogState extends State<_RegisterDialog> {
  final TextEditingController _nameCtrl = TextEditingController();
  final TextEditingController _idCtrl = TextEditingController();
  final TextEditingController _regionCtrl = TextEditingController();
  final TextEditingController _passCtrl = TextEditingController();
  bool _submitting = false;
  String? _error;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _idCtrl.dispose();
    _regionCtrl.dispose();
    _passCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final hoTen = _nameCtrl.text.trim();
    final id = _idCtrl.text.trim();
    final khuVuc = _regionCtrl.text.trim();
    final pass = _passCtrl.text;

    if (hoTen.isEmpty || id.isEmpty || pass.isEmpty) {
      setState(() =>
          _error = 'Vui lòng nhập đầy đủ họ tên, tài khoản và mật khẩu.');
      return;
    }
    if (pass.length < 6) {
      setState(() => _error = 'Mật khẩu phải từ 6 ký tự trở lên.');
      return;
    }

    setState(() {
      _submitting = true;
      _error = null;
    });
    final res = await widget.onRegister(
      hoTen,
      id,
      pass,
      khuVuc.isEmpty ? null : khuVuc,
    );
    if (!mounted) return;
    if (res['success'] == true) {
      Navigator.of(context).pop(res);
    } else {
      setState(() {
        _submitting = false;
        _error =
            res['message']?.toString() ?? 'Không thể đăng ký tài khoản.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      title: const Text(
        'Tạo tài khoản nông hộ',
        style: TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.bold,
          color: _AuthScreenState.ink,
        ),
      ),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextField(
              controller: _nameCtrl,
              enabled: !_submitting,
              decoration: _dialogInputDecoration('Họ và tên'),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _idCtrl,
              enabled: !_submitting,
              decoration: _dialogInputDecoration(
                'Số điện thoại hoặc Email',
                hint: '0912345678 hoặc example@email.com',
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _regionCtrl,
              enabled: !_submitting,
              decoration: _dialogInputDecoration('Khu vực (VD: Đắk Lắk)'),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _passCtrl,
              enabled: !_submitting,
              obscureText: true,
              decoration: _dialogInputDecoration(
                'Mật khẩu (tối thiểu 6 ký tự)',
              ),
            ),
            if (_error != null) ...[
              const SizedBox(height: 10),
              Text(
                _error!,
                style: TextStyle(color: Colors.red.shade700, fontSize: 12),
              ),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: _submitting ? null : () => Navigator.of(context).pop(),
          child: const Text(
            'Hủy',
            style: TextStyle(color: _AuthScreenState.muted),
          ),
        ),
        FilledButton(
          style: FilledButton.styleFrom(
            backgroundColor: _AuthScreenState.clayDeep,
            foregroundColor: Colors.white,
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          ),
          onPressed: _submitting ? null : _submit,
          child: const Text('Đăng ký'),
        ),
      ],
    );
  }
}
