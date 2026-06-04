import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:kidguard_app/theme/app_theme.dart';
import 'package:lottie/lottie.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});
  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {

  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(seconds: 3), () {
      // Navigate to ProfileSelector or Onboarding
      // context.go('/profile-selector');
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(gradient: AppTheme.parentGradient),
        child: Stack(
          children: [
            // ── Background floating bubbles ─────────────────────────────
            ...List.generate(8, (i) => Positioned(
              left: (i * 53.0) % MediaQuery.of(context).size.width,
              top:  (i * 97.0) % MediaQuery.of(context).size.height,
              child: Container(
                width: 60 + (i * 10).toDouble(),
                height: 60 + (i * 10).toDouble(),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white.withOpacity(0.08),
                ),
              ).animate(onPlay: (c) => c.repeat(reverse: true))
               .scale(duration: Duration(seconds: 2 + i), curve: Curves.easeInOut)
               .fadeIn(),
            )),

            // ── Main content ───────────────────────────────────────────
            Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Logo / Lottie animation
                  Container(
                    width: 160, height: 160,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.2),
                          blurRadius: 30, spreadRadius: 5,
                        ),
                      ],
                    ),
                    child: const ClipOval(
                      child: Padding(
                        padding: EdgeInsets.all(20),
                        // Replace with your Lottie animation file
                        child: Icon(Icons.shield_rounded,
                            size: 80, color: AppTheme.primary),
                      ),
                    ),
                  ).animate().scale(
                    duration: 800.ms, curve: Curves.elasticOut,
                  ).fadeIn(duration: 500.ms),

                  const SizedBox(height: 32),

                  // App name
                  const Text('KidGuard',
                    style: TextStyle(
                      fontSize: 48, fontWeight: FontWeight.w900,
                      color: Colors.white, letterSpacing: 2,
                    ),
                  ).animate().slideY(begin: 0.5, duration: 600.ms, delay: 300.ms)
                   .fadeIn(duration: 600.ms, delay: 300.ms),

                  const SizedBox(height: 8),

                  Text('Safe Learning for Every Child',
                    style: TextStyle(
                      fontSize: 16, color: Colors.white.withOpacity(0.85),
                      fontWeight: FontWeight.w500, letterSpacing: 1,
                    ),
                  ).animate().fadeIn(duration: 600.ms, delay: 600.ms),

                  const SizedBox(height: 60),

                  // Loading dots
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(3, (i) => Container(
                      margin: const EdgeInsets.symmetric(horizontal: 4),
                      width: 10, height: 10,
                      decoration: const BoxDecoration(
                        color: Colors.white, shape: BoxShape.circle,
                      ),
                    ).animate(onPlay: (c) => c.repeat())
                     .scale(
                       delay: Duration(milliseconds: i * 200),
                       duration: 600.ms, curve: Curves.easeInOut,
                     )),
                  ).animate().fadeIn(duration: 600.ms, delay: 900.ms),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
