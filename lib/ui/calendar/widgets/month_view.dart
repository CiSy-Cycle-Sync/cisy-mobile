import "package:material_ui/material_ui.dart";

import "day_cell.dart";

const _months = [ "Jan", "Feb", "Mar", "Apr", "May", "Jun", "Jul", "Aug", "Sep", "Oct", "Nov", "Dec"];

class MonthView extends StatelessWidget {
  const MonthView({
    super.key,
    required this.month,
    required this.today,
    required this.periodDays,
    required this.unsavedDays,
    required this.isEditing,
    required this.onDayTap,
  });

  final DateTime month;
  final DateTime today;
  final Set<DateTime> periodDays;
  final Set<DateTime> unsavedDays;
  final bool isEditing;
  final void Function(DateTime date) onDayTap;

  @override
  Widget build(BuildContext context) {
    final daysInMonth = DateTime(month.year, month.month + 1, 0).day;
    final emptyCells = month.weekday - 1; // monday

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 24, 16, 8),
          child: Text(
            "${_months[month.month - 1]} ${month.year}",
            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
          ),
        ),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 7,
            childAspectRatio: 1.15,
          ),
          itemCount: emptyCells + daysInMonth,
          itemBuilder: (context, index) {
            if (index < emptyCells) return const SizedBox.shrink();

            final date =
                DateTime(month.year, month.month, index - emptyCells + 1);
            final isFuture = date.isAfter(today);

            return DayCell(
              day: date.day,
              isToday: date == today,
              isPeriod: periodDays.contains(date),
              isUnsaved: unsavedDays.contains(date),
              isEditing: isEditing,
              isFuture: isFuture,
              onTap: isEditing && !isFuture ? () => onDayTap(date) : null,
            );
          },
        ),
      ],
    );
  }
}