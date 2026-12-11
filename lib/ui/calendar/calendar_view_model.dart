import "dart:collection";

import "package:material_ui/material_ui.dart";

class CalendarViewModel extends ChangeNotifier {
  CalendarViewModel({required this.accountCreatedAt});

  static const monthsBeforeSignup = 12;
  static const monthsAhead = 18;

  //FIXME: accountCreatedAt needed from backend
  final DateTime accountCreatedAt;

  final Set<DateTime> _periodDays = {};
  bool _isEditing = false;

  Set<DateTime> get periodDays => UnmodifiableSetView(_periodDays);
  bool get isEditing => _isEditing;

  DateTime get today {
    final now = DateTime.now();
    return DateTime(now.year, now.month, now.day);
  }

  DateTime get currentMonth => _monthOf(today);

  DateTime get firstMonth {
    final beforeSignup = DateTime(
      accountCreatedAt.year,
      accountCreatedAt.month - monthsBeforeSignup,
    );
    if (_periodDays.isEmpty) return beforeSignup;

    final earliest = _periodDays.reduce((a, b) => a.isBefore(b) ? a : b);
    return earliest.isBefore(beforeSignup) ? _monthOf(earliest) : beforeSignup;
  }

  int get pastMonthCount => _monthsBetween(firstMonth, currentMonth);

  void toggleDay(DateTime date) {
    if (!_periodDays.remove(date)) {
      _periodDays.add(date);
    }
    notifyListeners();
  }

  void toggleEditing() {
    _isEditing = !_isEditing;
    notifyListeners();
    // TODO: saving to backend
  }

  static DateTime _monthOf(DateTime date) => DateTime(date.year, date.month);

  static int _monthsBetween(DateTime from, DateTime to) =>
      (to.year - from.year) * 12 + (to.month - from.month);
}