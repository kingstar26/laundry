import '../models/user_model.dart';

class AuthService {
  // In a real app, this would connect to Firebase Auth
  // For now, we'll use a mock implementation
  
  UserModel? _currentUser;
  UserModel? get currentUser => _currentUser;

  Future<UserModel?> registerWithEmail({
    required String email,
    required String password,
    required String name,
    required String phoneNumber,
  }) async {
    // Mock registration
    await Future.delayed(const Duration(seconds: 1));
    _currentUser = UserModel(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      name: name,
      email: email,
      phoneNumber: phoneNumber,
      role: UserRole.customer,
      createdAt: DateTime.now(),
    );
    return _currentUser;
  }

  Future<UserModel?> registerWithPhone({
    required String phoneNumber,
    required String name,
    String? email,
  }) async {
    // Mock registration
    await Future.delayed(const Duration(seconds: 1));
    _currentUser = UserModel(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      name: name,
      email: email ?? '',
      phoneNumber: phoneNumber,
      role: UserRole.customer,
      createdAt: DateTime.now(),
    );
    return _currentUser;
  }

  Future<UserModel?> loginWithEmail({
    required String email,
    required String password,
  }) async {
    // Mock login
    await Future.delayed(const Duration(seconds: 1));
    _currentUser = UserModel(
      id: '1',
      name: 'Test User',
      email: email,
      phoneNumber: '+254700000000',
      role: UserRole.customer,
      createdAt: DateTime.now(),
    );
    return _currentUser;
  }

  Future<UserModel?> loginWithPhone({
    required String phoneNumber,
  }) async {
    // Mock login
    await Future.delayed(const Duration(seconds: 1));
    _currentUser = UserModel(
      id: '1',
      name: 'Test User',
      email: 'test@example.com',
      phoneNumber: phoneNumber,
      role: UserRole.customer,
      createdAt: DateTime.now(),
    );
    return _currentUser;
  }

  Future<void> logout() async {
    _currentUser = null;
  }

  Future<UserModel?> loginAsOwner({
    required String email,
    required String password,
  }) async {
    // Mock owner login
    await Future.delayed(const Duration(seconds: 1));
    _currentUser = UserModel(
      id: 'owner1',
      name: 'Laundry Owner',
      email: email,
      phoneNumber: '+254700000001',
      role: UserRole.owner,
      createdAt: DateTime.now(),
    );
    return _currentUser;
  }
}


