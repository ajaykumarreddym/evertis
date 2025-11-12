import 'package:carousel_slider/carousel_slider.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:url_launcher/url_launcher.dart';

import '../controllers/recycle_centers_controller.dart';
import '../models/recycle_centers_model.dart';

class RecycleCentersScreen extends StatelessWidget {
  final RecycleCentersController controller =
      Get.put(RecycleCentersController());

  RecycleCentersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.green.shade50,
      appBar: AppBar(
        title: Text(
          'Recycle Centers',
          style: GoogleFonts.poppins(
            color: Colors.green.shade900,
            fontSize: 24,
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: Colors.green.shade100,
      ),
      body: Stack(
        children: [
          Obx(() => GoogleMap(
                initialCameraPosition: controller.initialCameraPosition.value,
                markers: Set<Marker>.of(controller.markers),
                onMapCreated: controller.onMapCreated,
                myLocationEnabled: true,
                myLocationButtonEnabled: false,
              )),
          Positioned(
            top: 16,
            left: 16,
            right: 16,
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(8),
                boxShadow: const [
                  BoxShadow(
                    color: Colors.black26,
                    blurRadius: 5,
                    offset: Offset(0, 2),
                  ),
                ],
              ),
              child: TextField(
                controller: controller.searchController,
                decoration: InputDecoration(
                  hintText: 'Search for a location',
                  prefixIcon: const Icon(Icons.search),
                  suffixIcon: IconButton(
                    icon: const Icon(Icons.clear),
                    onPressed: () => controller.searchController.clear(),
                  ),
                  border: InputBorder.none,
                ),
                onSubmitted: (_) => controller.searchLocation(),
              ),
            ),
          ),
          Positioned(
            left: 16,
            bottom: 16,
            child: FloatingActionButton(
              onPressed: controller.getCurrentLocation,
              backgroundColor: Colors.green,
              child: const Icon(Icons.my_location),
            ),
          ),
          Obx(() => controller.isLoading.value
              ? const Center(child: CircularProgressIndicator())
              : const SizedBox.shrink()),
        ],
      ),
      // bottomNavigationBar: BottomNavigationBar(
      //   selectedItemColor: Colors.green.shade900,
      //   unselectedItemColor: Colors.grey,
      //   currentIndex: controller.currentIndex.value, // Updated
      //   onTap: (index) {
      //     controller.onBottomNavTap(index); // Handle bottom nav tap
      //   },
      //   items: const [
      //     BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
      //     BottomNavigationBarItem(
      //         icon: Icon(Icons.location_on), label: 'Recycle Centers'),
      //   ],
      // ),
    );
  }
}

class RecycleCenterDetailsSheet extends StatelessWidget {
  final RecycleCentersModel center;
  final controller = Get.find<RecycleCentersController>();
  final RxBool isCopied = false.obs;
  final RxInt currentCarouselIndex = 0.obs;
  RecycleCenterDetailsSheet({super.key, required this.center});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildImageCarousel(),
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          center.name,
                          style: const TextStyle(
                              fontSize: 20, fontWeight: FontWeight.bold),
                        ),
                      ),
                      CircleAvatar(
                        radius: 25,
                        backgroundColor: Colors.green,
                        child: IconButton(
                          icon:
                              const Icon(Icons.directions, color: Colors.white),
                          onPressed: () => controller.getDirections(center),
                          tooltip: "Get Direction",
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      _buildRatingRow(),
                      const SizedBox(width: 20),
                      _buildStatusChip(center.openStatus),
                    ],
                  ),
                  const SizedBox(height: 16),
                  _buildInfoRow(center.address),
                  const SizedBox(height: 8),
                  if (center.phoneNumber.isNotEmpty)
                    _buildPhoneRow(center.phoneNumber),
                  const SizedBox(height: 8),
                  if (center.website.isNotEmpty)
                    _buildWebsiteRow(center.website),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildImageCarousel() {
    return center.photos.isNotEmpty
        ? Column(
            children: [
              CarouselSlider(
                options: CarouselOptions(
                  height: 200.0,
                  viewportFraction: 1.0,
                  enlargeCenterPage: false,
                  autoPlay: true,
                  onPageChanged: (index, reason) {
                    currentCarouselIndex.value = index;
                  },
                ),
                items: center.photos.map((photo) {
                  return Builder(
                    builder: (BuildContext context) {
                      return Container(
                        width: MediaQuery.of(context).size.width,
                        // margin: const EdgeInsets.symmetric(horizontal: 1.0),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(15.0),
                          image: DecorationImage(
                            image: NetworkImage(photo),
                            fit: BoxFit.cover,
                          ),
                        ),
                      );
                    },
                  );
                }).toList(),
              ),
              const SizedBox(height: 10),
              Obx(() => Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: center.photos.asMap().entries.map((entry) {
                      return Container(
                        width: 8.0,
                        height: 8.0,
                        margin: const EdgeInsets.symmetric(horizontal: 4.0),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.blue.withOpacity(
                            currentCarouselIndex.value == entry.key ? 0.9 : 0.4,
                          ),
                        ),
                      );
                    }).toList(),
                  )),
            ],
          )
        : Container(
            height: 200,
            decoration: BoxDecoration(
              color: Colors.grey[300],
              borderRadius: BorderRadius.circular(15.0),
            ),
            child: Icon(Icons.image, size: 50, color: Colors.grey[600]),
          );
  }

  Widget _buildRatingRow() {
    return Row(
      children: [
        const Icon(Icons.star, color: Colors.amber, size: 20),
        const SizedBox(width: 4),
        Text(
          '${center.rating.toStringAsFixed(1)} (${center.reviewCount} reviews)',
          style: TextStyle(fontSize: 16, color: Colors.grey[600]),
        ),
      ],
    );
  }

  Widget _buildStatusChip(String status) {
    bool isOpen = status.toLowerCase() == 'open';
    return Container(
      // width: 80
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: isOpen ? Colors.green : Colors.red,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        status,
        style:
            const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
      ),
    );
  }

  Widget _buildInfoRow(String text) {
    return Text(
      text,
      style: const TextStyle(fontSize: 16),
    );
  }

  Widget _buildPhoneRow(String phoneNumber) {
    return Obx(() => ListTile(
          contentPadding: EdgeInsets.zero,
          leading: Icon(Icons.phone, color: Colors.green.shade800),
          title: Text(phoneNumber, style: const TextStyle(fontSize: 16)),
          onTap: () => controller.callRecycleCenter(phoneNumber),
          trailing: GestureDetector(
            onTap: () {
              Clipboard.setData(ClipboardData(text: phoneNumber));
              isCopied.value = true;
              Future.delayed(
                  const Duration(seconds: 2), () => isCopied.value = false);
            },
            child: Icon(
              isCopied.value ? Icons.check_circle : Icons.copy,
              color: isCopied.value ? Colors.green : Colors.green.shade800,
            ),
          ),
        ));
  }

  Widget _buildWebsiteRow(String website) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Icon(Icons.language, color: Colors.green.shade800),
      title: Text(website, style: const TextStyle(fontSize: 16)),
      onTap: () => _launchUrl(website),
    );
  }

  void _launchUrl(String url) async {
    Uri uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    } else {
      Get.snackbar('Error', 'Could not launch $url');
    }
  }
}
