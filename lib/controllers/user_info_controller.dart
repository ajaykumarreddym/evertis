import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';

import '../controllers/login_controller.dart';
import '../models/user_model.dart';

class UserInfoController extends GetxController {
  var name = ''.obs;
  var email = ''.obs;
  var location = ''.obs;
  var profilePicUrl = ''.obs;

  var isFormValid = false.obs;
  var isUploading = false.obs;

  var nameError = Rx<String?>(null);
  var emailError = Rx<String?>(null);
  var locationError = Rx<String?>(null);

  final ImagePicker _picker = ImagePicker();
  File? _imageFile;

  void updateName(String value) {
    name.value = value;
    validateName();
  }

  // Update email and validate
  void updateEmail(String value) {
    email.value = value;
    validateEmail();
  }

  // Update location and validate
  void updateLocation(String value) {
    location.value = value;
    validateLocation();
  }

  // Validate name field
  void validateName() {
    if (name.value.isEmpty) {
      nameError.value = 'Name is required';
    } else {
      nameError.value = null;
    }
    validateForm();
  }

  // Validate email field
  void validateEmail() {
    if (email.value.isEmpty) {
      emailError.value = 'Email is required';
    } else if (!GetUtils.isEmail(email.value)) {
      emailError.value = 'Enter a valid email';
    } else {
      emailError.value = null;
    }
    validateForm();
  }

  // Validate location field
  void validateLocation() {
    if (location.value.isEmpty) {
      locationError.value = 'Location is required';
    } else {
      locationError.value = null;
    }
    validateForm();
  }

  // Form validation method
  void validateForm() {
    isFormValid.value = nameError.value == null &&
        emailError.value == null &&
        locationError.value == null &&
        name.value.isNotEmpty &&
        email.value.isNotEmpty &&
        location.value.isNotEmpty;
  }

  Future<void> pickImage() async {
    final pickedFile = await _picker.pickImage(source: ImageSource.gallery);

    if (pickedFile != null) {
      _imageFile = File(pickedFile.path);
      await _uploadProfilePicture();
    } else {
      Get.snackbar('No image selected', 'Please select an image.');
    }
  }

  Future<void> _uploadProfilePicture() async {
    if (_imageFile != null && await _imageFile!.exists()) {
      isUploading.value = true;
      String uid = FirebaseAuth.instance.currentUser?.phoneNumber ?? '';

      if (uid.isEmpty) {
        Get.snackbar('Error', 'User not authenticated');
        isUploading.value = false;
        return;
      }

      // Always use a fixed filename for the profile picture
      String fileName = 'profile_picture.jpg';
      Reference storageRef =
          FirebaseStorage.instance.ref().child('profile_pic/$uid/$fileName');

      try {
        // Delete the existing file if it exists
        try {
          await storageRef.delete();
        } catch (e) {
          // Ignore error if file doesn't exist
        }

        UploadTask uploadTask = storageRef.putFile(_imageFile!);

        uploadTask.snapshotEvents.listen((TaskSnapshot snapshot) {
          double progress = snapshot.bytesTransferred / snapshot.totalBytes;
          print('Upload progress: ${(progress * 100).toStringAsFixed(2)}%');
        });

        TaskSnapshot snapshot = await uploadTask;
        String downloadUrl = await snapshot.ref.getDownloadURL();
        profilePicUrl.value = downloadUrl;

        // Update or create user document in Firestore
        DocumentReference userRef =
            FirebaseFirestore.instance.collection('users').doc(uid);

        await userRef.set(
            {
              'profile_pic': downloadUrl,
              'uid': uid,
              // Add other necessary fields for the user here
            },
            SetOptions(
                merge:
                    true)); // This will create the document if it doesn't exist, or update it if it does

        Get.snackbar('Success', 'Profile picture updated successfully');
      } catch (e) {
        print('Error uploading file: $e');
        Get.snackbar('Upload Failed', 'Failed to upload profile picture: $e');
      } finally {
        isUploading.value = false;
      }
    } else {
      print('Image file is null or does not exist');
      Get.snackbar('Error', 'Image file is invalid or does not exist');
    }
  }

  void saveUserInfo() async {
    if (isFormValid.value) {
      final loginController = Get.find<LoginController>();
      String fullMobileNumber =
          '${loginController.selectedCountryCode.value}${loginController.phoneNumber.value}';

      UserModel user = UserModel(
        username: name.value,
        email: email.value,
        location: location.value,
        mobileNumber: fullMobileNumber,
        profile_pic: profilePicUrl.value,
      );

      try {
        await FirebaseFirestore.instance
            .collection('users')
            .doc(fullMobileNumber)
            .set(user.toMap());
        showSuccessSnackbar('Login Successfully!');
        Get.offNamed('/home');
      } catch (e) {
        Get.snackbar('Error', 'Failed to save user information');
      }
    } else {
      Get.snackbar('Error', 'Please fill out all fields');
    }
  }
}
