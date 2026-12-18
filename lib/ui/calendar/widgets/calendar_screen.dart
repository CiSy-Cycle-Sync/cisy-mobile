import "package:cisy_mobile/routing/routes.dart";
import "package:go_router/go_router.dart";
import "package:material_ui/material_ui.dart";
import "../../core/themes/app_colors.dart";
import "../calendar_view_model.dart";
import "month_view.dart";
import "weekday_header.dart";

const _cisyLogo = "assets/images/app_logo.png";

class CalendarScreen extends StatefulWidget {
  const CalendarScreen({super.key, required this.viewModel});

  final CalendarViewModel viewModel;

  @override
  State<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends State<CalendarScreen> {
  static const _centerKey = ValueKey("current-month");

  CalendarViewModel get viewModel => widget.viewModel;

  @override
  void initState() {
    super.initState();
    viewModel.addListener(_showError);
    // The first load starts before this screen exists and may already have failed.
    WidgetsBinding.instance.addPostFrameCallback((_) => _showError());
  }

  @override
  void dispose() {
    viewModel.removeListener(_showError);
    super.dispose();
  }

  void _showError() {
    final message = viewModel.errorMessage;
    if (message == null || !mounted) return;
    viewModel.clearError();
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
  }

  Widget _buildMonth(DateTime month, DateTime today, Set<DateTime> unsavedDays) {
    return MonthView(
      month: month,
      today: today,
      periodDays: viewModel.periodDays,
      unsavedDays: unsavedDays,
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
        // Computed once per build instead of once per month.
        final unsavedDays = viewModel.unsavedDays;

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
                  unsavedDays,
                ),
              ),
              SliverList.builder(
                key: _centerKey,
                itemCount: CalendarViewModel.monthsAhead + 1,
                itemBuilder: (context, index) => _buildMonth(
                  DateTime(currentMonth.year, currentMonth.month + index),
                  today,
                  unsavedDays,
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