import 'dart:convert';

class Member {
  const Member({
    required this.id,
    required this.name,
    required this.phone,
    this.email = '',
    required this.joinedDate,
  });

  final String id;
  final String name;
  final String phone;
  final String email;
  final DateTime joinedDate;

  String get initials {
    final parts = name.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty) return '?';
    if (parts.length == 1) return parts.first.substring(0, 1).toUpperCase();
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }

  Map<String, dynamic> toMap() => {
        'id': id,
        'name': name,
        'phone': phone,
        'email': email,
        'joinedDate': joinedDate.toIso8601String(),
      };

  factory Member.fromMap(Map<String, dynamic> map) => Member(
        id: map['id'] as String,
        name: map['name'] as String,
        phone: map['phone'] as String,
        email: (map['email'] as String?) ?? '',
        joinedDate: DateTime.parse(map['joinedDate'] as String),
      );

  String toJson() => jsonEncode(toMap());
  factory Member.fromJson(String source) =>
      Member.fromMap(jsonDecode(source) as Map<String, dynamic>);
}
