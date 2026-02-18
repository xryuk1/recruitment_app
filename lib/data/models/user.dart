class User {
  final String id;
  final String name;
  final String email;
  final String? phoneNumber;
  final String? avatar;
  final String? cinOrPassport;
  final String? identityPic;
  final String? address;
  final String? city;
  final String? country;
  final String? postalCode;
  final String type;
  final dynamic resume;

  final List<String>? skills;
  final String? bio;
  final String? cvUrl;
  final String? website;
  final String? companyDescription;

  User({
    required this.id,
    required this.name,
    required this.email,
    this.phoneNumber,
    this.avatar,
    this.cinOrPassport,
    this.identityPic,
    this.address,
    this.city,
    this.country,
    this.postalCode,
    required this.type,
    this.resume,
    this.skills,
    this.bio,
    this.cvUrl,
    this.website,
    this.companyDescription,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: (json['_id'] ?? json['id'] ?? '').toString(),
      name: (json['name'] ?? '').toString(),
      email: (json['email'] ?? '').toString(),
      phoneNumber: (json['phoneNumber'] ?? json['phone'])?.toString(),
      avatar: (json['avatar'] ?? json['photo'] ?? json['companyLogo'])
          ?.toString(),
      cinOrPassport: json['cinOrPassport']?.toString(),
      identityPic: json['identityPic']?.toString(),
      address: json['address']?.toString(),
      city: json['city']?.toString(),
      country: json['country']?.toString(),
      postalCode: json['postalCode']?.toString(),
      type: (json['type'] ?? json['role'] ?? 'employee').toString(),
      resume: json['resume'],
      skills: json['skills'] != null ? List<String>.from(json['skills']) : null,
      bio: json['bio']?.toString(),
      cvUrl: json['cvUrl']?.toString(),
      website: json['website']?.toString(),
      companyDescription: json['companyDescription']?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'name': name,
      'email': email,
      'phoneNumber': phoneNumber,
      'avatar': avatar,
      'cinOrPassport': cinOrPassport,
      'identityPic': identityPic,
      'address': address,
      'city': city,
      'country': country,
      'postalCode': postalCode,
      'type': type,
      'resume': resume,
      'skills': skills,
      'bio': bio,
      'cvUrl': cvUrl,
      'website': website,
      'companyDescription': companyDescription,
    };
  }

  User copyWith({
    String? id,
    String? name,
    String? email,
    String? phoneNumber,
    String? avatar,
    String? cinOrPassport,
    String? identityPic,
    String? address,
    String? city,
    String? country,
    String? postalCode,
    String? type,
    dynamic resume,
    List<String>? skills,
    String? bio,
    String? cvUrl,
    String? website,
    String? companyDescription,
  }) {
    return User(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      avatar: avatar ?? this.avatar,
      cinOrPassport: cinOrPassport ?? this.cinOrPassport,
      identityPic: identityPic ?? this.identityPic,
      address: address ?? this.address,
      city: city ?? this.city,
      country: country ?? this.country,
      postalCode: postalCode ?? this.postalCode,
      type: type ?? this.type,
      resume: resume ?? this.resume,
      skills: skills ?? this.skills,
      bio: bio ?? this.bio,
      cvUrl: cvUrl ?? this.cvUrl,
      website: website ?? this.website,
      companyDescription: companyDescription ?? this.companyDescription,
    );
  }

  bool get isEmployee => type == 'employee';
  bool get isCompany => type == 'entreprise';

  String? get photo => avatar;
  String? get phone => phoneNumber;
  String? get companyName => type == 'entreprise' ? name : null;
  String? get companyLogo => type == 'entreprise' ? avatar : null;
}