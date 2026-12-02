import 'dart:async';

import 'package:flutter/material.dart';

import '../widgets/login_icons.dart';
import 'home_screen.dart';
import 'login_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  Timer? _timer;
  bool _showLogin = false;

  @override
  void initState() {
    super.initState();
    _timer = Timer(const Duration(milliseconds: 1000), () {
      if (mounted) {
        setState(() {
          _showLogin = true;
        });
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _openHome() {
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(builder: (_) => const CompareHomeScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_showLogin) {
      return LoginScreen(
        onSignUpWithGoogle: _openHome,
        onLogInWithGoogle: _openHome,
      );
    }

    final double logoTop = MediaQuery.sizeOf(context).height * (343 / 874);

    return Scaffold(
      key: ValueKey('splash_screen'),
      backgroundColor: Color(0xFF1F1F1F),
      body: DecoratedBox(
        decoration: BoxDecoration(color: Color(0xFF1F1F1F)),
        child: Stack(
          children: [
            Positioned(
              top: logoTop,
              left: 0,
              right: 0,
              child: Center(
                child: SizedBox(
                  key: const ValueKey('splash_logo_card'),
                  width: 94,
                  height: 94,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.all(Radius.circular(18.173)),
                    ),
                    child: Center(
                      child: BrandChevronMark(size: 94, color: Colors.black),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
