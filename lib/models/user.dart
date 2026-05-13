class User {
  final int? id;
  final String username;
  final String? password;

  const User({
    this.id,
    required this.username,
    this.password,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'username': username,
      'password': password,
    };
  }

  factory User.fromMap(
    Map<String, dynamic> map,
  ) {
    return User(
      id: map['id'] as int?,
      username: map['username'] as String,
      password: map['password'] as String?,
    );
  }

  @override
  String toString() {
    return 'User(id: $id, username: $username)';
  }
}
