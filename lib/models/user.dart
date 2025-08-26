class UserLocal {
  final String id;
  final String email;
  final String accessToken;
  final String username;

  UserLocal({
    required this.username,
    required this.id,
    required this.email,
    required this.accessToken,
  });

  Map<String, dynamic> toMap() {
    return {
      "id": id,
      "username": username,
      "email": email,
      "accessToken": accessToken,
    };
  }

  factory UserLocal.fromMap(Map map) {
    return UserLocal(
      id: map["id"] ?? "",
      email: map["email"] ?? "",
      accessToken: map["accessToken"] ?? "",
      username: map["username"] ?? "",
    );
  }
}
