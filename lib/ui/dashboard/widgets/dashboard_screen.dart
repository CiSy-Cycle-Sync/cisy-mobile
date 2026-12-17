import "package:cisy_mobile/ui/dashboard/widgets/cycle_length_card.dart";
import "package:material_ui/material_ui.dart";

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
                : Padding(
                    padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          viewModel.isViewingToday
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
                          viewModel.selectedPhase.title,
                          style: AppTextStyles.heading1.copyWith(
                            fontSize: 34,
                            height: 1.2,
                          ),
                        ),
                        const SizedBox(height: 40),
                        Center(
                          child: CycleRing(
                            cycleLength: viewModel.cycleLength,
                            selectedDay: viewModel.selectedDay,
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
                            child: Column(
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
                                  "of ${viewModel.cycleLength} day cycle",
                                  style: TextStyle(
                                    fontSize: 16,
                                    color: Colors.grey.shade600,
                                  ),
                                ),
                                const SizedBox(height: 14),
                                _StatusChip(text: viewModel.statusText),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 24),
                        Center(
                          child: Text(
                            "Drag the dot to explore your cycle",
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
