import 'package:material_ui/material_ui.dart';

import '../theme/date_range_picker_style.dart';

enum _DayHighlight { none, start, end, startEnd, inRange }

class DayCalendarPane extends StatefulWidget {
  const DayCalendarPane({
    super.key,
    required this.month,
    required this.style,
    required this.onDaySelected,
    required this.onMonthChanged,
    this.selectedStart,
    this.selectedEnd,
    this.firstDate,
    this.lastDate,
    this.enable = true,
    this.firstYear = 1900,
    this.lastYear = 2100,
  });

  final DateTime month;
  final DateRangePickerStyle style;
  final ValueChanged<DateTime> onDaySelected;
  final ValueChanged<DateTime> onMonthChanged;
  final DateTime? selectedStart;
  final DateTime? selectedEnd;

  /// Ngày sớm nhất được chọn (null = không giới hạn).
  final DateTime? firstDate;

  /// Ngày muộn nhất được chọn (null = không giới hạn).
  final DateTime? lastDate;

  /// `true` = cho phép chọn ngày, `false` = không cho chọn.
  final bool enable;

  /// Năm đầu / cuối trong lưới chọn năm (giống Material DatePicker).
  final int firstYear;
  final int lastYear;

  static bool isDateEnabled({
    required DateTime date,
    DateTime? firstDate,
    DateTime? lastDate,
    bool enable = true,
  }) {
    if (!enable) return false;
    final d = dateOnly(date);
    if (firstDate != null && d.isBefore(dateOnly(firstDate))) return false;
    if (lastDate != null && d.isAfter(dateOnly(lastDate))) return false;
    return true;
  }

  static const weekdays = ['T2', 'T3', 'T4', 'T5', 'T6', 'T7', 'CN'];

  static const monthNames = [
    'Tháng 1',
    'Tháng 2',
    'Tháng 3',
    'Tháng 4',
    'Tháng 5',
    'Tháng 6',
    'Tháng 7',
    'Tháng 8',
    'Tháng 9',
    'Tháng 10',
    'Tháng 11',
    'Tháng 12',
  ];

  static String formatMonthYear(DateTime date) =>
      '${monthNames[date.month - 1]}/${date.year}';

  static String formatDate(DateTime date) =>
      '${date.day}/${date.month}/${date.year}';

  static DateTime dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);

  static bool isSameDay(DateTime? a, DateTime b) {
    if (a == null) return false;
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }

  @override
  State<DayCalendarPane> createState() => _DayCalendarPaneState();
}

class _DayCalendarPaneState extends State<DayCalendarPane> {
  bool _showYearPicker = false;
  final _yearScrollController = ScrollController();

  @override
  void dispose() {
    _yearScrollController.dispose();
    super.dispose();
  }

  void _toggleYearPicker() {
    setState(() => _showYearPicker = !_showYearPicker);
    if (_showYearPicker) {
      WidgetsBinding.instance.addPostFrameCallback(
        (_) => _scrollToSelectedYear(),
      );
    }
  }

  void _scrollToSelectedYear() {
    if (!_yearScrollController.hasClients) return;
    final index = widget.month.year - widget.firstYear;
    const rowHeight = 52.0;
    final row = index ~/ 3;
    final target = (row * rowHeight) - 80;
    _yearScrollController.jumpTo(
      target.clamp(0.0, _yearScrollController.position.maxScrollExtent),
    );
  }

  void _selectYear(int year) {
    widget.onMonthChanged(DateTime(year, widget.month.month));
    setState(() => _showYearPicker = false);
  }

  void _shiftMonth(int delta) {
    if (_showYearPicker) return;
    final next = DateTime(widget.month.year, widget.month.month + delta);
    widget.onMonthChanged(next);
  }

  List<_DayCellData> _buildDays() {
    final first = DateTime(widget.month.year, widget.month.month, 1);
    final daysInMonth = DateTime(
      widget.month.year,
      widget.month.month + 1,
      0,
    ).day;
    final leading = first.weekday - 1;
    final total = ((leading + daysInMonth + 6) ~/ 7) * 7;

    final cells = <_DayCellData>[];
    for (var i = 0; i < total; i++) {
      final dayOffset = i - leading + 1;
      final date = DateTime(widget.month.year, widget.month.month, dayOffset);
      cells.add(
        _DayCellData(date: date, inMonth: date.month == widget.month.month),
      );
    }
    return cells;
  }

