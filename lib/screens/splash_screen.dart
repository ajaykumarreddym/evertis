import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/splash_controller.dart';

class SplashScreen extends StatelessWidget {
  final SplashController splashController = Get.put(SplashController());

  SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.green.shade100,
      body: SafeArea(
        child: Stack(
          children: [
            Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Fade-in Logo
                  Obx(() => AnimatedOpacity(
                        opacity:
                            splashController.isLogoVisible.value ? 1.0 : 0.0,
                        duration: const Duration(seconds: 1),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(50),
                          child: Image.asset(
                            'assets/evertis_logo_green.png', // Replace with your logo
                            width: 100,
                            height: 100,
                            fit: BoxFit.cover,
                          ),
                        ),
                      )),
                  const SizedBox(height: 5),
                  // Fade-in App Name
                  Obx(() => AnimatedOpacity(
                        opacity:
                            splashController.isLogoVisible.value ? 1.0 : 0.0,
                        duration: const Duration(seconds: 1),
                        child: const Text(
                          'Evertis',
                          style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: Color(
                                0xFF1B5E20), // Dark green from the palette
                          ),
                        ),
                      )),
                ],
              ),
            ),
            // Circular Progress Indicator at the bottom
            Positioned(
              bottom: 30,
              left: 0,
              right: 0,
              child: Center(
                child: CircularProgressIndicator(
                  valueColor: AlwaysStoppedAnimation<Color>(
                    Colors.green.shade800,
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
