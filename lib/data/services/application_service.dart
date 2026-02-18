import 'dart:convert';
import 'dart:typed_data';
import 'package:http/http.dart' as http;
import '../models/application.dart';
import '../../core/constants/api_constants.dart';
import 'auth_service.dart';

class ApplicationService {
  final AuthService _authService = AuthService();

  Future<Map<String, dynamic>> applyToJob({
    required String jobId,
    required Uint8List cvBytes,
    required String cvFilename,
    String? coverLetter,
  }) async {
    try {
      final token = await _authService.getToken();
      if (token == null) {
        return {'success': false, 'message': 'Non authentifié'};
      }

      var request = http.MultipartRequest(
        'POST',
        Uri.parse('${ApiConstants.baseUrl}${ApiConstants.applyToJob}'),
      );

      request.headers.addAll(ApiConstants.multipartHeaders(token: token));
      request.fields['jobID'] = jobId;
      if (coverLetter != null) {
        request.fields['coverLetter'] = coverLetter;
      }

      request.files.add(
        http.MultipartFile.fromBytes('cv', cvBytes, filename: cvFilename),
      );

      final streamedResponse = await request.send();
      final response = await http.Response.fromStream(streamedResponse);
      final data = jsonDecode(response.body);

      if (response.statusCode == 200 || response.statusCode == 201) {
        return {
          'success': true,
          'application': Application.fromJson(data['application'] ?? data),
        };
      } else {
        return {
          'success': false,
          'message': data['message'] ?? 'Erreur lors de la candidature',
        };
      }
    } catch (e) {
      return {'success': false, 'message': 'Erreur de connexion: $e'};
    }
  }

  Future<Map<String, dynamic>> getMyApplications() async {
    try {
      final token = await _authService.getToken();
      if (token == null) {
        return {'success': false, 'message': 'Non authentifié'};
      }

      final userId = await _authService.getUserId();
      if (userId == null || userId.isEmpty) {
        return {'success': false, 'message': 'ID utilisateur introuvable'};
      }

      final response = await http.get(
        Uri.parse(
          '${ApiConstants.baseUrl}${ApiConstants.applicationsByApplicant}/$userId',
        ),
        headers: ApiConstants.headers(token: token),
      );

      final body = jsonDecode(response.body);

      if (response.statusCode == 200) {
        final List<dynamic> rawList = body is List
            ? body
            : (body['applications'] ?? body);
        final applications = rawList
            .map<Application>((json) => Application.fromJson(json))
            .toList();
        return {'success': true, 'applications': applications};
      } else {
        return {
          'success': false,
          'message':
              (body is Map ? body['message'] : null) ??
              'Erreur lors de la récupération des candidatures',
        };
      }
    } catch (e) {
      return {'success': false, 'message': 'Erreur de connexion: $e'};
    }
  }

  Future<Map<String, dynamic>> getJobApplications(String jobId) async {
    try {
      final token = await _authService.getToken();
      if (token == null) {
        return {'success': false, 'message': 'Non authentifié'};
      }

      final response = await http.get(
        Uri.parse(
          '${ApiConstants.baseUrl}${ApiConstants.applicationsByJob}/$jobId',
        ),
        headers: ApiConstants.headers(token: token),
      );

      final body = jsonDecode(response.body);

      if (response.statusCode == 200) {
        final List<dynamic> rawList = body is List
            ? body
            : (body['applications'] ?? body);
        final applications = rawList
            .map<Application>((json) => Application.fromJson(json))
            .toList();
        return {'success': true, 'applications': applications};
      } else {
        return {
          'success': false,
          'message':
              (body is Map ? body['message'] : null) ??
              'Erreur lors de la récupération des candidatures',
        };
      }
    } catch (e) {
      return {'success': false, 'message': 'Erreur de connexion: $e'};
    }
  }

  Future<Map<String, dynamic>> getCompanyApplications() async {
    try {
      final token = await _authService.getToken();
      if (token == null) {
        return {'success': false, 'message': 'Non authentifié'};
      }

      final userId = await _authService.getUserId();
      if (userId == null || userId.isEmpty) {
        return {'success': false, 'message': 'ID utilisateur introuvable'};
      }

      final response = await http.get(
        Uri.parse(
          '${ApiConstants.baseUrl}${ApiConstants.applicationsByEntreprise}/$userId',
        ),
        headers: ApiConstants.headers(token: token),
      );

      final body = jsonDecode(response.body);

      if (response.statusCode == 200) {
        final List<dynamic> rawList = body is List
            ? body
            : (body['applications'] ?? body);
        final applications = rawList
            .map<Application>((json) => Application.fromJson(json))
            .toList();
        return {'success': true, 'applications': applications};
      } else {
        return {
          'success': false,
          'message':
              (body is Map ? body['message'] : null) ??
              'Erreur lors de la récupération des candidatures',
        };
      }
    } catch (e) {
      return {'success': false, 'message': 'Erreur de connexion: $e'};
    }
  }

  Future<Map<String, dynamic>> updateApplicationStatus({
    required String applicationId,
    required String status,
  }) async {
    try {
      final token = await _authService.getToken();
      if (token == null) {
        return {'success': false, 'message': 'Non authentifié'};
      }

      final response = await http.put(
        Uri.parse(
          '${ApiConstants.baseUrl}${ApiConstants.applyToJob}/$applicationId',
        ),
        headers: ApiConstants.headers(token: token),
        body: jsonEncode({'status': status}),
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 200) {
        return {
          'success': true,
          'application': Application.fromJson(data['application'] ?? data),
        };
      } else {
        return {
          'success': false,
          'message':
              data['message'] ?? 'Erreur lors de la mise à jour du statut',
        };
      }
    } catch (e) {
      return {'success': false, 'message': 'Erreur de connexion: $e'};
    }
  }
}