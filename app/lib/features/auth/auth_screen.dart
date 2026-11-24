import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../data/app_scope.dart';
import '../../data/app_store.dart';
import '../../ui/screens/app_shell.dart';
import '../../ui/widgets/ui_kit.dart';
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
    showAppToast(context, message, isError: isError);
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
    final hoTen = result['hoTen']?.toString().trim() ?? '';
    final khuVuc = result['khuVuc']?.toString().trim() ?? '';
    final displayFarmer = (hoTen.isNotEmpty && hoTen != seededFarmerName)
        ? hoTen
        : (_account.isNotEmpty ? _account : farmerName);
    final displayGarden = (khuVuc.isNotEmpty && khuVuc != seededGardenName)
        ? khuVuc
        : gardenName;
    try {
      final store = AppScope.read(context);
      store.replaceWith(
        AppStore.empty(
          farmerNameInit: displayFarmer,
          gardenNameInit: displayGarden,
        ),
      );
      await store.onSyncNow?.call();
    } catch (_) {}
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
                      ],
                    ),

                    const SizedBox(height: 24),

                    TextField(
                      key: ValueKey(_loginMethod),
                      controller: isPhone
                          ? _phoneController
                          : _emailController,
                      keyboardType: isPhone
                          ? TextInputType.phone
                          : TextInputType.text,
                      autocorrect: false,
                      enableSuggestions: false,
                      smartDashesType: SmartDashesType.disabled,
                      smartQuotesType: SmartQuotesType.disabled,
                      textCapitalization: TextCapitalization.none,
                      textInputAction: TextInputAction.send,
                      onSubmitted: (_) {
                        if (!_otpSent && !_isLoading) _sendOtp();
                      },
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
                        textInputAction: TextInputAction.done,
                        onSubmitted: (_) {
                          if (!_isLoading) _verifyOtp();
                        },
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                          LengthLimitingTextInputFormatter(6),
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
