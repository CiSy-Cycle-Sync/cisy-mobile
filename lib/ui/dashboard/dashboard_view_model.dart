import "dart:math";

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

  /// Days since the first day of the last menstruation (starting at 1).
  /// Keeps counting past [cycleLength] when the period is late.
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
    return today.difference(start).inDays + 1;
  }

  /// True when today is past the expected cycle length.
  bool get isLate => currentDay > cycleLength;

  int get daysLate => max(0, currentDay - cycleLength);

  int get selectedDay => _selectedDay ?? currentDay;

  // Compared via _selectedDay instead of the day itself: when the period is
  // late, dragging to the last ring day must still count as "not today".
  bool get isViewingToday => _selectedDay == null;

  /// Day the ring marker is drawn at. A late period has no slice on the
  /// ring, so the marker stays on the last day.
  int get markerDay => min(selectedDay, cycleLength);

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

  // Late days belong to the last phase of the cycle.
  CyclePhase get selectedPhase => phaseOf(markerDay);

  String get statusText =>
      isViewingToday && selectedPhase == CyclePhase.menstruation
      ? "Period Active"
      : selectedPhase.shortLabel;

  /// Line below the day number: how late the period is (only for today),
  /// otherwise the expected cycle length.
  String get cycleInfoText {
    if (isViewingToday && isLate) {
      return daysLate == 1 ? "Period 1 day late" : "Period $daysLate days late";
    }
    return "of $cycleLength day cycle";
  }

  bool get highlightCycleInfo => isViewingToday && isLate;

  /// The period is late enough that the hint should stand out more.
  bool get isLateWarning =>
      highlightCycleInfo && daysLate >= CycleConfig.daysLateWarning;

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
