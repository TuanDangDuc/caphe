import 'package:flutter/material.dart';

import 'data/app_scope.dart';
import 'data/app_store.dart';
import 'package:caphe_app/features/auth/auth_screen.dart';
import 'features/transaction/data/transaction_repository.dart';
import 'services/app_repository.dart';
import 'theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Nạp sổ tay từ bộ nhớ máy; máy chưa có dữ liệu thì hỏi máy chủ ngay.
  final repository = AppRepository();
  final store = await repository.load();
  await transactionRepo.load();
  runApp(CapheApp(store: store));
}

class CapheApp extends StatefulWidget {
  const CapheApp({super.key, this.store});

  final AppStore? store;

  @override
  State<CapheApp> createState() => _CapheAppState();
}

class _CapheAppState extends State<CapheApp> {
  late final AppStore store = widget.store ?? AppStore.seeded();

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
        home: const AuthScreen(),
      ),
    );
  }
}
