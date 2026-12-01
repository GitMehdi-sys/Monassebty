class AppUser {
  final String id;
  final String phone;
  final String username;
  final String fullName;
  final String role;
  final Map<String, dynamic>? vendorDetails;
  final Map<String, dynamic>? vendorRequest;

  const AppUser({
    required this.id,
    required this.phone,
    required this.username,
    required this.fullName,
    required this.role,
    this.vendorDetails,
    this.vendorRequest,
  });

  bool get isAdmin => role == 'superadmin' || role == 'moderator';
  bool get isVendor => role == 'vendor';
  bool get isUser => role == 'user';

  String get displayName {
    final brand = vendorDetails?['brand_name']?.toString();
    if (brand != null && brand.isNotEmpty) return brand;
    if (fullName.isNotEmpty) return fullName;
    if (username.isNotEmpty) return username;
    return phone;
  }

  factory AppUser.fromJson(Map<String, dynamic> json) {
    return AppUser(
      id: (json['_id'] ?? json['id'] ?? '').toString(),
      phone: (json['phone'] ?? '').toString(),
      username: (json['username'] ?? '').toString(),
      fullName: (json['full_name'] ?? json['fullName'] ?? json['username'] ?? '').toString(),
      role: (json['role'] ?? 'user').toString(),
      vendorDetails: json['vendorDetails'] is Map<String, dynamic>
          ? Map<String, dynamic>.from(json['vendorDetails'] as Map)
          : null,
      vendorRequest: json['vendorRequest'] is Map<String, dynamic>
          ? Map<String, dynamic>.from(json['vendorRequest'] as Map)
          : null,
    );
  }
}
