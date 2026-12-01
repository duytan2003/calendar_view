import 'package:material_ui/material_ui.dart';

import '../models/date_range.dart';
import '../theme/date_range_picker_style.dart';
import 'day_calendar_pane.dart';

/// Popover chọn khoảng ngày (2 lịch tháng cạnh nhau).
///
/// Highlight ngày đầu/cuối + tô dải range ở giữa.
/// Bấm tiêu đề tháng để mở lưới chọn năm (giống Material DatePicker).
class DateRangePicker extends StatefulWidget {
  const DateRangePicker({
    super.key,
    this.initialRange,
    this.firstDate,
    this.lastDate,
    this.enable = true,
    this.style = const DateRangePickerStyle(),
    this.cancelLabel = 'Hủy',
    this.applyLabel = 'Áp dụng',
    this.showArrow = true,
    this.firstYear = 2000,
    this.lastYear = 2300,
    required this.onApply,
    this.onCancel,
  });

  final DateRange? initialRange;

  /// Ngày sớm nhất được chọn (null = không giới hạn).
  final DateTime? firstDate;

  /// Ngày muộn nhất được chọn (null = không giới hạn).
  final DateTime? lastDate;

  /// `true` = cho phép chọn ngày, `false` = không cho chọn.
  final bool enable;

  final DateRangePickerStyle style;
  final String cancelLabel;
  final String applyLabel;
  final bool showArrow;
  final int firstYear;
  final int lastYear;
  final ValueChanged<DateRange> onApply;
  final VoidCallback? onCancel;

  @override
  State<DateRangePicker> createState() => _DateRangePickerState();
}

class _DateRangePickerState extends State<DateRangePicker> {
  DateTime? _start;
  DateTime? _end;
  late DateTime _leftMonth;
  late DateTime _rightMonth;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    final initial = widget.initialRange;
    _start = initial != null ? DayCalendarPane.dateOnly(initial.start) : null;
    _end = initial != null ? DayCalendarPane.dateOnly(initial.end) : null;

