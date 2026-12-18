import "dart:collection";

import "package:material_ui/material_ui.dart";

import "../../data/repositories/period_repository.dart";
import "../../data/repositories/profile_repository.dart";

class CalendarViewModel extends ChangeNotifier {
  CalendarViewModel({
    required this._repository,
    required this._profileRepository,
  });

  static const monthsBeforeSignup = 12;
  static const monthsAhead = 18;

  final PeriodRepository _repository;
  final ProfileRepository _profileRepository;

  DateTime _accountCreatedAt = DateTime.now();

  final Set<DateTime> _periodDays = {};
  // State as last loaded from / saved to the backend, used to send only changes.
  Set<DateTime> _savedPeriodDays = {};
  bool _isEditing = false;
  bool _isLoading = false;
  String? _errorMessage; // shown once by the screen, then cleared

  DateTime get accountCreatedAt => _accountCreatedAt;
  Set<DateTime> get periodDays => UnmodifiableSetView(_periodDays);
  // Days marked in the current edit but not saved yet.
  Set<DateTime> get unsavedDays => _periodDays.difference(_savedPeriodDays);
  bool get isEditing => _isEditing;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  bool get hasChanges =>
      _periodDays.length != _savedPeriodDays.length ||
      !_periodDays.containsAll(_savedPeriodDays);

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

  Future<void> load() async {
    _isLoading = true;
    notifyListeners();

    try {
      _accountCreatedAt = (await _profileRepository.getProfile()).createdAt;
    } catch (e) {
      _accountCreatedAt = DateTime.now();
    }

    try {
      final days = await _repository.getPeriodDays();
      _periodDays
        ..clear()
        ..addAll(days);
      _savedPeriodDays = {...days};
    } catch (e) {
      _errorMessage = "Your period days couldn't be loaded.";
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void toggleDay(DateTime date) {
    if (!_periodDays.remove(date)) {
      _periodDays.add(date);
    }
    notifyListeners();
  }

  void startEditing() {
    _isEditing = true;
    notifyListeners();
  }

  // Only reachable without changes (the button shows "Save" otherwise),
  // but resets to the saved state to be safe.
  void cancelEditing() {
    _periodDays
      ..clear()
      ..addAll(_savedPeriodDays);
    _isEditing = false;
    notifyListeners();
  }

  Future<void> save() async {
    _isLoading = true;
    notifyListeners();

    try {
      final added = _periodDays.difference(_savedPeriodDays);
      final removed = _savedPeriodDays.difference(_periodDays);
      // PUT/DELETE are idempotent, so a retry after a partial failure is safe.
      await Future.wait([
        ...added.map(_repository.addPeriodDay),
        ...removed.map(_repository.removePeriodDay),
      ]);
      _savedPeriodDays = {..._periodDays};
      _isEditing = false;
    } catch (e) {
      // Stay in edit mode with the changes, so the user can simply retry.
      _errorMessage = "Your changes couldn't be saved. Please try again.";
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // No notifyListeners: the message was already shown, nothing to redraw.
  void clearError() => _errorMessage = null;

  static DateTime _monthOf(DateTime date) => DateTime(date.year, date.month);

  static int _monthsBetween(DateTime from, DateTime to) =>
      (to.year - from.year) * 12 + (to.month - from.month);
}