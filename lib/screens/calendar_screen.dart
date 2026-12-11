import "package:material_ui/material_ui.dart";

const _cisyRed = Color(0xFFC9282D);
const _cisyLogo = "assets/images/app_logo.png";
const _weekdays = ["Mo", "Tu", "We", "Th", "Fr", "Sa", "Su"];
const _months = [ "Jan", "Feb", "Mar", "Apr", "May", "Jun", "Jul", "Aug", "Sep", "Oct", "Nov", "Dec"];

const _monthsBeforeSignup = 12; 
const _monthsAhead = 18;  

DateTime _monthOf(DateTime date) => DateTime(date.year, date.month);

int _monthsBetween(DateTime from, DateTime to) =>
    (to.year - from.year) * 12 + (to.month - from.month);

class CalendarScreen extends StatefulWidget {
  const CalendarScreen({super.key});

  @override
  State<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends State<CalendarScreen> {
  //FIXME: _accountCreatedAt needed from backend
  final DateTime _accountCreatedAt = DateTime(2026, 12, 1); 

  final Key _centerKey = UniqueKey();
  final Set<DateTime> _periodDays = {};
  bool _isEditing = false;
 
  DateTime get _firstMonth {
    final beforeSignup = DateTime(
      _accountCreatedAt.year,
      _accountCreatedAt.month - _monthsBeforeSignup,
    );
    if (_periodDays.isEmpty) return beforeSignup;

    final earliest = _periodDays.reduce((a, b) => a.isBefore(b) ? a : b);
    return earliest.isBefore(beforeSignup) ? _monthOf(earliest) : beforeSignup;
  }

  void _toggleDay(DateTime date) {
    setState(() {
      if (!_periodDays.remove(date)) {
        _periodDays.add(date);
      }
    });
  }

  void _toggleEditing() {
    setState(() => _isEditing = !_isEditing);
    // TODO: saving to backend
  }

  Widget _buildMonth(DateTime month, DateTime today) {
    return _MonthView(
      month: month,
      today: today,
      periodDays: _periodDays,
      isEditing: _isEditing,
      onDayTap: _toggleDay,
    );
  }

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final currentMonth = _monthOf(today);
    final pastMonthCount = _monthsBetween(_firstMonth, currentMonth);

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        leading: Padding(
          padding: const EdgeInsets.all(12),
          child: Image.asset(_cisyLogo),
          ),
        title: _isEditing ? const Text("Edit period") : null,
        actions: [
          IconButton(
            icon: const Icon(Icons.bar_chart),
            onPressed: () {
              // TODO: Dashboard
            },
          ),
          IconButton(
            icon: const Icon(Icons.person),
            onPressed: (){
              //TODO: Login Screen
            },
          ),
        ],
        bottom: const PreferredSize(
          preferredSize: Size.fromHeight(44),
          child: _WeekdayHeader(),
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
            itemCount: _monthsAhead + 1,
            itemBuilder: (context, index) => _buildMonth(
              DateTime(currentMonth.year, currentMonth.month + index),
              today,
            ),
          ),
          const SliverToBoxAdapter(child: SizedBox(height: 100)),
        ],
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
      floatingActionButton: _isEditing
          ? FloatingActionButton.extended(
              onPressed: _toggleEditing,
              backgroundColor: _cisyRed,
              foregroundColor: Colors.white,
              icon: const Icon(Icons.check),
              label: const Text("Save"),
            )
          : FloatingActionButton(
              onPressed: _toggleEditing,
              backgroundColor: _cisyRed,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              child: const Icon(Icons.add),
            ),
    );
  }
}

class _WeekdayHeader extends StatelessWidget {
  const _WeekdayHeader();

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 44,
      color: _cisyRed,
      child: Row(
        children: [
          for (final day in _weekdays)
            Expanded(
              child: Container(
                alignment: Alignment.center,
                decoration: const BoxDecoration(
                  border: Border(right: BorderSide(color: Color(0x33FFFFFF))),
                ),
                child: Text(
                  day,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _MonthView extends StatelessWidget {
  const _MonthView({
    required this.month,
    required this.today,
    required this.periodDays,
    required this.isEditing,
    required this.onDayTap,
  });

  final DateTime month;
  final DateTime today;
  final Set<DateTime> periodDays;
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

            return _DayCell(
              day: date.day,
              isToday: date == today,
              isPeriod: periodDays.contains(date),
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

class _DayCell extends StatelessWidget {
  const _DayCell({
    required this.day,
    required this.isToday,
    required this.isPeriod,
    required this.isEditing,
    required this.isFuture,
    required this.onTap,
  });

  final int day;
  final bool isToday;
  final bool isPeriod;
  final bool isEditing;
  final bool isFuture;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    BoxDecoration? decoration;
    Color textColor = _cisyRed.withValues(alpha: 0.7);

    if (isPeriod) {
      decoration = const BoxDecoration(color: _cisyRed, shape: BoxShape.circle);
      textColor = Colors.white;
    } else if (isToday) {
      decoration = BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: _cisyRed, width: 2),
      );
    } else if (isEditing && !isFuture) {
      decoration = BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: _cisyRed.withValues(alpha: 0.3)),
      );
    }

    if (isEditing && isFuture) {
      textColor = Colors.grey.shade400;
    }

    return Center(
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: Container(
          width: 36,
          height: 36,
          alignment: Alignment.center,
          decoration: decoration,
          child: Text(
            "$day",
            style: TextStyle(color: textColor, fontWeight: FontWeight.w500),
          ),
        ),
      ),
    );
  }
}