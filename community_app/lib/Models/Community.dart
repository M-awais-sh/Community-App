class Community {
  int communityId;
  int adminId;
  String communityName;

  Community({
    required this.communityId,
    required this.adminId,
    required this.communityName,
  });

  static Community fromJson(Map<String, dynamic> json) {
    return Community(
      communityId: json['community_id'],
      adminId: json['admin_id'],
      communityName: json['community_name'],
    );
  }
}
