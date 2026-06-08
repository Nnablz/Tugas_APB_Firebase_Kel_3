import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:confetti/confetti.dart';
import '../widgets/auth_wrapper.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  late ConfettiController _confettiController;
  bool _showLogo = false;

  @override
  void initState() {
    super.initState();
    _confettiController = ConfettiController(duration: const Duration(milliseconds: 600));
    _startSequence();
  }

  void _startSequence() async {
    await Future.delayed(const Duration(milliseconds: 1000));
    
    HapticFeedback.heavyImpact();
    _confettiController.play();
    
    await Future.delayed(const Duration(milliseconds: 200));
    if (mounted) {
      setState(() {
        _showLogo = true;
      });
    }

    await Future.delayed(const Duration(milliseconds: 1800));
    
    if (mounted) {
      Navigator.pushReplacement(
        context,
        PageRouteBuilder(
          transitionDuration: const Duration(milliseconds: 800),
          pageBuilder: (_, __, ___) => const AuthWrapper(),
          transitionsBuilder: (_, animation, __, child) {
            return FadeTransition(opacity: animation, child: child);
          },
        ),
      );
    }
  }

  @override
  void dispose() {
    _confettiController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0A0A0A),
      body: Stack(
        alignment: Alignment.center,
        children: [
          Center(
            child: _showLogo
                ? const Text(
                    "DopaQuest",
                    style: TextStyle(
                      fontSize: 48,
                      fontWeight: FontWeight.w900,
                      color: Colors.white,
                      letterSpacing: 2.0,
                      shadows: [
                        Shadow(color: Colors.blueAccent, blurRadius: 20),
                        Shadow(color: Colors.pinkAccent, blurRadius: 40),
                      ],
                    ),
                  )
                    .animate()
                    .scaleXY(begin: 0.5, end: 1.0, curve: Curves.easeOutBack, duration: 600.ms)
                    .fadeIn(duration: 400.ms)
                : Container(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.amber.withValues(alpha: 0.3),
                          blurRadius: 50,
                          spreadRadius: 10,
                        ),
                      ],
                    ),
                    child: const Icon(
                      Icons.inventory_2,
                      size: 140,
                      color: Colors.amber,
                    ),
                  )
                    .animate()
                    .fadeIn(duration: 300.ms)
                    .shakeX(delay: 500.ms, duration: 400.ms, hz: 4)
                    .scaleXY(delay: 900.ms, end: 1.5, duration: 200.ms, curve: Curves.easeOut)
                    .fadeOut(delay: 1000.ms, duration: 200.ms),
          ),
          
          Align(
            alignment: Alignment.center,
            child: ConfettiWidget(
              confettiController: _confettiController,
              blastDirectionality: BlastDirectionality.explosive,
              emissionFrequency: 0.05,
              numberOfParticles: 40,
              maxBlastForce: 60,
              minBlastForce: 20,
              gravity: 0.2,
              colors: const [
                Colors.amber,
                Colors.yellowAccent,
                Colors.blueAccent,
                Colors.pinkAccent,
              ],
            ),
          ),
        ],
      ),
    );
  }
}
