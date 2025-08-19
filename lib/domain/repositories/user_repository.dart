import '../entities/user.dart';

abstract class UserRepository {
  Future<List<User>> getAllUsers();
  Future<User?> getUserById(String id);
  Future<User?> getCurrentUser();
  Future<void> setCurrentUser(String userId);
}