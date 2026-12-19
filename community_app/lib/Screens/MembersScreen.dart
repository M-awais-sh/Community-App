import 'package:community_app/Models/Member.dart';
import 'package:community_app/Screens/AddMemberScreen.dart';
import 'package:community_app/Screens/MemberDetailsScreen.dart';
import 'package:community_app/Services/api_service.dart';
import 'package:flutter/material.dart';

class MembersScreen extends StatefulWidget {
  const MembersScreen({super.key});

  @override
  State<MembersScreen> createState() => _MembersScreenState();
}

class _MembersScreenState extends State<MembersScreen> {
  String _search = '';

  Future<void> _refreshMembers() async {
    try {
      await ApiService.refreshMembers();
      if (mounted) setState(() {});
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Unable to load members. Please try again.'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final members = Members.where(
      (member) => member.name.toLowerCase().startsWith(_search.toLowerCase()),
    ).toList();
    return Scaffold(
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          await Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => AddMemberScreen()),
          );
          if (mounted) setState(() {});
        },
        tooltip: 'Add Member',
        child: Icon(Icons.add),
      ),
      appBar: AppBar(title: Text('Members')),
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
                  _search = value;
                });
              },
            ),
            SizedBox(height: 16.0),
            Text(
              'Members List',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
            ),
            SizedBox(height: 10),
            Expanded(
              child: RefreshIndicator(
                onRefresh: _refreshMembers,
                child: ListView.builder(
                  physics: const AlwaysScrollableScrollPhysics(),
                  itemCount: members.isEmpty ? 1 : members.length,
                  itemBuilder: (context, index) {
                    if (members.isEmpty) {
                      return const Center(child: Text('No members found.'));
                    }
                    final member = members[index];
                    return Card(
                      child: ListTile(
                        minTileHeight: 75,
                        leading: CircleAvatar(child: Text(member.name[0])),
                        title: Text(
                          member.name,
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        subtitle: Text(member.phone),
                        trailing: Icon(Icons.arrow_forward_ios),
                        onTap: () async {
                          await Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) =>
                                  MemberDetailScreen(member: member),
                            ),
                          );
                          // Refresh in case the member was edited or removed
                          if (mounted) setState(() {});
                        },
                      ),
                    );
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
