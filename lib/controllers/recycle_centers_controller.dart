import 'dart:convert';

import 'package:evertis/models/recycle_centers_model.dart';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:get/get.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:http/http.dart' as http;
import 'package:url_launcher/url_launcher.dart';

import '../constants/api_key.dart';
import '../screens/recycle_centers_screen.dart';

class RecycleCentersController extends GetxController {
  final searchController = TextEditingController();
  final markers = <Marker>{}.obs;
  final selectedCenter = Rxn<RecycleCentersModel>();
  final isLoading = false.obs;
  var currentIndex = 1.obs;
  var currentIndexImage = 0.obs;

  final initialCameraPosition = Rx<CameraPosition>(const CameraPosition(
    target: LatLng(17.4065, 78.4772), // Default to Hyderabad coordinates
    zoom: 12.0,
  ));

  GoogleMapController? mapController;
  final String googlePlacesApiKey = GoogleMapsApiKey.google_maps_key;

  @override
  void onInit() {
    super.onInit();
    requestLocationPermission();
  }

  void setCurrentIndex(int index) {
    currentIndexImage.value = index;
  }

  Future<void> requestLocationPermission() async {
    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        Get.snackbar('Permission Denied', 'Location permissions are denied');
        return;
      }
    }

    if (permission == LocationPermission.deniedForever) {
      Get.snackbar(
          'Permission Denied', 'Location permissions are permanently denied');
      return;
    }

    getCurrentLocation();
  }

  void onMapCreated(GoogleMapController controller) {
    mapController = controller;
  }

  Future<void> getCurrentLocation() async {
    try {
      Position position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );
      initialCameraPosition.value = CameraPosition(
        target: LatLng(position.latitude, position.longitude),
        zoom: 12.0,
      );
      mapController?.animateCamera(
          CameraUpdate.newCameraPosition(initialCameraPosition.value));
      await getNearbyRecycleCenters(position);
    } catch (e) {
      print('Error getting location: $e');
      Get.snackbar('Error', 'Unable to get current location');
    }
  }

  Future<void> searchLocation() async {
    try {
      isLoading.value = true;
      final response = await http.get(Uri.parse(
          'https://maps.googleapis.com/maps/api/geocode/json?address=${searchController.text}&key=$googlePlacesApiKey'));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['results'].isNotEmpty) {
          final location = data['results'][0]['geometry']['location'];
          final LatLng searchedLocation =
              LatLng(location['lat'], location['lng']);

          mapController?.animateCamera(
            CameraUpdate.newCameraPosition(
              CameraPosition(target: searchedLocation, zoom: 12.0),
            ),
          );

          await getNearbyRecycleCenters(Position(
            latitude: searchedLocation.latitude,
            longitude: searchedLocation.longitude,
            timestamp: DateTime.now(),
            accuracy: 0,
            altitude: 0,
            heading: 0,
            speed: 0,
            speedAccuracy: 0,
            altitudeAccuracy: 0,
            headingAccuracy: 0,
          ));
        } else {
          Get.snackbar('Error', 'Location not found');
        }
      } else {
        Get.snackbar('Error', 'Failed to search location');
      }
    } catch (e) {
      print('Error searching location: $e');
      Get.snackbar('Error', 'Unable to find location');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> getNearbyRecycleCenters(Position position) async {
    final String placesUrl =
        'https://maps.googleapis.com/maps/api/place/nearbysearch/json'
        '?location=${position.latitude},${position.longitude}'
        '&radius=10000'
        '&keyword=recycling center|waste management|scrap yard|eco-friendly stores|NGO|green waste recycling|plastic recycling|nylon recycling|paper recycling|'
        '&key=$googlePlacesApiKey';

    try {
      isLoading.value = true;
      final response = await http.get(Uri.parse(placesUrl));

      if (response.statusCode == 200) {
        Map<String, dynamic> data = json.decode(response.body);
        List<dynamic> places = data['results'];

        // Clear existing markers
        markers.clear();

        for (var place in places) {
          final recycleCenter = RecycleCentersModel(
            id: place['place_id'],
            name: place['name'],
            latitude: place['geometry']['location']['lat'],
            longitude: place['geometry']['location']['lng'],
            rating: place['rating']?.toDouble() ?? 0.0,
            reviewCount: place['user_ratings_total'] ?? 0,
            address: place['vicinity'] ?? '',
            openStatus:
                place['opening_hours']?['open_now'] == true ? 'Open' : 'Closed',
            phoneNumber: '',
            website: '',
            photos: [],
          );

          // Add new marker
          markers.add(Marker(
            markerId: MarkerId(recycleCenter.id),
            position: LatLng(recycleCenter.latitude, recycleCenter.longitude),
            infoWindow: InfoWindow(title: recycleCenter.name),
            icon: BitmapDescriptor.defaultMarkerWithHue(
                BitmapDescriptor.hueGreen),
            onTap: () => getPlaceDetails(recycleCenter),
          ));
        }

        // Trigger the markers update
        markers.refresh();

        // Check if no markers found
        if (markers.isEmpty) {
          Get.snackbar('No Results', 'No recycle centers found in this area');
        }
      } else {
        print('Error fetching nearby recycle centers: ${response.statusCode}');
        Get.snackbar('Error', 'Failed to load recycle centers');
      }
    } catch (e) {
      print('Error fetching recycle centers: $e');
      Get.snackbar('Error', 'Unable to load recycle centers');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> getPlaceDetails(RecycleCentersModel center) async {
    final String detailsUrl =
        'https://maps.googleapis.com/maps/api/place/details/json'
        '?place_id=${center.id}'
        '&fields=formatted_phone_number,website,photo'
        '&key=$googlePlacesApiKey';

    try {
      final response = await http.get(Uri.parse(detailsUrl));

      if (response.statusCode == 200) {
        Map<String, dynamic> data = json.decode(response.body);
        final result = data['result'];

        center.phoneNumber = result['formatted_phone_number'] ?? '';
        center.website = result['website'] ?? '';

        if (result['photos'] != null) {
          center.photos = (result['photos'] as List).map((photo) {
            return 'https://maps.googleapis.com/maps/api/place/photo'
                '?maxwidth=400'
                '&photo_reference=${photo['photo_reference']}'
                '&key=$googlePlacesApiKey';
          }).toList();
        }

        showRecycleCenterDetails(center);
      } else {
        print('Error fetching place details: ${response.statusCode}');
        Get.snackbar('Error', 'Failed to load place details');
      }
    } catch (e) {
      print('Error fetching place details: $e');
      Get.snackbar('Error', 'Unable to load place details');
    }
  }

  Future<void> callRecycleCenter(String phoneNumber) async {
    final Uri launchUri = Uri(
      scheme: 'tel',
      path: phoneNumber,
    );
    if (await canLaunchUrl(launchUri)) {
      await launchUrl(launchUri);
    } else {
      Get.snackbar('Error', 'Unable to make a call');
    }
  }

  void showRecycleCenterDetails(RecycleCentersModel center) {
    selectedCenter.value = center;
    Get.bottomSheet(
      RecycleCenterDetailsSheet(center: center),
      backgroundColor: Colors.red,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
    );
  }

  // Future<void> getDirections(RecycleCentersModel center) async {
  //   final directionsUrl =
  //       'https://www.google.com/maps/dir/?api=1&destination=${center.latitude},${center.longitude}';
  //   Uri uri = Uri.parse(directionsUrl);
  //   if (await canLaunchUrl(uri)) {
  //     await launchUrl(uri);
  //   } else {
  //     Get.snackbar('Error', 'Unable to open directions');
  //   }
  // }
  Future<void> getDirections(RecycleCentersModel center) async {
    String googleMapsUrl =
        'https://www.google.com/maps/dir/?api=1&destination=${center.latitude},${center.longitude}';

    String appleMapsUrl =
        'https://maps.apple.com/?daddr=${center.latitude},${center.longitude}&dirflg=d';

    if (GetPlatform.isIOS) {
      // iOS: Open in Apple Maps if available, otherwise fallback to Google Maps
      if (await canLaunchUrl(Uri.parse(appleMapsUrl))) {
        await launchUrl(Uri.parse(appleMapsUrl));
      } else if (await canLaunchUrl(Uri.parse(googleMapsUrl))) {
        await launchUrl(Uri.parse(googleMapsUrl));
      } else {
        Get.snackbar('Error', 'Unable to open directions');
      }
    } else {
      // Android: Open in Google Maps if available, otherwise fallback to browser
      Uri googleMapsUri = Uri.parse(googleMapsUrl);
      if (await canLaunchUrl(googleMapsUri)) {
        await launchUrl(googleMapsUri, mode: LaunchMode.externalApplication);
      } else {
        Get.snackbar('Error', 'Unable to open directions');
      }
    }
  }

  void onBottomNavTap(int index) {
    currentIndex.value = index;
    switch (index) {
      case 0:
        // Navigate to Home screen
        Get.offNamed('/home');
        break;
      case 1:
        // Stay on Recycle Centers screen
        break;
      case 2:
        // Navigate to Recycle Material screen
        Get.offNamed('/recycle-material');
        break;
    }
  }
}
