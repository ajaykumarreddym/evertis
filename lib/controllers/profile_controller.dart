import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:evertis/controllers/login_controller.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';

class ProfileController extends GetxController {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseStorage _storage = FirebaseStorage.instance;

  Rx<Map<String, dynamic>> userData = Rx<Map<String, dynamic>>({});

  @override
  void onInit() {
    super.onInit();
    fetchUserData();
  }

  Future<void> fetchUserData() async {
    try {
      User? user = _auth.currentUser;
      if (user != null) {
        DocumentSnapshot userSnapshot =
            await _firestore.collection('users').doc(user.phoneNumber).get();
        if (userSnapshot.exists) {
          userData.value = userSnapshot.data() as Map<String, dynamic>;
        }
      } else {
        Get.snackbar('Error', 'No user logged in.');
      }
    } catch (e) {
      print('Error fetching user data: $e');
      Get.snackbar('Error', 'Failed to fetch user data');
    }
  }

  Future<void> updateProfile(Map<String, dynamic> updatedData) async {
    try {
      User? user = _auth.currentUser;
      if (user != null) {
        await _firestore
            .collection('users')
            .doc(user.phoneNumber)
            .update(updatedData);
        userData.value.addAll(updatedData);
        userData.refresh();
        showSuccessSnackbar('Profile updated successfully');
      }
    } catch (e) {
      print('Error updating profile: $e');
      Get.snackbar('Error', 'Failed to update profile');
    }
  }

  Future<void> updateProfilePicture() async {
    final ImagePicker picker = ImagePicker();
    final XFile? image = await picker.pickImage(source: ImageSource.gallery);

    if (image != null) {
      File imageFile = File(image.path);
      try {
        User? user = _auth.currentUser;
        if (user != null) {
          String fileName = 'profile_pic/${user.uid}.jpg';
          Reference storageRef = _storage.ref().child(fileName);
          UploadTask uploadTask = storageRef.putFile(imageFile);

          await uploadTask.whenComplete(() async {
            String downloadUrl = await storageRef.getDownloadURL();
            await _firestore
                .collection('users')
                .doc(user.phoneNumber)
                .update({'profile_pic': downloadUrl});

            userData.value['profile_pic'] = downloadUrl;
            userData.refresh();
            Get.snackbar('Success', 'Profile picture updated successfully');
          });
        }
      } catch (e) {
        print('Error updating profile picture: $e');
        Get.snackbar('Error', 'Failed to update profile picture');
      }
    }
  }

  void signOut() async {
    try {
      await _auth.signOut();
      Get.offAllNamed('/login');
    } catch (e) {
      print('Error signing out: $e');
      Get.snackbar('Error', 'Failed to sign out');
    }
  }
}
