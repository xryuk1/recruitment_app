import 'dart:convert';
import 'dart:typed_data';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user.dart';
import '../../core/constants/api_constants.dart';
import '../../core/constants/app_constants.dart';

class AuthService {

  Future<Map<String, dynamic>> register({
    required Map<String, dynamic> userData,
    Map<String, dynamic>? resumeData,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('${ApiConstants.baseUrl}${ApiConstants.signup}'),
        headers: ApiConstants.headers(),
        body: jsonEncode({'user': userData, 'resume': resumeData ?? {}}),
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 200 || response.statusCode == 201) {
        final token = data['token']?.toString();
        if (token != null) {
          final userInfo = (data['user'] is Map<String, dynamic>)
              ? data['user'] as Map<String, dynamic>
              : {
                  '_id': (data['userId'] ?? data['id'] ?? '').toString(),
                  'id': (data['userId'] ?? data['id'] ?? '').toString(),
                  'type': (data['type'] ?? userData['type'] ?? 'employee')
                      .toString(),
                  'email': userData['email']?.toString(),
                  'name': userData['name']?.toString(),
                };
          await _saveAuthData(token, userInfo);
        }
        return {'success': true, 'data': data};
      } else {
        return {
          'success': false,
          'message': data['message'] ?? 'Erreur lors de l\'inscription',
        };
      }
    } catch (e) {
      return {'success': false, 'message': 'Erreur de connexion: $e'};
    }
  }

  Future<Map<String, dynamic>> login({
    required String email,
    required String password,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('${ApiConstants.baseUrl}${ApiConstants.login}'),
        headers: ApiConstants.headers(),
        body: jsonEncode({'email': email, 'password': password}),
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 200 || response.statusCode == 201) {
        final token = data['token']?.toString();
        if (token != null) {

          final userData = data['user'] ?? data;
          await _saveAuthData(token, userData);
        }
        return {'success': true, 'data': data};
      } else {
        return {
          'success': false,
          'message': data['message'] ?? 'Email ou mot de passe incorrect',
        };
      }
    } catch (e) {
      return {'success': false, 'message': 'Erreur de connexion: $e'};
    }
  }

  Future<void> _saveAuthData(String token, dynamic userData) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(AppConstants.tokenKey, token);

    if (userData != null && userData is Map) {
      final cleanUser = Map<String, dynamic>.from(userData);

      cleanUser.remove('token');

      final role = (cleanUser['type'] ?? cleanUser['role'] ?? 'employee')
          .toString();
      cleanUser['type'] = role;

      await prefs.setString(AppConstants.userKey, jsonEncode(cleanUser));
      await prefs.setString(AppConstants.userRoleKey, role);
    }
  }

  Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(AppConstants.tokenKey);
  }

  Future<User?> getCurrentUser() async {
    final prefs = await SharedPreferences.getInstance();
    final userJson = prefs.getString(AppConstants.userKey);
    if (userJson != null) {
      return User.fromJson(jsonDecode(userJson));
    }
    return null;
  }

  Future<String?> getUserId() async {
    final user = await getCurrentUser();
    return user?.id;
  }

  Future<Map<String, dynamic>> getProfile() async {
    try {
      final token = await getToken();
      if (token == null) {
        return {'success': false, 'message': 'Non authentifié'};
      }

      final response = await http.get(
        Uri.parse('${ApiConstants.baseUrl}${ApiConstants.getUserById}'),
        headers: ApiConstants.headers(token: token),
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 200) {

        final userData = data['user'] ?? data;
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString(AppConstants.userKey, jsonEncode(userData));
        return {
          'success': true,
          'data': {'user': userData},
        };
      } else {
        return {
          'success': false,
          'message':
              data['message'] ?? 'Erreur lors de la récupération du profil',
        };
      }
    } catch (e) {
      return {'success': false, 'message': 'Erreur de connexion: $e'};
    }
  }

  Future<Map<String, dynamic>> uploadAvatar({
    required Uint8List bytes,
    required String filename,
  }) async {
    try {
      final token = await getToken();
      final request = http.MultipartRequest(
        'POST',
        Uri.parse('${ApiConstants.baseUrl}${ApiConstants.uploadAvatar}'),
      );

      request.headers.addAll(ApiConstants.multipartHeaders(token: token));
      request.files.add(
        http.MultipartFile.fromBytes('avatar', bytes, filename: filename),
      );

      final streamResponse = await request.send();
      final response = await http.Response.fromStream(streamResponse);
      final data = jsonDecode(response.body);

      if (response.statusCode == 200 || response.statusCode == 201) {
        return {
          'success': true,
          'avatarPath': data['avatarPath'] ?? data['avatar'],
        };
      } else {
        return {
          'success': false,
          'message': data['message'] ?? 'Erreur lors de l\'upload',
        };
      }
    } catch (e) {
      return {'success': false, 'message': 'Erreur de connexion: $e'};
    }
  }

  Future<Map<String, dynamic>> uploadIdentityPic({
    required Uint8List bytes,
    required String filename,
  }) async {
    try {
      final token = await getToken();
      final request = http.MultipartRequest(
        'POST',
        Uri.parse('${ApiConstants.baseUrl}${ApiConstants.uploadIdentityPic}'),
      );

      request.headers.addAll(ApiConstants.multipartHeaders(token: token));
      request.files.add(
        http.MultipartFile.fromBytes('identityPic', bytes, filename: filename),
      );

      final streamResponse = await request.send();
      final response = await http.Response.fromStream(streamResponse);
      final data = jsonDecode(response.body);

      if (response.statusCode == 200 || response.statusCode == 201) {
        return {
          'success': true,
          'identityPicPath': data['identityPicPath'] ?? data['identityPic'],
        };
      } else {
        return {
          'success': false,
          'message': data['message'] ?? 'Erreur lors de l\'upload',
        };
      }
    } catch (e) {
      return {'success': false, 'message': 'Erreur de connexion: $e'};
    }
  }

  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(AppConstants.tokenKey);
    await prefs.remove(AppConstants.userKey);
    await prefs.remove(AppConstants.userRoleKey);
  }

  Future<bool> isLoggedIn() async {
    final token = await getToken();
    return token != null;
  }

  Future<String?> getUserRole() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(AppConstants.userRoleKey);
  }
}