    if (_start != null) {
      _leftMonth = DateTime(_start!.year, _start!.month);
      final endMonth = _end != null
          ? DateTime(_end!.year, _end!.month)
          : _leftMonth;
      _rightMonth =
          endMonth.year == _leftMonth.year && endMonth.month == _leftMonth.month
          ? DateTime(_leftMonth.year, _leftMonth.month + 1)
          : endMonth;
    } else {
      _leftMonth = DateTime(now.year, now.month);
      _rightMonth = DateTime(now.year, now.month + 1);
    }
  }

  void _setLeftMonth(DateTime month) {
    setState(() {
      _leftMonth = DateTime(month.year, month.month);
      if (!_leftMonth.isBefore(_rightMonth)) {
        _rightMonth = DateTime(_leftMonth.year, _leftMonth.month + 1);
      }
    });
  }

  void _setRightMonth(DateTime month) {
    setState(() {
      _rightMonth = DateTime(month.year, month.month);
      if (!_rightMonth.isAfter(_leftMonth)) {
        _leftMonth = DateTime(_rightMonth.year, _rightMonth.month - 1);
      }
    });
  }

  void _onDaySelected(DateTime day) {
    if (!widget.enable) return;
    if (!DayCalendarPane.isDateEnabled(
      date: day,
      firstDate: widget.firstDate,
      lastDate: widget.lastDate,
      enable: widget.enable,
    )) {
      return;
    }

    setState(() {
      if (_start == null || (_start != null && _end != null)) {
        _start = day;
        _end = null;
      } else if (day.isBefore(_start!)) {
        _start = day;
        _end = null;
      } else {
        _end = day;
      }
    });
  }

  void _apply() {
    if (!widget.enable || _start == null) return;
    final end = _end ?? _start!;
    widget.onApply(DateRange.normalized(start: _start!, end: end));
  }

  void _cancel() => widget.onCancel?.call();

  int get _resolvedFirstYear => widget.firstDate?.year ?? widget.firstYear;

  int get _resolvedLastYear => widget.lastDate?.year ?? widget.lastYear;

  @override
  Widget build(BuildContext context) {
    final style = widget.style;
    final canApply = widget.enable && _start != null;

    return CustomPaint(
      painter: widget.showArrow
          ? _PopoverArrowPainter(
              color: style.backgroundColor,
              shadowColor: style.shadow.first.color,
            )
          : null,
      child: Container(
        width: 560,
        margin: EdgeInsets.only(top: widget.showArrow ? 10 : 0),
        decoration: BoxDecoration(
          color: style.backgroundColor,
          borderRadius: BorderRadius.circular(style.borderRadius),
          boxShadow: style.shadow,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 16, 12, 8),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: DayCalendarPane(
                      month: _leftMonth,
                      style: style,
                      selectedStart: _start,
                      selectedEnd: _end,
                      firstDate: widget.firstDate,
                      lastDate: widget.lastDate,
                      enable: widget.enable,
                      firstYear: _resolvedFirstYear,
                      lastYear: _resolvedLastYear,
                      onDaySelected: _onDaySelected,
                      onMonthChanged: _setLeftMonth,
                    ),
                  ),
                  Container(
                    width: 1,
                    height: 280,
                    margin: const EdgeInsets.symmetric(horizontal: 8),
                    color: style.dividerColor,
                  ),
                  Expanded(
                    child: DayCalendarPane(
                      month: _rightMonth,
                      style: style,
                      selectedStart: _start,
                      selectedEnd: _end,
                      firstDate: widget.firstDate,
                      lastDate: widget.lastDate,
                      enable: widget.enable,
                      firstYear: _resolvedFirstYear,
                      lastYear: _resolvedLastYear,
                      onDaySelected: _onDaySelected,
                      onMonthChanged: _setRightMonth,
                    ),
                  ),
                ],
              ),
            ),
            Divider(height: 1, thickness: 1, color: style.dividerColor),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  OutlinedButton(
                    onPressed: _cancel,
                    style: OutlinedButton.styleFrom(
                      foregroundColor: style.cancelButtonTextStyle.color,
                      side: BorderSide(color: style.borderColor),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 12,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(
                          style.buttonBorderRadius,
                        ),
                      ),
                    ),
                    child: Text(
                      widget.cancelLabel,
                      style: style.cancelButtonTextStyle,
                    ),
                  ),
                  const SizedBox(width: 8),
                  FilledButton(
                    onPressed: canApply ? _apply : null,
                    style: FilledButton.styleFrom(
                      backgroundColor: style.applyButtonColor,
                      disabledBackgroundColor: style.applyButtonColor
                          .withValues(alpha: 0.4),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 12,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(
                          style.buttonBorderRadius,
                        ),
                      ),
                    ),
                    child: Text(
                      widget.applyLabel,
                      style: style.applyButtonTextStyle,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PopoverArrowPainter extends CustomPainter {
  _PopoverArrowPainter({required this.color, required this.shadowColor});

  final Color color;
  final Color shadowColor;

  @override
  void paint(Canvas canvas, Size size) {
    const arrowWidth = 16.0;
    const arrowHeight = 10.0;
    final centerX = size.width / 2;

    final path = Path()
      ..moveTo(centerX - arrowWidth / 2, arrowHeight)
      ..lineTo(centerX, 0)
      ..lineTo(centerX + arrowWidth / 2, arrowHeight)
      ..close();

    canvas.drawShadow(path, shadowColor, 4, true);
    canvas.drawPath(path, Paint()..color = color);
  }

  @override
  bool shouldRepaint(covariant _PopoverArrowPainter oldDelegate) {
    return oldDelegate.color != color || oldDelegate.shadowColor != shadowColor;
  }
}

/// Hiển thị [DateRangePicker] dạng dialog.
Future<DateRange?> showDateRangePickerDialog({
  required BuildContext context,
  DateRange? initialRange,
  DateTime? firstDate,
  DateTime? lastDate,
  bool enable = true,
  DateRangePickerStyle style = const DateRangePickerStyle(),
  String cancelLabel = 'Hủy',
  String applyLabel = 'Áp dụng',
  int firstYear = 1900,
  int lastYear = 2100,
  bool barrierDismissible = true,
}) {
  return showDialog<DateRange>(
    context: context,
    barrierDismissible: barrierDismissible,
    barrierColor: Colors.black26,
    builder: (ctx) {
      return Dialog(
        backgroundColor: Colors.transparent,
        elevation: 0,
        insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
        child: DateRangePicker(
          initialRange: initialRange,
          firstDate: firstDate,
          lastDate: lastDate,
          enable: enable,
          style: style,
          cancelLabel: cancelLabel,
          applyLabel: applyLabel,
          firstYear: firstYear,
          lastYear: lastYear,
          showArrow: false,
          onApply: (range) => Navigator.of(ctx).pop(range),
          onCancel: () => Navigator.of(ctx).pop(),
        ),
      );
    },
  );
}

/// Hiển thị [DateRangePicker] dạng popover theo vị trí.
Future<DateRange?> showDateRangePopover({
  required BuildContext context,
  required RelativeRect position,
  DateRange? initialRange,
  DateTime? firstDate,
  DateTime? lastDate,
  bool enable = true,
  DateRangePickerStyle style = const DateRangePickerStyle(),
  String cancelLabel = 'Hủy',
  String applyLabel = 'Áp dụng',
  int firstYear = 1900,
  int lastYear = 2100,
}) {
  return showMenu<DateRange>(
    context: context,
    position: position,
    color: Colors.transparent,
    elevation: 0,
    constraints: const BoxConstraints(minWidth: 560, maxWidth: 560),
    items: [
      PopupMenuItem<DateRange>(
        enabled: false,
        padding: EdgeInsets.zero,
        child: DateRangePicker(
          initialRange: initialRange,
          firstDate: firstDate,
          lastDate: lastDate,
          enable: enable,
          style: style,
          cancelLabel: cancelLabel,
          applyLabel: applyLabel,
          firstYear: firstYear,
          lastYear: lastYear,
          showArrow: true,
          onApply: (range) => Navigator.of(context).pop(range),
          onCancel: () => Navigator.of(context).pop(),
        ),
      ),
    ],
  );
}
