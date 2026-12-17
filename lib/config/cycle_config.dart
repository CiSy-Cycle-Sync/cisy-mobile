/// Central place for cycle related constants.
abstract final class CycleConfig {
  /// Fallback values used until the user has logged at least one complete
  /// cycle (two separate menstruations) and the backend returns averages.
  static const defaultCycleLength = 28;
  static const defaultPeriodLength = 5;

  /// How many of the most recent cycles the backend uses for the averages.
  /// Set to null to use all logged cycles.
  static const int? cyclesForAverage = null; ///6;

  /// From this many days late on, the late hint on the dashboard turns
  /// bright red instead of dark red.
  static const daysLateWarning = 10;
}
