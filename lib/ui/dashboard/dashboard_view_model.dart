import "package:material_ui/material_ui.dart";

import "../../config/cycle_config.dart";
import "cycle_phase.dart";

class PhaseRange {
  const PhaseRange(this.phase, this.startDay, this.endDay);

  final CyclePhase phase;
  final int startDay;
  final int endDay;
}

class DashboardViewModel extends ChangeNotifier {
  DashboardViewModel({
    required this.lastPeriodStart,
    this.periodStartDates = const [],
    this.cycleLength = CycleConfig.defaultCycleLength,
    this.periodLength = CycleConfig.defaultPeriodLength,
  });

  // FIXME: from logged period days -> backend
  final DateTime lastPeriodStart;
  final int cycleLength;
  final int periodLength;
  final List<DateTime> periodStartDates;

  int? _selectedDay; // null = today

  /// Which day of the cycle today is (starting at 1)
  int get currentDay {
    final now = DateTime.now();
    final today = DateTime.utc(now.year, now.month, now.day);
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
      totalDays += _dateOnly(sorted[i]).difference(_dateOnly(sorted[i - 1])).inDays;
    }
    return (totalDays / (sorted.length - 1)).round();
  }

  static DateTime _dateOnly(DateTime date) => DateTime.utc(date.year, date.month, date.day);
}