import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

class TopBar extends StatelessWidget {
  const TopBar({super.key, required this.onRefresh});

  final VoidCallback onRefresh;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 65,
      padding: const EdgeInsets.symmetric(horizontal: 30),
      decoration: const BoxDecoration(
        color: canvas,
        border: Border(bottom: BorderSide(color: graphite)),
      ),
      child: Row(
        children: [
          const Text(
            'Nông trại Cà Phê · Tây Nguyên',
            style: TextStyle(
              color: forest,
              fontSize: 15,
              fontWeight: FontWeight.w700,
            ),
          ),
          const Spacer(),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: surfaceLift,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: graphite),
            ),
            child: const Row(
              children: [
                Icon(Icons.circle, size: 8, color: statusGreen),
                SizedBox(width: 7),
                Text(
                  'Dữ liệu thực tế',
                  style: TextStyle(
                    color: muted,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          IconButton(
            tooltip: 'Làm mới',
            onPressed: onRefresh,
            icon: const Icon(Icons.refresh_rounded, size: 21, color: forest),
          ),
          const SizedBox(width: 8),
          Text(
            'Vụ mùa ${DateTime.now().year}',
            style: const TextStyle(
              color: muted,
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
