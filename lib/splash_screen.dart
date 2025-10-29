import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'green_chem_app.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    );
    _animation = CurvedAnimation(parent: _controller, curve: Curves.easeInOut);
    _controller.forward();

    Future.delayed(const Duration(seconds: 3), () {
      if (!mounted) return;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const GreenChemApp()),
      );
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xfff1f8e9),
      body: Center(
        child: FadeTransition(
          opacity: _animation,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(24),
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  color: Color(0xffe8f5e9),
                ),
                child: const Icon(
                  Icons.science_rounded,
                  size: 80,
                  color: Color(0xff2e7d32),
                ),
              ),
              const SizedBox(height: 30),
              Text(
                "Green Chem",
                style: GoogleFonts.tajawal(
                  fontSize: 26,
                  fontWeight: FontWeight.bold,
                  color: const Color(0xff1b5e20),
                ),
              ),
              const SizedBox(height: 12),
              Text(
                "إدارة الأسمدة والمبيدات والتقاوي بسهولة",
                style: GoogleFonts.tajawal(color: Colors.green.shade700),
              ),
              const SizedBox(height: 40),
              const CircularProgressIndicator(color: Color(0xff2e7d32)),
            ],
          ),
        ),
      ),
    );
  }
}
