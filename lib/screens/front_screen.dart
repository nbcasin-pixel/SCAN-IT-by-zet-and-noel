import 'package:flutter/material.dart';
import '../constants/app_colors.dart';
import '../state/app_state_provider.dart';
import '../widgets/logo_widgets.dart';
import 'login_screen.dart';
import 'dashboard_screen.dart';
import 'onboarding/welcome_screen.dart';

/// Front/Welcome screen
class FrontScreen extends StatelessWidget {
  const FrontScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = AppStateProvider.of(context);
    
    // Check if user is already logged in
    if (state.isLoggedIn) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        // Check onboarding status before navigating
        final hasCompletedOnboarding = state.hasCompletedOnboarding;
        if (hasCompletedOnboarding) {
          // Returning user - go to dashboard
          Navigator.of(context).pushReplacement(
            MaterialPageRoute(builder: (_) => const DashboardScreen()),
          );
        } else {
          // First-time user - show onboarding
          Navigator.of(context).pushReplacement(
            MaterialPageRoute(builder: (_) => const WelcomeScreen()),
          );
        }
      });
    }
    
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                const Spacer(flex: 2),
                const LogoLarge(),
                const SizedBox(height: 12),
                Text(
                  'Your pocket expense tracker',
                  style: TextStyle(
                    color: Colors.blue.shade900,
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 40),
                SizedBox(
                  width: double.infinity,
                  height: 56,
                  child: FilledButton(
                    onPressed: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(builder: (_) => const LoginScreen()),
                      );
                    },
                    child: const Text('Get Started', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600)),
                  ),
                ),
                const SizedBox(height: 230),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

