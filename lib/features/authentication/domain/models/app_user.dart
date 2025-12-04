class AppUser {
  final String userId;
  final String email;
  final String name;

  AppUser({required this.userId, required this.email, required this.name});

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'userId': userId,
      'email': email,
      'name': name,
    };
  }

  factory AppUser.fromJson(Map<String, dynamic> map) {
    return AppUser(
      userId: map['userId'] as String,
      email: map['email'] as String,
      name: map['name'] as String,
    );
  }
}
