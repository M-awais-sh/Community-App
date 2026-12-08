import 'package:community_app/Models/Member.dart';

class Donation {
    Member member;
    int amount;
    DateTime date;
  
    Donation({
      required this.member,
      required this.amount,
      required this.date,
    });
}

List<Donation> donations = [

];