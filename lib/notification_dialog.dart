import 'package:flutter/material.dart';

class NotificationDialog extends StatelessWidget {
  final Function onYes;
  final Function onNo;

  const NotificationDialog({super.key, required this.onYes, required this.onNo});

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text('Enable Notifications?'),
      content: Text('Would you like to receive notifications from us?'),
      actions: <Widget>[
        TextButton(
          onPressed: () {
            onNo(); // Call the onNo function when No is pressed
            Navigator.of(context).pop(); // Close the dialog
          },
          child: Text('No'),
        ),
        TextButton(
          onPressed: () {
            onYes(); // Call the onYes function when Yes is pressed
            Navigator.of(context).pop(); // Close the dialog
          },
          child: Text('Yes'),
        ),
      ],
    );
  }
}
