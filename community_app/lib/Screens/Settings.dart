import 'package:community_app/Models/AppSecurity.dart';
import 'package:community_app/Models/AppSession.dart';
import 'package:community_app/Models/CommunityData.dart';
import 'package:community_app/Models/Donation.dart';
import 'package:community_app/Models/Expense.dart';
import 'package:community_app/Models/Member.dart';
import 'package:community_app/Screens/PinScreen.dart';
import 'package:community_app/Screens/ReportScreen.dart';
import 'package:community_app/Screens/WelcomeScreen.dart';
import 'package:flutter/material.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  // Shows a short message at the bottom of the screen
  void _showMessage(String text) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Settings')),
      body: Padding(
        padding: EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ListTile(
              leading: Icon(Icons.line_weight, size: 30),
              title: Text('Reports', style: TextStyle(fontSize: 18)),
              trailing: Icon(Icons.arrow_forward_ios),
              onTap: () {
                // Handle reports
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) {
                      return ReportScreen();
                    },
                  ),
                );
              },
            ),
            Divider(),
            ListTile(
              leading: Icon(Icons.lock_outline, size: 30),
              title: Text('Add PIN', style: TextStyle(fontSize: 18)),
              onTap: () {
                if (AppSecurity.hasPin) {
                  _showMessage('PIN already exists. Use Change PIN instead.');
                } else {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => PinScreen(mode: PinMode.create),
                    ),
                  );
                }
              },
            ),
            Divider(),
            ListTile(
              leading: Icon(Icons.lock, size: 30),
              title: Text('Change PIN', style: TextStyle(fontSize: 18)),
              onTap: () {
                if (!AppSecurity.hasPin) {
                  _showMessage('Please add a PIN first.');
                } else {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => PinScreen(mode: PinMode.change),
                    ),
                  );
                }
              },
            ),
            Divider(),
            ListTile(
              leading: Icon(Icons.exit_to_app),
              title: Text('Logout', style: TextStyle(fontSize: 18)),
              onTap: () {
                AppSession.clear();

                Members.clear();
                donations.clear();
                expenses.clear();

                Communitydata.data.totalDonations = 0;
                Communitydata.data.totalExpenses = 0;
                Communitydata.data.balance = 0;

                Navigator.pushAndRemoveUntil(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const WelcomeScreen(),
                  ),
                  (route) => false,
                );
              },
            ),
            Divider(),
            ListTile(
              leading: Icon(Icons.lock_open),
              title: Text('Remove PIN'),
              onTap: () {
                if (AppSecurity.hasPin) {
                  TextEditingController pinController = TextEditingController();
                  showDialog(
                    context: context,
                    builder: (context) {
                      return AlertDialog(
                        title: Text('PIN Confirmation'),
                        content: TextFormField(
                          controller: pinController,
                          keyboardType: TextInputType.number,
                          obscureText: true,
                          decoration: InputDecoration(
                            labelText: 'Enter Current PIN',
                            border: OutlineInputBorder(),
                          ),
                        ),
                        actions: [
                          TextButton(
                            onPressed: () {
                              Navigator.pop(context);
                            },
                            child: Text('Cancel'),
                          ),

                          TextButton(
                            onPressed: () async {
                              if (pinController.text.trim() !=
                                  AppSecurity.pin) {
                                _showMessage('Password Incorrect!');
                                return;
                              }

                              await AppSecurity.removePin();
                              Navigator.pop(context);
                              _showMessage('PIN removed Successfully');
                            },
                            child: Text('Remove'),
                          ),
                        ],
                      );
                    },
                  );
                } else {
                  _showMessage('No PIN is set. Add PIN first to remove PIN');
                }
              },
            ),
            Divider(),
            ListTile(
              leading: Icon(Icons.info, size: 30),
              title: Text('About', style: TextStyle(fontSize: 18)),
              onTap: () {
                showDialog(
                  barrierDismissible: false,
                  context: context,
                  builder: (BuildContext context) {
                    return AlertDialog(
                      title: Text('About'),
                      content: Text(
                        'Community App\nVersion 1.0.0\nDeveloped by DevAwais',
                      ),
                      actions: [
                        TextButton(
                          onPressed: () {
                            Navigator.of(context).pop();
                          },
                          child: Text('OK'),
                        ),
                      ],
                    );
                  },
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
