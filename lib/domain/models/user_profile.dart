import 'package:equatable/equatable.dart';
import '../../core/formatters.dart';

class UserProfile extends Equatable {
  const UserProfile({
    required this.name,
    required this.email,
  });

  static const UserProfile michaelDev = UserProfile(
    name: 'Michael Dev',
    email: 'michaeldev@gmail.com',
  );

  final String name;
  final String email;

  String get initials => CdFormatters.initials(name);

  UserProfile copyWith({
    String? name,
    String? email,
  }) {
    return UserProfile(
      name: name ?? this.name,
      email: email ?? this.email,
    );
  }

  factory UserProfile.fromJson(Map<String, dynamic> json) {
    return UserProfile(
      name: json['name'] as String? ?? michaelDev.name,
      email: json['email'] as String? ?? michaelDev.email,
    );
  }

  Map<String, dynamic> toJson() => {
        'name': name,
        'email': email,
      };

  @override
  List<Object?> get props => [name, email];
}
