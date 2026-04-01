import 'dart:async';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'landingPage.dart';
import 'mainScreen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {

  double opacity = 0;

  @override
  void initState() {
    super.initState();

    // 🔥 Fade animation
    Future.delayed(const Duration(milliseconds: 300), () {
      if (!mounted) return;
      setState(() {
        opacity = 1;
      });
    });

    // 🔥 Check login after delay
    Timer(const Duration(seconds: 2), () {
      checkUser();
    });
  }

  void checkUser() {
    final user = FirebaseAuth.instance.currentUser;

    if (!mounted) return; // 🔥 IMPORTANT

    if (user != null) {
      // ✅ LOGGED IN
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => MainScreen(uid: user.uid),
        ),
      );
    } else {
      // ❌ NOT LOGGED IN
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => const LandingPage(),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,

      body: Center(
        child: AnimatedOpacity(
          duration: const Duration(seconds: 1),
          opacity: opacity,
          child: Image.asset(
            "assets/logo.png",
            width: 250,
          ),
        ),
      ),
    );
  }
}