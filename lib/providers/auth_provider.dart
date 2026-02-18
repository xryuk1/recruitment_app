import 'dart:typed_data';
import 'package:flutter/material.dart';
import '../data/models/user.dart';
import '../data/services/auth_service.dart';

class AuthProvider extends ChangeNotifier {
  final AuthService _authService = AuthService();

  User? _currentUser;
  bool _isLoading = false;
  String? _errorMessage;

  User? get currentUser => _currentUser;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  bool get isLoggedIn => _currentUser != null;

  String? get userRole => _currentUser?.type;
  bool get isEmployee => _currentUser?.isEmployee ?? false;
  bool get isCompany => _currentUser?.isCompany ?? false;

  Future<void> initialize() async {
    _isLoading = true;
    notifyListeners();

    try {
      _currentUser = await _authService.getCurrentUser();
    } catch (e) {
      _currentUser = null;
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<bool> login(String email, String password) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final result = await _authService.login(email: email, password: password);

      if (result['success']) {
        final data = result['data'];
        _currentUser = User.fromJson(data['user'] ?? data);
        _isLoading = false;
        notifyListeners();
        return true;
      } else {
        _errorMessage = result['message'];
        _isLoading = false;
        notifyListeners();
        return false;
      }
    } catch (e) {
      _errorMessage = 'Erreur de connexion';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> register({
    required Map<String, dynamic> userData,
    Map<String, dynamic>? resumeData,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final result = await _authService.register(
        userData: userData,
        resumeData: resumeData,
      );

      if (result['success']) {
        final data = result['data'];

        if (data['user'] != null) {
          _currentUser = User.fromJson(data['user']);
        } else {

          _currentUser = User(
            id: data['userId'] ?? '',
            name: userData['name'] ?? '',
            email: userData['email'] ?? '',
            type: userData['type'] ?? 'employee',
          );
        }
        _isLoading = false;
        notifyListeners();
        return true;
      } else {
        _errorMessage = result['message'];
        _isLoading = false;
        notifyListeners();
        return false;
      }
    } catch (e) {
      _errorMessage = 'Erreur lors de l\'inscription';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<void> refreshProfile() async {
    try {
      final result = await _authService.getProfile();
      if (result['success']) {
        _currentUser = User.fromJson(result['data']['user']);
        notifyListeners();
      }
    } catch (_) {}
  }

  Future<bool> uploadAvatar({
    required Uint8List bytes,
    required String filename,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final result = await _authService.uploadAvatar(
        bytes: bytes,
        filename: filename,
      );
      _isLoading = false;

      if (result['success']) {
        if (_currentUser != null) {
          _currentUser = _currentUser!.copyWith(avatar: result['avatarPath']);
        }
        notifyListeners();
        return true;
      } else {
        _errorMessage = result['message'];
        notifyListeners();
        return false;
      }
    } catch (e) {
      _isLoading = false;
      _errorMessage = 'Erreur lors de l\'upload';
      notifyListeners();
      return false;
    }
  }

  Future<bool> uploadIdentityPic({
    required Uint8List bytes,
    required String filename,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final result = await _authService.uploadIdentityPic(
        bytes: bytes,
        filename: filename,
      );
      _isLoading = false;

      if (result['success']) {
        if (_currentUser != null) {
          _currentUser = _currentUser!.copyWith(
            identityPic: result['identityPicPath'],
          );
        }
        notifyListeners();
        return true;
      } else {
        _errorMessage = result['message'];
        notifyListeners();
        return false;
      }
    } catch (e) {
      _isLoading = false;
      _errorMessage = 'Erreur lors de l\'upload';
      notifyListeners();
      return false;
    }
  }

  Future<void> logout() async {
    await _authService.logout();
    _currentUser = null;
    notifyListeners();
  }
}