import 'package:calendar_view/calendar_view.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Calendar View',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF4F46E5)),
        useMaterial3: true,
      ),
      home: const ExamplePage(),
    );
  }
}

class ExamplePage extends StatefulWidget {
  const ExamplePage({super.key});

  @override
  State<ExamplePage> createState() => _ExamplePageState();
}

class _ExamplePageState extends State<ExamplePage> {
  DateRange _range = DateRange(
    start: DateTime(2028, 1, 16),
    end: DateTime(2028, 11, 16),
  );
  bool _showPicker = true;

  String get _rangeLabel =>
      '${DayCalendarPane.formatDate(_range.start)} → '
      '${DayCalendarPane.formatDate(_range.end)}';

  Future<void> _openDialog() async {
    final result = await showDateRangePickerDialog(
      context: context,
      initialRange: _range,
    );
    if (result != null) setState(() => _range = result);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF3F4F6),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 600),
              child: Column(
                children: [
                  const Text(
                    'Calendar View',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF111827),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    _rangeLabel,
                    style: const TextStyle(
                      fontSize: 15,
                      color: Color(0xFF6B7280),
                    ),
                  ),
                  Text(
                    '${_range.dayCount} ngày',
                    style: const TextStyle(
                      fontSize: 13,
                      color: Color(0xFF9CA3AF),
                    ),
                  ),
                  const SizedBox(height: 24),
                  Material(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(8),
                    child: InkWell(
                      onTap: () => setState(() => _showPicker = !_showPicker),
                      borderRadius: BorderRadius.circular(8),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 12,
                        ),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: const Color(0xFFE5E7EB)),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.calendar_month_outlined,
                              size: 18,
                              color: Color(0xFF374151),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              _rangeLabel,
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w500,
                                color: Color(0xFF111827),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Icon(
                              _showPicker
                                  ? Icons.keyboard_arrow_up
                                  : Icons.keyboard_arrow_down,
                              size: 18,
                              color: const Color(0xFF6B7280),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  if (_showPicker) ...[
                    const SizedBox(height: 12),
                    DateRangePicker(
                      initialRange: _range,
                      showArrow: true,
                      onApply: (range) {
                        setState(() {
                          _range = range;
                          _showPicker = false;
                        });
                      },
                      onCancel: () => setState(() => _showPicker = false),
                    ),
                  ],
                  const SizedBox(height: 24),
                  TextButton(
                    onPressed: _openDialog,
                    child: const Text('Hoặc mở dạng dialog'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
