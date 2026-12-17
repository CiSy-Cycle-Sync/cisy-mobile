import "package:cisy_mobile/routing/routes.dart";
import "package:go_router/go_router.dart";
import "package:material_ui/material_ui.dart";
import "../../core/themes/app_colors.dart";
import "../calendar_view_model.dart";
import "month_view.dart";
import "weekday_header.dart";

const _cisyLogo = "assets/images/app_logo.png";

class CalendarScreen extends StatelessWidget {
  const CalendarScreen({super.key, required this.viewModel});

  final CalendarViewModel viewModel;

  static const _centerKey = ValueKey("current-month");

  Widget _buildMonth(DateTime month, DateTime today) {
    return MonthView(
      month: month,
      today: today,
      periodDays: viewModel.periodDays,
      isEditing: viewModel.isEditing,
      onDayTap: viewModel.toggleDay,
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: viewModel,
      builder: (context, _) {
        final today = viewModel.today;
        final currentMonth = viewModel.currentMonth;
        final pastMonthCount = viewModel.pastMonthCount;

        return Scaffold(
          backgroundColor: Colors.white,
          appBar: AppBar(
            backgroundColor: Colors.white,
            surfaceTintColor: Colors.transparent,
            leading: Padding(
              padding: const EdgeInsets.all(12),
              child: Image.asset(_cisyLogo),
            ),
            title: viewModel.isEditing ? const Text("Edit period") : null,
            actions: [
              IconButton(
                icon: const Icon(Icons.bar_chart),
                iconSize: 28,
                onPressed: () => context.push(Routes.dashboard),
              ),
            ],
            bottom: const PreferredSize(
              preferredSize: Size.fromHeight(44),
              child: WeekdayHeader(),
            ),
          ),
          body: CustomScrollView(
            center: _centerKey,
            slivers: [
              SliverList.builder(
                itemCount: pastMonthCount,
                itemBuilder: (context, index) => _buildMonth(
                  DateTime(currentMonth.year, currentMonth.month - index - 1),
                  today,
                ),
              ),
              SliverList.builder(
                key: _centerKey,
                itemCount: CalendarViewModel.monthsAhead + 1,
                itemBuilder: (context, index) => _buildMonth(
                  DateTime(currentMonth.year, currentMonth.month + index),
                  today,
                ),
              ),
              const SliverToBoxAdapter(child: SizedBox(height: 100)),
            ],
          ),
          floatingActionButtonLocation:
              FloatingActionButtonLocation.centerFloat,
          floatingActionButton: viewModel.isEditing
              ? viewModel.hasChanges
                  ? FloatingActionButton.extended(
                      onPressed: viewModel.isLoading ? null : viewModel.save,
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                      icon: const Icon(Icons.check),
                      label: const Text("Save"),
                    )
                  : FloatingActionButton.extended(
                      onPressed: viewModel.cancelEditing,
                      backgroundColor: Colors.white,
                      foregroundColor: AppColors.primary,
                      icon: const Icon(Icons.close),
                      label: const Text("Cancel"),
                    )
              : FloatingActionButton(
                  onPressed: viewModel.isLoading ? null : viewModel.startEditing,
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: const Icon(Icons.add),
                ),
        );
      },
    );
  }
}