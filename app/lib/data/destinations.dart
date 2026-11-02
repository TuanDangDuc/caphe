import 'package:flutter/material.dart';

import '../models/farm_destination.dart';

const destinations = <FarmDestination>[
  FarmDestination(
    'Trang chủ',
    Icons.home_outlined,
    Icons.home_rounded,
    'TỔNG QUAN',
  ),
  FarmDestination(
    'Vườn & Chi phí',
    Icons.eco_outlined,
    Icons.eco_rounded,
    'CANH TÁC',
  ),
  FarmDestination(
    'Cân & Bán cà',
    Icons.scale_outlined,
    Icons.scale_rounded,
    'GIAO DỊCH',
  ),
  FarmDestination(
    'Đại lý & Ký gửi',
    Icons.storefront_outlined,
    Icons.storefront_rounded,
    'KÝ GỬI ẢO',
  ),
];