  @override
  Widget build(BuildContext context) {
    final style = widget.style;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            _NavButton(
              icon: Icons.chevron_left,
              enabled: !_showYearPicker,
              color: style.navIconColor,
              onTap: () => _shiftMonth(-1),
            ),
            Expanded(
              child: InkWell(
                onTap: _toggleYearPicker,
                borderRadius: BorderRadius.circular(8),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    vertical: 4,
                    horizontal: 4,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Flexible(
                        child: Text(
                          DayCalendarPane.formatMonthYear(widget.month),
                          textAlign: TextAlign.center,
                          style: style.monthHeaderStyle,
                        ),
                      ),
                      const SizedBox(width: 2),
                      Icon(
                        _showYearPicker
                            ? Icons.arrow_drop_up
                            : Icons.arrow_drop_down,
                        size: 20,
                        color: style.navIconColor,
                      ),
                    ],
                  ),
                ),
              ),
            ),
            _NavButton(
              icon: Icons.chevron_right,
              enabled: !_showYearPicker,
              color: style.navIconColor,
              onTap: () => _shiftMonth(1),
            ),
          ],
        ),
        const SizedBox(height: 12),
        if (_showYearPicker)
          _YearGrid(
            firstYear: widget.firstYear,
            lastYear: widget.lastYear,
            selectedYear: widget.month.year,
            style: style,
            controller: _yearScrollController,
            onYearSelected: _selectYear,
          )
        else
          _DayGrid(
            days: _buildDays(),
            selectedStart: widget.selectedStart,
            selectedEnd: widget.selectedEnd,
            firstDate: widget.firstDate,
            lastDate: widget.lastDate,
            enable: widget.enable,
            style: style,
            onDaySelected: widget.onDaySelected,
          ),
      ],
    );
  }
}

class _DayGrid extends StatelessWidget {
  const _DayGrid({
    required this.days,
    required this.selectedStart,
    required this.selectedEnd,
    required this.firstDate,
    required this.lastDate,
    required this.enable,
    required this.style,
    required this.onDaySelected,
  });

  final List<_DayCellData> days;
  final DateTime? selectedStart;
  final DateTime? selectedEnd;
  final DateTime? firstDate;
  final DateTime? lastDate;
  final bool enable;
  final DateRangePickerStyle style;
  final ValueChanged<DateTime> onDaySelected;

  _DayHighlight _highlightFor(DateTime date) {
    final start = selectedStart;
    if (start == null) return _DayHighlight.none;

    final d = DayCalendarPane.dateOnly(date);
    final s = DayCalendarPane.dateOnly(start);

    if (selectedEnd == null) {
      return DayCalendarPane.isSameDay(s, d)
          ? _DayHighlight.startEnd
          : _DayHighlight.none;
    }

    final e = DayCalendarPane.dateOnly(selectedEnd!);
    if (DayCalendarPane.isSameDay(s, d) && DayCalendarPane.isSameDay(e, d)) {
      return _DayHighlight.startEnd;
    }
    if (DayCalendarPane.isSameDay(s, d)) return _DayHighlight.start;
    if (DayCalendarPane.isSameDay(e, d)) return _DayHighlight.end;
    if (d.isAfter(s) && d.isBefore(e)) return _DayHighlight.inRange;
    return _DayHighlight.none;
  }

  @override
  Widget build(BuildContext context) {
    final today = DayCalendarPane.dateOnly(DateTime.now());

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: DayCalendarPane.weekdays
              .map(
                (d) => Expanded(
                  child: Center(child: Text(d, style: style.weekdayStyle)),
                ),
              )
              .toList(),
        ),
        const SizedBox(height: 4),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: days.length,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 7,
            mainAxisSpacing: 4,
            crossAxisSpacing: 4,
          ),
          itemBuilder: (context, index) {
            final cell = days[index];
            if (!cell.inMonth) {
              return const SizedBox.shrink();
            }

            final highlight = _highlightFor(cell.date);
            final isToday = DayCalendarPane.isSameDay(today, cell.date);

            final enabled = DayCalendarPane.isDateEnabled(
              date: cell.date,
              firstDate: firstDate,
              lastDate: lastDate,
              enable: enable,
            );

            return _DayCell(
              label: '${cell.date.day}',
              highlight: highlight,
              isToday: isToday,
              outside: false,
              enabled: enabled,
              style: style,
              onTap: enabled
                  ? () => onDaySelected(DayCalendarPane.dateOnly(cell.date))
                  : null,
            );
          },
        ),
      ],
    );
  }
}

