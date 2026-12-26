class UserProfile {
  const UserProfile({required this.name, required this.email});

  final String name;
  final String email;

  static const UserProfile empty = UserProfile(name: '', email: '');

  String get firstName {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return 'FRIEND';
    return trimmed.split(RegExp(r'\s+')).first.toUpperCase();
  }

  String get displayFirstName {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return 'Friend';
    return trimmed.split(RegExp(r'\s+')).first;
  }

  UserProfile copyWith({String? name, String? email}) {
    return UserProfile(name: name ?? this.name, email: email ?? this.email);
  }

  Map<String, dynamic> toJson() => {'name': name, 'email': email};

  factory UserProfile.fromJson(Map<String, dynamic> json) {
    final name = json['name'];
    final email = json['email'];
    if (name != null && name is! String) {
      throw const FormatException('Invalid profile name.');
    }
    if (email != null && email is! String) {
      throw const FormatException('Invalid profile email.');
    }
    return UserProfile(
      name: name as String? ?? '',
      email: email as String? ?? '',
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is UserProfile && name == other.name && email == other.email;

  @override
  int get hashCode => Object.hash(name, email);
}
