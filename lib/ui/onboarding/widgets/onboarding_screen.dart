import "package:material_ui/material_ui.dart";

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
    //TODO: add other phases as well (future impl)
    // const MenstruationPage(),
    // const FollicularPage(),
    // const OvulationPage(),
    // LutealPage(onFinish: _finish),
  ];

  void _nextPage() {
    _pageController.nextPage(
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeOut,
    );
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