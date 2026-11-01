import 'package:flutter/material.dart';

import '../data/destinations.dart';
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
    const primaryPages = [0, 1, 5, 6];
    final selectedBottom = primaryPages.contains(selectedIndex)
        ? primaryPages.indexOf(selectedIndex)
        : 4;
    return NavigationBar(
      height: 67,
      selectedIndex: selectedBottom,
      backgroundColor: surfaceLift,
      indicatorColor: forestLight,
      onDestinationSelected: (index) {
        if (index < primaryPages.length) {
          onSelect(primaryPages[index]);
          return;
        }
        showModalBottomSheet<void>(
          context: context,
          backgroundColor: surfaceLift,
          showDragHandle: true,
          builder: (context) => SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  for (final page in [2, 3, 4, 7, 8, 9])
                    ListTile(
                      leading: Icon(destinations[page].icon, color: irisGlow),
                      title: Text(destinations[page].title),
                      onTap: () {
                        Navigator.pop(context);
                        onSelect(page);
                      },
                    ),
                ],
              ),
            ),
          ),
        );
      },
      destinations: const [
        NavigationDestination(
          icon: Icon(Icons.grid_view_outlined),
          selectedIcon: Icon(Icons.grid_view_rounded),
          label: 'Tổng quan',
        ),
        NavigationDestination(
          icon: Icon(Icons.grass_outlined),
          selectedIcon: Icon(Icons.grass_rounded),
          label: 'Mùa vụ',
        ),
        NavigationDestination(
          icon: Icon(Icons.scale_outlined),
          selectedIcon: Icon(Icons.scale_rounded),
          label: 'Phiếu cân',
        ),
        NavigationDestination(
          icon: Icon(Icons.price_change_outlined),
          selectedIcon: Icon(Icons.price_change_rounded),
          label: 'Chốt giá',
        ),
        NavigationDestination(
          icon: Icon(Icons.menu_rounded),
          selectedIcon: Icon(Icons.menu_open_rounded),
          label: 'Thêm',
        ),
      ],
    );
  }
}

