import 'package:calendar_view/calendar_view.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('DateRangePicker hiển thị lịch ngày tiếng Việt', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(
            child: DateRangePicker(
              showArrow: false,
              initialRange: DateRange(
                start: DateTime(2028, 1, 16),
                end: DateTime(2028, 11, 16),
              ),
              onApply: (_) {},
            ),
          ),
        ),
      ),
    );

    expect(find.text('Hủy'), findsOneWidget);
    expect(find.text('Áp dụng'), findsOneWidget);
    expect(find.text('Tháng 1/2028'), findsOneWidget);
    expect(find.text('Tháng 11/2028'), findsOneWidget);
    expect(find.text('T2'), findsWidgets);
    expect(find.text('CN'), findsWidgets);

    await tester.tap(find.text('Tháng 1/2028'));
    await tester.pumpAndSettle();

    expect(find.text('2028'), findsWidgets);

    await tester.tap(find.text('2030'));
    await tester.pumpAndSettle();

    expect(find.text('Tháng 1/2030'), findsOneWidget);
    expect(find.text('Tháng 1/2028'), findsNothing);
  });

  testWidgets('Hủy tự đóng dialog', (tester) async {
    DateRange? result = DateRange(
      start: DateTime(2028, 1, 1),
      end: DateTime(2028, 1, 2),
    );

    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) {
            return TextButton(
              onPressed: () async {
                result = await showDateRangePickerDialog(
                  context: context,
                  initialRange: DateRange(
                    start: DateTime(2028, 1, 16),
                    end: DateTime(2028, 2, 16),
                  ),
                );
              },
              child: const Text('Mở'),
            );
          },
        ),
      ),
    );

    await tester.tap(find.text('Mở'));
    await tester.pumpAndSettle();
    expect(find.text('Hủy'), findsOneWidget);

    await tester.tap(find.text('Hủy'));
    await tester.pumpAndSettle();

    expect(find.text('Hủy'), findsNothing);
    expect(result, isNull);
  });

  test('DateRange.normalized đảo khi start > end', () {
    final range = DateRange.normalized(
      start: DateTime(2028, 11, 16),
      end: DateTime(2028, 1, 16),
    );
    expect(range.start, DateTime(2028, 1, 16));
    expect(range.end, DateTime(2028, 11, 16));
    expect(range.dayCount, 306);
  });
}
