class Application {
  final String id;
  final String jobId;
  final String applicantId;
  final String? applicantName;
  final String? applicantEmail;
  final String? applicantPhone;
  final String? applicantPhoto;
  final String cvUrl;
  final String? coverLetter;
  final String status;
  final DateTime appliedAt;

  final String? jobTitle;
  final String? companyName;
  final String? entrepriseId;

  Application({
    required this.id,
    required this.jobId,
    required this.applicantId,
    this.applicantName,
    this.applicantEmail,
    this.applicantPhone,
    this.applicantPhoto,
    required this.cvUrl,
    this.coverLetter,
    this.status = 'pending',
    required this.appliedAt,
    this.jobTitle,
    this.companyName,
    this.entrepriseId,
  });

  factory Application.fromJson(Map<String, dynamic> json) {

    String jobId = '';
    String? jobTitle;
    String? companyName;

    final jobField = json['jobID'] ?? json['jobId'] ?? json['job'];
    if (jobField is Map<String, dynamic>) {
      jobId = jobField['_id'] ?? '';
      jobTitle = jobField['title'];
      companyName = jobField['companyName'];
    } else if (jobField is String) {
      jobId = jobField;
    }

    String applicantId = '';
    String? applicantName;
    String? applicantEmail;
    String? applicantPhone;
    String? applicantPhoto;

    final applicantField =
        json['applicantID'] ??
        json['applicantId'] ??
        json['employeeId'] ??
        json['employee'];
    if (applicantField is Map<String, dynamic>) {
      applicantId = applicantField['_id'] ?? '';
      applicantName = applicantField['name'];
      applicantEmail = applicantField['email'];
      applicantPhone = applicantField['phoneNumber'] ?? applicantField['phone'];
      applicantPhoto = applicantField['avatar'] ?? applicantField['photo'];
    } else if (applicantField is String) {
      applicantId = applicantField;
    }

    jobTitle = json['jobTitle'] ?? jobTitle;
    companyName = json['companyName'] ?? companyName;
    applicantName =
        json['employeeName'] ?? json['applicantName'] ?? applicantName;
    applicantEmail =
        json['employeeEmail'] ?? json['applicantEmail'] ?? applicantEmail;
    applicantPhone =
        json['employeePhone'] ?? json['applicantPhone'] ?? applicantPhone;
    applicantPhoto =
        json['employeePhoto'] ?? json['applicantPhoto'] ?? applicantPhoto;

    return Application(
      id: (json['_id'] ?? json['id'] ?? '').toString(),
      jobId: jobId.toString(),
      applicantId: applicantId.toString(),
      applicantName: applicantName?.toString(),
      applicantEmail: applicantEmail?.toString(),
      applicantPhone: applicantPhone?.toString(),
      applicantPhoto: applicantPhoto?.toString(),
      cvUrl: (json['cvUrl'] ?? json['cv'] ?? '').toString(),
      coverLetter: json['coverLetter']?.toString(),
      status: (json['status'] ?? 'pending').toString(),
      appliedAt: json['appliedAt'] != null
          ? DateTime.tryParse(json['appliedAt'].toString()) ?? DateTime.now()
          : (json['createdAt'] != null
                ? DateTime.tryParse(json['createdAt'].toString()) ??
                      DateTime.now()
                : DateTime.now()),
      jobTitle: jobTitle?.toString(),
      companyName: companyName?.toString(),
      entrepriseId:
          json['entrepriseID']?.toString() ?? json['entrepriseId']?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'jobID': jobId,
      'applicantID': applicantId,
      'applicantName': applicantName,
      'applicantEmail': applicantEmail,
      'applicantPhone': applicantPhone,
      'applicantPhoto': applicantPhoto,
      'cvUrl': cvUrl,
      'coverLetter': coverLetter,
      'status': status,
      'appliedAt': appliedAt.toIso8601String(),
      'jobTitle': jobTitle,
      'companyName': companyName,
      'entrepriseID': entrepriseId,
    };
  }

  String? get employeeName => applicantName;
  String? get employeeEmail => applicantEmail;
  String? get employeePhone => applicantPhone;
  String? get employeePhoto => applicantPhoto;

  String get statusLabel {
    switch (status) {
      case 'pending':
        return 'En attente';
      case 'reviewed':
        return 'Examinée';
      case 'accepted':
        return 'Acceptée';
      case 'rejected':
        return 'Refusée';
      default:
        return status;
    }
  }

  bool get isPending => status == 'pending';
  bool get isReviewed => status == 'reviewed';
  bool get isAccepted => status == 'accepted';
  bool get isRejected => status == 'rejected';
}