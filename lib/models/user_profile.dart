class UserProfile {
  const UserProfile({
    required this.id,
    required this.name,
    required this.email,
    required this.phone,
    required this.avatarUrl,
    this.gender,
    this.dateOfBirth,
  });

  final String id;
  final String name;
  final String email;
  final String phone;
  final String avatarUrl;
  final String? gender;
  final DateTime? dateOfBirth;

  UserProfile copyWith({
    String? id,
    String? name,
    String? email,
    String? phone,
    String? avatarUrl,
    String? gender,
    DateTime? dateOfBirth,
  }) {
    return UserProfile(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      gender: gender ?? this.gender,
      dateOfBirth: dateOfBirth ?? this.dateOfBirth,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'email': email,
        'phone': phone,
        'avatarUrl': avatarUrl,
        'gender': gender,
        'dateOfBirth': dateOfBirth?.toIso8601String(),
      };

  factory UserProfile.fromJson(Map<String, dynamic> json) {
    final dateText = json['dateOfBirth']?.toString();
    return UserProfile(
      id: _stringValue(json['id'], _profileId(json['email'], json['phone'])),
      name: _stringValue(json['name'], 'Patient'),
      email: _stringValue(json['email'], ''),
      phone: _stringValue(json['phone'], ''),
      avatarUrl: _stringValue(json['avatarUrl'], ''),
      gender: _optionalString(json['gender']),
      dateOfBirth: dateText == null || dateText.isEmpty
          ? null
          : DateTime.tryParse(dateText),
    );
  }

  static String idFor({required String email, required String phone}) {
    return _profileId(email, phone);
  }
}

String _profileId(Object? email, Object? phone) {
  final key = _stringValue(email, _stringValue(phone, 'guest'));
  return key.trim().toLowerCase().replaceAll(RegExp(r'[^a-z0-9]+'), '-');
}

String _stringValue(Object? value, String fallback) {
  final text = value?.toString().trim() ?? '';
  return text.isEmpty ? fallback : text;
}

String? _optionalString(Object? value) {
  final text = value?.toString().trim() ?? '';
  return text.isEmpty ? null : text;
}
