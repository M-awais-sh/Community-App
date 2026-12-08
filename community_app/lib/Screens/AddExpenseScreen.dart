import 'package:community_app/Models/CommunityData.dart';
import 'package:community_app/Models/Expense.dart';
import 'package:flutter/material.dart';

class AddExpenseScreen extends StatefulWidget {
  const AddExpenseScreen({super.key});

  @override
  State<AddExpenseScreen> createState() => _AddExpenseScreenState();
}

class _AddExpenseScreenState extends State<AddExpenseScreen> {
  TextEditingController recipientController = TextEditingController();
  TextEditingController amountController = TextEditingController();
  TextEditingController purposeController = TextEditingController();
  DateTime selectedDate = DateTime.now();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Add Expense'),
      ),
      body: Padding(
        padding: EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Recipient Name *', style: TextStyle(fontWeight: FontWeight.bold)),
            SizedBox(height: 10),
            TextField(
              controller: recipientController,
              decoration: InputDecoration(
                labelText: 'Enter Recipient Name',
                border: OutlineInputBorder(),
              ),
            ),
            SizedBox(height: 16.0),
            Text('Amount *', style: TextStyle(fontWeight: FontWeight.bold)),
            SizedBox(height: 10),
            TextField(
              controller: amountController,
              decoration: InputDecoration(
                labelText: 'Enter Amount',
                border: OutlineInputBorder(),
              ),
            ),
            SizedBox(height: 16),
            Text('Date *', style: TextStyle(fontWeight: FontWeight.bold)),
            SizedBox(height: 10),
            Container(
              decoration: BoxDecoration(
                border: Border.all(color: Colors.grey),
                borderRadius: BorderRadius.circular(8.0),
              ),
              child: ListTile(
                title: Text('${selectedDate.day.toString().padLeft(2, '0')}-${selectedDate.month.toString().padLeft(2, '0')}-${selectedDate.year}'),
                trailing: Icon(Icons.calendar_today),
                onTap: () async {
                  DateTime? picked = await showDatePicker(
                    context: context,
                    initialDate: selectedDate,
                    firstDate: DateTime(2000),
                    lastDate: DateTime(2040),
                  );
                  if (picked != null && picked != selectedDate)
                  { setState(() {
                      selectedDate = picked;
                    });
                  }
                },
              ),
            ),
            SizedBox(height: 16),
            Text('Purpose/Notes (Optional)', style: TextStyle(fontWeight: FontWeight.bold)),
            SizedBox(height: 10),
            TextFormField(
              controller: purposeController,
              maxLines: 3,
              decoration: InputDecoration(
                hintText: 'Enter Purpose or Description\nfor the Expense',
                hintStyle: TextStyle(color: Colors.grey),
                border: OutlineInputBorder(),
              ),
            ),
            SizedBox(height: 28),
            ElevatedButton(
              onPressed: () {
                // Handle form submission
                String name = recipientController.text;
                int amount = int.parse(amountController.text);
                String purpose = purposeController.text;
                if(amount <= Communitydata.data.totalDonations)
                {
                  
                  expenses.add(Expense(recipientName: name, amount: amount, date: selectedDate, purpose: purpose)); 
                  Communitydata.data.balance -= amount;
                  Communitydata.data.totalExpenses += amount;
                  recipientController.text = '';
                  amountController.text = '';
                  purposeController.text = '';
                  showDialog(context: context, builder: (context){
                      return AlertDialog(title: Text('Successful'),
                            content: Text('Expense Added Successfully'),
                            actions: [
                              TextButton(onPressed: (){
                                Navigator.pop(context);
                              }, child: Text('OK'))
                            ],
                      );
                    });
                }
                else
                {
                  showDialog(context: context, builder: (context){
                      return AlertDialog(title: Text('Failed'),
                            content: Text('Expense Amount cannot be greater that available Balance!'),
                            actions: [
                              TextButton(onPressed: (){
                                Navigator.pop(context);
                              }, child: Text('OK'))
                            ],
                      );
                    });
                }
              },
              child: Text('Save', style: TextStyle(fontSize: 16.0)),
            ),
          ],
        ),
      ),
    );
  }
}