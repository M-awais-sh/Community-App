class Expense {
    String recipientName;
    int amount;
    DateTime date;
    String? purpose;
  
    Expense({
      required this.recipientName,
      required this.amount,
      required this.date,
      this.purpose,
    });
}

List<Expense> expenses = [

];