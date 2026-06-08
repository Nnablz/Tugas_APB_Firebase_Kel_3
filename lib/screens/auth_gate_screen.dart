import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../services/auth_service.dart';
import 'email_auth_screen.dart';

class AuthGateScreen extends ConsumerWidget {
  const AuthGateScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      backgroundColor: const Color(0xFF121212),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 40.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.blueAccent.withValues(alpha: 0.5),
                        blurRadius: 40,
                        spreadRadius: 10,
                      ),
                    ],
                  ),
                  child: const Icon(Icons.shield, size: 100, color: Colors.blueAccent),
                ).animate().shimmer(duration: 2.seconds, curve: Curves.easeInOut).fadeIn(),

                const SizedBox(height: 32),

                const Text(
                  "A New Hero or an Old Legend?",
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 1.2,
                    color: Colors.white,
                  ),
                ).animate().slideY(begin: 0.3).fadeIn(),

                const SizedBox(height: 48),

                _buildSection(
                  context: context,
                  ref: ref,
                  sectionLabel: "CREATE YOUR HERO",
                  title: "NEW ADVENTURER",
                  subtitle: "Start your adventure from scratch.",
                  glowColor: Colors.purpleAccent,
                  emailButtonColor: Colors.purple.shade600,
                  isLogin: false,
                ).animate().slideX(begin: -0.2).fadeIn(delay: 200.ms),

                const SizedBox(height: 32),

                _buildSection(
                  context: context,
                  ref: ref,
                  sectionLabel: "RESUME QUEST",
                  title: "RETURNING HERO",
                  subtitle: "Pick up right where you left off.",
                  glowColor: Colors.tealAccent,
                  emailButtonColor: Colors.teal.shade600,
                  isLogin: true,
                ).animate().slideX(begin: 0.2).fadeIn(delay: 400.ms),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSection({
    required BuildContext context,
    required WidgetRef ref,
    required String sectionLabel,
    required String title,
    required String subtitle,
    required Color glowColor,
    required Color emailButtonColor,
    required bool isLogin,
  }) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: const Color(0xFF1E1E1E),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: glowColor.withValues(alpha: 0.3), width: 2),
        boxShadow: [
          BoxShadow(
            color: glowColor.withValues(alpha: 0.15),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            sectionLabel,
            style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: glowColor, letterSpacing: 2),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 12),
          Text(
            title,
            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: Colors.white),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          Text(
            subtitle,
            style: const TextStyle(fontSize: 14, color: Colors.white54),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 24),
          Row(
            children: [
              Expanded(
                child: _buildAuthButton(
                  context: context,
                  icon: Icons.g_mobiledata,
                  label: "Google",
                  color: Colors.blue.shade600,
                  onTap: () async {
                    try {
                      await ref.read(authServiceProvider).signInWithGoogle();
                    } catch (e) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text(e.toString().replaceAll('Exception: ', '')), backgroundColor: Colors.redAccent)
                      );
                    }
                  },
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: _buildAuthButton(
                  context: context,
                  icon: Icons.email,
                  label: "Email",
                  color: emailButtonColor,
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => EmailAuthScreen(isLogin: isLogin)),
                    );
                  },
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildAuthButton({
    required BuildContext context,
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: color.withValues(alpha: 0.4),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (icon == Icons.g_mobiledata)
              const Text("G ", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 24))
            else
              Icon(icon, color: Colors.white, size: 24),
            const SizedBox(width: 4),
            Text(
              label,
              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16),
            ),
          ],
        ),
      ),
    );
  }
}
