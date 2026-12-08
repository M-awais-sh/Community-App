import 'package:community_app/Models/CommunityData.dart';
import 'package:community_app/Models/Donation.dart';
import 'package:community_app/Models/Member.dart';
import 'package:flutter/material.dart';

const List<String> monthNames = [
  'January', 'February', 'March', 'April', 'May', 'June',
  'July', 'August', 'September', 'October', 'November', 'December',
];

class MemberDetailScreen extends StatefulWidget {
  final Member member;

  const MemberDetailScreen({super.key, required this.member});

  @override
  State<MemberDetailScreen> createState() => _MemberDetailScreenState();
}

class _MemberDetailScreenState extends State<MemberDetailScreen> {
  Member get member => widget.member;

  // This member's donations from the global list, oldest first
  List<Donation> get _memberDonations {
    final list = donations.where((d) => d.member == member).toList();
    list.sort((a, b) => a.date.compareTo(b.date));
    return list;
  }

  String _monthLabel(DateTime date) =>
      '${monthNames[date.month - 1]} ${date.year}';

  // Edit name, phone and expected donation
  void _editMember() {
    final nameController = TextEditingController(text: member.name);
    final phoneController = TextEditingController(text: member.phone);
    final amountController =
        TextEditingController(text: member.donationAmount.toString());

    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text('Edit Member'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameController,
                decoration: InputDecoration(labelText: 'Full Name'),
              ),
              TextField(
                controller: phoneController,
                keyboardType: TextInputType.phone,
                decoration: InputDecoration(labelText: 'Phone Number'),
              ),
              TextField(
                controller: amountController,
                keyboardType: TextInputType.number,
                decoration:
                    InputDecoration(labelText: 'Expected Monthly Donation'),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: Text('Cancel'),
            ),
            TextButton(
              onPressed: () {
                final name = nameController.text.trim();
                final phone = phoneController.text.trim();
                final amount = int.tryParse(amountController.text.trim());

                if (name.isEmpty || phone.isEmpty || amount == null) return;

                setState(() {
                  member.name = name;
                  member.phone = phone;
                  member.donationAmount = amount;
                });
                Navigator.pop(dialogContext);
              },
              child: Text('Save'),
            ),
          ],
        );
      },
    );
  }

  // Remove the member and all their donations, after confirmation
  void _removeMember() {
    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text('Remove Member'),
          content: Text('Are you sure you want to remove ${member.name}?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: Text('Cancel'),
            ),
            TextButton(
              onPressed: () {
                // Subtract this member's donations from the totals
                for (final d in _memberDonations) {
                  Communitydata.data.totalDonations -= d.amount;
                  Communitydata.data.balance -= d.amount;
                }
                donations.removeWhere((d) => d.member == member);
                Members.remove(member);

                Navigator.pop(dialogContext); // close dialog
                Navigator.pop(context); // back to members list
              },
              child: Text('Remove', style: TextStyle(color: Colors.red)),
            ),
          ],
        );
      },
    );
  }

  // Edit the amount of one donation
  void _editDonation(Donation donation) {
    final amountController =
        TextEditingController(text: donation.amount.toString());

    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text('Edit ${_monthLabel(donation.date)}'),
          content: TextField(
            controller: amountController,
            keyboardType: TextInputType.number,
            decoration: InputDecoration(labelText: 'Donation Amount'),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: Text('Cancel'),
            ),
            TextButton(
              onPressed: () {
                final newAmount = int.tryParse(amountController.text.trim());
                if (newAmount == null) return;

                // Adjust the totals by the difference
                final difference = newAmount - donation.amount;
                Communitydata.data.totalDonations += difference;
                Communitydata.data.balance += difference;

                setState(() {
                  donation.amount = newAmount;
                });
                Navigator.pop(dialogContext);
              },
              child: Text('Save'),
            ),
          ],
        );
      },
    );
  }

  // Remove one donation record
  void _removeDonation(Donation donation) {
    Communitydata.data.totalDonations -= donation.amount;
    Communitydata.data.balance -= donation.amount;

    setState(() {
      donations.remove(donation);
    });
  }

  @override
  Widget build(BuildContext context) {
    final memberDonations = _memberDonations;

    return Scaffold(
      appBar: AppBar(
        title: Text('Member Details'),
      ),
      body: Padding(
        padding: EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Name', style: TextStyle(fontWeight: FontWeight.bold)),
            Text(member.name, style: TextStyle(fontSize: 16)),
            SizedBox(height: 12),
            Text('Phone Number', style: TextStyle(fontWeight: FontWeight.bold)),
            Text(member.phone, style: TextStyle(fontSize: 16)),
            SizedBox(height: 12),
            Text('Expected Monthly Donation',
                style: TextStyle(fontWeight: FontWeight.bold)),
            Text('${member.donationAmount}', style: TextStyle(fontSize: 16)),
            SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: _editMember,
                    icon: Icon(Icons.edit),
                    label: Text('Edit'),
                  ),
                ),
                SizedBox(width: 10),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: _removeMember,
                    icon: Icon(Icons.delete),
                    label: Text('Remove'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.red,
                      foregroundColor: Colors.white,
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: 20),
            Text('Donations by Month',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
            SizedBox(height: 10),
            Expanded(
              child: memberDonations.isEmpty
                  ? Center(child: Text('No donations recorded yet.'))
                  : ListView.builder(
                      itemCount: memberDonations.length,
                      itemBuilder: (context, index) {
                        final donation = memberDonations[index];
                        return Card(
                          child: ListTile(
                            title: Text(_monthLabel(donation.date),
                                style: TextStyle(fontWeight: FontWeight.bold)),
                            subtitle: Text('Amount: ${donation.amount}'),
                            trailing: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                IconButton(
                                  icon: Icon(Icons.edit, color: Colors.green),
                                  onPressed: () => _editDonation(donation),
                                ),
                                IconButton(
                                  icon: Icon(Icons.delete, color: Colors.red),
                                  onPressed: () => _removeDonation(donation),
                                ),
                              ],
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