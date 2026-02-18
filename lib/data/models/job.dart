class Job {
  final String id;
  final String title;
  final String description;
  final String companyId;
  final String? companyName;
  final String? companyLogo;
  final String location;
  final String address;
  final String type;
  final String contract;
  final String? salary;
  final String? city;
  final String pricingType;
  final double price;
  final String workHours;
  final String duration;
  final String startTime;
  final String endTime;
  final List<String> requirements;
  final List<String> responsibilities;
  final DateTime createdAt;
  final DateTime startDate;
  final DateTime endDate;
  final DateTime? deadline;
  final bool isActive;
  final int applicationsCount;

  Job({
    required this.id,
    required this.title,
    required this.description,
    required this.companyId,
    this.companyName,
    this.companyLogo,
    required this.location,
    required this.address,
    required this.type,
    required this.contract,
    this.salary,
    this.city,
    required this.pricingType,
    required this.price,
    required this.workHours,
    required this.duration,
    required this.startTime,
    required this.endTime,
    required this.requirements,
    required this.responsibilities,
    required this.createdAt,
    required this.startDate,
    required this.endDate,
    this.deadline,
    this.isActive = true,
    this.applicationsCount = 0,
  });

  factory Job.fromJson(Map<String, dynamic> json) {
    String companyId = '';
    String? companyName;
    String? companyLogo;

    final userIdField = json['userID'] ?? json['companyId'] ?? json['company'];
    if (userIdField is Map<String, dynamic>) {
      companyId = userIdField['_id'] ?? '';
      companyName = userIdField['name'];
      companyLogo = userIdField['avatar'];
    } else if (userIdField is String) {
      companyId = userIdField;
    }

    companyName = json['companyName'] ?? companyName;
    companyLogo = json['companyLogo'] ?? companyLogo;

    return Job(
      id: json['_id'] ?? json['id'] ?? '',
      title: json['title'] ?? '',
      description: json['description'] ?? '',
      companyId: companyId,
      companyName: companyName,
      companyLogo: companyLogo,
      location: json['location'] ?? json['city'] ?? '',
      address: (json['address'] ?? '').toString(),
      type: (json['type'] ?? 'full-time').toString(),
      contract: (json['contract'] ?? '').toString(),
      salary: json['salary']?.toString(),
      city: json['city']?.toString(),
      pricingType: (json['pricing_type'] ?? json['pricingType'] ?? '')
          .toString(),
      price: json['price'] != null
          ? (json['price'] is num
                ? (json['price'] as num).toDouble()
                : double.tryParse(json['price'].toString()) ?? 0.0)
          : 0.0,
      workHours: (json['work_hours'] ?? json['workHours'] ?? '').toString(),
      duration: (json['duration'] ?? '').toString(),
      startTime: (json['startTime'] ?? '').toString(),
      endTime: (json['endTime'] ?? '').toString(),
      requirements: json['requirements'] != null
          ? List<String>.from(json['requirements'])
          : [],
      responsibilities: json['responsibilities'] != null
          ? List<String>.from(json['responsibilities'])
          : [],
      createdAt: json['createdAt'] != null
          ? DateTime.tryParse(json['createdAt'].toString()) ?? DateTime.now()
          : DateTime.now(),
      startDate: json['startDate'] != null
          ? DateTime.tryParse(json['startDate'].toString()) ?? DateTime.now()
          : DateTime.now(),
      endDate: json['endDate'] != null
          ? DateTime.tryParse(json['endDate'].toString()) ?? DateTime.now()
          : DateTime.now(),
      deadline: json['deadline'] != null
          ? DateTime.tryParse(json['deadline'].toString())
          : null,
      isActive: json['isActive'] ?? true,
      applicationsCount: json['applicationsCount'] ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'title': title,
      'description': description,
      'userID': companyId,
      'companyName': companyName,
      'companyLogo': companyLogo,
      'location': location,
      'address': address,
      'type': type,
      'contract': contract,
      'salary': salary,
      'city': city,
      'pricing_type': pricingType,
      'price': price,
      'work_hours': workHours,
      'duration': duration,
      'startTime': startTime,
      'endTime': endTime,
      'requirements': requirements,
      'responsibilities': responsibilities,
      'createdAt': createdAt.toIso8601String(),
      'startDate': startDate.toIso8601String(),
      'endDate': endDate.toIso8601String(),
      'deadline': deadline?.toIso8601String(),
      'isActive': isActive,
      'applicationsCount': applicationsCount,
    };
  }

  String get typeLabel {
    switch (type) {
      case 'full-time':
        return 'Temps plein';
      case 'part-time':
        return 'Temps partiel';
      case 'contract':
        return 'Contrat';
      case 'internship':
        return 'Stage';
      default:
        return type;
    }
  }

  bool get isExpired {
    if (deadline == null) return false;
    return DateTime.now().isAfter(deadline!);
  }
}