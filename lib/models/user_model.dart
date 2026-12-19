class UserModel {
  final String id, fullName, email;
  final DateTime createdAt;
  const UserModel({
    required this.id,
    required this.fullName,
    required this.email,
    required this.createdAt,
  });

  UserModel copyWith({String? fullName, String? email}) => UserModel(
    id: id,
    fullName: fullName ?? this.fullName,
    email: email ?? this.email,
    createdAt: createdAt,
  );
  Map<String, dynamic> toJson() => {
    'id': id,
    'fullName': fullName,
    'email': email,
    'createdAt': createdAt.toIso8601String(),
  };
  factory UserModel.fromJson(Map<String, dynamic> json) => UserModel(
    id: json['id'],
    fullName: json['fullName'],
    email: json['email'],
    createdAt: DateTime.parse(json['createdAt']),
  );
}
