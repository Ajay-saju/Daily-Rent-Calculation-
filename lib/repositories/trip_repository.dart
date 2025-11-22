import 'package:hive/hive.dart';
import '../models/daily_record_model.dart';

class TripRepository {
  static const String boxName = 'daily_records';

  Future<Box<DailyRecord>> get _box async => await Hive.openBox<DailyRecord>(boxName);

  Future<void> saveDailyRecord(DailyRecord record) async {
    final box = await _box;
    await box.add(record);
  }

  Future<int> getWeeklyTrips(String mobileNumber) async {
    final box = await _box;
    final now = DateTime.now();
    
    // Find the last reset point (Sunday 4 AM)
    DateTime lastResetPoint = _getLastResetPoint(now);

    // Filter records for this user after the reset point
    final weeklyRecords = box.values.where((record) {
      return record.mobileNumber == mobileNumber &&
             record.date.isAfter(lastResetPoint);
    });

    // Sum total rides
    int totalTrips = 0;
    for (var record in weeklyRecords) {
      totalTrips += record.totalRides;
    }
    return totalTrips;
  }

  DateTime _getLastResetPoint(DateTime now) {
    // Weekday 7 is Sunday in Dart
    if (now.weekday == DateTime.sunday) {
      if (now.hour >= 4) {
        // Today is Sunday and it's past 4 AM, so the reset was today at 4 AM
        return DateTime(now.year, now.month, now.day, 4, 0, 0);
      } else {
        // Today is Sunday but before 4 AM, so reset was last Sunday
        final lastSunday = now.subtract(const Duration(days: 7));
        return DateTime(lastSunday.year, lastSunday.month, lastSunday.day, 4, 0, 0);
      }
    } else {
      // Not Sunday, go back to last Sunday
      int daysSinceSunday = now.weekday; // Mon=1 ... Sat=6
      // If now is Mon(1), we want last Sunday (1 day ago? No, Mon-Sun is 1 day diff?)
      // DateTime.sunday is 7.
      // If Mon(1), last Sunday was 1 day ago? No.
      // Subtract (now.weekday) days?
      // Mon(1) - 1 = Sun? No, Mon(1) - 1 day = Sun. Correct.
      // Tue(2) - 2 days = Sun. Correct.
      // Sat(6) - 6 days = Sun. Correct.
      final lastSunday = now.subtract(Duration(days: now.weekday));
      return DateTime(lastSunday.year, lastSunday.month, lastSunday.day, 4, 0, 0);
    }
  }
}
