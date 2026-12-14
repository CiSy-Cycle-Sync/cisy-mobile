import "package:cisy_mobile/ui/onboarding/widgets/pages/follicular_page.dart";
import "package:cisy_mobile/ui/onboarding/widgets/pages/luteal_page.dart";
import "package:cisy_mobile/ui/onboarding/widgets/pages/menstruation_page.dart";
import "package:cisy_mobile/ui/onboarding/widgets/pages/ovulation_page.dart";
import "package:go_router/go_router.dart";
import "package:material_ui/material_ui.dart";

import "../../../routing/routes.dart";
import "../onboarding_view_model.dart";
import "page_indicator.dart";
import "pages/welcome_page.dart";

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key, required this.viewModel});

  final OnboardingViewModel viewModel;

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final _pageController = PageController();

  late final List<Widget> _pages = [
    WelcomePage(onMore: _nextPage),
    const MenstruationPage(),
    const FollicularPage(),
    const OvulationPage(),
    LutealPage(onFinish: _finish),
  ];

  void _nextPage() {
    // Last page -> onboarding finished, go to login/signup
    if (widget.viewModel.currentPage >= _pages.length - 1) {
      _finish();
      return;
    }
    _pageController.nextPage(
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeOut,
    );
  }

  Future<void> _finish() async {
    await widget.viewModel.complete();
    if (mounted) context.go(Routes.auth);
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          PageView(
            controller: _pageController,
            onPageChanged: widget.viewModel.setPage,
            children: _pages,
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 24,
            child: SafeArea(
              child: ListenableBuilder(
                listenable: widget.viewModel,
                builder: (context, _) => PageIndicator(
                  count: _pages.length,
                  current: widget.viewModel.currentPage,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}