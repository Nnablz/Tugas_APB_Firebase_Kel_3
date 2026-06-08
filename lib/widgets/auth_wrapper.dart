import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/auth_service.dart';
import '../screens/account_screen.dart';
import '../screens/auth_gate_screen.dart';
import '../widgets/hive_init_wrapper.dart';

class AuthWrapper extends ConsumerWidget {
  const AuthWrapper({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authStateProvider);

    return authState.when(
      data: (user) {
        if (user != null) {
          return HiveInitWrapper(user: user, child: const AccountScreen());
        } else {
          return const AuthGateScreen();
        }
      },
      loading: () => const Scaffold(
        body: Center(
          child: CircularProgressIndicator(color: Colors.tealAccent),
        ),
      ),
      error: (error, stackTrace) => Scaffold(
        body: Center(
          child: Text("Authentication corrupted: $error", style: const TextStyle(color: Colors.red)),
        ),
      ),
    );
  }
}


