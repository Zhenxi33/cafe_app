import 'dart:convert';

class UserProfile {
  const UserProfile({
    required this.name,
    required this.email,
    this.sex = '',
    this.phone = '',
    this.passwordHash = '',
  });

  final String name;
  final String email;
  final String sex;
  final String phone;

  /// Lightweight offline demo password digest stored locally on this device.
  ///
  /// This is strictly for local UI demo verification and is not a substitute
  /// for server-side cryptographic authentication (e.g. bcrypt/Argon2).
  final String passwordHash;

  static const UserProfile empty = UserProfile(name: '', email: '');

  bool get hasRegisteredAccount =>
      email.trim().isNotEmpty && passwordHash.isNotEmpty;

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

  bool matchesCredentials({required String email, required String password}) {
    if (!hasRegisteredAccount) return false;
    final normalizedEmail = email.trim().toLowerCase();
    if (this.email.trim().toLowerCase() != normalizedEmail) return false;
    return passwordHash == hashDemoPassword(password);
  }

  /// Deterministic 64-bit FNV-1a (two 32-bit JS/Web-safe lanes) digest used
  /// only so offline demo passwords are not stored in plaintext in local storage.
  static String hashDemoPassword(String password) {
    final bytes = utf8.encode('cafe_app_v1|$password');

    var h1 = 0x811C9DC5;
    var h2 = 0x84222325;
    for (final byte in bytes) {
      h1 = _mul32(h1 ^ byte, 0x01000193);
      h2 = _mul32(h2 ^ ((byte + 0x5A) & 0xFF), 0x01000193);
    }

    return '${h1.toRadixString(16).padLeft(8, '0')}'
        '${h2.toRadixString(16).padLeft(8, '0')}';
  }

  static int _mul32(int a, int b) {
    final lo = (a & 0xFFFF) * b;
    final hi = (((a >>> 16) * b) & 0xFFFF) << 16;
    return (lo + hi) & 0xFFFFFFFF;
  }

  UserProfile copyWith({
    String? name,
    String? email,
    String? sex,
    String? phone,
    String? passwordHash,
  }) {
    return UserProfile(
      name: name ?? this.name,
      email: email ?? this.email,
      sex: sex ?? this.sex,
      phone: phone ?? this.phone,
      passwordHash: passwordHash ?? this.passwordHash,
    );
  }

  Map<String, dynamic> toJson() => {
    'name': name,
    'email': email,
    'sex': sex,
    'phone': phone,
    'passwordHash': passwordHash,
  };

  factory UserProfile.fromJson(Map<String, dynamic> json) {
    final name = json['name'];
    final email = json['email'];
    final sex = json['sex'];
    final phone = json['phone'];
    final passwordHash = json['passwordHash'];
    if (name != null && name is! String) {
      throw const FormatException('Invalid profile name.');
    }
    if (email != null && email is! String) {
      throw const FormatException('Invalid profile email.');
    }
    if (sex != null && sex is! String) {
      throw const FormatException('Invalid profile sex.');
    }
    if (phone != null && phone is! String) {
      throw const FormatException('Invalid profile phone.');
    }
    if (passwordHash != null && passwordHash is! String) {
      throw const FormatException('Invalid profile passwordHash.');
    }
    return UserProfile(
      name: name as String? ?? '',
      email: email as String? ?? '',
      sex: sex as String? ?? '',
      phone: phone as String? ?? '',
      passwordHash: passwordHash as String? ?? '',
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is UserProfile &&
          name == other.name &&
          email == other.email &&
          sex == other.sex &&
          phone == other.phone &&
          passwordHash == other.passwordHash;

  @override
  int get hashCode => Object.hash(name, email, sex, phone, passwordHash);
}
