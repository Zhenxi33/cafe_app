class UserProfile {
  const UserProfile({
    required this.name,
    required this.email,
  });

  final String name;
  final String email;

  static const UserProfile empty = UserProfile(
    name: '',
    email: '',
  );

  String get firstName {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return 'FRIEND';
    return trimmed.split(RegExp(r'\s+')).first.toUpperCase();
  }

  UserProfile copyWith({
    String? name,
    String? email,
  }) {
    return UserProfile(
      name: name ?? this.name,
      email: email ?? this.email,
    );
  }

  Map<String, dynamic> toJson() => {
    'name': name,
    'email': email,
  };

  factory UserProfile.fromJson(Map<String, dynamic> json) => UserProfile(
    name: json['name'] as String? ?? '',
    email: json['email'] as String? ?? '',
  );
}
