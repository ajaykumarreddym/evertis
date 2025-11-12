import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../models/ngo_model.dart';

class NGODetailsController extends GetxController {
  final RxString name = ''.obs;
  final RxString briefInfo = ''.obs;
  final RxString email = ''.obs;
  final RxString mobile = ''.obs;
  final RxString location = ''.obs;
  final RxString websiteUrl = ''.obs;
  final Rxn<double> latitude = Rxn<double>();
  final Rxn<double> longitude = Rxn<double>();
  final RxList<String> collectedWasteTypes = <String>[].obs;

  final RxBool isFormValid = false.obs;

  @override
  void onInit() {
    super.onInit();
    ever(name, (_) => validateForm());
    ever(briefInfo, (_) => validateForm());
    ever(email, (_) => validateForm());
    ever(mobile, (_) => validateForm());
    ever(location, (_) => validateForm());
    ever(collectedWasteTypes, (_) => validateForm());
  }

  void clearForm() {
    name.value = '';
    briefInfo.value = '';
    email.value = '';
    mobile.value = '';
    location.value = '';
    websiteUrl.value = '';
    latitude.value = null;
    longitude.value = null;
    collectedWasteTypes.clear();
  }

  void validateForm() {
    isFormValid.value = name.isNotEmpty &&
        briefInfo.isNotEmpty &&
        GetUtils.isEmail(email.value) &&
        mobile.isNotEmpty &&
        location.isNotEmpty &&
        collectedWasteTypes.isNotEmpty;
  }

  void setName(String value) => name.value = value;
  void setBriefInfo(String value) => briefInfo.value = value;
  void setEmail(String value) => email.value = value;
  void setMobile(String value) => mobile.value = value;
  void setLocation(String value) => location.value = value;
  void setWebsiteUrl(String value) => websiteUrl.value = value;
  void setLatitude(double? value) => latitude.value = value;
  void setLongitude(double? value) => longitude.value = value;
  void setCollectedWasteTypes(List<String> value) =>
      collectedWasteTypes.value = value;

  Future<bool> uploadNGOData() async {
    final ngo = NgoModel(
      name: name.value,
      avatar: "", // You may want to implement avatar upload separately
      collectedWasteType: collectedWasteTypes,
      websiteUrl: websiteUrl.value.isNotEmpty ? websiteUrl.value : null,
      email: email.value,
      mobile: mobile.value,
      briefInfo: briefInfo.value,
      location: location.value,
      latitude: latitude.value,
      longitude: longitude.value,
    );

    try {
      await FirebaseFirestore.instance.collection('ngos').add(ngo.toMap());
      return true;
    } catch (e) {
      print('Error uploading NGO data: $e');
      Get.snackbar(
        'Error',
        'Failed to upload NGO details',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
      return false;
    }
  }
}
