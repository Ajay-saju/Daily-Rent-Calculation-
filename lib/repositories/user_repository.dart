import 'package:hive/hive.dart';
import '../models/user_model.dart';

class UserRepository {
  static const String boxName = 'users';

  Future<Box<User>> get _box async => await Hive.openBox<User>(boxName);

  Future<User> loginOrRegister(String mobileNumber) async {
    final box = await _box;
    
    try {
      final existingUser = box.values.firstWhere(
        (user) => user.mobileNumber == mobileNumber,
      );
      return existingUser;
    } catch (e) {
      // User not found, create new
      final newUser = User(
        mobileNumber: mobileNumber,
        createdAt: DateTime.now(),
      );
      await box.add(newUser);
      return newUser;
    }
  }
}
