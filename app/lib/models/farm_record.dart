import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

class FarmRecord {
  const FarmRecord({
    required this.title,
    required this.subtitle,
    required this.status,
    required this.value,
    required this.icon,
    this.tone = forest,
    this.year = 2025,
    this.month = 1,
    this.statistic,
  });

  final String title;
  final String subtitle;
  final String status;
  final String value;
  final IconData icon;
  final Color tone;
  final int year;
  final int month;
  final double? statistic;
}

