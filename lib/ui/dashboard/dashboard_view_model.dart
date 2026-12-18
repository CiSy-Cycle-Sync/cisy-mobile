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
  DashboardViewModel({required this._repository});

  final PeriodRepository _repository;

  CycleStats? _stats; // null until the first load finished
  bool _isLoading = false;
  int? _selectedDay; // null = today

  String? _errorMessage; // set when the last load failed

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  Future<void> load() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final now = DateTime.now();
      _stats = await _repository.getCycleStats(
        today: DateTime(now.year, now.month, now.day),
        cycles: CycleConfig.cyclesForAverage,
      );
    } catch (e) {
      _errorMessage = "Your cycle data couldn't be loaded.";
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Cycle length the ring is drawn with: the backend average, or the
  /// default until one complete cycle is logged. Never below
  /// [CycleConfig.minCycleLength], so all phases fit on the ring.
  int get cycleLength => max(
    _stats?.averageCycleLength ?? CycleConfig.defaultCycleLength,
    CycleConfig.minCycleLength,
  );

  /// Menstruation length on the ring: the backend average, or the default.
  /// Capped so at least [CycleConfig.minFollicularDays] remain before the
  /// ovulation phase.
  int get periodLength {
    final maxPeriodLength =
        _ovulationStartDay - 1 - CycleConfig.minFollicularDays;
    return (_stats?.averagePeriodLength ?? CycleConfig.defaultPeriodLength)
        .clamp(1, maxPeriodLength);
  }

  int get _ovulationDay =>
      cycleLength - CycleConfig.ovulationDaysBeforeNextPeriod;
  int get _ovulationStartDay =>
      _ovulationDay - CycleConfig.ovulationWindowRadius;
  int get _ovulationEndDay => _ovulationDay + CycleConfig.ovulationWindowRadius;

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

  /// The four phases back to back, covering day 1 to [cycleLength] without
  /// gaps. The clamping in [cycleLength] and [periodLength] guarantees that
  /// every phase has at least one day.
  ///
  ///   1 ... periodLength | ... | ovulation day ± radius | ... cycleLength
  ///   menstruation        follicular   ovulation          luteal
  List<PhaseRange> get phases => [
    PhaseRange(CyclePhase.menstruation, 1, periodLength),
    PhaseRange(CyclePhase.follicular, periodLength + 1, _ovulationStartDay - 1),
    PhaseRange(CyclePhase.ovulation, _ovulationStartDay, _ovulationEndDay),
    PhaseRange(CyclePhase.luteal, _ovulationEndDay + 1, cycleLength),
  ];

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

  /// Median cycle length computed by the backend.
  /// Null until at least one complete cycle is logged.
  int? get averageCycleLength => _stats?.averageCycleLength;
}
