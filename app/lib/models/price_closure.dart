class PriceClosure {
  const PriceClosure({
    required this.consignmentId,
    required this.cropYear,
    required this.month,
    required this.weightKg,
    required this.total,
    required this.advance,
  });

  final String consignmentId;
  final int cropYear;
  final int month;
  final double weightKg;
  final double total;
  final double advance;
}

