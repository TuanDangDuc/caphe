import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'data/app_scope.dart';
import 'data/app_store.dart';
import 'features/auth/auth_screen.dart';
import 'features/auth/auth_service.dart';
import 'features/transaction/data/transaction_repository.dart';
import 'services/app_repository.dart';
import 'theme/app_theme.dart';
import 'ui/screens/app_shell.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Nạp sổ tay từ bộ nhớ máy; máy chưa có dữ liệu thì hỏi máy chủ ngay.
  final repository = AppRepository();
  final store = await repository.load();
  await transactionRepo.load();
  store.attachTransactions(transactionRepo);
  var authenticated = false;
  try {
    authenticated = await AuthService.isAuthenticated();
  } catch (_) {}
  runApp(CapheApp(store: store, initialAuthenticated: authenticated));
}

class CapheApp extends StatefulWidget {
  const CapheApp({super.key, this.store, this.initialAuthenticated = false});

  final AppStore? store;
  final bool initialAuthenticated;

  @override
  State<CapheApp> createState() => _CapheAppState();
}

class _CapheAppState extends State<CapheApp> {
  late final AppStore store = widget.store ?? AppStore.empty();

  @override
  void dispose() {
    store.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AppScope(
      store: store,
      child: ListenableBuilder(
        listenable: store,
        builder: (context, _) => MaterialApp(
          title: 'Sổ Cà Phê',
          debugShowCheckedModeBanner: false,
          theme: buildAppTheme(),
          builder: (context, child) {
            if (child == null) return const SizedBox.shrink();
            final mq = MediaQuery.of(context);
            if (!store.largeTextMode) return child;
            final currentScale = mq.textScaler.scale(14) / 14;
            final targetScale = math.max(currentScale, 1.18);
            return MediaQuery(
              data: mq.copyWith(textScaler: TextScaler.linear(targetScale)),
              child: child,
            );
          },
          home: widget.initialAuthenticated
              ? const AppShell()
              : const AuthScreen(),
        ),
      ),
    );
  }
}
