import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LoginController extends GetxController {
  var phoneNumber = ''.obs;
  var otpCode = ''.obs;
  var verificationId = ''.obs;
  var selectedCountryCode = '+91'.obs; // Default country code set to India
  var isPhoneNumberValid = false.obs;
  var showError = false.obs;

  final FirebaseAuth _auth = FirebaseAuth.instance;

  final Map<String, int> countryPhoneLength = {
    '+91': 10, // India
    '+1': 10, // USA
    '+44': 11, // UK
    // Add more countries as needed
  };

  void updatePhoneNumber(String value) {
    phoneNumber.value = value;
    int requiredLength = countryPhoneLength[selectedCountryCode.value] ?? 10;

    if (RegExp(r'^[0-9]+$').hasMatch(phoneNumber.value) &&
        phoneNumber.value.length == requiredLength) {
      isPhoneNumberValid.value = true;
      showError.value = false;
    } else {
      isPhoneNumberValid.value = false;
      showError.value = phoneNumber.value.isNotEmpty;
    }
  }

  void updateCountryCode(String code) {
    selectedCountryCode.value = code;
    updatePhoneNumber(phoneNumber.value); // Re-validate the phone number
  }

  void updateOtpCode(String value) {
    otpCode.value = value;
  }

  /* void sendOtp() async {
    showSuccessSnackbar('Verifing with the chrome for the OTP! Please Wait');
    if (isPhoneNumberValid.value) {
      try {
        await _auth.verifyPhoneNumber(
          phoneNumber: '${selectedCountryCode.value}${phoneNumber.value}',
          verificationCompleted: (PhoneAuthCredential credential) async {
            await _auth.signInWithCredential(credential);
            _checkUserExists();
          },
          verificationFailed: (FirebaseAuthException e) {
            print("Error: ${e.message}");
            _showErrorSnackbar(
                'Verification failed an error occurred', 'Please try again');
          },
          codeSent: (String verificationId, int? resendToken) {
            this.verificationId.value = verificationId;
            Get.toNamed('/otp');
            showSuccessSnackbar(
                'OTP sent successfully to ${selectedCountryCode.value}${phoneNumber.value}');
          },
          codeAutoRetrievalTimeout: (String verificationId) {},
          timeout: const Duration(seconds: 60),
        );
      } catch (e) {
        _showErrorSnackbar('Error', 'Failed to send OTP');
      }
    } else {
      showError.value = true;
    }
  } */

  void sendOtp() async {
    if (isPhoneNumberValid.value) {
      try {
        // Show a loader dialog
        Get.dialog(
          const Center(
            child: CircularProgressIndicator(
              valueColor: AlwaysStoppedAnimation<Color>(Colors.green),
            ),
          ),
          barrierDismissible: false,
        );

        await _auth.verifyPhoneNumber(
          phoneNumber: '${selectedCountryCode.value}${phoneNumber.value}',
          verificationCompleted: (PhoneAuthCredential credential) async {
            await _auth.signInWithCredential(credential);
            Get.back(); // Close the loader
            _checkUserExists();
          },
          verificationFailed: (FirebaseAuthException e) {
            Get.back(); // Close the loader
            print("Error: ${e.message}");
            _showErrorSnackbar(
                'Verification failed an error occurred', 'Please try again');
          },
          codeSent: (String verificationId, int? resendToken) {
            Get.back(); // Close the loader
            this.verificationId.value = verificationId;
            Get.toNamed('/otp');
            showSuccessSnackbar(
                'OTP sent successfully to ${selectedCountryCode.value}${phoneNumber.value}');
          },
          codeAutoRetrievalTimeout: (String verificationId) {
            Get.back(); // Close the loader, if necessary
          },
          timeout: const Duration(seconds: 60),
        );
      } catch (e) {
        Get.back(); // Close the loader
        _showErrorSnackbar('Error', 'Failed to send OTP');
      }
    } else {
      showError.value = true;
    }
  }

  void verifyOtp() async {
    try {
      PhoneAuthCredential credential = PhoneAuthProvider.credential(
        verificationId: verificationId.value,
        smsCode: otpCode.value,
      );
      await _auth.signInWithCredential(credential);

      _checkUserExists();
      showSuccessSnackbar('Otp Verified Please Wait!');
    } catch (e) {
      _showErrorSnackbar('Error', 'Invalid OTP');
    }
  }

  Future<void> _checkUserExists() async {
    final prefs = await SharedPreferences.getInstance();
    String fullMobileNumber =
        '${selectedCountryCode.value}${phoneNumber.value}';

    var userDoc = await FirebaseFirestore.instance
        .collection('users')
        .doc(fullMobileNumber)
        .get();

    if (userDoc.exists) {
      await prefs.setBool('isLoggedIn', true);
      await prefs.setString('mobileNumber', fullMobileNumber);
      showSuccessSnackbar('Login Successfully!');
      Get.offNamed('/home');
    } else {
      await prefs.setBool('isLoggedIn', true);
      await prefs.setString('mobileNumber', fullMobileNumber);
      Get.offNamed('/userinfo');
    }
  }

  Future<void> logout() async {
    await _auth.signOut();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('isLoggedIn', false);
    Get.offAllNamed('/login');
  }

  void _showErrorSnackbar(String title, String message) {
    Get.snackbar(
      title,
      message,
      snackPosition: SnackPosition.TOP,
      backgroundColor: Colors.red[100],
      colorText: Colors.red[900],
      margin: const EdgeInsets.all(8),
      borderRadius: 8,
      duration: const Duration(seconds: 3),
      isDismissible: true,
      dismissDirection: DismissDirection.horizontal,
      forwardAnimationCurve: Curves.easeOutBack,
      icon: const Icon(Icons.error, color: Colors.red),
      shouldIconPulse: true,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      snackStyle: SnackStyle.FLOATING,
      titleText: Text(
        title,
        style: GoogleFonts.poppins(
          fontWeight: FontWeight.bold,
          fontSize: 16,
          color: Colors.red[900],
        ),
      ),
      messageText: Text(
        message,
        style: GoogleFonts.poppins(
          fontSize: 14,
          color: Colors.red[800],
        ),
      ),
    );
  }
}

void showSuccessSnackbar(String message) {
  Get.snackbar(
    'Success',
    message,
    snackPosition: SnackPosition.TOP,
    backgroundColor: Colors.green,
    colorText: Colors.white,
    icon: const Icon(Icons.check_circle, color: Colors.white),
    duration: const Duration(seconds: 3),
    margin: const EdgeInsets.all(10),
    borderRadius: 10,
    isDismissible: true,
    dismissDirection: DismissDirection.horizontal,
    forwardAnimationCurve: Curves.easeOutBack,
  );
}
