import '../models/booking.dart';

// SlotService - handles time slot logic & availability
class SlotService {
  static const int totalCounters = 3;

  ///  CONFIG
  static const int openingHour = 9;
  static const int closingHour = 18;
  static const int slotInterval = 30;

  // Normalize date (remove time part)
  static DateTime _baseDate([DateTime? date]) {
    final now = date ?? DateTime.now();
    return DateTime(now.year, now.month, now.day);
  }

  ///  NORMALIZE TIME (REMOVE SECONDS)
  static DateTime _normalize(DateTime dt) {
    return DateTime(dt.year, dt.month, dt.day, dt.hour, dt.minute);
  }

  ///  Generate time slots (9 AM to 6 PM, every 30 mins)
  static List<DateTime> generateSlots({DateTime? date}) {
    final base = _baseDate(date);

    DateTime start = DateTime(base.year, base.month, base.day, openingHour, 0);
    DateTime end = DateTime(base.year, base.month, base.day, closingHour, 0);

    final slots = <DateTime>[];

    while (start.isBefore(end)) {
      slots.add(start);
      start = start.add(const Duration(minutes: slotInterval));
    }

    return slots;
  }

  /// Check if two bookings overlap (CORE LOGIC)
  static bool _hasOverlap({
    required DateTime start,
    required DateTime end,
    required Booking booking,
  }) {
    final s = _normalize(start);
    final e = _normalize(end);
    final bs = _normalize(booking.start);
    final be = _normalize(booking.end);

    return s.isBefore(be) && e.isAfter(bs);
  }

  /// Check if a counter is free (no overlapping booking)
  static bool _isCounterFree({
    required int counter,
    required DateTime start,
    required DateTime end,
    required List<Booking> bookings,
  }) {
    final counterBookings = bookings.where((b) => b.counterId == counter);

    for (final booking in counterBookings) {
      if (_hasOverlap(start: start, end: end, booking: booking)) {
        return false; //  blocked
      }
    }

    return true; // ✅ free
  }

  /// Get closing time of the day
  static DateTime _closingTime(DateTime date) {
    return DateTime(date.year, date.month, date.day, closingHour, 0);
  }

  ///  Check if slot is available (at least one counter free)
  static bool isSlotAvailable({
    required DateTime slotStart,
    required int duration,
    required List<Booking> bookings,
  }) {
    final start = _normalize(slotStart);
    final end = _normalize(start.add(Duration(minutes: duration)));

    ///  OUTSIDE BUSINESS HOURS
    if (end.isAfter(_closingTime(start))) return false;

    ///  CHECK EACH COUNTER
    for (int counter = 1; counter <= totalCounters; counter++) {
      if (_isCounterFree(
        counter: counter,
        start: start,
        end: end,
        bookings: bookings,
      )) {
        return true; // at least one counter free
      }
    }

    return false;
  }

  ///  Count how many counters are available
  static int availableCounters({
    required DateTime slotStart,
    required int duration,
    required List<Booking> bookings,
  }) {
    final start = _normalize(slotStart);
    final end = _normalize(start.add(Duration(minutes: duration)));

    if (end.isAfter(_closingTime(start))) return 0;

    int count = 0;

    for (int counter = 1; counter <= totalCounters; counter++) {
      if (_isCounterFree(
        counter: counter,
        start: start,
        end: end,
        bookings: bookings,
      )) {
        count++;
      }
    }

    return count;
  }

  ///  Get first available counter for booking
  static int? getAvailableCounter({
    required DateTime slotStart,
    required int duration,
    required List<Booking> bookings,
  }) {
    final start = _normalize(slotStart);
    final end = _normalize(start.add(Duration(minutes: duration)));

    if (end.isAfter(_closingTime(start))) return null;

    for (int counter = 1; counter <= totalCounters; counter++) {
      if (_isCounterFree(
        counter: counter,
        start: start,
        end: end,
        bookings: bookings,
      )) {
        return counter;
      }
    }

    return null;
  }
}
