import "package:cisy_mobile/ui/dashboard/widgets/cycle_length_card.dart";
import "package:material_ui/material_ui.dart";

import "../../core/reusable_components/continue_btn.dart";
import "../../core/themes/app_colors.dart";
import "../../core/themes/app_text_styles.dart";
import "../dashboard_view_model.dart";
import "cycle_ring.dart";

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key, required this.viewModel});

  final DashboardViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: viewModel,
      builder: (context, _) {
        return Scaffold(
          backgroundColor: Colors.white,
          appBar: AppBar(
            backgroundColor: Colors.white,
            surfaceTintColor: Colors.transparent,
          ),
          body: SafeArea(
            child: viewModel.isLoading
                ? const Center(child: CircularProgressIndicator())
                : viewModel.errorMessage != null
                ? _ErrorState(
                    message: viewModel.errorMessage!,
                    onRetry: viewModel.load,
                  )
                : Padding(
                    padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          !viewModel.hasPeriodData
                              ? "GET STARTED"
                              : viewModel.isViewingToday
                              ? "YOU'RE IN YOUR"
                              : "DAY ${viewModel.selectedDay} IS IN YOUR",
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            letterSpacing: 1.5,
                            color: Colors.grey.shade600,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          viewModel.hasPeriodData
                              ? viewModel.selectedPhase.title
                              : "Track your cycle",
                          style: AppTextStyles.heading1.copyWith(
                            fontSize: 34,
                            height: 1.2,
                          ),
                        ),
                        const SizedBox(height: 40),
                        Center(
                          child: CycleRing(
                            cycleLength: viewModel.cycleLength,
                            // Without data the ring only shows the phases.
                            selectedDay: viewModel.hasPeriodData
                                ? viewModel.markerDay
                                : null,
                            onDaySelected: viewModel.selectDay,
                            onDragEnd: viewModel.resetToToday,
                            markerColor: AppColors.primary,
                            fillColor: AppColors.secondary.withValues(
                              alpha: 0.12,
                            ),
                            segments: [
                              for (final range in viewModel.phases)
                                RingSegment(
                                  startDay: range.startDay,
                                  endDay: range.endDay,
                                  color: range.phase.color,
                                ),
                            ],
                            child: viewModel.hasPeriodData
                                ? _DayInfo(viewModel: viewModel)
                                : const _NoDataInfo(),
                          ),
                        ),
                        const SizedBox(height: 24),
                        Center(
                          child: Text(
                            viewModel.hasPeriodData
                                ? "Drag the dot to explore your cycle"
                                : "Add your period days in the calendar",
                            style: TextStyle(
                              fontSize: 14,
                              color: Colors.grey.shade500,
                            ),
                          ),
                        ),
                        const SizedBox(height: 24),
                        AverageCycleCard(
                          averageDays: viewModel.averageCycleLength,
                        ),
                      ],
                    ),
                  ),
          ),
        );
      },
    );
  }
}

/// Content in the middle of the ring when period data exists.
class _DayInfo extends StatelessWidget {
  const _DayInfo({required this.viewModel});

  final DashboardViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          "Day ${viewModel.selectedDay}",
          style: AppTextStyles.heading1.copyWith(
            fontSize: 44,
            height: 1.1,
            color: Colors.black87,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          viewModel.cycleInfoText,
          style: viewModel.highlightCycleInfo
              ? TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  // Dark red at first, bright red once it's very late.
                  color: viewModel.isLateWarning
                      ? AppColors.primary
                      : AppColors.menstruation,
                )
              : TextStyle(fontSize: 16, color: Colors.grey.shade600),
        ),
        const SizedBox(height: 14),
        _StatusChip(text: viewModel.statusText),
      ],
    );
  }
}

/// Content in the middle of the ring before any period is logged.
class _NoDataInfo extends StatelessWidget {
  const _NoDataInfo();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 40),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            "No data yet",
            style: AppTextStyles.heading1.copyWith(
              fontSize: 28,
              height: 1.1,
              color: Colors.black87,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            "Log your first period to see where you are in your cycle",
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 14, color: Colors.grey.shade600),
          ),
        ],
      ),
    );
  }
}

/// Shown instead of the dashboard when loading the cycle data failed.
class _ErrorState extends StatelessWidget {
  const _ErrorState({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.cloud_off, size: 48, color: AppColors.primary),
          const SizedBox(height: 16),
          Text(
            message,
            textAlign: TextAlign.center,
            style: AppTextStyles.heading1.copyWith(
              fontSize: 20,
              height: 1.3,
              color: Colors.black87,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            "Check your connection and try again.",
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 14, color: Colors.grey.shade600),
          ),
          const SizedBox(height: 24),
          ContinueButton(label: "Try again", onPressed: onRetry),
        ],
      ),
    );
  }
}

class _StatusChip extends StatelessWidget {
  const _StatusChip({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.primary.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.primary.withValues(alpha: 0.15)),
      ),
      child: Text(
        text,
        style: const TextStyle(
          color: AppColors.menstruation,
          fontSize: 15,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}
