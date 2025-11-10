import 'package:flutter/material.dart';
import 'dart:math' as math;
import '../../constants/app_colors.dart';
import '../dashboard_screen.dart';

/// Screen 3: Confirmation
/// Final onboarding screen with success celebration
class ConfirmationScreen extends StatefulWidget {
  final double totalBudget;

  const ConfirmationScreen({
    super.key,
    required this.totalBudget,
  });

  @override
  State<ConfirmationScreen> createState() => _ConfirmationScreenState();
}

class _ConfirmationScreenState extends State<ConfirmationScreen>
    with TickerProviderStateMixin {
  late AnimationController _checkmarkController;
  late AnimationController _confettiController;
  late AnimationController _fadeController;
  
  late Animation<double> _checkmarkScaleAnimation;
  late Animation<double> _checkmarkRotationAnimation;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();

    // Checkmark animation
    _checkmarkController = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );

    _checkmarkScaleAnimation = TweenSequence<double>([
      TweenSequenceItem(
        tween: Tween<double>(begin: 0.0, end: 1.2)
            .chain(CurveTween(curve: Curves.easeOut)),
        weight: 60,
      ),
      TweenSequenceItem(
        tween: Tween<double>(begin: 1.2, end: 1.0)
            .chain(CurveTween(curve: Curves.elasticOut)),
        weight: 40,
      ),
    ]).animate(_checkmarkController);

    _checkmarkRotationAnimation = Tween<double>(
      begin: -0.2,
      end: 0.0,
    ).animate(
      CurvedAnimation(
        parent: _checkmarkController,
        curve: Curves.easeOut,
      ),
    );

    // Confetti animation - longer duration for more visible effect
    _confettiController = AnimationController(
      duration: const Duration(milliseconds: 4000),
      vsync: this,
    );

    // Fade animation
    _fadeController = AnimationController(
      duration: const Duration(milliseconds: 400),
      vsync: this,
    );

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _fadeController,
        curve: Curves.easeOut,
      ),
    );

    // Start animations
    _fadeController.forward();
    Future.delayed(const Duration(milliseconds: 200), () {
      _checkmarkController.forward();
      _confettiController.forward();
    });
  }

  @override
  void dispose() {
    _checkmarkController.dispose();
    _confettiController.dispose();
    _fadeController.dispose();
    super.dispose();
  }

  void _startTracking() {
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const DashboardScreen()),
      (_) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(
        children: [
          // Confetti layer
          AnimatedBuilder(
            animation: _confettiController,
            builder: (context, child) {
              return CustomPaint(
                size: Size.infinite,
                painter: _ConfettiPainter(_confettiController.value),
              );
            },
          ),
          // Main content
          SafeArea(
            child: FadeTransition(
              opacity: _fadeAnimation,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Column(
                  children: [
                    const Spacer(flex: 2),
                    // Success Checkmark
                    AnimatedBuilder(
                      animation: _checkmarkController,
                      builder: (context, child) {
                        return Transform.scale(
                          scale: _checkmarkScaleAnimation.value,
                          child: Transform.rotate(
                            angle: _checkmarkRotationAnimation.value,
                            child: Container(
                              width: 120,
                              height: 120,
                              decoration: BoxDecoration(
                                color: AppColors.groceries,
                                shape: BoxShape.circle,
                                boxShadow: [
                                  BoxShadow(
                                    color: AppColors.groceries.withOpacity(0.3),
                                    blurRadius: 20,
                                    spreadRadius: 5,
                                  ),
                                ],
                              ),
                              child: const Icon(
                                Icons.check_rounded,
                                size: 70,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                    const SizedBox(height: 48),
                    // Headline
                    const Text(
                      'You\'re All Set!',
                      style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.w700,
                        color: AppColors.black,
                        letterSpacing: -0.5,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 12),
                    // Subheadline with budget
                    RichText(
                      textAlign: TextAlign.center,
                      text: TextSpan(
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w400,
                          color: AppColors.black.withOpacity(0.6),
                          height: 1.5,
                        ),
                        children: [
                          const TextSpan(text: 'Your monthly budget of '),
                          TextSpan(
                            text: '₱${widget.totalBudget.toStringAsFixed(0)}',
                            style: const TextStyle(
                              fontWeight: FontWeight.w700,
                              color: AppColors.primary,
                            ),
                          ),
                          const TextSpan(text: ' is ready'),
                        ],
                      ),
                    ),
                    const SizedBox(height: 32),
                    // Body text
                    Container(
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.05),
                            blurRadius: 16,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 48,
                            height: 48,
                            decoration: BoxDecoration(
                              color: AppColors.primary.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: const Icon(
                              Icons.camera_alt_rounded,
                              color: AppColors.primary,
                              size: 24,
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Text(
                              'Start scanning receipts to track your spending. You\'ll get alerts when you\'re close to your budget limits.',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w400,
                                color: AppColors.black.withOpacity(0.7),
                                height: 1.5,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Spacer(flex: 3),
                    // CTA Button
                    SizedBox(
                      width: double.infinity,
                      height: 54,
                      child: FilledButton(
                        onPressed: _startTracking,
                        style: FilledButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          foregroundColor: Colors.white,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: const [
                            Text(
                              'Start Tracking',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                                letterSpacing: 0.2,
                              ),
                            ),
                            SizedBox(width: 8),
                            Icon(Icons.arrow_forward_rounded, size: 20),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Custom painter for confetti animation
class _ConfettiPainter extends CustomPainter {
  final double progress;
  final List<_ConfettiParticle> particles;

  _ConfettiPainter(this.progress) : particles = _generateParticles();

  static List<_ConfettiParticle> _generateParticles() {
    final random = math.Random(42); // Fixed seed for consistency
    final colors = [
      AppColors.dining,
      AppColors.groceries,
      AppColors.transportation,
      AppColors.utilities,
      AppColors.other,
      AppColors.primary,
      AppColors.primaryDark,
    ];
    
    return List.generate(90, (index) {
      final shapeType = random.nextInt(4); // 0=rectangle, 1=circle, 2=star, 3=diamond
      return _ConfettiParticle(
        x: random.nextDouble(),
        y: -0.15 - random.nextDouble() * 0.1, // Start at different heights
        color: colors[random.nextInt(colors.length)],
        size: random.nextDouble() * 10 + 5, // Larger size range
        rotation: random.nextDouble() * math.pi * 2,
        rotationSpeed: (random.nextDouble() - 0.5) * 8, // Variable rotation speed
        drift: (random.nextDouble() - 0.5) * 0.5, // More horizontal spread
        velocity: random.nextDouble() * 0.8 + 0.6, // Variable fall speed
        shapeType: shapeType,
        opacity: random.nextDouble() * 0.3 + 0.7, // Varied opacity
      );
    });
  }

  @override
  void paint(Canvas canvas, Size size) {
    for (var particle in particles) {
      // Calculate position with physics
      final x = size.width * (particle.x + particle.drift * progress);
      final y = size.height * (particle.y + progress * particle.velocity * 1.5);
      final rotation = particle.rotation + progress * particle.rotationSpeed;
      
      // Fade out as it falls
      final opacity = particle.opacity * math.max(0, 1 - progress * 0.7);
      if (opacity <= 0 || y > size.height + 50) continue; // Skip if invisible or off-screen

      final paint = Paint()
        ..color = particle.color.withOpacity(opacity)
        ..style = PaintingStyle.fill;

      canvas.save();
      canvas.translate(x, y);
      canvas.rotate(rotation);

      // Draw different shapes based on type
      switch (particle.shapeType) {
        case 0: // Rectangle
          canvas.drawRRect(
            RRect.fromRectAndRadius(
              Rect.fromCenter(
                center: Offset.zero,
                width: particle.size,
                height: particle.size * 1.5,
              ),
              const Radius.circular(2),
            ),
            paint,
          );
          break;
        case 1: // Circle
          canvas.drawCircle(
            Offset.zero,
            particle.size * 0.5,
            paint,
          );
          break;
        case 2: // Star
          _drawStar(canvas, paint, particle.size);
          break;
        case 3: // Diamond
          final path = Path()
            ..moveTo(0, -particle.size * 0.5)
            ..lineTo(particle.size * 0.5, 0)
            ..lineTo(0, particle.size * 0.5)
            ..lineTo(-particle.size * 0.5, 0)
            ..close();
          canvas.drawPath(path, paint);
          break;
      }

      canvas.restore();
    }
  }

  void _drawStar(Canvas canvas, Paint paint, double size) {
    final path = Path();
    final radius = size * 0.4;
    final innerRadius = radius * 0.5;
    final numPoints = 5;
    
    for (int i = 0; i < numPoints * 2; i++) {
      final angle = (i * math.pi) / numPoints;
      final r = i.isEven ? radius : innerRadius;
      final x = r * math.cos(angle);
      final y = r * math.sin(angle);
      
      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }
    path.close();
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(_ConfettiPainter oldDelegate) => true;
}

/// Confetti particle data class
class _ConfettiParticle {
  final double x;
  final double y;
  final Color color;
  final double size;
  final double rotation;
  final double rotationSpeed;
  final double drift;
  final double velocity;
  final int shapeType; // 0=rectangle, 1=circle, 2=star, 3=diamond
  final double opacity;

  _ConfettiParticle({
    required this.x,
    required this.y,
    required this.color,
    required this.size,
    required this.rotation,
    required this.rotationSpeed,
    required this.drift,
    required this.velocity,
    required this.shapeType,
    required this.opacity,
  });
}

