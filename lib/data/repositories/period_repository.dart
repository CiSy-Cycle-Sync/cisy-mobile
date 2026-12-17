import "../services/api_client.dart";

/// Endpoints (user is identified by the request header, not the URL):
///   GET    /period-days          -> 200 [{"date": "2026-12-14"}, ...]
///   PUT    /period-days/{date}   -> 204 (idempotent, creates or keeps the day)
///   DELETE /period-days/{date}   -> 204 (idempotent)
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

  // yyyy-MM-dd
  static String _formatDate(DateTime date) =>
      date.toIso8601String().substring(0, 10);
}
