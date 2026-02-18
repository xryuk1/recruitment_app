import 'package:flutter/material.dart';
import '../data/models/job.dart';
import '../data/services/job_service.dart';

class JobProvider extends ChangeNotifier {
  final JobService _jobService = JobService();

  List<Job> _allJobs = [];
  List<Job> _myJobs = [];
  Job? _selectedJob;
  bool _isLoading = false;
  String? _errorMessage;

  List<Job> get allJobs => _allJobs;
  List<Job> get myJobs => _myJobs;
  Job? get selectedJob => _selectedJob;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  Future<void> fetchAllJobs() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final result = await _jobService.getAllJobs();

      if (result['success']) {
        _allJobs = result['jobs'];
      } else {
        _errorMessage = result['message'];
      }
    } catch (e) {
      _errorMessage = 'Erreur lors du chargement des offres';
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<void> fetchMyJobs() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final result = await _jobService.getMyJobs();

      if (result['success']) {
        _myJobs = result['jobs'];
      } else {
        _errorMessage = result['message'];
      }
    } catch (e) {
      _errorMessage = 'Erreur lors du chargement de vos offres';
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<void> fetchJobById(String jobId) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final result = await _jobService.getJobById(jobId);

      if (result['success']) {
        _selectedJob = result['job'];
      } else {
        _errorMessage = result['message'];
      }
    } catch (e) {
      _errorMessage = 'Erreur lors du chargement de l\'offre';
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<bool> createJob({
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
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final result = await _jobService.createJob(
        title: title,
        description: description,
        location: location,
        address: address,
        type: type,
        contract: contract,
        pricingType: pricingType,
        price: price,
        workHours: workHours,
        duration: duration,
        startTime: startTime,
        endTime: endTime,
        requirements: requirements,
        responsibilities: responsibilities,
        startDate: startDate,
        endDate: endDate,
        deadline: deadline,
        salary: salary,
        city: city,
      );

      _isLoading = false;

      if (result['success']) {
        _myJobs.insert(0, result['job']);
        notifyListeners();
        return true;
      } else {
        _errorMessage = result['message'];
        notifyListeners();
        return false;
      }
    } catch (e) {
      _isLoading = false;
      _errorMessage = 'Erreur lors de la création de l\'offre';
      notifyListeners();
      return false;
    }
  }

  Future<bool> updateJob({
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
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final result = await _jobService.updateJob(
        jobId: jobId,
        title: title,
        description: description,
        location: location,
        type: type,
        salary: salary,
        requirements: requirements,
        responsibilities: responsibilities,
        deadline: deadline,
        isActive: isActive,
      );

      _isLoading = false;

      if (result['success']) {
        final updatedJob = result['job'] as Job;
        final allIdx = _allJobs.indexWhere((j) => j.id == jobId);
        if (allIdx >= 0) _allJobs[allIdx] = updatedJob;

        final myIdx = _myJobs.indexWhere((j) => j.id == jobId);
        if (myIdx >= 0) _myJobs[myIdx] = updatedJob;

        if (_selectedJob?.id == jobId) _selectedJob = updatedJob;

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

  Future<bool> deleteJob(String jobId) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final result = await _jobService.deleteJob(jobId);

      _isLoading = false;

      if (result['success']) {
        _allJobs.removeWhere((j) => j.id == jobId);
        _myJobs.removeWhere((j) => j.id == jobId);
        if (_selectedJob?.id == jobId) _selectedJob = null;
        notifyListeners();
        return true;
      } else {
        _errorMessage = result['message'];
        notifyListeners();
        return false;
      }
    } catch (e) {
      _isLoading = false;
      _errorMessage = 'Erreur lors de la suppression';
      notifyListeners();
      return false;
    }
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}