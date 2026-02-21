import 'package:flutter/material.dart';
import 'taskbar.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _navigate();
  }

  Future<void> _navigate() async {
    await Future.delayed(const Duration(seconds: 3));

    if (!mounted) return;

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) =>
            const Taskbar(userId: '0', email: 'guest@popbites.com'),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Center(
        child: Transform.scale(
          scale: 2.5, // 🔥 BIGGER LOGO (change 2.0 – 2.5 if needed)
          child: Image.asset(
            'assets/images/news/pop_bite.logo.png',
          ),
        ),
      ),
    );
  }
}
