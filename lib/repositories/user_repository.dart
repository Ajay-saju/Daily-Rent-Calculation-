import 'package:hive/hive.dart';
import '../models/user_model.dart';

class UserRepository {
  static const String boxName = 'users';

  Future<Box<User>> get _box async => await Hive.openBox<User>(boxName);

  Future<List<User>> getAllUsers() async {
    final box = await _box;
    return box.values.toList();
  }

  Future<User> createUser({
    required String name,
    required String mobileNumber,
    required String pin,
  }) async {
    final box = await _box;
    
    if (box.values.length >= 4) {
      throw Exception('Maximum 4 users allowed');
    }

    if (box.values.any((user) => user.mobileNumber == mobileNumber)) {
      throw Exception('User with this mobile number already exists');
    }

    final newUser = User(
      name: name,
      mobileNumber: mobileNumber,
      pin: pin,
      createdAt: DateTime.now(),
    );
    await box.add(newUser);
    return newUser;
  }

  Future<bool> verifyPin(User user, String pin) async {
    return user.pin == pin;
  }
}
