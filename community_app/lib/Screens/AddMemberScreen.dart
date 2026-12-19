import 'package:community_app/Models/AppSession.dart';
import 'package:community_app/Services/api_service.dart';
import 'package:flutter/material.dart';

class AddMemberScreen extends StatefulWidget {
  const new({super.key});

  @override
  State<AddMemberScreen> createState() => _AddMemberScreenState();
}

class _AddMemberScreenState extends State<AddMemberScreen> {
  TextEditingController nameController = TextEditingController();
  TextEditingController phoneController = TextEditingController();
  TextEditingController expDonationController = TextEditingController();
  bool _saving = false;

  @override
  void dispose() {
    nameController.dispose();
    phoneController.dispose();
    expDonationController.dispose();
    super.dispose();
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _saveMember() async {
    final community = AppSession.community;
    if (community == null) {
      _showMessage('Please log in to add a member.');
      return;
    }

    final name = nameController.text.trim();
    final phone = phoneController.text.trim();
    final amount = int.tryParse(expDonationController.text.trim());
    if (name.isEmpty || phone.isEmpty) {
      _showMessage('Full name and phone number are required.');
      return;
    }
    if (amount == null || amount < 0) {
      _showMessage('Enter a valid monthly donation amount.');
      return;
    }

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Add Member'),
        content: Text('Add $name to your community?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('OK'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted || AppSession.community != community) {
      return;
    }

    setState(() => _saving = true);
    try {
      final result = await ApiService.addMember(
        name,
        phone,
        amount,
        community.communityId,
      );
      if (AppSession.community != community) return;
      if (mounted) _showMessage(result["message"].toString());
      if (result["success"] != true) return;

      if (mounted) {
        nameController.clear();
        phoneController.clear();
        expDonationController.clear();
      }
      try {
        await ApiService.refreshMembers();
      } catch (_) {
        if (mounted) {
          _showMessage(
            'Member saved. Pull down on the Members screen to refresh the list.',
          );
        }
      }
    } catch (_) {
      if (mounted) {
        _showMessage(
          'Unable to confirm the save. Refresh Members before trying again.',
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: !_saving,
      child: Scaffold(
        appBar: AppBar(title: Text('Add Member')),
        body: Padding(
          padding: EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Full Name *',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              SizedBox(height: 10),
              TextField(
                controller: nameController,
                decoration: InputDecoration(
                  labelText: 'Enter Full Name',
                  border: OutlineInputBorder(),
                ),
              ),
              SizedBox(height: 16.0),
              Text(
                'Phone Number *',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              SizedBox(height: 10),
              TextField(
                controller: phoneController,
                decoration: InputDecoration(
                  labelText: 'Enter Phone Number',
                  border: OutlineInputBorder(),
                ),
              ),
              SizedBox(height: 16.0),
              Text(
                'Expected Monthly Donation *',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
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
                onPressed: _saving ? null : _saveMember,
                child: Text('Save', style: TextStyle(fontSize: 16.0)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
