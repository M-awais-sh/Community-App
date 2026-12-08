import 'package:community_app/Models/Member.dart';
import 'package:flutter/material.dart';

class AddMemberScreen extends StatefulWidget {
  const new({super.key});

  @override
  State<AddMemberScreen> createState() => _AddMemberScreenState();
}

class _AddMemberScreenState extends State<AddMemberScreen> {
  TextEditingController nameController  = TextEditingController();
  TextEditingController phoneController = TextEditingController();
  TextEditingController expDonationController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Add Member'),
      ),
      body: Padding(
        padding: EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Full Name *', style: TextStyle(fontWeight: FontWeight.bold)),
            SizedBox(height: 10),
            TextField(
              controller: nameController,
              decoration: InputDecoration(
                labelText: 'Enter Full Name',
                border: OutlineInputBorder(),
              ),
            ),
            SizedBox(height: 16.0),
            Text('Phone Number *', style: TextStyle(fontWeight: FontWeight.bold)),
            SizedBox(height: 10),
            TextField(
              controller: phoneController,
              decoration: InputDecoration(
                labelText: 'Enter Phone Number',
                border: OutlineInputBorder(),
              ),
            ),
            SizedBox(height: 16.0),
            Text('Expected Monthly Donation *', style: TextStyle(fontWeight: FontWeight.bold)),
            SizedBox(height: 10),
            TextField(
              controller: expDonationController,
              decoration: InputDecoration(
                labelText: 'Enter Expected Monthly Donation(e.g 500)',
                border: OutlineInputBorder(),
              ),
            ),
            SizedBox(height: 28),
            ElevatedButton(
              onPressed: () {
                setState(() {
                  String fullname = nameController.text;
                  String phoneNo = phoneController.text;
                  int expDon = int.parse(expDonationController.text);
                  // Members.add(Member(name: fullname, donationAmount: expDon, phone: phoneNo));
                  nameController.text = '';
                  phoneController.text = '';
                  expDonationController.text = '';
                  showDialog(context: context, builder: (context){
                  return AlertDialog(title: Text('Success'), content: Text('Memeber Added Successfully.'),
                    actions: [
                      TextButton(onPressed: (){
                        Navigator.pop(context);
                      }, child: Text('OK'))
                    ],
                  );
                });
                });
              },
              child: Text('Save', style: TextStyle(fontSize: 16.0)),
            ),
          ],
        ),
      ),
    );
  }
}