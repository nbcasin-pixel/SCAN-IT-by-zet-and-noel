import 'package:flutter/material.dart';
import '../constants/app_colors.dart';

/// Large logo widget for front screen
class LogoLarge extends StatelessWidget {
  const LogoLarge({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          width: 200,
          height: 200,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 8, offset: Offset(0, 4))],
          ),
          child: const Center(
            child: Icon(Icons.receipt_long, size: 96, color: AppColors.primary),
          ),
        ),
        const SizedBox(height: 16),
        Text(
          'scan-it',
          style: TextStyle(
            color: Colors.blue.shade900,
            fontWeight: FontWeight.w800,
            fontSize: 28,
            letterSpacing: 1.2,
          ),
        ),
      ],
    );
  }
}

/// Medium logo widget for onboarding screens
class LogoMedium extends StatelessWidget {
  const LogoMedium({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          width: 70,
          height: 70,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
            boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 8, offset: Offset(0, 4))],
          ),
          child: const Center(
            child: Icon(Icons.receipt_long, size: 36, color: AppColors.primary),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'SCAN-IT',
          style: TextStyle(
            color: Colors.blue.shade900,
            fontWeight: FontWeight.w800,
            fontSize: 16,
          ),
        ),
      ],
    );
  }
}

/// Small logo widget for login/signup screens
class LogoSmall extends StatelessWidget {
  const LogoSmall({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          width: 90,
          height: 90,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
            boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 8, offset: Offset(0, 4))],
          ),
          child: const Center(
            child: Icon(Icons.receipt_long, size: 46, color: AppColors.primary),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'SCAN-IT',
          style: TextStyle(color: Colors.blue.shade900, fontWeight: FontWeight.w800),
        ),
      ],
    );
  }
}

