import 'dart:async';
import 'package:art_gallery_app/screens/startup_screen.dart';
import 'package:flutter/material.dart';
//import 'home_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    Timer(const Duration(seconds: 180), () {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => StartupScreen()),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        backgroundColor: Color(0xFF0acffe),
        body: Container(
          decoration: BoxDecoration(
              gradient: LinearGradient(
                  colors: [Color(0xFF0acffe), Color(0xFF0acffe)])),
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Image.asset(
                  'assets/images/art_icon.png',
                  width: 180,
                  height: 180,
                  color: Color(0xFF764ba2),
                ),
                const SizedBox(height: 24),
                const Text(
                  "Art Gallery",
                  style: TextStyle(
                    fontSize: 40,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF764ba2),
                    letterSpacing: 1.2,
                  ),
                ),
                //const SizedBox(height: 8),
                // const Text(
                //   "Explore Timeless Masterpieces",
                //   style: TextStyle(
                //     fontSize: 25,
                //     fontWeight: FontWeight.bold,
                //     color: Colors.white,
                //   ),
                // ),
              ],
            ),
          ),
        ));
  }
}
