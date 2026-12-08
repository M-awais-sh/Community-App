import 'package:community_app/Screens/DonationReportScreen.dart';
import 'package:community_app/Screens/ExpenseReportScreen.dart';
import 'package:flutter/material.dart';

class ReportScreen extends StatefulWidget {
  const new({super.key});

  @override
  State<ReportScreen> createState() => _ReportScreenState();
}

class _ReportScreenState extends State<ReportScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Reports'),),
      body: Padding(padding: EdgeInsets.all(16),
       child: Column(
        children: [
          ListTile(
            leading: Icon(Icons.arrow_circle_down_rounded, size: 30,),
            title: Text('Donations Report', style: TextStyle(fontSize: 18),),
            trailing: Icon(Icons.arrow_forward_ios),
            onTap: () {
              Navigator.push(context, MaterialPageRoute(builder: (context){
                return DonationReportScreen();
              }));
            },
          ),
          Divider(),
          ListTile(
            leading: Icon(Icons.arrow_circle_up_rounded, size: 30,),
            title: Text('Expenses Report', style: TextStyle(fontSize: 18),),
            trailing: Icon(Icons.arrow_forward_ios),
            onTap: () {
              Navigator.push(context, MaterialPageRoute(builder: (context){
                return ExpenseReportScreen();
              }));
            },
          )
        ],
       ),
      ),
    );
  }
}