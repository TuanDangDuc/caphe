import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../ui/screens/app_shell.dart';
import '../transaction/data/transaction_repository.dart';
import 'auth_service.dart';

enum LoginMethod {
  phone,
  email,
}

class AuthScreen extends StatefulWidget {
  const AuthScreen({
    super.key,
    this.transactionRepository,
    this.onSendPhoneOtp,
    this.onSendEmailOtp,
    this.onVerifyPhoneOtp,
    this.onVerifyEmailOtp,
  });

  final TransactionRepository? transactionRepository;
  final Future<Map<String, dynamic>> Function(String phone)? onSendPhoneOtp;
  final Future<Map<String, dynamic>> Function(String email)? onSendEmailOtp;
  final Future<Map<String, dynamic>> Function(String phone, String otp)?
      onVerifyPhoneOtp;
  final Future<Map<String, dynamic>> Function(String email, String otp)?
      onVerifyEmailOtp;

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

  LoginMethod _loginMethod = LoginMethod.phone;

  bool _isLoading = false;
  bool _otpSent = false;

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
      if (_loginMethod == LoginMethod.phone) {
        if (widget.onSendPhoneOtp != null) {
          await widget.onSendPhoneOtp!(_account);
        } else {
          await AuthService.sendPhoneOtp(phone: _account);
        }
      } else {
        if (widget.onSendEmailOtp != null) {
          await widget.onSendEmailOtp!(_account);
        } else {
          await AuthService.sendEmailOtp(email: _account);
        }
      }

      if (!mounted) return;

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

      if (!mounted) return;

      if (result['success'] != true) {
        _showMessage(
          result['message']?.toString() ?? 'Xác nhận OTP thất bại.',
          isError: true,
        );
        return;
      }

      final repo = widget.transactionRepository ?? transactionRepo;
      await repo.syncNow();
      if (!mounted) return;

      Navigator.of(context).pushReplacement(
        MaterialPageRoute(
          builder: (_) => const AppShell(),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      _showMessage('Xác nhận OTP thất bại: $e', isError: true);
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  Widget _methodButton({
    required String label,
    required IconData icon,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return Expanded(
      child: OutlinedButton.icon(
        onPressed: _isLoading ? null : onTap,
        icon: Icon(icon, size: 18),
        label: Text(label),
        style: OutlinedButton.styleFrom(
          foregroundColor: selected ? Colors.white : clayDeep,
          backgroundColor: selected ? clayDeep : Colors.white,
          side: const BorderSide(color: clayDeep),
          padding: const EdgeInsets.symmetric(vertical: 13),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
    );
  }
@override
  Widget build(BuildContext context) {
    final bool isPhone = _loginMethod == LoginMethod.phone;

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
                        const SizedBox(width: 10),
                        _methodButton(
                          label: 'Email',
                          icon: Icons.email_outlined,
                          selected: !isPhone,
onTap: () =>
                              _changeLoginMethod(LoginMethod.email),
                        ),
                      ],
                    ),

                    const SizedBox(height: 24),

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
SizedBox(
                      height: 52,
                      child: ElevatedButton(
                        onPressed: _isLoading
                            ? null
                            : (_otpSent ? _verifyOtp : _sendOtp),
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
                                _otpSent
                                    ? 'XÁC NHẬN ĐĂNG NHẬP'
                                    : 'GỬI MÃ OTP',
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  letterSpacing: 0.5,
                                ),
                              ),
                      ),
                    ),

                    if (_otpSent) ...[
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

                    const SizedBox(height: 24),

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
