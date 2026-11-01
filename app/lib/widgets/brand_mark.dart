import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

class BrandMark extends StatelessWidget {
  const BrandMark({super.key, this.size = 40});

  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: surfaceLift,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: graphite),
      ),
      child: Icon(
        Icons.spa_rounded,
        size: size * .58,
        color: coffee,
      ),
    );
  }
}

