import 'package:flutter/material.dart';

import 'screens/farm_shell.dart';
import 'theme/app_theme.dart';

export 'screens/farm_shell.dart';

void main() {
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
