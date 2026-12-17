import "../models/cycle_stats.dart";
import "../services/api_client.dart";

/// Endpoints (user is identified by the request header, not the URL):
///   GET    /period-days          -> 200 [{"date": "2026-12-14"}, ...]
///   PUT    /period-days/{date}   -> 204 (idempotent, creates or keeps the day)
///   DELETE /period-days/{date}   -> 204 (idempotent)
///   GET    /cycle-stats?today=2026-12-17&cycles=6
///                                -> 200 {"lastPeriodStart": "2026-12-13",
///                                        "averageCycleLength": 29,
///                                        "averagePeriodLength": 5}
///                                   (every field may be null, see CycleStats)
/// Days are sent as objects so fields like flow strength can be added later
/// without breaking the API.
class PeriodRepository {
  PeriodRepository({required this._api});

  final ApiClient _api;

  Future<Set<DateTime>> getPeriodDays() async {
    final json = await _api.get("/period-days") as List<dynamic>;
    return {
      for (final entry in json)
        DateTime.parse((entry as Map<String, dynamic>)["date"] as String),
    };
  }

  Future<void> addPeriodDay(DateTime date) =>
      _api.put("/period-days/${_formatDate(date)}");

  Future<void> removePeriodDay(DateTime date) =>
      _api.delete("/period-days/${_formatDate(date)}");

  /// [today] is the user's local date, so the server doesn't depend on its
  /// own clock / timezone. [cycles] is how many recent cycles the averages
  /// are based on; null leaves the param out, so the backend uses all cycles.
  Future<CycleStats> getCycleStats({
    required DateTime today,
    required int? cycles,
  }) async {
    final cyclesParam = cycles == null ? "" : "&cycles=$cycles";
    final json = await _api.get(
          "/cycle-stats?today=${_formatDate(today)}$cyclesParam",
        )
        as Map<String, dynamic>;
    return CycleStats.fromJson(json);
  }

  // yyyy-MM-dd
  static String _formatDate(DateTime date) =>
      date.toIso8601String().substring(0, 10);
}
