enum UserRole { admin, resident }

class UserAccount {
  final String id;
  final String name;
  final String roleLabel;
  final String email;
  final String phone;
  final UserRole role;
  final String? residentId;
  final String? address;

  const UserAccount({
    required this.id,
    required this.name,
    required this.roleLabel,
    required this.email,
    required this.phone,
    required this.role,
    this.residentId,
    this.address,
  });

  String get initials {
    final parts = name.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty) return 'RQ';
    if (parts.length == 1) return parts.first.substring(0, 1).toUpperCase();
    return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
  }
}