import "package:material_ui/material_ui.dart";

import "../../config/cycle_config.dart";
import "../../data/models/cycle_stats.dart";
import "../../data/repositories/period_repository.dart";
import "cycle_phase.dart";

class PhaseRange {
  const PhaseRange(this.phase, this.startDay, this.endDay);

  final CyclePhase phase;
  final int startDay;
  final int endDay;
}

class DashboardViewModel extends ChangeNotifier {
  DashboardViewModel({
    required this._repository,
    this.periodStartDates = const [],
    this.cycleLength = CycleConfig.defaultCycleLength,
    this.periodLength = CycleConfig.defaultPeriodLength,
  });

  final PeriodRepository _repository;

  final int cycleLength;
  final int periodLength;
  final List<DateTime> periodStartDates;

  CycleStats? _stats; // null until the first load finished
  bool _isLoading = false;
  int? _selectedDay; // null = today

  bool get isLoading => _isLoading;

  Future<void> load() async {
    _isLoading = true;
    notifyListeners();

    try {
      final now = DateTime.now();
      _stats = await _repository.getCycleStats(
        today: DateTime(now.year, now.month, now.day),
        cycles: CycleConfig.cyclesForAverage,
      );
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// False until the user has logged at least one period day.
  /// The screen shows an empty state in that case.
  bool get hasPeriodData => _stats?.lastPeriodStart != null;

  /// Which day of the cycle today is (starting at 1).
  /// Only valid when [hasPeriodData] is true.
  int get currentDay {
    final now = DateTime.now();
    final today = DateTime.utc(now.year, now.month, now.day);
    final lastPeriodStart = _stats!.lastPeriodStart!;
    final start = DateTime.utc(
      lastPeriodStart.year,
      lastPeriodStart.month,
      lastPeriodStart.day,
    );
    return today.difference(start).inDays % cycleLength + 1;
  }

  int get selectedDay => _selectedDay ?? currentDay;

  bool get isViewingToday => selectedDay == currentDay;

  List<PhaseRange> get phases {
    final ovulationDay = cycleLength - 14;
    return [
      PhaseRange(CyclePhase.menstruation, 1, periodLength),
      PhaseRange(CyclePhase.follicular, periodLength + 1, ovulationDay - 2),
      PhaseRange(CyclePhase.ovulation, ovulationDay - 1, ovulationDay + 1),
      PhaseRange(CyclePhase.luteal, ovulationDay + 2, cycleLength),
    ];
  }

  CyclePhase phaseOf(int day) =>
      phases.firstWhere((r) => day >= r.startDay && day <= r.endDay).phase;

  CyclePhase get selectedPhase => phaseOf(selectedDay);

  String get statusText =>
      isViewingToday && selectedPhase == CyclePhase.menstruation
      ? "Period Active"
      : selectedPhase.shortLabel;

  void selectDay(int day) {
    if (day == selectedDay) return;
    _selectedDay = day;
    notifyListeners();
  }

  void resetToToday() {
    _selectedDay = null;
    notifyListeners();
  }

  int? get averageCycleLength {
    if (periodStartDates.length < 2) return null;

    final sorted = [...periodStartDates]..sort();
    var totalDays = 0;
    for (var i = 1; i < sorted.length; i++) {
      totalDays += _dateOnly(sorted[i])
          .difference(_dateOnly(sorted[i - 1]))
          .inDays;
    }
    return (totalDays / (sorted.length - 1)).round();
  }

  static DateTime _dateOnly(DateTime date) =>
      DateTime.utc(date.year, date.month, date.day);
}
