import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:evertis/screens/recycle_material_screen.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:get/get.dart';

class HomeController extends GetxController {
  var username = ''.obs;
  var mobileNumber = ''.obs;
  var profileImageUrl = ''.obs;
  var userCollections = <String, dynamic>{}.obs;
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  var carouselItems = [
    'assets/campaign_banner1.png',
    'assets/campaign_banner2.png',
    'assets/campaign_banner3.png',
    'assets/campaign_banner4.png',
    'assets/campaign_banner5.png'
  ].obs;

  @override
  void onInit() {
    super.onInit();
    // loadUserData();
    fetchUserCollections();
  }

  // void loadUserData() async {
  //   SharedPreferences prefs = await SharedPreferences.getInstance();
  //   username.value = prefs.getString('username') ?? 'User';
  //   mobileNumber.value = prefs.getString('mobileNumber') ?? '+0000000000';
  //   profileImageUrl.value = prefs.getString('profile_pic') ?? '';
  //   print(profileImageUrl.value);
  //   print(mobileNumber.value);
  //   fetchUserCollections();
  // }

  Future<void> fetchUserCollections() async {
    try {
      User? user = _auth.currentUser;
      if (user != null) {
        DocumentSnapshot userSnapshot =
            await _firestore.collection('users').doc(user.phoneNumber).get();
        if (userSnapshot.exists) {
          userCollections.value = userSnapshot.data() as Map<String, dynamic>;
        }
      } else {
        Get.snackbar('Error', 'No user logged in.');
      }
      // print(uid);
    } catch (e) {
      print('Error fetching user data: $e');
    }
  }

  void navigateToProfile() {
    Get.toNamed('/profile');
  }

  void navigateToRecycleDetails() {
    Get.to(() => const RecycleMaterialScreen());
  }

  void navigateToSustainableCooking() {
    Get.toNamed('/sustainable_cooking');
  }

  void navigateToChatbot() {
    Get.toNamed('/chatbot');
  }

  void navigateToRecycleCenters() {
    Get.toNamed('/recycle_centers');
  }

  void naviagateToRecycleMaterial() {
    Get.toNamed('/');
  }
}
