import 'package:flutter/material.dart';

class HelpDialog extends StatelessWidget {
  const HelpDialog({super.key});

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text('Customer Support'),
      content: Text(
        'If you need assistance, please contact our customer support at:\n\n'
        'Email: support@popbites.com\nPhone: +1 234 567 890\n\n'
        'We are here to help you 24/7.',
        style: TextStyle(fontSize: 16),
      ),
      actions: <Widget>[
        TextButton(
          onPressed: () {
            Navigator.of(context)
                .pop(); // Close the dialog and go back to ProfilePage
          },
          child: Text('OK'),
        ),
      ],
    );
  }
}
