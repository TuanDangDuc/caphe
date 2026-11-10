import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

class MobileNavigation extends StatelessWidget {
  const MobileNavigation({
    super.key,
    required this.selectedIndex,
    required this.onSelect,
  });

  final int selectedIndex;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    return NavigationBar(
      height: 70,
      selectedIndex: selectedIndex.clamp(0, 3),
      backgroundColor: surfaceLift,
      indicatorColor: forestLight.withValues(alpha: .35),
      onDestinationSelected: onSelect,
      destinations: const [
        NavigationDestination(
          icon: Icon(Icons.home_outlined, size: 24),
          selectedIcon: Icon(Icons.home_rounded, size: 24, color: forest),
          label: 'Trang chủ',
        ),
        NavigationDestination(
          icon: Icon(Icons.eco_outlined, size: 24),
          selectedIcon: Icon(Icons.eco_rounded, size: 24, color: forest),
          label: 'Vườn & Chi phí',
        ),
        NavigationDestination(
          icon: Icon(Icons.scale_outlined, size: 24),
          selectedIcon: Icon(Icons.scale_rounded, size: 24, color: forest),
          label: 'Cân & Bán cà',
        ),
        NavigationDestination(
          icon: Icon(Icons.storefront_outlined, size: 24),
          selectedIcon: Icon(Icons.storefront_rounded, size: 24, color: forest),
          label: 'Đại lý & Ký gửi',
        ),
      ],
    );
  }
}


