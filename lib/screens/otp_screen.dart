import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/login_controller.dart';

class OtpScreen extends StatelessWidget {
  final LoginController loginController = Get.find<LoginController>();

  OtpScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor:
          Colors.green[50], // Light green background for sustainability theme
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            return SingleChildScrollView(
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: constraints.maxHeight),
                child: IntrinsicHeight(
                  child: Padding(
                    padding: EdgeInsets.all(
                        MediaQuery.of(context).size.width * 0.05),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // Back Button
                        Align(
                          alignment: Alignment.centerLeft,
                          child: IconButton(
                            icon: Icon(Icons.arrow_back_ios,
                                color: Colors.green[800]),
                            onPressed: () => Get.back(),
                          ),
                        ),
                        SizedBox(
                            height: MediaQuery.of(context).size.height * 0.02),
                        // Header
                        _buildHeader(),
                        SizedBox(
                            height: MediaQuery.of(context).size.height * 0.08),
                        // OTP Input
                        _buildOtpInput(),
                        SizedBox(
                            height: MediaQuery.of(context).size.height * 0.09),
                        // Resend Code
                        _buildResendCode(),
                        SizedBox(
                            height: MediaQuery.of(context).size.height * 0.03),
                        // Continue Button
                        _buildContinueButton(),
                        SizedBox(
                            height: MediaQuery.of(context).size.height * 0.05),
                        // Sustainable Cooking Tip
                        _buildSustainableTip(),
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Column(
      children: [
        Icon(Icons.eco, size: 60, color: Colors.green[700]),
        const SizedBox(height: 16),
        Text(
          'Verify your phone number',
          style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Colors.green[800]),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 12),
        Text(
          'Enter the 6-digit code we sent to',
          style: TextStyle(fontSize: 16, color: Colors.green[600]),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 8),
        Text(
          '${loginController.selectedCountryCode.value}${loginController.phoneNumber.value}',
          style: const TextStyle(
              fontSize: 16, fontWeight: FontWeight.bold, color: Colors.black),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  Widget _buildOtpInput() {
    return TextField(
      decoration: InputDecoration(
        labelText: 'Verification Code',
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.green[700]!, width: 2),
        ),
        labelStyle: TextStyle(color: Colors.green[600]),
      ),
      keyboardType: TextInputType.number,
      maxLength: 6,
      textAlign: TextAlign.center,
      onChanged: loginController.updateOtpCode,
      style:
          TextStyle(fontSize: 20, letterSpacing: 8, color: Colors.green[800]),
    );
  }

  Widget _buildResendCode() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text('Didn\'t get a code?', style: TextStyle(color: Colors.green[900])),
        const SizedBox(width: 8),
        TextButton(
          onPressed: () => loginController.sendOtp(),
          style: TextButton.styleFrom(
            foregroundColor: Colors.black,
            backgroundColor: Colors.green[100],
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
              side: BorderSide(color: Colors.green[300]!, width: 1),
            ),
          ),
          child: const Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.refresh, size: 18),
              SizedBox(width: 8),
              Text('Resend OTP',
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildContinueButton() {
    return Obx(() => ElevatedButton(
          onPressed: loginController.otpCode.value.length == 6
              ? () => loginController.verifyOtp()
              : null,
          style: ElevatedButton.styleFrom(
            foregroundColor: Colors.white,
            backgroundColor: loginController.otpCode.value.length == 6
                ? Colors.green[700]
                : Colors.grey,
            padding: const EdgeInsets.symmetric(vertical: 16),
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
          child: const Text('Verify', style: TextStyle(fontSize: 18)),
        ));
  }

  Widget _buildSustainableTip() {
    return Card(
      elevation: 2,
      color: Colors.green[100],
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Icon(Icons.lightbulb_outline, color: Colors.green[700], size: 32),
            const SizedBox(height: 8),
            Text(
              'Eco-Tip: Use reusable containers for leftovers to reduce plastic waste!',
              style: TextStyle(color: Colors.green[800], fontSize: 14),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
