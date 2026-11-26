enum UserRole {
  member,
  admin,
}

class AppUser {
  const AppUser({
    required this.id,
    required this.fullName,
    required this.email,
    required this.role,
    this.phoneNumber = '',
  });

  final String id;
  final String fullName;
  final String email;
  final String phoneNumber;
  final UserRole role;

  bool get isAdmin => role == UserRole.admin;
  bool get isMember => role == UserRole.member;
}
