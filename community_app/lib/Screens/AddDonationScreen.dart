import 'package:community_app/Models/CommunityData.dart';
import 'package:community_app/Models/Donation.dart';
import 'package:community_app/Models/Member.dart';
import 'package:flutter/material.dart';

class AddDonationScreen extends StatefulWidget {
  const AddDonationScreen({super.key});

  @override
  State<AddDonationScreen> createState() => _AddDonationScreenState();
}

class _AddDonationScreenState extends State<AddDonationScreen> {
  List<Member> members = Members;
  TextEditingController amountController = TextEditingController();
  Member? selectedMember;
  DateTime selectedDate = DateTime.now();

  void _showMessage(String title, String message) {
    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text(title),
          content: Text(message),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: Text('OK'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Add Donation'),
      ),
      body: Padding(
        padding: EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Member *', style: TextStyle(fontWeight: FontWeight.bold)),
            DropdownButton<Member>(
              isExpanded: true,
              hint: Text('Select Member'),
              value: selectedMember,
              items: members.map((member) {
                return DropdownMenuItem<Member>(
                  value: member,
                  child: Text(member.name),
                );
              }).toList(),
              onChanged: (newValue) {
                setState(() {
                  selectedMember = newValue;
                });
              },
            ),
            SizedBox(height: 16.0),
            Text('Donation Date *', style: TextStyle(fontWeight: FontWeight.bold)),
            SizedBox(height: 10),
            Container(
              decoration: BoxDecoration(
                border: Border.all(color: Colors.grey),
                borderRadius: BorderRadius.circular(8.0),
              ),
              child: ListTile(
                title: Text(
                    '${selectedDate.day.toString().padLeft(2, '0')}-${selectedDate.month.toString().padLeft(2, '0')}-${selectedDate.year}'),
                trailing: Icon(Icons.calendar_today),
                onTap: () async {
                  DateTime? picked = await showDatePicker(
                    context: context,
                    initialDate: selectedDate,
                    firstDate: DateTime(2000),
                    lastDate: DateTime(2040),
                  );
                  if (picked != null && picked != selectedDate) {
                    setState(() {
                      selectedDate = picked;
                    });
                  }
                },
              ),
            ),
            SizedBox(height: 16.0),
            Text('Donation Amount *', style: TextStyle(fontWeight: FontWeight.bold)),
            SizedBox(height: 10),
            TextField(
              controller: amountController,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: 'Enter Donation Amount(e.g 500)',
                border: OutlineInputBorder(),
              ),
            ),
            SizedBox(height: 28),
            ElevatedButton(
              onPressed: () {
                if (selectedMember == null) {
                  _showMessage('Member selection', 'Please select member from list');
                  return;
                }

                final amount = int.tryParse(amountController.text.trim());
                if (amount == null || amount <= 0) {
                  _showMessage('Invalid amount', 'Please enter a valid donation amount.');
                  return;
                }

                donations.add(Donation(
                  member: selectedMember!,
                  amount: amount,
                  date: selectedDate,
                ));
                Communitydata.data.totalDonations += amount;
                Communitydata.data.balance += amount;

                setState(() {
                  amountController.text = '';
                  selectedMember = null;
                });

                _showMessage('Successful', 'Donation added successfully');
              },
              child: Text('Save', style: TextStyle(fontSize: 16.0)),
            ),
          ],
        ),
      ),
    );
  }
}