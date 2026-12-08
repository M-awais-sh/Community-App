import 'package:community_app/Models/Donation.dart';
import 'package:community_app/Models/Expense.dart';
import 'package:community_app/Screens/Home_Screen.dart';
import 'package:community_app/Screens/MembersScreen.dart';
import 'package:flutter/material.dart';

class TransactionsScreen extends StatefulWidget {
  const TransactionsScreen({super.key});

  @override
  State<TransactionsScreen> createState() => _TransactionsScreenState();
}

class _TransactionsScreenState extends State<TransactionsScreen> {
  List<Donation> dons = donations;   // global lists in model class
  List<Expense> exps = expenses;

  int selectedOption = 1;

  // Format a date as dd-mm-yyyy
  String _formatDate(DateTime date) {
    return '${date.day.toString().padLeft(2, '0')}-'
        '${date.month.toString().padLeft(2, '0')}-'
        '${date.year}';
  }

  // Builds the list based on the selected option (All, Donations, Expenses)
  List<Map<String, dynamic>> get _transactions {
    List<Map<String, dynamic>> list = [];

    // Add donations if "All" or "Donations" is selected
    if (selectedOption == 1 || selectedOption == 2) {
      for (final d in dons) {
        list.add({
          'title': d.member.name,
          'type': 'Donation',
          'amount': d.amount,
          'date': d.date,
        });
      }
    }

    // Add expenses if "All" or "Expenses" is selected
    if (selectedOption == 1 || selectedOption == 3) {
      for (final e in exps) {
        list.add({
          'title': 'Expense',
          'type': 'Expense',
          'amount': e.amount,
          'date': e.date,
        });
      }
    }

    // Newest transactions first
    list.sort((a, b) => b['date'].compareTo(a['date']));
    return list;
  }

  @override
  Widget build(BuildContext context) {
    final transactions = _transactions;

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
        currentIndex: 2,
        selectedItemColor: Colors.greenAccent,
        unselectedItemColor: Colors.grey,
        onTap: (index) {
          // Handle navigation based on the selected index
          if (index == 1) {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => MembersScreen()),
            );
          } else if (index == 0) {
            // Navigate to Records screen
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) {
                return HomeScreen();
              }),
            );
          }
        },
      ),
      appBar: AppBar(
        title: Text('Transactions'),
      ),
      body: Padding(
        padding: EdgeInsets.all(16.0),
        child: Column(
          children: [
            Row(
              spacing: 10,
              children: [
                Expanded(
                  child: InkWell(
                    onTap: () {
                      setState(() {
                        selectedOption = 1;
                      });
                    },
                    child: Container(
                      height: 50,
                      decoration: BoxDecoration(
                        color: selectedOption == 1
                            ? Colors.green
                            : const Color.fromARGB(255, 240, 227, 227),
                        border: Border.all(),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Center(
                        child: Text(
                          'All',
                          style: TextStyle(
                            color: selectedOption == 1 ? Colors.white : Colors.black,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                Expanded(
                    child: InkWell(
                  onTap: () {
                    setState(() {
                      selectedOption = 2;
                    });
                  },
                  child: Container(
                    height: 50,
                    decoration: BoxDecoration(
                      color: selectedOption == 2
                          ? Colors.green
                          : const Color.fromARGB(255, 240, 227, 227),
                      border: Border.all(),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Center(
                      child: Text(
                        'Donations',
                        style: TextStyle(
                          color: selectedOption == 2 ? Colors.white : Colors.black,
                        ),
                      ),
                    ),
                  ),
                )),
                Expanded(
                    child: InkWell(
                  onTap: () {
                    setState(() {
                      selectedOption = 3;
                    });
                  },
                  child: Container(
                    height: 50,
                    decoration: BoxDecoration(
                      color: selectedOption == 3
                          ? Colors.green
                          : const Color.fromARGB(255, 240, 227, 227),
                      border: Border.all(),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Center(
                      child: Text(
                        'Expenses',
                        style: TextStyle(
                          color: selectedOption == 3 ? Colors.white : Colors.black,
                        ),
                      ),
                    ),
                  ),
                )),
              ],
            ),
            SizedBox(height: 16),
            // List of transactions below the filter row
            Expanded(
              child: transactions.isEmpty
                  ? Center(child: Text('No transactions found.'))
                  : ListView.builder(
                      itemCount: transactions.length,
                      itemBuilder: (context, index) {
                        final item = transactions[index];
                        final isDonation = item['type'] == 'Donation';

                        return Card(
                          child: ListTile(
                            leading: CircleAvatar(
                              backgroundColor:
                                  isDonation ? Colors.green : Colors.red,
                              child: Icon(
                                isDonation
                                    ? Icons.arrow_downward
                                    : Icons.arrow_upward,
                                color: Colors.white,
                              ),
                            ),
                            title: Text(
                              item['title'],
                              style: TextStyle(fontWeight: FontWeight.bold),
                            ),
                            subtitle: Text(
                              '${item['type']} • ${_formatDate(item['date'])}',
                            ),
                            trailing: Text(
                              '${item['amount']}',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: isDonation ? Colors.green : Colors.red,
                              ),
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}