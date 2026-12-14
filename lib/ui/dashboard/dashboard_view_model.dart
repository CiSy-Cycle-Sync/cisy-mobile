import "package:material_ui/material_ui.dart";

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
    this.cycleLength = 28,
    this.periodLength = 5,
  });

  // FIXME: from logged period days -> backend
  final DateTime lastPeriodStart;
  final int cycleLength;
  final int periodLength;

  int? _selectedDay; // null = bugün

  /// Bugün döngünün kaçıncı günü (1'den başlar)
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
}