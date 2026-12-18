import "package:cisy_mobile/ui/core/themes/app_colors.dart";
import "package:go_router/go_router.dart";
import "package:material_ui/material_ui.dart";

import "../../../routing/routes.dart";
import "../../dashboard/cycle_phase.dart";
import "../onboarding_view_model.dart";
import "page_indicator.dart";
import "pages/follicular_page.dart";
import "pages/luteal_page.dart";
import "pages/menstruation_page.dart";
import "pages/ovulation_page.dart";
import "pages/welcome_page.dart";
import "phase_hero.dart";

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key, required this.viewModel});

  final OnboardingViewModel viewModel;

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final _pageController = PageController();

  late final List<Widget Function(double offset)> _pages = [
    (_) => WelcomePage(onMore: _nextPage),
    (offset) => MenstruationPage(pageOffset: offset),
    (offset) => FollicularPage(pageOffset: offset),
    (offset) => OvulationPage(pageOffset: offset),
    (offset) => LutealPage(pageOffset: offset, onFinish: _finish),
  ];

   final List<Color> _backgrounds = [
    Colors.white,
    AppColors.menstruation,
    AppColors.follicular,
    AppColors.ovulation,
    AppColors.luteal,
  ];

  void _nextPage() {
    _pageController.nextPage(
      duration: const Duration(milliseconds: 700),
      curve: Curves.easeInOutCubic,
    );
  }

  Future<void> _finish() async {
    await widget.viewModel.complete();
    if (mounted) context.go(Routes.auth);
  }

  double get _currentPage {
    if (_pageController.hasClients &&
        _pageController.position.haveDimensions) {
      return _pageController.page ?? 0;
    }
    return _pageController.initialPage.toDouble();
  }

  Color _backgroundAt(double page) {
    final last = _backgrounds.length - 1;
    final from = page.floor().clamp(0, last);
    final to = (from + 1).clamp(0, last);
    final t = (page - from).clamp(0.0, 1.0);
    return Color.lerp(
      _backgrounds[from],
      _backgrounds[to],
      Curves.easeInOut.transform(t),
    )!;
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: AnimatedBuilder(
        animation: _pageController,
        builder: (context, child) => ColoredBox(
          color: _backgroundAt(_currentPage),
          child: child,
        ),
        child: Stack(
          children: [
            Positioned.fill(
              child: IgnorePointer(
                child: PhaseHero(pageController: _pageController),
              ),
            ),
            PageView.builder(
              controller: _pageController,
              scrollDirection: Axis.vertical,
              itemCount: _pages.length,
              onPageChanged: widget.viewModel.setPage,
              itemBuilder: (context, index) => AnimatedBuilder(
                animation: _pageController,
                builder: (context, _) {
                  final offset = index - _currentPage;
                  final page = _pages[index](offset);

                  if (index != 0) return page;
                  final distance = offset.abs().clamp(0.0, 1.0);
                  return Opacity(
                    opacity: 1 - distance,
                    child: Transform.scale(scale: 1 + distance * 0.2, child: page),
                  );
                },
              ),
            ),
            Positioned(
              right: 16,
              top: 0,
              bottom: 0,
              child: Center(
                child: ListenableBuilder(
                  listenable: widget.viewModel,
                  builder: (context, _) {
                    final onWelcome = widget.viewModel.currentPage == 0;
                    return PageIndicator(
                      axis: Axis.vertical,
                      count: _pages.length,
                      current: widget.viewModel.currentPage,
                      activeColor: onWelcome ? Colors.black87 : Colors.white,
                      inactiveColor: onWelcome
                          ? const Color(0xFFBDBDBD)
                          : Colors.white.withValues(alpha: 0.4),
                    );
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}