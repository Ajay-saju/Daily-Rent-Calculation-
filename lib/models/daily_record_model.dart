import 'package:hive/hive.dart';

part 'daily_record_model.g.dart';

@HiveType(typeId: 1)
class DailyRecord extends HiveObject {
  @HiveField(0)
  final String id; // unique id, e.g., uuid or timestamp

  @HiveField(1)
  final String mobileNumber;

  @HiveField(2)
  final DateTime date;

  @HiveField(3)
  final double totalEarnings;

  @HiveField(4)
  final double cashCollected;

  @HiveField(5)
  final double totalTolls;

  @HiveField(6)
  final int totalRides;

  @HiveField(7)
  final double ridesRates;

  // Calculated fields stored for history
  @HiveField(8)
  final double excessCash;

  @HiveField(9)
  final double serviceFees;

  DailyRecord({
    required this.id,
    required this.mobileNumber,
    required this.date,
    required this.totalEarnings,
    required this.cashCollected,
    required this.totalTolls,
    required this.totalRides,
    required this.ridesRates,
    required this.excessCash,
    required this.serviceFees,
  });
}
