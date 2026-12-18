/// Central place for cycle related constants.
abstract final class CycleConfig {
  /// Fallback values used until the user has logged at least one complete
  /// cycle (two separate menstruations) and the backend returns averages.
  static const defaultCycleLength = 28;
  static const defaultPeriodLength = 5;

  /// How many of the most recent cycles the backend uses for the averages.
  /// Set to null to use all logged cycles.
  static const int? cyclesForAverage = null;

  ///6;

  /// From this many days late on, the late hint on the dashboard turns
  /// bright red instead of dark red.
  static const daysLateWarning = 10;

  // --- Phase calculation on the dashboard ring ---

  /// Ovulation happens about this many days before the next period starts.
  static const ovulationDaysBeforeNextPeriod = 14;

  /// The ovulation phase spans the ovulation day ± this many days
  /// (1 = a 3 day window).
  static const ovulationWindowRadius = 1;

  /// Minimum number of follicular days between the end of the menstruation
  /// and the ovulation phase. A longer average period gets shortened on the
  /// ring to keep this gap.
  static const minFollicularDays = 1;

  /// Shortest cycle the ring is drawn with. Shorter averages (usually from
  /// wrongly logged days) are raised to this value.
  /// Must be at least ovulationDaysBeforeNextPeriod + ovulationWindowRadius
  /// + minFollicularDays + 2, otherwise no menstruation day fits.
  static const minCycleLength = 21;
}
