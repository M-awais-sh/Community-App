import 'package:flutter/material.dart';

class DonationReportScreen extends StatefulWidget {
  const new({super.key});

  @override
  State<DonationReportScreen> createState() => _DonationReportScreenState();
}

class _DonationReportScreenState extends State<DonationReportScreen> {

  int _selectedIndex = 1;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Donations Report'),),
      body: Padding(padding: EdgeInsets.all(16),
        child: Column(
          children: [
            Row(
              spacing: 10,
              children: [
                Expanded(child: InkWell(
                  onTap: (){
                    setState(() {
                      _selectedIndex = 1;
                    });
                  },
                  child: Container(
                    height: 50,
                    decoration: BoxDecoration(
                      border: Border.all(),
                      borderRadius: BorderRadius.circular(8),
                      color: _selectedIndex == 1 ? Colors.green : const Color.fromARGB(255, 223, 218, 218),
                    ),
                    child: Center(child: Text('Weekly', style: TextStyle(color: _selectedIndex == 1 ? Colors.white : Colors.black),)),
                  ),
                )),
                Expanded(child: InkWell(
                  onTap: (){
                    setState(() {
                      _selectedIndex = 2;
                    });
                  },
                  child: Container(
                    height: 50,
                    decoration: BoxDecoration(
                      border: Border.all(),
                      borderRadius: BorderRadius.circular(8),
                      color: _selectedIndex == 2 ? Colors.green : const Color.fromARGB(255, 223, 218, 218),
                    ),
                    child: Center(child: Text('Yearly', style: TextStyle(color: _selectedIndex == 2 ? Colors.white : Colors.black),)),
                  ),
                )),
              ],
            ),
            SizedBox(height: 10,),
          ],
        ),
      ),
    );
  }
}