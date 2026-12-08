class Communitydata {
  int totalDonations;
  int balance;
  int totalExpenses;

  Communitydata({required this.balance, required this.totalDonations, required this.totalExpenses});
  static var data = Communitydata(balance: 0, totalDonations: 0, totalExpenses: 0);
}

