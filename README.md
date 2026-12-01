# calendar_view

Package Flutter chọn **khoảng ngày** (date range) với giao diện song ngữ lịch tháng, tối giản và dễ tùy biến.

Hai tháng cạnh nhau · tô range rõ ràng · chọn năm kiểu Material · tiếng Việt sẵn

---

## Tính năng

- **2 lịch tháng** song song — chọn ngày bắt đầu / kết thúc nhanh
- **Range highlight** — ngày đầu/cuối nổi bật, các ngày giữa được tô nhẹ
- **Chọn năm** — bấm tiêu đề tháng để mở lưới năm (giống Material DatePicker)
- **Giới hạn khoảng** — `firstDate` / `lastDate`
- **Bật / tắt chọn** — `enable` (mặc định `true`)
- **Tuần bắt đầu Thứ 2** — `T2 → CN`
- **Ẩn ngày ngoài tháng** — lưới gọn, chỉ hiện ngày thuộc tháng đang xem
- **Tuỳ chỉnh style** — màu, typography, kích thước ô qua `DateRangePickerStyle`
- **Hiển thị linh hoạt** — widget nhúng, dialog hoặc popover

---

## Cài đặt

Thêm vào `pubspec.yaml`:

```yaml
dependencies:
  calendar_view:
    path: ../calendar_view   # hoặc git / pub khi publish
```

```bash
flutter pub get
```

---

## Dùng nhanh

```dart
import 'package:calendar_view/calendar_view.dart';
import 'package:material_ui/material_ui.dart';

DateRangePicker(
  initialRange: DateRange(
    start: DateTime(2026, 1, 16),
    end: DateTime(2026, 2, 12),
  ),
  firstDate: DateTime(2020),
  lastDate: DateTime(2035, 12, 31),
  enable: true,
  onApply: (range) {
    debugPrint('${range.start} → ${range.end}');
  },
  onCancel: () {},
)
```

### Mở dạng dialog

```dart
final result = await showDateRangePickerDialog(
  context: context,
  initialRange: currentRange,
  firstDate: DateTime(2020),
  lastDate: DateTime(2035, 12, 31),
);

if (result != null) {
  // dùng result.start / result.end
}
```

### Mở dạng popover

```dart
final result = await showDateRangePopover(
  context: context,
  position: relativeRect, // RelativeRect theo vị trí nút
  initialRange: currentRange,
);
```

---

## API chính

| Thành phần | Mô tả |
|---|---|
| `DateRangePicker` | Widget chọn khoảng ngày (2 tháng) |
| `DateRange` | Model `start` / `end`, có `dayCount`, `normalized` |
| `DateRangePickerStyle` | Token màu, chữ, kích thước ô |
| `DayCalendarPane` | Lưới 1 tháng (dùng nội bộ / mở rộng) |
| `showDateRangePickerDialog` | Helper mở dialog |
| `showDateRangePopover` | Helper mở popover |

### Tham số hữu ích

```dart
DateRangePicker(
  initialRange: ...,
  firstDate: DateTime?,   // ngày sớm nhất được chọn
  lastDate: DateTime?,    // ngày muộn nhất được chọn
  enable: true,           // false = không cho chọn
  showArrow: true,        // mũi tên popover
  cancelLabel: 'Hủy',
  applyLabel: 'Áp dụng',
  style: DateRangePickerStyle(...),
  onApply: (DateRange range) {},
  onCancel: () {},
)
```

---

## Tuỳ chỉnh giao diện

```dart
DateRangePicker(
  style: const DateRangePickerStyle(
    selectedDayColor: Color(0xFF0EA5E9),
    rangeBackgroundColor: Color(0xFFE0F2FE),
    applyButtonColor: Color(0xFF0EA5E9),
    dayCellSize: 34,
  ),
  onApply: (_) {},
)
```

---

## Chạy demo

```bash
flutter run
```

Mở app demo trong `lib/main.dart` để thử popover và dialog.

---

## Cấu trúc

```
lib/
├── calendar_view.dart          # export công khai
└── src/
    ├── models/date_range.dart
    ├── theme/date_range_picker_style.dart
    └── widgets/
        ├── date_range_picker.dart
        └── day_calendar_pane.dart
```

---

## License

MIT — dùng tự do cho dự án cá nhân và thương mại.
