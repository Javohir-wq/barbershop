import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

class BookingItem {
  final String serviceName;
  final int price;
  final String date;
  final String time;

  const BookingItem({
    required this.serviceName,
    required this.price,
    required this.date,
    this.time = '',
  });

  String get dateTimeLabel => time.isEmpty ? date : '$date $time';

  Map<String, dynamic> toMap() => {
        'serviceName': serviceName,
        'price': price,
        'date': date,
        'time': time,
      };

  factory BookingItem.fromMap(Map<String, dynamic> map) => BookingItem(
        serviceName: map['serviceName'] as String? ?? '',
        price: (map['price'] as num?)?.toInt() ?? 0,
        date: map['date'] as String? ?? '',
        time: map['time'] as String? ?? '',
      );
}

class BookingsStore extends ChangeNotifier {
  static const _kBookings = 'bookings';

  final List<BookingItem> bookings = [];

  Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_kBookings);
    bookings.clear();
    if (raw != null && raw.isNotEmpty) {
      try {
        bookings.addAll(
          (jsonDecode(raw) as List).map(
            (e) => BookingItem.fromMap(Map<String, dynamic>.from(e as Map)),
          ),
        );
      } catch (_) {
        // Ignore broken cache.
      }
    }
    notifyListeners();
  }

  Future<void> addBooking({
    required String serviceName,
    required int price,
    required String date,
    String time = '',
  }) async {
    bookings.add(
      BookingItem(serviceName: serviceName, price: price, date: date, time: time),
    );
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _kBookings,
      jsonEncode(bookings.map((e) => e.toMap()).toList()),
    );
  }
}

final BookingsStore bookingsStore = BookingsStore();
