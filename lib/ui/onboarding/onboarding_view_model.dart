import "package:material_ui/material_ui.dart";

class OnboardingViewModel extends ChangeNotifier {
  int _currentPage = 0;

  int get currentPage => _currentPage;

  void setPage(int index) {
    _currentPage = index;
    notifyListeners();
  }

  Future<void> complete() async {
    // TODO: saving "onboarding completed"
  }
}