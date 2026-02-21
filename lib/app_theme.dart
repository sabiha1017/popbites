import 'package:flutter/material.dart';

ThemeData appTheme() {
  return ThemeData(
    primaryColor: Colors.red, // Primary color set to red
    scaffoldBackgroundColor: Colors.black, // Set the background color to black
    colorScheme: const ColorScheme.dark(
      primary: Colors.red,
      secondary: Colors.white, // Accent color is set to white
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: Colors.black, // AppBar background color
      centerTitle: true,
      titleTextStyle: TextStyle(
        color: Colors.red, // ✅ AppBar title in red
        fontSize: 22,
        fontWeight: FontWeight.bold,
      ),
    ),
    bottomNavigationBarTheme: const BottomNavigationBarThemeData(
      selectedItemColor: Colors.red, // Selected item color in bottom navigation
      unselectedItemColor: Colors.white, // Unselected items will be white
      backgroundColor: Colors.black, // Bottom navigation background color
    ),
    inputDecorationTheme: InputDecorationTheme(
      fillColor: Colors.black12, // Input fields' background color
      filled: true, // Ensure fields are filled with the background color
      border: OutlineInputBorder(
        borderRadius:
            BorderRadius.circular(12), // Border radius for input fields
      ),
    ),
    textTheme: const TextTheme(
      titleLarge: TextStyle(color: Colors.white), // Set headline color
      titleMedium: TextStyle(color: Colors.white), // Set subtitle text color
      bodyMedium: TextStyle(color: Colors.white), // Default body text color
    ),
  );
}
