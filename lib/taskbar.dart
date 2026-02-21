import 'dart:async';
import 'package:flutter/material.dart';
import 'home_page.dart';
import 'categories_page.dart';
import 'settings_page.dart';

class Taskbar extends StatefulWidget {
  final String userId;
  final String email;

  const Taskbar({super.key, required this.userId, required this.email});

  @override
  State<Taskbar> createState() => _TaskbarState();
}

class _TaskbarState extends State<Taskbar> with TickerProviderStateMixin {
  int _selectedIndex = 0;
  bool _showBottomNav = true; // ✅ Control bottom navigation visibility
  Timer? _hideTimer;
  late AnimationController _navAnimationController;
  late Animation<Offset> _slideAnimation;

  @override
  void initState() {
    super.initState();

    // ✅ Animation controller for smooth slide up/down effect
    _navAnimationController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );

    _slideAnimation =
        Tween<Offset>(
          begin: Offset.zero, // Normal position
          end: const Offset(0, 1), // Slide down to hide
        ).animate(
          CurvedAnimation(
            parent: _navAnimationController,
            curve: Curves.easeInOut,
          ),
        );

    _startHideTimer(); // ✅ Start initial hide timer
  }

  @override
  void dispose() {
    _hideTimer?.cancel();
    _navAnimationController.dispose();
    super.dispose();
  }

  // ✅ Start timer to auto-hide bottom nav after 2 seconds of inactivity
  void _startHideTimer() {
    _hideTimer?.cancel();
    _hideTimer = Timer(const Duration(seconds: 2), () {
      // ✅ Changed from 3 to 2 seconds
      if (mounted && _showBottomNav) {
        setState(() {
          _showBottomNav = false;
        });
        _navAnimationController.forward(); // Play hide animation
      }
    });
  }

  // ✅ Callback from HomePage to control bottom nav visibility
  void _updateBottomNavVisibility(bool isVisible) {
    if (!isVisible && _showBottomNav) {
      // Hide requested
      setState(() {
        _showBottomNav = false;
      });
      _navAnimationController.forward(); // Play hide animation
    } else if (isVisible && !_showBottomNav) {
      // Show requested
      setState(() {
        _showBottomNav = true;
      });
      _navAnimationController.reverse(); // Play show animation
      _startHideTimer(); // Restart auto-hide timer
    }
  }

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
      _showBottomNav = true; // ✅ Always show when user taps navigation
    });
    _navAnimationController.reverse(); // Play show animation
    _startHideTimer(); // Restart auto-hide timer
  }

  @override
  Widget build(BuildContext context) {
    List<Widget> pages = [
      HomePage(
        onSaveArticle: (List<Map<String, dynamic>> newSavedNews) {},
        onOpenSavedNews: (int index) {},
        userId: widget.userId,
        onBottomBarVisibilityChange:
            _updateBottomNavVisibility, // ✅ Pass callback
      ),
      const CategoriesPage(),
      SettingsPage(email: widget.email, userId: widget.userId),
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'PopBites',
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: Color.fromARGB(255, 231, 26, 26),
          ),
        ),
        centerTitle: true,
        backgroundColor: Colors.black,
        automaticallyImplyLeading: false,
      ),
      body: pages[_selectedIndex],
      bottomNavigationBar: SlideTransition(
        // ✅ Animated slide transition
        position: _slideAnimation,
        child: BottomNavigationBar(
          currentIndex: _selectedIndex,
          onTap: _onItemTapped,
          backgroundColor: Colors.black,
          selectedItemColor: Colors.red,
          unselectedItemColor: Colors.white,
          type: BottomNavigationBarType.fixed,
          items: const [
            BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
            BottomNavigationBarItem(
              icon: Icon(Icons.category),
              label: 'Categories',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.settings),
              label: 'Settings',
            ),
          ],
        ),
      ),
    );
  }
}
