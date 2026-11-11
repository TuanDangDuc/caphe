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

  Map<String, dynamic> toRequestJson() => {
        'muaVuId': muaVuId,
        'tenVu': tenVu,
        'calculatedAt': calculatedAt.toUtc().toIso8601String(),
        ...report.toJson(),
      };

  Map<String, dynamic> toJson() => {
        'id': id,
        'muaVuId': muaVuId,
        'tenVu': tenVu,
        'calculatedAt': calculatedAt.toIso8601String(),
        'report': report.toJson(),
      };

  factory SeasonSettlementSnapshot.fromJson(Map<String, dynamic> json) {
    final rawReport = json['report'];
    final reportMap = rawReport is Map<String, dynamic>
        ? rawReport
        : Map<String, dynamic>.from(rawReport as Map? ?? const {});
    return SeasonSettlementSnapshot(
      id: json['id']?.toString() ?? '',
      muaVuId: json['muaVuId']?.toString() ?? '',
      tenVu: json['tenVu']?.toString() ?? '',
      calculatedAt:
          DateTime.tryParse(json['calculatedAt']?.toString() ?? '') ??
              DateTime.fromMillisecondsSinceEpoch(0),
      report: SeasonSettlementReport.fromJson(reportMap),
    );
  }

  SeasonSettlementSnapshot copyWith({
    String? id,
    String? muaVuId,
    String? tenVu,
  }) =>
      SeasonSettlementSnapshot(
        id: id ?? this.id,
        muaVuId: muaVuId ?? this.muaVuId,
        tenVu: tenVu ?? this.tenVu,
        calculatedAt: calculatedAt,
        report: report,
      );
}
