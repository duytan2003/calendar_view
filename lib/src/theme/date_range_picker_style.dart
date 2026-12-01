import 'package:material_ui/material_ui.dart';

/// Token giao diện cho [DateRangePicker], theo design lịch ngày.
class DateRangePickerStyle {
  const DateRangePickerStyle({
    this.backgroundColor = Colors.white,
    this.borderColor = const Color(0xFFE5E7EB),
    this.dividerColor = const Color(0xFFE5E7EB),
    this.monthHeaderStyle = const TextStyle(
      fontSize: 14,
      fontWeight: FontWeight.w600,
      color: Color(0xFF111827),
    ),
    this.weekdayStyle = const TextStyle(
      fontSize: 12,
      fontWeight: FontWeight.w700,
      color: Color(0xFF9CA3AF),
    ),
    this.dayStyle = const TextStyle(
      fontSize: 13,
      fontWeight: FontWeight.w500,
      color: Color(0xFF111827),
    ),
    this.outsideDayStyle = const TextStyle(
      fontSize: 13,
      fontWeight: FontWeight.w500,
      color: Color(0xFFD1D5DB),
    ),
    this.selectedDayStyle = const TextStyle(
      fontSize: 13,
      fontWeight: FontWeight.w600,
      color: Colors.white,
    ),
    this.inRangeDayStyle = const TextStyle(
      fontSize: 13,
      fontWeight: FontWeight.w600,
      color: Color(0xFF0284C7),
    ),
    this.selectedDayColor = const Color(0xFF0EA5E9),
    this.rangeBackgroundColor = const Color(0xFFE0F2FE),
    this.rangeBorderColor = const Color(0xFFBAE6FD),
    this.todayColor = const Color(0xFF0EA5E9),
    this.todayTextStyle = const TextStyle(
      fontSize: 13,
      fontWeight: FontWeight.w600,
      color: Color(0xFF0EA5E9),
    ),
    this.navIconColor = const Color(0xFF6B7280),
    this.applyButtonColor = const Color(0xFF0EA5E9),
    this.applyButtonTextStyle = const TextStyle(
      fontSize: 14,
      fontWeight: FontWeight.w600,
      color: Colors.white,
    ),
    this.cancelButtonTextStyle = const TextStyle(
      fontSize: 14,
      fontWeight: FontWeight.w500,
      color: Color(0xFF374151),
    ),
    this.borderRadius = 12,
    this.buttonBorderRadius = 8,
    this.dayCellSize = 34,
    this.shadow = const [
      BoxShadow(color: Color(0x1A000000), blurRadius: 24, offset: Offset(0, 8)),
    ],
  });

  final Color backgroundColor;
  final Color borderColor;
  final Color dividerColor;
  final TextStyle monthHeaderStyle;
  final TextStyle weekdayStyle;
  final TextStyle dayStyle;
  final TextStyle outsideDayStyle;
  final TextStyle selectedDayStyle;
  final TextStyle inRangeDayStyle;
  final Color selectedDayColor;
  final Color rangeBackgroundColor;
  final Color rangeBorderColor;
  final Color todayColor;
  final TextStyle todayTextStyle;
  final Color navIconColor;
  final Color applyButtonColor;
  final TextStyle applyButtonTextStyle;
  final TextStyle cancelButtonTextStyle;
  final double borderRadius;
  final double buttonBorderRadius;
  final double dayCellSize;
  final List<BoxShadow> shadow;
}
