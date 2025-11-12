import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SplashController extends GetxController {
  var isLogoVisible = false.obs;
  var username = ''.obs;
  var mobileNumber = ''.obs;
  var profileImageUrl = ''.obs;
  @override
  void onInit() {
    super.onInit();
    _startAnimation();
  }

  void _startAnimation() async {
    await Future.delayed(const Duration(milliseconds: 500));
    isLogoVisible.value = true;
    await Future.delayed(const Duration(seconds: 1));
    fetchDataAndNavigate();
  }

  Future<void> fetchDataAndNavigate() async {
    final prefs = await SharedPreferences.getInstance();
    bool isLoggedIn = prefs.getBool('isLoggedIn') ?? false;
    String? mobileNumber = prefs.getString('mobileNumber');

    if (isLoggedIn && mobileNumber != null) {
      // Check if the user exists in Firestore
      var userDoc = await FirebaseFirestore.instance
          .collection('users')
          .doc(mobileNumber)
          .get();

      if (userDoc.exists) {
        // User exists, navigate to the home page
        username.value = userDoc['username'] ?? '';
        profileImageUrl.value = userDoc['profile_pic'] ?? '';

        // Store the retrieved data in SharedPreferences
        await prefs.setString('username', username.value);
        await prefs.setString('profile_pic', profileImageUrl.value);
        Get.offNamed('/home');
      } else {
        // User data not found, navigate to user info page
        Get.offNamed('/login');
      }
    } else {
      // Not logged in, navigate to the login page
      Get.offNamed('/login');
    }
  }
}
