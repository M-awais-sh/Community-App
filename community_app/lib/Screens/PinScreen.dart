import 'package:community_app/Models/AppSecurity.dart';
import 'package:flutter/material.dart';

enum PinMode { create, change, login }

class PinScreen extends StatefulWidget {
  final PinMode mode;

  const PinScreen({super.key, required this.mode});

  @override
  State<PinScreen> createState() => _PinScreenState();
}

class _PinScreenState extends State<PinScreen> {
  TextEditingController currentController = TextEditingController();
  TextEditingController newController = TextEditingController();
  TextEditingController confirmController = TextEditingController();

  @override
  void dispose() {
    currentController.dispose();
    newController.dispose();
    confirmController.dispose();
    super.dispose();
  }

  String get _title {
    switch (widget.mode) {
      case PinMode.create:
        return 'Add PIN';
      case PinMode.change:
        return 'Change PIN';
      case PinMode.login:
        return 'Enter PIN';
    }
  }

  void _showMessage(String text) {
    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          content: Text(text),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: Text('OK'),
            ),
          ],
        );
      },
    );
  }

  // Login mode verifies only the local lock, never a backend session.
  void _login() {
    if (currentController.text.trim() == AppSecurity.pin) {
      _showMessage(
        'PIN verified. Backend session validation is required before access.',
      );
    } else {
      currentController.clear();
      _showMessage('Wrong PIN. Please try again.');
    }
  }

  // Create or change: check the inputs, then save
  Future<void> _savePin() async {
    final newPin = newController.text.trim();
    final confirm = confirmController.text.trim();

    if (widget.mode == PinMode.change &&
        currentController.text.trim() != AppSecurity.pin) {
      _showMessage('Current PIN is incorrect.');
      return;
    }

    if (newPin.length < 4) {
      _showMessage('PIN must be at least 4 digits.');
      return;
    }

    if (newPin != confirm) {
      _showMessage('PINs do not match.');
      return;
    }

    await AppSecurity.savePin(newPin);

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('PIN saved successfully.')),
    );
    Navigator.pop(context);
  }

  Widget _pinField(TextEditingController controller, String label) {
    return TextField(
      controller: controller,
      keyboardType: TextInputType.number,
      obscureText: true,
      decoration: InputDecoration(
        labelText: label,
        border: OutlineInputBorder(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bool isLogin = widget.mode == PinMode.login;
    final bool isChange = widget.mode == PinMode.change;

    return Scaffold(
      appBar: AppBar(
        title: Text(_title),
        automaticallyImplyLeading: !isLogin, // no back button on login screen
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (isLogin)
                _pinField(currentController, 'Enter PIN'),

              if (isChange) ...[
                _pinField(currentController, 'Current PIN'),
                SizedBox(height: 16),
              ],

              if (!isLogin) ...[
                _pinField(newController, 'New PIN (at least 4 digits)'),
                SizedBox(height: 16),
                _pinField(confirmController, 'Confirm PIN'),
              ],

              SizedBox(height: 28),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: isLogin ? _login : _savePin,
                  child: Text(
                    isLogin ? 'Verify PIN' : 'Save',
                    style: TextStyle(fontSize: 16.0),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}