import 'package:hive/hive.dart';

part 'user_model.g.dart';

@HiveType(typeId: 0)
class User extends HiveObject {
  @HiveField(0)
  final String mobileNumber;

  @HiveField(1)
  final DateTime createdAt;

  @HiveField(2)
  final String name;

  @HiveField(3)
  final String pin;

  User({
    required this.mobileNumber,
    required this.createdAt,
    required this.name,
    required this.pin,
  });
}
