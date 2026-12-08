import 'package:community_app/Models/Member.dart';
import 'package:community_app/Screens/AddMemberScreen.dart';
import 'package:community_app/Screens/MemberDetailsScreen.dart';
import 'package:flutter/material.dart';

class MembersScreen extends StatefulWidget {
  const MembersScreen({super.key});

  @override
  State<MembersScreen> createState() => _MembersScreenState();
}

class _MembersScreenState extends State<MembersScreen> {
  List<Member> members = Members;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          await Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => AddMemberScreen()),
          );
          // Show the newly added member
          setState(() {
            members = Members;
          });
        },
        tooltip: 'Add Member',
        child: Icon(Icons.add),
      ),
      appBar: AppBar(
        title: Text('Members'),
      ),
      body: Padding(
        padding: EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextFormField(
              decoration: InputDecoration(
                labelText: 'Search Members',
                prefixIcon: Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8.0),
                ),
              ),
              onChanged: (value) {
                setState(() {
                  members = Members
                      .where((member) =>
                          member.name.toLowerCase().startsWith(value.toLowerCase()))
                      .toList();
                });
              },
            ),
            SizedBox(height: 16.0),
            Text('Members List', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
            SizedBox(height: 10),
            Expanded(
              child: ListView.builder(
                itemCount: members.length,
                itemBuilder: (context, index) {
                  final member = members[index];
                  return Card(
                    child: ListTile(
                      minTileHeight: 75,
                      leading: CircleAvatar(
                        child: Text(member.name[0]),
                      ),
                      title: Text(member.name,
                          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                      subtitle: Text(member.phone),
                      trailing: Icon(Icons.arrow_forward_ios),
                      onTap: () async {
                        await Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => MemberDetailScreen(member: member),
                          ),
                        );
                        // Refresh in case the member was edited or removed
                        setState(() {
                          members = Members;
                        });
                      },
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