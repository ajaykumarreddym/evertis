import 'dart:convert';
import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:csv/csv.dart';
import 'package:evertis/models/ngo_model.dart';
import 'package:evertis/models/recycle_waste_info_model.dart';
import 'package:file_picker/file_picker.dart'; // File picker import
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;

import '../constants/api_key.dart';

class RecycleMaterialController extends GetxController {
  RxList<NgoModel> ngoList = <NgoModel>[].obs;
  RxBool isSuperAdmin = false.obs;
  RxString currentUserPhoneNumber = ''.obs;
  RxInt expandedSection = (-1).obs;

  RxBool isFetchingLocation = false.obs;
  RxBool isUploadEnabled = false.obs;

  var selectedCategory = 'NGO List'.obs;
  // final recyclingInfo = <String, dynamic>{}.obs;
  var recyclingInfo = Rxn<RecyclingWasteInfoModel>();
  final isLoading = false.obs;
  final selectedMaterials = <String>[].obs;
  final allFieldsFilled = false.obs;
  RxString currentLocation = ''.obs;
  RxString userCurrentLocation = ''.obs;
  final isLoadingNgo = false.obs; // Loading state for NGO
  final isLoadingInfo = false.obs; // Loading state for information

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  @override
  void onInit() {
    super.onInit();
    getCurrentUserPhoneNumber();
    checkSuperAdminStatus();
  }

  void fetchData() async {
    if (!allFieldsFilled.value) {
      Get.snackbar('Error', 'Please fill all required fields.');
      return;
    }
    // Fetch NGOs
    fetchNgos(currentLocation.value);

    // Fetch Recycling Info
    if (selectedMaterials.isNotEmpty) {
      await fetchWasteRecyclingInfo(selectedMaterials);
    }
  }

  void checkAllFieldsFilled() {
    allFieldsFilled.value =
        selectedMaterials.isNotEmpty && userCurrentLocation.value.isNotEmpty;
  }

  void toggleMaterial(String type) {
    if (selectedMaterials.contains(type)) {
      selectedMaterials.remove(type);
    } else {
      selectedMaterials.add(type);
    }
    checkAllFieldsFilled();
  }

  void setLocation(String location) {
    userCurrentLocation.value = location;
    checkAllFieldsFilled();
  }

  // Modify existing setters to call checkAllFieldsFilled
  // void setMaterialType(String type) {
  //   selectedMaterials.value = type;
  //   checkAllFieldsFilled();
  // }

  // void setWeight(double value) {
  //   currentWeight.value = value;
  //   checkAllFieldsFilled();
  // }

  // Get current logged-in user's phone number
  void getCurrentUserPhoneNumber() {
    User? user = _auth.currentUser;
    if (user != null) {
      currentUserPhoneNumber.value = user.phoneNumber ?? '';
      print(currentUserPhoneNumber.value);
    } else {
      Get.snackbar('Error', 'No user logged in.');
    }
  }

  // Check if the user is a super admin
  void checkSuperAdminStatus() async {
    User? user = _auth.currentUser;
    if (user != null) {
      var userSnapshot =
          await _firestore.collection('users').doc(user.phoneNumber).get();
      isSuperAdmin.value = userSnapshot['isSuperAdmin'] ?? false;
    }
  }

  // Handle file picking for CSV upload

