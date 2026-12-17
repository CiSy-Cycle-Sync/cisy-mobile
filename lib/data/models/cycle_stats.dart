import "package:material_ui/material_ui.dart";

/// Cycle statistics computed by the backend from the logged period days.
@immutable
class CycleStats {
  const CycleStats({
    required this.lastPeriodStart,
    required this.averageCycleLength,
    required this.averagePeriodLength,
  });

  /// First day of the most recent menstruation, null if nothing is logged.
  final DateTime? lastPeriodStart;

  /// Both averages are null until at least one complete cycle
  /// (two separate menstruations) is logged.
  final int? averageCycleLength;
  final int? averagePeriodLength;

  factory CycleStats.fromJson(Map<String, dynamic> json) {
    final lastStart = json["lastPeriodStart"] as String?;
    return CycleStats(
      lastPeriodStart: lastStart == null ? null : DateTime.parse(lastStart),
      averageCycleLength: json["averageCycleLength"] as int?,
      averagePeriodLength: json["averagePeriodLength"] as int?,
    );
  }
}
