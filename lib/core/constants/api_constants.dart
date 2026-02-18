class ApiConstants {
  static const String baseUrl = 'http://127.0.0.1:3000';

  static const String login = '/auth/login';
  static const String signup = '/auth/signup';
  static const String getUserById = '/auth/user';
  static const String uploadAvatar = '/auth/upload-avatar';
  static const String uploadIdentityPic = '/auth/upload-identity-pic';
  static const String viewAvatar = '/auth/avatar';
  static const String viewIdentityPic = '/auth/identityPic';

  static const String getAllJobs = '/job';
  static const String getJobById = '/job';
  static const String createJob = '/job/create';
  static const String jobByCity = '/job/byCity';
  static const String jobByStartDate = '/job/byStartDate';
  static const String jobByPriceAndType =
      '/job/byPriceAndType';
  static const String jobByUser = '/job/by-user';
  static const String jobByDateRange =
      '/job/byDateRange';

  static const String applyToJob = '/applications';
  static const String getAllApplications = '/applications';
  static const String getApplicationById =
      '/applications';
  static const String applicationsByStatus =
      '/applications/status';
  static const String applicationsByJob =
      '/applications/job';
  static const String applicationsByApplicant =
      '/applications/byApplicant';
  static const String applicationsByEntreprise =
      '/applications/byEntreprise';

  static const String createResume = '/resumes';
  static const String getResumeById = '/resumes';
  static const String getResumeByUser =
      '/resumes/user';
  static const String updateResume = '/resumes';
  static const String deleteResume = '/resumes';

  static Map<String, String> headers({String? token}) {
    final Map<String, String> h = {'Content-Type': 'application/json'};
    if (token != null) {
      h['Authorization'] = 'Bearer $token';
    }
    return h;
  }

  static Map<String, String> multipartHeaders({String? token}) {
    final Map<String, String> h = {};
    if (token != null) {
      h['Authorization'] = 'Bearer $token';
    }
    return h;
  }

  static String getAvatarUrl(String path) {
    final filename = path.split('/').last;
    return '$baseUrl$viewAvatar/$filename';
  }

  static String getIdentityPicUrl(String path) {
    final filename = path.split('/').last;
    return '$baseUrl$viewIdentityPic/$filename';
  }
}