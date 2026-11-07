import '../../../services/farming_cycle_and_settlement_service.dart';

/// Bản quyết toán vụ lưu local — JOB1 chỉ đọc snapshot, không tính lại.
class SeasonSettlementSnapshot {
  const SeasonSettlementSnapshot({
    required this.id,
    required this.muaVuId,
    required this.tenVu,
    required this.calculatedAt,
    required this.report,
  });

  final String id;
  final String muaVuId;
  final String tenVu;
  final DateTime calculatedAt;
  final SeasonSettlementReport report;
}
