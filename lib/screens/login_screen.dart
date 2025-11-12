import 'package:country_picker/country_picker.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_custom_tabs/flutter_custom_tabs.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';

import '../controllers/login_controller.dart';

class LoginScreen extends StatelessWidget {
  final LoginController loginController = Get.put(LoginController());

  LoginScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Colors.green[50]!,
              Colors.green[100]!,
              Colors.green[
                  200]!, // Added a darker gradient to cover the entire screen
            ],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24.0),
                    child: Column(
                      children: [
                        SizedBox(
                            height: MediaQuery.of(context).size.height * 0.1),
                        // Logo
                        Hero(
                          tag: 'logo',
                          child: Container(
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.green.withOpacity(0.2),
                                  spreadRadius: 5,
                                  blurRadius: 10,
                                  offset: const Offset(0, 3),
                                ),
                              ],
                            ),
                            child: CircleAvatar(
                              radius: 60,
                              backgroundColor: Colors.white,
                              child: ClipOval(
                                child: Image.asset(
                                  'assets/evertis_logo_green.png',
                                  width: 110,
                                  height: 110,
                                  fit: BoxFit.cover,
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 24),
                        // App Name
                        Text(
                          'Evertis',
                          style: GoogleFonts.poppins(
                            fontSize: 36,
                            fontWeight: FontWeight.bold,
                            color: Colors.green[800],
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Manage Waste, Save the Planet',
                          style: GoogleFonts.poppins(
                            fontSize: 16,
                            color: Colors.green[800],
                          ),
                        ),
                        SizedBox(
                            height: MediaQuery.of(context).size.height * 0.06),
                        // Phone Number Input
                        Obx(() => Container(
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(12),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.green.withOpacity(0.1),
                                    blurRadius: 10,
                                    offset: const Offset(0, 4),
                                  ),
                                ],
                              ),
                              child: Row(
                                children: [
                                  // Country Picker
                                  InkWell(
                                    onTap: () {
                                      showCountryPicker(
                                        context: context,
                                        showPhoneCode: true,
                                        onSelect: (Country country) {
                                          loginController.updateCountryCode(
                                              '+${country.phoneCode}');
                                        },
                                      );
                                    },
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 16, vertical: 16),
                                      child: Row(
                                        children: [
                                          Text(
                                            loginController
                                                .selectedCountryCode.value,
                                            style: GoogleFonts.poppins(
                                              color: Colors.green[800],
                                              fontSize: 16,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                          const SizedBox(width: 8),
                                          Icon(Icons.arrow_drop_down,
                                              color: Colors.green[800]),
                                        ],
                                      ),
                                    ),
                                  ),
                                  Container(
                                    height: 28,
                                    width: 1,
                                    color: Colors.green[200],
                                  ),
                                  Expanded(
                                    child: TextFormField(
                                      decoration: InputDecoration(
                                        hintText: 'Phone Number',
                                        hintStyle: GoogleFonts.poppins(
                                            color: Colors.green[800]),
                                        border: InputBorder.none,
                                        contentPadding:
                                            const EdgeInsets.symmetric(
                                                horizontal: 16),
                                      ),
                                      style: GoogleFonts.poppins(
                                          color: Colors.black),
                                      keyboardType: TextInputType.phone,
                                      onChanged:
                                          loginController.updatePhoneNumber,
                                    ),
                                  ),
                                ],
                              ),
                            )),
                        if (loginController.showError.value)
                          Padding(
                            padding: const EdgeInsets.only(top: 8.0),
                            child: Text(
                              'Please enter a valid mobile number',
                              style: GoogleFonts.poppins(
                                  color: Colors.red[700], fontSize: 12),
                            ),
                          ),
                        const SizedBox(height: 24),
                        // Log In Button
                      ],
                    ),
                  ),
                ),
              ),
              // Adjusted Footer

              const SizedBox(height: 24),
              // Log In Button
              Obx(() => ElevatedButton(
                    onPressed: loginController.isPhoneNumberValid.value
                        ? () => loginController.sendOtp()
                        : null,
                    style: ElevatedButton.styleFrom(
                      foregroundColor: Colors.white,
                      backgroundColor: loginController.isPhoneNumberValid.value
                          ? Colors.black // Active state: Black
                          : Colors.grey, // Inactive state: Red
                      padding: const EdgeInsets.symmetric(
                          vertical: 16), // Padding for height
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      minimumSize: Size(
                        MediaQuery.of(context).size.width -
                            48, // Same width as input box
                        60, // Height
                      ),
                      maximumSize: Size(
                        MediaQuery.of(context).size.width -
                            48, // Same width as input box
                        60, // Height
                      ),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16), // Same horizontal padding as input
                      child: Text(
                        'Log In',
                        style: GoogleFonts.poppins(
                            fontSize: 18, fontWeight: FontWeight.w700),
                      ),
                    ),
                  )),

              const SizedBox(height: 16),
              // Skip Button
              // TextButton(
              //   onPressed: () => Get.offNamed('/home'),
              //   style: TextButton.styleFrom(
              //     padding: const EdgeInsets.symmetric(
              //         vertical: 10, horizontal: 32), // Increase padding
              //     backgroundColor: Colors.green[
              //         50], // Soft green background for a subtle appearance
              //     shape: RoundedRectangleBorder(
              //       borderRadius: BorderRadius.circular(12), // Rounded corners
              //       side: BorderSide(
              //         color: Colors
              //             .green[700]!, // Border color for better definition
              //         width: 2,
              //       ),
              //     ),
              //     shadowColor:
              //         Colors.green[200], // Shadow to give it a floating effect
              //     elevation: 5, // Elevation for depth
              //   ),
              //   child: Text(
              //     'Guest',
              //     style: GoogleFonts.poppins(
              //       fontSize: 20, // Slightly larger font for better readability
              //       fontWeight: FontWeight.w500, // Increase weight for emphasis
              //       color: Colors.black, // Green color to match the theme
              //       decoration: TextDecoration.none,
              //     ),
              //   ),
              // ),

              Padding(
                padding: const EdgeInsets.symmetric(vertical: 16.0),
                child: Column(
                  children: [
                    // Guest Button

                    const SizedBox(height: 16),
                    // Privacy Policy and Terms of Use
                    Text.rich(
                      TextSpan(
                        text:
                            'By proceesing, you are indicating that you have read & agree to our ',
                        style: GoogleFonts.poppins(
                          color: Colors.grey[600],
                          fontSize: 14,
                        ),
                        children: [
                          TextSpan(
                            text: 'Privacy Policy & Disclaimer',
                            style: TextStyle(
                              color: Colors.green[900],
                              decoration: TextDecoration.none,
                            ),
                            recognizer: TapGestureRecognizer()
                              ..onTap = () {
                                launchWithCustomCloseButton(
                                  context,
                                  'https://sites.google.com/view/evertis-privacy-policy',
                                );
                              },
                          ),

                          // const TextSpan(text: ' and '),
                        ],
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> launchWithCustomCloseButton(
      BuildContext context, String url) async {
    final theme = Theme.of(context);
    try {
      await launchUrl(
        Uri.parse(url),
        customTabsOptions: CustomTabsOptions(
            colorSchemes: CustomTabsColorSchemes.defaults(
              toolbarColor: theme.colorScheme.surface,
            ),
            showTitle: true,
            closeButton: CustomTabsCloseButton(
              icon: CustomTabsCloseButtonIcons.back,
            )),
        safariVCOptions: SafariViewControllerOptions(
          preferredBarTintColor: theme.colorScheme.surface,
          preferredControlTintColor: theme.colorScheme.onSurface,
          dismissButtonStyle: SafariViewControllerDismissButtonStyle.close,
        ),
      );
    } catch (e) {
      debugPrint(e.toString());
    }
  }
}
