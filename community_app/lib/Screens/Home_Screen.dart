
// ignore_for_file: unused_import

import 'package:community_app/Models/CommunityData.dart';
import 'package:community_app/Models/Member.dart';
import 'package:community_app/Screens/AddDonationScreen.dart';
import 'package:community_app/Screens/AddExpenseScreen.dart';
import 'package:community_app/Screens/AddMemberScreen.dart';
import 'package:community_app/Screens/MembersScreen.dart';
import 'package:community_app/Screens/Settings.dart';
import 'package:community_app/Screens/TransactionScreen.dart';
import 'package:community_app/Services/api_service.dart';
import 'package:flutter/material.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late final Future<void> _memberLoad;

  @override
  void initState() {
    super.initState();
    _memberLoad = _loadMembers();
  }

  Future<void> _loadMembers() async {
    try {
      await ApiService.refreshMembers();
      if (mounted) setState(() {});
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Unable to load members. Pull down on the Members screen to retry.')),
      );
    }
  }
  
  Future<void> _openScreen(Widget screen) async {
    await _memberLoad;
    if (!mounted) return;
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => screen),
    );
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      bottomNavigationBar: BottomNavigationBar(
        items: const <BottomNavigationBarItem>[
          BottomNavigationBarItem(
            icon: Icon(Icons.home),
            label: 'Home',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.group),
            label: 'Members',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.monetization_on_outlined),
            label: 'Records',
          ),
        ],
        currentIndex: 0,
        selectedItemColor: Colors.greenAccent,
        unselectedItemColor: Colors.grey,
        onTap: (index) {
          // Handle navigation based on the selected index
          if (index == 1) {
            _openScreen(MembersScreen());
          } else if (index == 2) {
            // Navigate to Records screen
            _openScreen(TransactionsScreen());
          }
        },
      ),
      appBar: AppBar(
        title: Text('Community App'),
        actions: [
          IconButton(
            icon: Icon(Icons.settings),
            onPressed: () {
              // Navigate to the Settings screen
              _openScreen(SettingsScreen());
            },
          ),
        ],
      ),
      body: Padding(padding: EdgeInsets.all(16.0), 
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
          Row(
            spacing: 10,
            children: [
              Expanded(child: Container(
                height: 100,
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.greenAccent),
                  borderRadius: BorderRadius.circular(8.0),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.people, size: 40),
                    Text('Members', style: TextStyle(fontSize: 16)),
                    Text('${Members.length}', style: TextStyle(fontSize: 14)),
                  ],
                ),
              )),
              Expanded(child: Container(
                height: 100,
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.greenAccent),
                  borderRadius: BorderRadius.circular(8.0),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.monetization_on_outlined, size: 40),
                    Text('Total Donations', style: TextStyle(fontSize: 16)),
                    Text('${Communitydata.data.totalDonations}', style: TextStyle(fontSize: 14)),
                  ],
                ),
              )
              ),
            ],
          ),
          SizedBox(height: 20),
          Row(
            spacing: 10,
            children: [
              Expanded(child: Container(
                height: 100,
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.greenAccent),
                  borderRadius: BorderRadius.circular(8.0),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.payments_outlined, size: 40),
                    Text('Total Expenses', style: TextStyle(fontSize: 16)),
                    Text('${Communitydata.data.totalExpenses}', style: TextStyle(fontSize: 14)),
                  ],
                ),
              )),
              Expanded(child: Container(
                height: 100,
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.greenAccent),
                  borderRadius: BorderRadius.circular(8.0),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.monetization_on_outlined, size: 40),
                    Text('Available Balance', style: TextStyle(fontSize: 16)),
                    Text('${Communitydata.data.balance}', style: TextStyle(fontSize: 14)),
                  ],
                ),
              )
              ),
            ],
          ),
          SizedBox(height: 20),
          Text('Quick Actions', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          SizedBox(height: 10),
          Row(children: [
            Expanded(
              child: InkWell(
                onTap: () {
                  // Navigate to Add Member Screen
                  _openScreen(AddMemberScreen());
                },
                child: Container(
                  height: 100,  
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.greenAccent),
                    borderRadius: BorderRadius.circular(8.0),
                  ),
                  child: Column(
                    spacing: 10,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      CircleAvatar(
                        backgroundColor: Colors.greenAccent,
                        child: Icon(Icons.person_add, color: Colors.white),
                      ),
                      Text('Add Member', style: TextStyle(fontSize: 16)),
                    ],
                  ),
                ),
              ),
            ),
            SizedBox(width: 10),
            Expanded(
              child: InkWell(
                onTap: () {
                  // Navigate to Add Donation Screen
                  _openScreen(AddDonationScreen());
                },
                child: Container(
                  height: 100,
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.greenAccent),
                    borderRadius: BorderRadius.circular(8.0),
                  ),
                  child: Column(
                    spacing: 10,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      CircleAvatar(
                        backgroundColor: Colors.greenAccent,
                        child: Icon(Icons.add, color: Colors.white),
                      ),
                      Text('Add Donation', style: TextStyle(fontSize: 16)),
                    ],
                  ),
                ),
              ),
            ),
          ],),
          SizedBox(height: 10),
          InkWell(
            onTap: () {
              // Navigate to Add Expense Screen
              _openScreen(AddExpenseScreen());
            },
            child: Container(
              height: 100,
              width: double.infinity,
              decoration: BoxDecoration(
                border: Border.all(color: Colors.greenAccent),
                borderRadius: BorderRadius.circular(8.0),
              ),
              child: Row(
                spacing: 10,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircleAvatar(
                    backgroundColor: Colors.greenAccent,
                    child: Icon(Icons.payment, color: Colors.white),
                  ),
                  Text('Add Expense', style: TextStyle(fontSize: 16)),
                ],
              ),
            ),
          )
        ],
      ),
      )
    );
  }
}
