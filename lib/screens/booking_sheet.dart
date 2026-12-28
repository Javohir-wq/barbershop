import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';

import '../data.dart';
import '../services/bookings_store.dart';
import '../services/notification_store.dart';
import '../services/schedule_store.dart';
import '../theme.dart';
import '../widgets/common.dart';

String _two(int v) => v.toString().padLeft(2, '0');

void showBookingSheet(
  BuildContext context,
  ServiceItem service,
  ScaffoldMessengerState messenger,
) {
  final serviceLabel = context.tr(service.name);
  final bookedLabel = context.tr(
    'booked_msg',
    namedArgs: {'name': serviceLabel},
  );
  int selectedDay = 0;
  String? selectedTime;

  showModalBottomSheet<void>(
    context: context,
    backgroundColor: Colors.transparent,
    isScrollControlled: true,
    builder: (sheetContext) {
      return StatefulBuilder(
        builder: (ctx, setSheetState) {
          final now = DateTime.now();
          final days = List.generate(7, (i) => now.add(Duration(days: i)));
          final selectedDate = days[selectedDay];
          final dateStr =
              '${_two(selectedDate.day)}.${_two(selectedDate.month)}.${selectedDate.year}';
          final bookedTimes = bookingsStore.bookings
              .where((b) => b.date == dateStr)
              .map((b) => b.time)
              .toSet();
          final available = scheduleStore.slots
              .where((s) => !bookedTimes.contains(s))
              .toList();

          return Container(
            decoration: BoxDecoration(
              color: sheetContext.card,
              borderRadius:
                  const BorderRadius.vertical(top: Radius.circular(28)),
            ),
            padding: EdgeInsets.fromLTRB(
              20,
              12,
              20,
              20 + MediaQuery.of(sheetContext).padding.bottom,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: sheetContext.border,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  sheetContext.tr('book_choose_date'),
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: sheetContext.textColor,
                  ),
                ),
                const SizedBox(height: 10),
                SizedBox(
                  height: 62,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: days.length,
                    separatorBuilder: (_, _) => const SizedBox(width: 8),
                    itemBuilder: (_, i) {
                      final d = days[i];
                      final sel = i == selectedDay;
                      return GestureDetector(
                        onTap: () => setSheetState(() {
                          selectedDay = i;
                          selectedTime = null;
                        }),
                        child: Container(
                          width: 58,
                          decoration: BoxDecoration(
                            color: sel ? AppColors.red : sheetContext.card2,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                              color: sel ? AppColors.red : sheetContext.border,
                            ),
                          ),
                          alignment: Alignment.center,
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                _two(d.day),
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w800,
                                  color: sel ? Colors.white : sheetContext.textColor,
                                ),
                              ),
                              Text(
                                _two(d.month),
                                style: TextStyle(
                                  fontSize: 11,
                                  color: sel ? Colors.white70 : sheetContext.muted,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  sheetContext.tr('book_choose_time'),
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: sheetContext.textColor,
                  ),
                ),
                const SizedBox(height: 10),
                if (available.isEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    child: Text(
                      sheetContext.tr('book_no_slots'),
                      style: TextStyle(
                        fontSize: 13,
                        color: sheetContext.muted,
                      ),
                    ),
                  )
                else
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final slot in available)
                        GestureDetector(
                          onTap: () =>
                              setSheetState(() => selectedTime = slot),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 14, vertical: 10),
                            decoration: BoxDecoration(
                              color: selectedTime == slot
                                  ? AppColors.red
                                  : sheetContext.card2,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: selectedTime == slot
                                    ? AppColors.red
                                    : sheetContext.border,
                              ),
                            ),
                            child: Text(
                              slot,
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: selectedTime == slot
                                    ? Colors.white
                                    : sheetContext.textColor,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                const SizedBox(height: 20),
                RedButton(
                  label: sheetContext.tr('book_confirm'),
                  showArrow: true,
                  onTap: () async {
                    if (selectedTime == null) {
                      ScaffoldMessenger.of(sheetContext).showSnackBar(
                        SnackBar(
                          content: Text(
                            sheetContext.tr('book_select_time_first'),
                          ),
                          backgroundColor: AppColors.red,
                          behavior: SnackBarBehavior.floating,
                        ),
                      );
                      return;
                    }
                    Navigator.pop(sheetContext);
                    final bookedTime = selectedTime!;
                    await bookingsStore.addBooking(
                      serviceName: service.name,
                      price: service.price,
                      date: dateStr,
                      time: bookedTime,
                    );
                    await notificationStore.add(
                      titleKey: 'notif_booking_title',
                      bodyKey: 'notif_booking_body',
                      args: {
                        'service': serviceLabel,
                        'date': dateStr,
                        'time': bookedTime,
                      },
                    );
                    messenger.showSnackBar(
                      SnackBar(
                        content: Text(bookedLabel),
                        backgroundColor: AppColors.red,
                        behavior: SnackBarBehavior.floating,
                      ),
                    );
                  },
                ),
              ],
            ),
          );
        },
      );
    },
  );
}