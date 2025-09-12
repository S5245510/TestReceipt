import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/api_service.dart';

class UserProvider with ChangeNotifier {
  Map<String, dynamic>? _user;
  bool _isLoggedIn = false;
  bool _isLoading = false;
  String? _error;

  // Getters
  Map<String, dynamic>? get user => _user;
  bool get isLoggedIn => _isLoggedIn;
  bool get isLoading => _isLoading;
  String? get error => _error;
  int? get userId => _user?['id'];
  String? get userEmail => _user?['email'];

  // Initialize user session
  Future<void> initialize() async {
    await _loadUserFromStorage();
  }

  // Register new user
  Future<bool> register(String email, String password) async {
    if (email.isEmpty || password.isEmpty) {
      _setError('Email and password are required');
      return false;
    }

    if (password.length < 6) {
      _setError('Password must be at least 6 characters');
      return false;
    }

    try {
      _setLoading(true);
      final response = await ApiService.registerUser(email, password);
      
      if (response['user'] != null) {
        _user = response['user'];
        _isLoggedIn = true;
        await _saveUserToStorage();
        _clearError();
        return true;
      } else {
        _setError('Registration failed');
        return false;
      }
    } catch (e) {
      _setError('Registration failed: ${e.toString()}');
      return false;
    } finally {
      _setLoading(false);
    }
  }

  // Login user
  Future<bool> login(String email, String password) async {
    if (email.isEmpty || password.isEmpty) {
      _setError('Email and password are required');
      return false;
    }

    try {
      _setLoading(true);
      final response = await ApiService.loginUser(email, password);
      
      if (response['user'] != null) {
        _user = response['user'];
        _isLoggedIn = true;
        await _saveUserToStorage();
        _clearError();
        return true;
      } else {
        _setError('Login failed');
        return false;
      }
    } catch (e) {
      _setError('Login failed: ${e.toString()}');
      return false;
    } finally {
      _setLoading(false);
    }
  }

  // Logout user
  Future<void> logout() async {
    try {
      _setLoading(true);
      
      // Clear user data
      _user = null;
      _isLoggedIn = false;
      
      // Remove from storage
      await _removeUserFromStorage();
      
      _clearError();
    } catch (e) {
      _setError('Logout failed: ${e.toString()}');
    } finally {
      _setLoading(false);
    }
  }

  // Update user profile
  Future<bool> updateProfile(String email) async {
    if (_user == null || !_isLoggedIn) {
      _setError('User not logged in');
      return false;
    }

    if (email.isEmpty) {
      _setError('Email is required');
      return false;
    }

    try {
      _setLoading(true);
      final response = await ApiService.getUser(_user!['id']);
      
      if (response != null) {
        _user = response;
        await _saveUserToStorage();
        _clearError();
        return true;
      } else {
        _setError('Profile update failed');
        return false;
      }
    } catch (e) {
      _setError('Profile update failed: ${e.toString()}');
      return false;
    } finally {
      _setLoading(false);
    }
  }

  // Get user statistics
  Future<Map<String, dynamic>?> getUserStats() async {
    if (_user == null || !_isLoggedIn) return null;

    try {
      return await ApiService.getUserStats(_user!['id']);
    } catch (e) {
      _setError('Failed to load user stats: ${e.toString()}');
      return null;
    }
  }

  // Delete user account
  Future<bool> deleteAccount() async {
    if (_user == null || !_isLoggedIn) {
      _setError('User not logged in');
      return false;
    }

    try {
      _setLoading(true);
      
      // Note: In a real app, you'd call the delete API endpoint
      // For now, just logout
      await logout();
      
      _clearError();
      return true;
    } catch (e) {
      _setError('Account deletion failed: ${e.toString()}');
      return false;
    } finally {
      _setLoading(false);
    }
  }

  // Check if user email is verified (placeholder)
  bool get isEmailVerified => true; // For demo purposes

  // Get user display name
  String get displayName {
    if (_user == null) return 'Guest';
    return _user!['email']?.split('@')[0] ?? 'User';
  }

  // Get user initials
  String get userInitials {
    if (_user == null) return 'G';
    final email = _user!['email'] ?? '';
    if (email.isEmpty) return 'U';
    return email[0].toUpperCase();
  }

  // Check if user has been active recently
  bool get isRecentUser {
    if (_user == null) return false;
    final createdAt = DateTime.tryParse(_user!['created_at'] ?? '');
    if (createdAt == null) return false;
    
    final daysSinceJoined = DateTime.now().difference(createdAt).inDays;
    return daysSinceJoined <= 30; // Within last 30 days
  }

  // Private helper methods
  void _setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }

  void _setError(String error) {
    _error = error;
    notifyListeners();
  }

  void _clearError() {
    _error = null;
    notifyListeners();
  }

  // Storage methods
  Future<void> _saveUserToStorage() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      if (_user != null) {
        await prefs.setString('user_id', _user!['id'].toString());
        await prefs.setString('user_email', _user!['email'] ?? '');
        await prefs.setBool('is_logged_in', true);
      }
    } catch (e) {
      debugPrint('Failed to save user to storage: $e');
    }
  }

  Future<void> _loadUserFromStorage() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final isLoggedIn = prefs.getBool('is_logged_in') ?? false;
      
      if (isLoggedIn) {
        final userId = prefs.getString('user_id');
        final userEmail = prefs.getString('user_email');
        
        if (userId != null && userEmail != null) {
          _user = {
            'id': int.tryParse(userId) ?? 0,
            'email': userEmail,
          };
          _isLoggedIn = true;
          notifyListeners();
        }
      }
    } catch (e) {
      debugPrint('Failed to load user from storage: $e');
    }
  }

  Future<void> _removeUserFromStorage() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove('user_id');
      await prefs.remove('user_email');
      await prefs.setBool('is_logged_in', false);
    } catch (e) {
      debugPrint('Failed to remove user from storage: $e');
    }
  }

  // Guest user functionality
  void loginAsGuest() {
    _user = {
      'id': 0,
      'email': 'guest@recipe-app.com',
    };
    _isLoggedIn = false; // Guest is not technically logged in
    _clearError();
    notifyListeners();
  }

  bool get isGuestUser => _user?['id'] == 0;

  // Validation helpers
  static bool isValidEmail(String email) {
    return RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(email);
  }

  static bool isValidPassword(String password) {
    return password.length >= 6;
  }

  static String? validateEmail(String? email) {
    if (email == null || email.isEmpty) {
      return 'Email is required';
    }
    if (!isValidEmail(email)) {
      return 'Please enter a valid email';
    }
    return null;
  }

  static String? validatePassword(String? password) {
    if (password == null || password.isEmpty) {
      return 'Password is required';
    }
    if (!isValidPassword(password)) {
      return 'Password must be at least 6 characters';
    }
    return null;
  }
}