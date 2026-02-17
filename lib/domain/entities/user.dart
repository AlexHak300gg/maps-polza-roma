import 'package:equatable/equatable.dart';

class User extends Equatable {
  final int id;
  final String fullName;
  final String email;
  final String? phone;
  final String? avatarPath;

  const User({
    required this.id,
    required this.fullName,
    required this.email,
    this.phone,
    this.avatarPath,
  });

  @override
  List<Object?> get props => [
        id,
        fullName,
        email,
        phone,
        avatarPath,
      ];

  User copyWith({
    int? id,
    String? fullName,
    String? email,
    String? phone,
    String? avatarPath,
  }) {
    return User(
      id: id ?? this.id,
      fullName: fullName ?? this.fullName,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      avatarPath: avatarPath ?? this.avatarPath,
    );
  }

  String get initials {
    final nameParts = fullName.split(' ');
    if (nameParts.length >= 2) {
      return '${nameParts[0][0]}${nameParts[1][0]}'.toUpperCase();
    } else if (nameParts.isNotEmpty) {
      return nameParts[0][0].toUpperCase();
    }
    return 'U';
  }

  @override
  String toString() {
    return 'User(id: $id, fullName: $fullName, email: $email, phone: $phone, avatarPath: $avatarPath)';
  }
}