import 'package:hive/hive.dart';

part 'user_model.g.dart';

@HiveType(typeId: 0)
class User extends HiveObject {
  @HiveField(0)
  final String mobileNumber;

  @HiveField(1)
  final DateTime createdAt;

  User({required this.mobileNumber, required this.createdAt});
}
