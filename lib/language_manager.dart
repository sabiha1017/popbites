import 'package:flutter/material.dart';

class LanguageManager {
  static String selectedLanguage = 'English'; // Default language

  // A list of available languages
  static const List<String> availableLanguages = [
    'English',
    'Spanish',
    'French',
    'German',
    'Telugu',
    'Hindi',
    'Urdu',
    'Malayalam',
    'Tamil',
    'Kannada',
    'Chinese',
  ];

  // Function to change language
  static void setLanguage(String language) {
    selectedLanguage = language;
  }

  // Function to get the current selected language
  static String getLanguage() {
    return selectedLanguage;
  }

  // Function to show available languages in a dropdown dialog
  static Future<void> showLanguageDialog(BuildContext context) async {
    final selectedLang = await showDialog<String>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text('Select Language'),
          content: DropdownButton<String>(
            value: selectedLanguage,
            items: availableLanguages
                .map<DropdownMenuItem<String>>((String value) {
              return DropdownMenuItem<String>(
                value: value,
                child: Text(value),
              );
            }).toList(),
            onChanged: (String? newValue) {
              if (newValue != null) {
                setLanguage(newValue);
                Navigator.of(context)
                    .pop(newValue); // Close dialog and return the new value
              }
            },
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context)
                    .pop(); // Close the dialog if Cancel is pressed
              },
              child: Text('Cancel'),
            ),
          ],
        );
      },
    );

    // If the user selected a language, print it (you can replace this with actual functionality)
    if (selectedLang != null) {
      ("Selected Language: $selectedLang");
    }
  }
}
