import 'package:flutter/material.dart';

import 'screens/farm_shell.dart';
import 'theme/app_theme.dart';

export 'screens/farm_shell.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  ErrorWidget.builder = (FlutterErrorDetails details) {
    return Material(
      color: const Color(0xFFF5F4EF),
      child: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.error_outline_rounded, color: Colors.red, size: 48),
              const SizedBox(height: 16),
              const Text(
                'Đã xảy ra lỗi hiển thị',
                style: TextStyle(
                  color: Colors.black87,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.red.withOpacity(0.08),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.red.withOpacity(0.3)),
                ),
                child: Text(
                  '${details.exception}',
                  style: const TextStyle(
                    color: Colors.red,
                    fontSize: 13,
                    fontFamily: 'monospace',
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  };
  runApp(const CapheApp());
}

class CapheApp extends StatelessWidget {
  const CapheApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Cà Phê',
      debugShowCheckedModeBanner: false,
      theme: buildAppTheme(),
      home: const FarmShell(),
    );
  }
}