class _YearGrid extends StatelessWidget {
  const _YearGrid({
    required this.firstYear,
    required this.lastYear,
    required this.selectedYear,
    required this.style,
    required this.controller,
    required this.onYearSelected,
  });

  final int firstYear;
  final int lastYear;
  final int selectedYear;
  final DateRangePickerStyle style;
  final ScrollController controller;
  final ValueChanged<int> onYearSelected;

  @override
  Widget build(BuildContext context) {
    final count = lastYear - firstYear + 1;

    return SizedBox(
      height: 260,
      child: GridView.builder(
        controller: controller,
        padding: const EdgeInsets.symmetric(vertical: 4),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 3,
          mainAxisExtent: 52,
        ),
        itemCount: count,
        itemBuilder: (context, index) {
          final year = firstYear + index;
          final selected = year == selectedYear;
          final isCurrentYear = year == DateTime.now().year;

          final TextStyle textStyle;
          if (selected) {
            textStyle = style.selectedDayStyle.copyWith(fontSize: 15);
          } else if (isCurrentYear) {
            textStyle = style.todayTextStyle.copyWith(fontSize: 15);
          } else {
            textStyle = style.dayStyle.copyWith(fontSize: 15);
          }

          return Center(
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: () => onYearSelected(year),
                borderRadius: BorderRadius.circular(24),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 150),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: selected ? style.selectedDayColor : null,
                    borderRadius: BorderRadius.circular(6),
                    border: !selected && isCurrentYear
                        ? Border.all(color: style.todayColor, width: 1.5)
                        : null,
                  ),
                  child: Text('$year', style: textStyle),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _DayCellData {
  const _DayCellData({required this.date, required this.inMonth});

  final DateTime date;
  final bool inMonth;
}

class _NavButton extends StatelessWidget {
  const _NavButton({
    required this.icon,
    required this.enabled,
    required this.color,
    required this.onTap,
  });

  final IconData icon;
  final bool enabled;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: enabled ? onTap : null,
      borderRadius: BorderRadius.circular(16),
      child: Padding(
        padding: const EdgeInsets.all(4),
        child: Icon(
          icon,
          size: 20,
          color: enabled ? color : color.withValues(alpha: 0.3),
        ),
      ),
    );
  }
}

class _DayCell extends StatelessWidget {
  const _DayCell({
    required this.label,
    required this.highlight,
    required this.isToday,
    required this.outside,
    required this.enabled,
    required this.style,
    required this.onTap,
  });

  final String label;
  final _DayHighlight highlight;
  final bool isToday;
  final bool outside;
  final bool enabled;
  final DateRangePickerStyle style;
  final VoidCallback? onTap;

  bool get _isEndpoint =>
      highlight == _DayHighlight.start ||
      highlight == _DayHighlight.end ||
      highlight == _DayHighlight.startEnd;

  bool get _isInRange => highlight == _DayHighlight.inRange;

  @override
  Widget build(BuildContext context) {
    TextStyle textStyle;
    if (!enabled) {
      textStyle = style.outsideDayStyle;
    } else if (_isEndpoint) {
      textStyle = style.selectedDayStyle;
    } else if (_isInRange) {
      textStyle = style.inRangeDayStyle;
    } else if (isToday) {
      textStyle = style.todayTextStyle;
    } else if (outside) {
      textStyle = style.outsideDayStyle;
    } else {
      textStyle = style.dayStyle;
    }

    Color? background;
    Border? border;
    if (enabled && _isEndpoint) {
      background = style.selectedDayColor;
    } else if (enabled && _isInRange) {
      background = style.rangeBackgroundColor;
      border = Border.all(color: style.rangeBorderColor);
    } else if (enabled && isToday) {
      border = Border.all(color: style.todayColor, width: 1.5);
    }

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Center(
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 150),
            width: style.dayCellSize,
            height: style.dayCellSize,
            decoration: BoxDecoration(
              color: background,
              borderRadius: BorderRadius.circular(8),
              border: border,
            ),
            alignment: Alignment.center,
            child: Text(label, style: textStyle),
          ),
        ),
      ),
    );
  }
}
