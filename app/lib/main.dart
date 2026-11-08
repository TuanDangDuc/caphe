import 'package:flutter/material.dart';

import 'data/app_scope.dart';
import 'data/app_store.dart';
import 'theme/app_theme.dart';
import 'ui/screens/app_shell.dart';
import 'features/auth/auth_screen.dart'; // Thêm import màn hình auth

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const CapheApp());
}

class CapheApp extends StatefulWidget {
  const CapheApp({super.key});

  @override
  State<CapheApp> createState() => _CapheAppState();
}

class _CapheAppState extends State<CapheApp> {
  late final AppStore store = AppStore.seeded();

  @override
  void dispose() {
    store.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AppScope(
      store: store,
      child: MaterialApp(
        title: 'Sổ Cà Phê',
        debugShowCheckedModeBanner: false,
        theme: buildAppTheme(),
        home: const AuthScreen(), // Đổi thành AuthScreen để hiện màn hình đăng nhập đầu tiên
      ),
    );
  }
}
