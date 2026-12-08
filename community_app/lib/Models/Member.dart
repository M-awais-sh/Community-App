class Member {
  int memberId;
  String name;
  int donationAmount;
  String phone;
  bool isActive;

  Member({
    required this.memberId,
    required this.name,
    required this.donationAmount,
    required this.phone,
    this.isActive = true,
  });

  static Member fromJson(Map<String, dynamic> json) {
    return Member(
      memberId: json['member_id'],
      name: json['name'],
      donationAmount: json['monthly_donation'],
      phone: json['phone'],
      isActive: json['is_active'],
    );
  }
}
List<Member> Members = [
  
];