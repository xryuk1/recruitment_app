import 'dart:typed_data';
import 'package:flutter/material.dart';
import '../data/models/application.dart';
import '../data/services/application_service.dart';

class ApplicationProvider extends ChangeNotifier {
  final ApplicationService _applicationService = ApplicationService();

  List<Application> _myApplications = [];
  List<Application> _jobApplications = [];
  bool _isLoading = false;
  String? _errorMessage;

  List<Application> get myApplications => _myApplications;
  List<Application> get jobApplications => _jobApplications;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  Future<void> fetchMyApplications() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final result = await _applicationService.getMyApplications();

      if (result['success']) {
        _myApplications = result['applications'];
      } else {
        _errorMessage = result['message'];
      }
    } catch (e) {
      _errorMessage = 'Erreur lors du chargement des candidatures';
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<void> fetchJobApplications(String jobId) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final result = await _applicationService.getJobApplications(jobId);

      if (result['success']) {
        _jobApplications = result['applications'];
      } else {
        _errorMessage = result['message'];
      }
    } catch (e) {
      _errorMessage = 'Erreur lors du chargement des candidatures';
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<bool> applyToJob({
    required String jobId,
    required Uint8List cvBytes,
    required String cvFilename,
    String? coverLetter,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final result = await _applicationService.applyToJob(
        jobId: jobId,
        cvBytes: cvBytes,
        cvFilename: cvFilename,
        coverLetter: coverLetter,
      );

      _isLoading = false;

      if (result['success']) {
        _myApplications.insert(0, result['application']);
        notifyListeners();
        return true;
      } else {
        _errorMessage = result['message'];
        notifyListeners();
        return false;
      }
    } catch (e) {
      _isLoading = false;
      _errorMessage = 'Erreur lors de la candidature';
      notifyListeners();
      return false;
    }
  }

  Future<bool> updateApplicationStatus({
    required String applicationId,
    required String status,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final result = await _applicationService.updateApplicationStatus(
        applicationId: applicationId,
        status: status,
      );

      _isLoading = false;

      if (result['success']) {

        final updatedApp = result['application'] as Application;
        final idx = _jobApplications.indexWhere((a) => a.id == applicationId);
        if (idx >= 0) _jobApplications[idx] = updatedApp;

        final myIdx = _myApplications.indexWhere((a) => a.id == applicationId);
        if (myIdx >= 0) _myApplications[myIdx] = updatedApp;

        notifyListeners();
        return true;
      } else {
        _errorMessage = result['message'];
        notifyListeners();
        return false;
      }
    } catch (e) {
      _isLoading = false;
      _errorMessage = 'Erreur lors de la mise à jour';
      notifyListeners();
      return false;
    }
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}