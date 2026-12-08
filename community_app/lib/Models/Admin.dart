class Admin {
  int adminId;
  String fullName;
  String email;

  Admin({
    required this.adminId,
    required this.fullName,
    required this.email,
  });

  static Admin fromJson(Map<String, dynamic> json) {
    return Admin(
      adminId: json['admin_id'],
      fullName: json['full_name'],
      email: json['email'],
    );
  }
}
