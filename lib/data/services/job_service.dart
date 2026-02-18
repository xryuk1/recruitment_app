import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/job.dart';
import '../../core/constants/api_constants.dart';
import 'auth_service.dart';

class JobService {
  final AuthService _authService = AuthService();

  Future<Map<String, dynamic>> getAllJobs() async {
    try {
      final token = await _authService.getToken();

      final response = await http.get(
        Uri.parse('${ApiConstants.baseUrl}${ApiConstants.getAllJobs}'),
        headers: ApiConstants.headers(token: token),
      );

      final body = jsonDecode(response.body);

      if (response.statusCode == 200) {
        final List<dynamic> rawList = body is List
            ? body
            : (body['jobs'] ?? body);
        final jobs = rawList.map<Job>((json) => Job.fromJson(json)).toList();
        return {'success': true, 'jobs': jobs};
      } else {
        return {
          'success': false,
          'message':
              (body is Map ? body['message'] : null) ??
              'Erreur lors de la récupération des offres',
        };
      }
    } catch (e) {
      return {'success': false, 'message': 'Erreur de connexion: $e'};
    }
  }

  Future<Map<String, dynamic>> getJobById(String jobId) async {
    try {
      final token = await _authService.getToken();

      final response = await http.get(
        Uri.parse('${ApiConstants.baseUrl}${ApiConstants.getJobById}/$jobId'),
        headers: ApiConstants.headers(token: token),
      );

      final body = jsonDecode(response.body);

      if (response.statusCode == 200) {
        final job = Job.fromJson(body['job'] ?? body);
        return {'success': true, 'job': job};
      } else {
        return {
          'success': false,
          'message':
              (body is Map ? body['message'] : null) ??
              'Erreur lors de la récupération de l\'offre',
        };
      }
    } catch (e) {
      return {'success': false, 'message': 'Erreur de connexion: $e'};
    }
  }

  Future<Map<String, dynamic>> createJob({
    required String title,
    required String description,
    required String location,
    required String address,
    required String type,
    required String contract,
    required String pricingType,
    required double price,
    required String workHours,
    required String duration,
    required String startTime,
    required String endTime,
    required List<String> requirements,
    required List<String> responsibilities,
    required DateTime startDate,
    required DateTime endDate,
    DateTime? deadline,
    String? salary,
    String? city,
  }) async {
    try {
      final token = await _authService.getToken();
      if (token == null) {
        return {'success': false, 'message': 'Non authentifié'};
      }

      final body = <String, dynamic>{
        'title': title,
        'description': description,
        'location': location,
        'address': address,
        'type': type,
        'contract': contract,
        'pricing_type': pricingType,
        'price': price,
        'work_hours': workHours,
        'duration': duration,
        'startTime': startTime,
        'endTime': endTime,
        'requirements': requirements,
        'responsibilities': responsibilities,
        'startDate': startDate.toIso8601String(),
        'endDate': endDate.toIso8601String(),
      };
      if (salary != null) body['salary'] = salary;
      if (city != null) body['city'] = city;
      if (deadline != null) body['deadline'] = deadline.toIso8601String();

      final response = await http.post(
        Uri.parse('${ApiConstants.baseUrl}${ApiConstants.createJob}'),
        headers: ApiConstants.headers(token: token),
        body: jsonEncode(body),
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 200 || response.statusCode == 201) {
        return {'success': true, 'job': Job.fromJson(data['job'] ?? data)};
      } else {
        return {
          'success': false,
          'message':
              data['message'] ?? 'Erreur lors de la création de l\'offre',
        };
      }
    } catch (e) {
      return {'success': false, 'message': 'Erreur de connexion: $e'};
    }
  }

  Future<Map<String, dynamic>> getMyJobs() async {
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
          '${ApiConstants.baseUrl}${ApiConstants.jobByUser}?userID=$userId',
        ),
        headers: ApiConstants.headers(token: token),
      );

      final body = jsonDecode(response.body);

      if (response.statusCode == 200) {
        final List<dynamic> rawList = body is List
            ? body
            : (body['jobs'] ?? body);
        final jobs = rawList.map<Job>((json) => Job.fromJson(json)).toList();
        return {'success': true, 'jobs': jobs};
      } else {
        return {
          'success': false,
          'message':
              (body is Map ? body['message'] : null) ??
              'Erreur lors de la récupération de vos offres',
        };
      }
    } catch (e) {
      return {'success': false, 'message': 'Erreur de connexion: $e'};
    }
  }

  Future<Map<String, dynamic>> updateJob({
    required String jobId,
    String? title,
    String? description,
    String? location,
    String? type,
    String? salary,
    List<String>? requirements,
    List<String>? responsibilities,
    DateTime? deadline,
    bool? isActive,
  }) async {
    try {
      final token = await _authService.getToken();
      if (token == null) {
        return {'success': false, 'message': 'Non authentifié'};
      }

      final body = <String, dynamic>{};
      if (title != null) body['title'] = title;
      if (description != null) body['description'] = description;
      if (location != null) body['location'] = location;
      if (type != null) body['type'] = type;
      if (salary != null) body['salary'] = salary;
      if (requirements != null) body['requirements'] = requirements;
      if (responsibilities != null) {
        body['responsibilities'] = responsibilities;
      }
      if (deadline != null) body['deadline'] = deadline.toIso8601String();
      if (isActive != null) body['isActive'] = isActive;

      final response = await http.put(
        Uri.parse('${ApiConstants.baseUrl}${ApiConstants.getJobById}/$jobId'),
        headers: ApiConstants.headers(token: token),
        body: jsonEncode(body),
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 200) {
        return {'success': true, 'job': Job.fromJson(data['job'] ?? data)};
      } else {
        return {
          'success': false,
          'message':
              data['message'] ?? 'Erreur lors de la mise à jour de l\'offre',
        };
      }
    } catch (e) {
      return {'success': false, 'message': 'Erreur de connexion: $e'};
    }
  }

  Future<Map<String, dynamic>> deleteJob(String jobId) async {
    try {
      final token = await _authService.getToken();
      if (token == null) {
        return {'success': false, 'message': 'Non authentifié'};
      }

      final response = await http.delete(
        Uri.parse('${ApiConstants.baseUrl}${ApiConstants.getJobById}/$jobId'),
        headers: ApiConstants.headers(token: token),
      );

      if (response.statusCode == 200 || response.statusCode == 204) {
        return {'success': true};
      } else {
        final data = jsonDecode(response.body);
        return {
          'success': false,
          'message':
              data['message'] ?? 'Erreur lors de la suppression de l\'offre',
        };
      }
    } catch (e) {
      return {'success': false, 'message': 'Erreur de connexion: $e'};
    }
  }
}