import 'package:equatable/equatable.dart';

/// Domain entity for a User.
class User extends Equatable {
  final int id;
  final int? remoteId;
  final String email;
  final String firstName;
  final String lastName;
  final String job;
  final String avatar;
  final bool isSynced;

  const User({
    required this.id,
    this.remoteId,
    required this.email,
    required this.firstName,
    required this.lastName,
    this.job = '',
    this.avatar = '',
    this.isSynced = true,
  });

  String get fullName =>
      [firstName, lastName].where((part) => part.trim().isNotEmpty).join(' ');

  @override
  List<Object?> get props => [
    id,
    remoteId,
    email,
    firstName,
    lastName,
    job,
    avatar,
    isSynced,
  ];
}
