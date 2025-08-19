import '../../domain/entities/user.dart';
import '../../domain/repositories/user_repository.dart';
import '../datasources/local_data_source.dart';

class UserRepositoryImpl implements UserRepository {
  final LocalDataSource dataSource;
  
  UserRepositoryImpl({required this.dataSource});
  
  @override
  Future<List<User>> getAllUsers() async {
    return await dataSource.getAllUsers();
  }
  
  @override
  Future<User?> getUserById(String id) async {
    return await dataSource.getUserById(id);
  }
    @override
  Future<User?> getCurrentUser() async {
    return await dataSource.getCurrentUser();
  }
  
  @override
  Future<void> setCurrentUser(String userId) async {
    await dataSource.setCurrentUser(userId);
  }
}