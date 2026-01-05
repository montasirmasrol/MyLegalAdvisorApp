class LawyerModel {
  final String id;
  final String email;
  final String name;
  final String phone;
  final String? profileImageUrl;
  final String specialization; // criminal, divorce, etc.
  final String? bio;
  final double? rating;
  final int? totalCases;
  final bool isSuspended;
  final bool isAvailable;
  final DateTime createdAt;
  final DateTime? lastLogin;

  LawyerModel({
    required this.id,
    required this.email,
    required this.name,
    required this.phone,
    this.profileImageUrl,
    required this.specialization,
    this.bio,
    this.rating,
    this.totalCases,
    this.isSuspended = false,
    this.isAvailable = true,
    required this.createdAt,
    this.lastLogin,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'email': email,
      'name': name,
      'phone': phone,
      'profileImageUrl': profileImageUrl,
      'specialization': specialization,
      'bio': bio,
      'rating': rating,
      'totalCases': totalCases,
      'isSuspended': isSuspended,
      'isAvailable': isAvailable,
      'createdAt': createdAt.toIso8601String(),
      'lastLogin': lastLogin?.toIso8601String(),
    };
  }

  factory LawyerModel.fromMap(Map<String, dynamic> map) {
    return LawyerModel(
      id: map['id'] ?? '',
      email: map['email'] ?? '',
      name: map['name'] ?? '',
      phone: map['phone']?.toString() ?? '', // Convert int to string if needed
      profileImageUrl: map['profileImageUrl'],
      specialization: map['specialization'] ?? '',
      bio: map['bio'],
      rating: map['rating']?.toDouble(),
      totalCases: map['totalCases'],
      isSuspended: map['isSuspended'] ?? false,
      isAvailable: map['isAvailable'] ?? true,
      createdAt: DateTime.parse(map['createdAt']),
      lastLogin: map['lastLogin'] != null ? DateTime.parse(map['lastLogin']) : null,
    );
  }

  LawyerModel copyWith({
    String? id,
    String? email,
    String? name,
    String? phone,
    String? profileImageUrl,
    String? specialization,
    String? bio,
    double? rating,
    int? totalCases,
    bool? isSuspended,
    bool? isAvailable,
    DateTime? createdAt,
    DateTime? lastLogin,
  }) {
    return LawyerModel(
      id: id ?? this.id,
      email: email ?? this.email,
      name: name ?? this.name,
      phone: phone ?? this.phone,
      profileImageUrl: profileImageUrl ?? this.profileImageUrl,
      specialization: specialization ?? this.specialization,
      bio: bio ?? this.bio,
      rating: rating ?? this.rating,
      totalCases: totalCases ?? this.totalCases,
      isSuspended: isSuspended ?? this.isSuspended,
      isAvailable: isAvailable ?? this.isAvailable,
      createdAt: createdAt ?? this.createdAt,
      lastLogin: lastLogin ?? this.lastLogin,
    );
  }
}