  Future<String?> pickCsvFile() async {
    FilePickerResult? result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['csv'],
    );
    if (result != null && result.files.single.path != null) {
      return result.files.single.path;
    }
    return null;
  }

  // CSV file upload method (only for Super Admins)
  Future<void> uploadNgoCsvFile(String csvFilePath) async {
    if (isSuperAdmin.value) {
      try {
        File csvFile = File(csvFilePath);
        final input = csvFile.openRead();
        final fields = await input
            .transform(utf8.decoder)
            .transform(const CsvToListConverter())
            .toList();

        await uploadCsvDataToFirestore(fields);

        Get.snackbar('Success',
            'CSV file uploaded and data processed successfully to Firebase!');
      } catch (e) {
        Get.snackbar('Error', 'Failed to upload CSV: $e');
      }
    } else {
      Get.snackbar('Error', 'You do not have admin privileges.');
    }
  }

  Future<void> uploadCsvDataToFirestore(List<List<dynamic>> data) async {
    final FirebaseFirestore firestore = FirebaseFirestore.instance;

    for (var i = 1; i < data.length; i++) {
      try {
        var row = data[i];

        String name = row[0].toString();
        String avatar = row[1].toString();
        List<String> collectedWasteType = row[2].toString().split(',');
        String websiteUrl = row[3].toString();
        String email = row[4].toString();
        String mobile = row[5].toString();
        String briefInfo = row[6].toString();
        String location = row[7].toString();
        double latitude = double.tryParse(row[8].toString()) ?? 0.0;
        double longitude = double.tryParse(row[9].toString()) ?? 0.0;

        NgoModel ngo = NgoModel(
          name: name,
          avatar: avatar,
          collectedWasteType: collectedWasteType,
          websiteUrl: websiteUrl,
          email: email,
          mobile: mobile,
          briefInfo: briefInfo,
          location: location,
          latitude: latitude,
          longitude: longitude,
        );

        await firestore.collection('ngos').add(ngo.toMap());
        print("Data uploaded successfully: ${ngo.toMap()}");
      } catch (e) {
        print("Error uploading data for row $i: $e");
        // You might want to handle this error, e.g., by collecting failed uploads
      }
    }
  }

  Future<void> getCurrentLocation() async {
    isFetchingLocation.value = true;
    try {
      // Check if location services are enabled
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        _showCustomSnackBar(
          'Location services are disabled.',
          Icons.location_disabled,
          Colors.red,
        );
        isFetchingLocation.value = false;
        return;
      }

      // Check for location permissions
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          _showCustomSnackBar(
            'Location permissions are denied',
            Icons.error,
            Colors.orange,
          );
          isFetchingLocation.value = false;
          return;
        }
      }

      if (permission == LocationPermission.deniedForever) {
        _showCustomSnackBar(
          'Location permissions are permanently denied',
          Icons.error_outline,
          Colors.red,
        );
        isFetchingLocation.value = false;
        return;
      }

      // Get the current position (latitude, longitude)
      Position position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );

      // Reverse geocode the coordinates to get the address
      List<Placemark> placemarks = await placemarkFromCoordinates(
        position.latitude,
        position.longitude,
      );

      // Format the location (for example, "City, Country")
      Placemark place = placemarks[0];
      String formattedLocation = "${place.locality}, ${place.country}";

      // Update the currentLocation observable
      currentLocation.value = formattedLocation;

      _showCustomSnackBar(
        'Location updated successfully',
        Icons.check_circle,
        Colors.green,
      );
    } catch (e) {
      _showCustomSnackBar(
        'Failed to get current location: $e',
        Icons.error,
        Colors.red,
      );
    } finally {
      isFetchingLocation.value = false; // Stop showing the loader
    }
  }

  void _showCustomSnackBar(String message, IconData icon, Color iconColor) {
    Get.snackbar(
      '',
      '',
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: Colors.white,
      borderRadius: 12,
      margin: const EdgeInsets.all(10),
      icon: Icon(icon, color: iconColor, size: 28),
      titleText: const Text(
        'Notification',
        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
      ),
      messageText: Text(
        message,
        style: const TextStyle(fontSize: 16),
      ),
      boxShadows: [
        BoxShadow(
          color: Colors.black.withOpacity(0.1),
          spreadRadius: 2,
          blurRadius: 8,
          offset: const Offset(0, 2), // Shadow position
        ),
      ],
      padding: const EdgeInsets.all(16),
      duration: const Duration(seconds: 3),
      animationDuration: const Duration(milliseconds: 300),
    );
  }

  void fetchNgos(String location) async {
    isLoadingNgo.value = true;
    try {
      var ngoDocs = await _firestore.collection('ngos').get();
      ngoList.value = ngoDocs.docs.map((doc) {
        var data = doc.data();
        return NgoModel(
          name: data['name'] ?? '',
          avatar: data['avatar'] ?? '',
          collectedWasteType:
              List<String>.from(data['collectedWasteType'] ?? []),
          websiteUrl: data['websiteUrl'] ?? '',
          email: data['email'] ?? '',
          mobile: data['mobile'] ?? '',
          briefInfo: data['briefInfo'] ?? '',
          location: data['location'] ?? '',
          latitude: (data['latitude'] as num?)?.toDouble() ?? 0.0,
          longitude: (data['longitude'] as num?)?.toDouble() ?? 0.0,
        );
      }).toList();
      print(ngoList);
      if (location.isNotEmpty) {
        // Implement sorting by location if needed
        // For example, you could sort by distance if you have the user's location
        // ngoList.sort((a, b) => calculateDistance(userLocation, a) - calculateDistance(userLocation, b));
      }

      expandedSection.value = 0;
    } catch (e) {
      Get.snackbar('Error', 'Failed to fetch NGOs: $e');
    } finally {
      isLoadingNgo.value = false;
    }
  }

  Future<void> fetchWasteRecyclingInfo(List<String> selectedMaterials) async {
    const String geminiApiUrl =
        "https://generativelanguage.googleapis.com/v1beta/models/gemini-pro:generateContent?key=${GeminiApi.gemini_api_key}";

    isLoadingInfo.value = true;
    recyclingInfo.value = null; // Clear previous data
    final selectedMaterialsString = selectedMaterials.join(", ");

    final requestBody = {
      "contents": [
        {
          "parts": [
            {
              "text":
                  // "Provide detailed information about recycling $selectedMaterialsString weighing $weight kg in $location. Include a catchy slogan, benefits, negative impacts if not recycled, recycling methods, uses of recycled material, nearby recycling locations (with names, addresses, and distances), potential earnings, waste deposit locations, and additional tips. Format the response as a valid JSON object with all these details. Do not include any Markdown formatting or code block delimiters in the response."

                  "Provide information about recycling $selectedMaterialsString. Include a catchy slogan, benefits, negative impacts if not recycled, recycling methods, uses of recycled material, and statistical data. Format the response as a valid JSON object with keys: slogan, benefits, negatives, methods, uses, statistics. Do not include any Markdown formatting or code block delimiters in the response."
            }
          ]
        }
      ]
    };

    try {
      final response = await http.post(
        Uri.parse(geminiApiUrl),
        headers: {"Content-Type": "application/json"},
        body: json.encode(requestBody),
      );
      if (response.statusCode == 200) {
        final decodedJson = json.decode(response.body);

        if (decodedJson['candidates'] != null &&
            decodedJson['candidates'].isNotEmpty) {
          final candidate = decodedJson['candidates'][0];
          if (candidate['content'] != null &&
              candidate['content']['parts'] != null) {
            var content = candidate['content']['parts'][0]['text'];
            content = preProcessJsonString(content);

            try {
              final Map<String, dynamic> contentJson = json.decode(content);
              recyclingInfo.value =
                  RecyclingWasteInfoModel.fromJson(contentJson);
              print("Parsed RecyclingWasteInfoModel: $recyclingInfo");
            } catch (jsonError) {
              print("Error parsing JSON content: $jsonError");
              print("Raw content: $content");
              // Set recyclingInfo to null or a default value when parsing fails
              recyclingInfo.value = null;
            }
          } else {
            throw Exception(
                'Invalid response format: content or parts missing.');
          }
        } else {
          throw Exception('No candidates found in the response.');
        }
      } else {
        throw Exception(
            'Failed to load recycling info: ${response.statusCode}');
      }
    } catch (e) {
      print("Error fetching recycling info: $e");
    } finally {
      isLoadingInfo.value = false;
    }
  }

// Helper function to clean up the JSON string if it contains unwanted formatting
  String preProcessJsonString(String jsonString) {
    return jsonString
        .replaceAll(RegExp(r'^```(?:JSON)?\s*|\s*```$'), '')
        .trim();
  }

//   Future<void> getRecycleCenters(
//       String location, List<String> materialTypes) async {
//     isLoading.value = true;
//     String keywords = materialTypes.join('|');
//     final url =
//         'https://maps.googleapis.com/maps/api/place/nearbysearch/json?location=$location&type=recycling_center&keyword=$keywords&key=${GoogleMapsApiKey.google_maps_key}';

//     try {
//       final response = await http.get(Uri.parse(url));
//       if (response.statusCode == 200) {
//         final data = json.decode(response.body);
//         recycleCenters.value = (data['results'] as List)
//             .map((center) => NearByRecycleCenters.fromJson(center))
//             .toList();
//       } else {
//         // Handle error
//         recycleCenters.clear();
//       }
//     } catch (e) {
//       // Handle exception
//       recycleCenters.clear();
//     } finally {
//       isLoading.value = false;
//     }
//   }
}
