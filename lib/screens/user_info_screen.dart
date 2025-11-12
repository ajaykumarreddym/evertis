import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';

import '../controllers/user_info_controller.dart';

class UserInfoScreen extends StatelessWidget {
  final UserInfoController userInfoController = Get.put(UserInfoController());

  UserInfoScreen({super.key});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.green[50],
      body: SafeArea(
        child: Stack(
          children: [
            SingleChildScrollView(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  IconButton(
                    icon: Icon(Icons.arrow_back_ios, color: Colors.green[800]),
                    onPressed: () => Get.back(),
                  ),

                  const SizedBox(height: 20),

                  _buildHeader(),

                  const SizedBox(height: 40),

                  _buildInputField(
                      'Name',
                      userInfoController.nameError,
                      userInfoController.updateName,
                      userInfoController.validateName),

                  const SizedBox(height: 20),

                  _buildInputField(
                      'Email',
                      userInfoController.emailError,
                      userInfoController.updateEmail,
                      userInfoController.validateEmail),

                  const SizedBox(height: 20),

                  _buildInputField(
                      'Location',
                      userInfoController.locationError,
                      userInfoController.updateLocation,
                      userInfoController.validateLocation),

                  const SizedBox(height: 100), // Extra space for button
                ],
              ),
            ),
            _buildLoadingOverlay(),
          ],
        ),
      ),
      bottomNavigationBar: Padding(
        padding: EdgeInsets.only(
          left: 24,
          right: 24,
          bottom: 24 + MediaQuery.of(context).viewInsets.bottom,
        ),
        child: _buildContinueButton(),
      ),
    );
  }

  Widget _buildHeader() {
    return Center(
      child: Column(
        children: [
          Text(
            'About you',
            style: GoogleFonts.poppins(
              fontSize: 28,
              fontWeight: FontWeight.bold,
              color: Colors.green[800],
            ),
          ),
          const SizedBox(height: 10),
          Text(
            'Add a few more details to your profile',
            style: GoogleFonts.poppins(
              fontSize: 16,
              color: Colors.green[600],
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildProfilePicture() {
    return Center(
      child: Column(
        children: [
          GestureDetector(
            onTap: userInfoController.pickImage,
            child: Obx(() {
              return Container(
                width: 120,
                height: 120,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.green[100],
                  border: Border.all(color: Colors.green, width: 2),
                  image: userInfoController.profilePicUrl.value.isNotEmpty
                      ? DecorationImage(
                          image: NetworkImage(
                              userInfoController.profilePicUrl.value),
                          fit: BoxFit.cover,
                        )
                      : null,
                ),
                child: userInfoController.profilePicUrl.value.isEmpty
                    ? Icon(Icons.camera_alt, size: 40, color: Colors.green[800])
                    : null,
              );
            }),
          ),
          const SizedBox(height: 10),
          Obx(() {
            return Text(
              userInfoController.profilePicUrl.value.isEmpty ? 'Add Pic' : '',
              style: GoogleFonts.poppins(
                fontSize: 16,
                color: Colors.green[800],
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildInputField(String label, Rx<String?> errorText,
      Function(String) onChanged, Function() onValidate) {
    return Obx(() => TextFormField(
          style: GoogleFonts.poppins(),
          cursorColor: Colors.green[700],
          decoration: InputDecoration(
            labelText: label,
            labelStyle: GoogleFonts.poppins(color: Colors.green[700]),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(15),
              borderSide: BorderSide(color: Colors.green[300]!),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(15),
              borderSide: BorderSide(color: Colors.green[700]!, width: 2),
            ),
            errorText: errorText.value,
            errorStyle: GoogleFonts.poppins(color: Colors.red[700]),
            filled: true,
            fillColor: Colors.green[50],
          ),
          onChanged: onChanged,
          onTap: onValidate,
          onEditingComplete: onValidate,
        ));
  }

  Widget _buildContinueButton() {
    return Obx(() => ElevatedButton(
          onPressed: userInfoController.isFormValid.value &&
                  !userInfoController.isUploading.value
              ? () => userInfoController.saveUserInfo()
              : null,
          style: ElevatedButton.styleFrom(
            foregroundColor: Colors.white,
            backgroundColor: userInfoController.isFormValid.value
                ? Colors.green[700]
                : Colors.grey,
            padding: const EdgeInsets.symmetric(vertical: 16),
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
          child: Text('Continue', style: GoogleFonts.poppins(fontSize: 18)),
        ));
  }

  Widget _buildLoadingOverlay() {
    return Obx(() {
      return userInfoController.isUploading.value
          ? Positioned.fill(
              child: Container(
                color: Colors.black.withOpacity(0.5),
                child: Center(
                  child: CircularProgressIndicator(
                    valueColor:
                        AlwaysStoppedAnimation<Color>(Colors.green[700]!),
                  ),
                ),
              ),
            )
          : const SizedBox.shrink();
    });
  }
}
