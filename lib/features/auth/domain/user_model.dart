class UserModel {
  final String id;
  final String email;
  final String? displayName;
  final DateTime createdAt;
  final Map<String, dynamic> preferences;

  UserModel({
    required this.id,
    required this.email,
    this.displayName,
    required this.createdAt,
    this.preferences = const {'unit_system': 'metric'},
  });

  factory UserModel.fromMap(Map<String, dynamic> map, String id) {
    return UserModel(
      id: id,
      email: map['email'] ?? '',
      displayName: map['displayName'],
      createdAt: map['createdAt'] != null ? DateTime.parse(map['createdAt'].toString()) : DateTime.now(),
      preferences: Map<String, dynamic>.from(map['preferences'] ?? {'unit_system': 'metric'}),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'email': email,
      'displayName': displayName,
      'createdAt': createdAt.toIso8601String(),
      'preferences': preferences,
    };
  }
}
