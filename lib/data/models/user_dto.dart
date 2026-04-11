import '../../domain/entities/user.dart';

/// DTO for ReqRes API user responses.
class UserDto {
  final int id;
  final String email;
  final String firstName;
  final String lastName;
  final String avatar;

  const UserDto({
    required this.id,
    required this.email,
    required this.firstName,
    required this.lastName,
    this.avatar = '',
  });

  factory UserDto.fromJson(Map<String, dynamic> json) {
    return UserDto(
      id: json['id'] as int,
      email: json['email'] as String? ?? '',
      firstName: json['first_name'] as String? ?? '',
      lastName: json['last_name'] as String? ?? '',
      avatar: json['avatar'] as String? ?? '',
    );
  }

  Map<String, dynamic> toJson() => {
    'email': email,
    'first_name': firstName,
    'last_name': lastName,
    'avatar': avatar,
  };

  User toEntity({int localId = 0, bool isSynced = true}) => User(
    id: localId,
    remoteId: id,
    email: email,
    firstName: firstName,
    lastName: lastName,
    job: '',
    avatar: avatar,
    isSynced: isSynced,
  );
}
