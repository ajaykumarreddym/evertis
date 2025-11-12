import 'package:evertis/controllers/recycle_material_controller.dart';
import 'package:evertis/screens/ngo_form.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:url_launcher/url_launcher.dart';

import '../models/recycle_waste_info_model.dart';

class RecycleMaterialScreen extends GetView<RecycleMaterialController> {
  const RecycleMaterialScreen({super.key});

  @override
  Widget build(BuildContext context) {
    Get.put(RecycleMaterialController());

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Recycle Material',
          style: GoogleFonts.poppins(
            color: Colors.green.shade900,
            fontSize: 24,
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: Colors.green.shade100,
      ),
      backgroundColor: Colors.green.shade50,

      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Obx(() {
              if (controller.isSuperAdmin.value) {
                return buildNgoDataUploadSection(
                    context); // Only for Super Admins
              } else {
                return const SizedBox.shrink(); // Regular users don't see this
              }
            }),
            _buildSearch(),
            const SizedBox(height: 10),
            // _buildWeightInputField(),
            // const SizedBox(height: 10),
            _buildLocationField(),
            const SizedBox(height: 10),
            _buildCategoryButtons(),
            const SizedBox(height: 10),
            _buildSelectedCategoryContent(),
          ],
        ),
      ),
      // floatingActionButton: FloatingActionButton(
      //   onPressed: () => _showSearchOrRecycleCenters(),
      //   backgroundColor: Colors.green,
      //   child: const Icon(Icons.map),
      // ),
    );
  }

  Widget buildNgoDataUploadSection(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            "Upload NGO Data",
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Colors.green,
            ),
          ),
          const SizedBox(height: 16),
          LayoutBuilder(
            builder: (context, constraints) {
              return Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  _buildButton(
                      "Select CSV File",
                      () async => await _showUploadCsvDialog(context),
                      constraints,
                      Colors.black),
                  const Divider(
                    thickness: 3,
                    color: Colors.black,
                    endIndent: 50,
                    indent: 50,
                  ),
                  _buildButton(
                      "Form based Entries",
                      () => Get.to(() => NGODetailsUploadScreen()),
                      constraints,
                      Colors.black),
                ],
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildButton(String text, VoidCallback onPressed,
      BoxConstraints constraints, Color btnColor) {
    return SizedBox(
      width: constraints.maxWidth > 600
          ? (constraints.maxWidth - 8) / 2
          : constraints.maxWidth,
      child: ElevatedButton(
          onPressed: onPressed,
          style: ElevatedButton.styleFrom(
            backgroundColor: btnColor,
            padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 10),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(30),
            ),
          ),
          child: Text(
            text,
            style: GoogleFonts.poppins(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          )),
    );
  }

  // Function to trigger CSV file upload
  Future<void> _showUploadCsvDialog(BuildContext context) async {
    final csvFilePath = await controller.pickCsvFile();
    if (csvFilePath != null) {
      controller.uploadNgoCsvFile(csvFilePath); // Upload the selected CSV
    }
  }

  Widget _buildSearch() {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                "Provide Recycle Details",
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Colors.green,
                ),
              ),

              Obx(() {
                final bool isEnabled = controller.allFieldsFilled.value;
                return GestureDetector(
                  onTap: isEnabled
                      ? () {
                          controller.fetchData();
                        }
                      : null,
                  child: Container(
                    width: 70,
                    height: 60,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: isEnabled
                          ? Colors.green.shade900
                          : Colors.grey.shade200,
                      boxShadow: [
                        BoxShadow(
                          color: isEnabled
                              ? Colors.green.withOpacity(0.3)
                              : Colors.grey.withOpacity(0.3),
                          spreadRadius: 1,
                          blurRadius: 3,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 300),
                      child: Icon(
                        Icons.search,
                        color: isEnabled ? Colors.white : Colors.grey,
                        size: 24,
                      ),
                    ),
                  ),
                );
              })
              // const SizedBox(width: 6),
            ],
          ),
          const SizedBox(height: 16),
          buildMaterialSelectionInput(),
        ],
      ),
    );
  }

  Widget buildMaterialSelectionInput() {
    final controller = Get.find<RecycleMaterialController>();
    final materials = [
      "Plastic",
      "Paper",
      "Metal",
      "Glass",
      "E-waste",
      "Organic",
      "Other's"
    ];

    return Obx(() => Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Select Materials:',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            DropdownButtonFormField<String>(
              decoration: InputDecoration(
                border: const OutlineInputBorder(),
                labelText: 'Select a Material',
                fillColor: Colors.grey[200],
              ),
              items: materials
                  .map((material) => DropdownMenuItem<String>(
                        value: material,
                        child: Text(material),
                      ))
                  .toList(),
              onChanged: (value) {
                if (value != null) {
                  controller.toggleMaterial(value);
                }
              },
              isExpanded: true,
            ),
            const SizedBox(height: 16),
            if (controller.selectedMaterials.isNotEmpty)
              Wrap(
                spacing: 8,
                children: [
                  const Text('Selected:',
                      style: TextStyle(fontWeight: FontWeight.bold)),
                  ...controller.selectedMaterials.map((material) => Chip(
                        label: Text(material),
                        onDeleted: () => controller.toggleMaterial(material),
                        deleteIconColor: Colors.red,
                      )),
                ],
              ),
          ],
        ));
  }

  Widget _buildLocationField() {
    return GetBuilder<RecycleMaterialController>(
      builder: (controller) {
        return TextFormField(
          controller:
              TextEditingController(text: controller.userCurrentLocation.value),
          decoration: InputDecoration(
            labelText: "Location",
            hintText: "Enter your location ",
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: Colors.green, width: 2),
            ),
            prefixIcon: const Icon(Icons.location_on, color: Colors.green),
            // suffixIcon: IconButton(
            //   icon: controller.isFetchingLocation.value
            //       ? const SizedBox(
            //           width: 24,
            //           height: 24,
            //           child: CircularProgressIndicator(
            //             strokeWidth: 2.0,
            //             color: Colors.green,
            //           ),
            //         )
            //       : const Icon(Icons.my_location, color: Colors.green),
            //   onPressed: controller.isFetchingLocation.value
            //       ? null
            //       : () => controller.getCurrentLocation(),
            // ),
            filled: true,
            fillColor: Colors.grey[200],
          ),
          onChanged: (value) => controller.setLocation(value),
          style: const TextStyle(fontSize: 16),
        );
      },
    );
  }

  Widget _buildCategoryButtons() {
    return Obx(() => Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            _buildCategoryButton('NGO List', Icons.add_business,
                () => controller.selectedCategory.value = 'NGO List'),
            _buildCategoryButton('Information', Icons.lightbulb_outline,
                () => controller.selectedCategory.value = 'Information'),
            // _buildCategoryButton('Recycle Centers', Icons.map,
            //     () => controller.selectedCategory.value = 'Recycle Centers'),
          ],
        ));
  }

  Widget _buildCategoryButton(
      String title, IconData icon, VoidCallback onPressed) {
    final isSelected = controller.selectedCategory.value == title;
    return ElevatedButton.icon(
      onPressed: onPressed,
      icon: Icon(icon, size: 34, color: Colors.black),
      label: Text(
        title,
        style: const TextStyle(
            color: Colors.white, fontWeight: FontWeight.bold, fontSize: 15),
      ),
      style: ElevatedButton.styleFrom(
        backgroundColor: isSelected ? Colors.green[900] : Colors.green[400],
        elevation: isSelected ? 8 : 4,
        side: isSelected
            ? const BorderSide(color: Colors.black, width: 2.0)
            : BorderSide.none,
      ),
    );
  }

  Widget _buildSelectedCategoryContent() {
    return Obx(() {
      final recyclingInfoModel = controller.recyclingInfo.value;
      if (controller.selectedCategory.value == 'NGO List') {
        return _buildNgoListSection();
      } else if (controller.selectedCategory.value == 'Information') {
        return buildWasteInfoDisplay(recyclingInfoModel);
      }
      // else if (controller.selectedCategory.value == 'Recycle Centers') {
      //   return buildNearbyRecycleCenters();
      // }
      return const SizedBox.shrink();
    });
  }

  Widget _buildNgoListSection() {
    return Obx(() {
      print(controller.ngoList);

      if (controller.isLoadingNgo.value) {
        return const Column(
          children: [
            SizedBox(
              height: 50,
            ),
            Center(child: CircularProgressIndicator()),
          ],
        );
      }
      if (controller.ngoList.isEmpty) {
        return Column(
          children: [
            const SizedBox(
              height: 50,
            ),
            Center(
                child: Padding(
              padding: const EdgeInsets.all(8.0),
              child: Text(
                "No NGOs found near you! Try Searching with other location.",
                textAlign: TextAlign.center,
                style: GoogleFonts.poppins(
                  color: Colors.green.shade900,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            )),
          ],
        );
      }

      return ListView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: controller.ngoList.length,
        itemBuilder: (context, index) {
          final ngo = controller.ngoList[index];
          return Card(
            elevation: 8,
            color: Colors.white,
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
            margin: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(15),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Container(
                  //   height: 120,
                  //   decoration: BoxDecoration(
                  //     image: DecorationImage(
                  //       image: NetworkImage(ngo.avatar),
                  //       fit: BoxFit.cover,
                  //     ),
                  //   ),
                  // ),
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          ngo.name,
                          style: GoogleFonts.poppins(
                            fontWeight: FontWeight.bold,
                            fontSize: 20,
                            color: Colors.green,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          ngo.briefInfo,
                          style: GoogleFonts.poppins(
                            color: Colors.black,
                            fontSize: 15,
                            // fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 12),
                        buildInfoRowNGO(Icons.delete_outline,
                            "Collected Waste: ${ngo.collectedWasteType.join(', ')}"),
                        buildInfoRowNGO(Icons.location_on, ngo.location),
                        buildInfoRowNGO(Icons.phone, ngo.mobile,
                            onTap: () =>
                                launchUrl(Uri.parse("tel:${ngo.mobile}"))),
                        buildInfoRowNGO(Icons.email, ngo.email,
                            onTap: () =>
                                launchUrl(Uri.parse("mailto:${ngo.email}"))),
                        if (ngo.websiteUrl!.isNotEmpty)
                          buildInfoRowNGO(Icons.language, "Visit Website",
                              onTap: () =>
                                  launchUrl(Uri.parse(ngo.websiteUrl!))),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      );
    });
  }

  Widget buildInfoRowNGO(IconData icon, String text, {VoidCallback? onTap}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: InkWell(
        onTap: onTap,
        child: Row(
          children: [
            Icon(icon, color: Colors.green, size: 20),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                text,
                style: GoogleFonts.poppins(
                  fontSize: 16,

                  color: Colors.black87,
                  // decoration: TextDecoration.none,
                  // color: onTap != null ? Colors.blue : Colors.black87,
                  decoration: onTap != null
                      ? TextDecoration.underline
                      : TextDecoration.none,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget buildWasteInfoDisplay(RecyclingWasteInfoModel? recyclingInfoModel) {
    if (controller.isLoadingInfo.value) {
      return const Column(
        children: [
          SizedBox(
            height: 50,
          ),
          Center(child: CircularProgressIndicator()),
        ],
      );
    }
    if (recyclingInfoModel == null) {
      return Column(
        children: [
          const SizedBox(
            height: 50,
          ),
          // Center(child: Text("No recycling info found. Please search once.")),
          Center(
              child: Padding(
            padding: const EdgeInsets.all(8.0),
            child: Text(
              "No recycling information found. Please search again!",
              textAlign: TextAlign.center,
              style: GoogleFonts.poppins(
                color: Colors.green.shade900,
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
          )),
        ],
      );
    }
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildWasteInfoSectionHeader("Slogan"),
          _buildWasteInfoCard(
              recyclingInfoModel.slogan, Icons.campaign, Colors.green),
          _buildWasteInfoSectionHeader("Benefits"),
          _buildWasteInfoListCard(
              recyclingInfoModel.benefits, Icons.thumb_up, Colors.blue),
          _buildWasteInfoSectionHeader("Negatives"),
          _buildWasteInfoListCard(
              recyclingInfoModel.negatives, Icons.warning, Colors.red),
          _buildWasteInfoSectionHeader("Recycling Methods"),
          _buildWasteInfoListCard(
              recyclingInfoModel.methods, Icons.recycling, Colors.teal),
          _buildWasteInfoSectionHeader("Uses"),
          _buildWasteInfoListCard(
              recyclingInfoModel.uses, Icons.build, Colors.orange),
          // _buildWasteInfoSectionHeader("Statistics"),
          // _buildStatisticsCard(recyclingInfoModel.statistics),
        ],
      ),
    );
  }

  Widget _buildWasteInfoSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 22,
          fontWeight: FontWeight.bold,
          color: Colors.black87,
        ),
      ),
    );
  }

  Widget _buildWasteInfoCard(String content, IconData icon, Color iconColor) {
    return Card(
      elevation: 4,
      margin: const EdgeInsets.symmetric(vertical: 8),
      child: ListTile(
        leading: Icon(icon, color: iconColor),
        title: Text(
          content,
          style: const TextStyle(fontSize: 18),
        ),
      ),
    );
  }

  Widget _buildWasteInfoListCard(
      List<String> items, IconData icon, Color iconColor) {
    return Card(
      elevation: 4,
      margin: const EdgeInsets.symmetric(vertical: 8),
      child: Column(
        children: items.map((item) {
          return ListTile(
            leading: Icon(icon, color: iconColor),
            title: Text(item),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildStatisticsCard(Map<String, String> statistics) {
    if (statistics.isEmpty) {
      return const Card(
        elevation: 4,
        margin: EdgeInsets.symmetric(vertical: 8),
        child: Padding(
          padding: EdgeInsets.all(16.0),
          child: Text("No statistics available"),
        ),
      );
    }

    return Card(
      elevation: 4,
      margin: const EdgeInsets.symmetric(vertical: 8),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: statistics.entries.map((entry) {
            return Padding(
              padding: const EdgeInsets.symmetric(vertical: 4.0),
              child: RichText(
                text: TextSpan(
                  style: const TextStyle(fontSize: 16, color: Colors.black87),
                  children: [
                    TextSpan(
                      text: "${entry.key}: ",
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    TextSpan(text: entry.value),
                  ],
                ),
              ),
            );
          }).toList(),
        ),
      ),
    );
  }

//   Widget buildNearbyRecycleCenters() {
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         const Text(
//           "Nearby Recycle Centers",
//           style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
//         ),
//         const SizedBox(height: 20),
//         Expanded(child: _buildRecycleCentersList()),
//       ],
//     );
//   }

//   Widget _buildRecycleCentersList() {
//     return Obx(() {
//       if (controller.isLoading.value) {
//         return const Center(child: CircularProgressIndicator());
//       }
//       if (controller.recycleCenters.isEmpty) {
//         return const Center(
//             child: Text("No recycle centers found for the given criteria."));
//       }
//       return ListView.builder(
//         itemCount: controller.recycleCenters.length,
//         itemBuilder: (context, index) {
//           final center = controller.recycleCenters[index];
//           return _buildRecycleCenterItem(
//             center.name,
//             center.address,
//             center.openingHours,
//           );
//         },
//       );
//     });
//   }

//   Widget _buildRecycleCenterItem(String name, String address, String hours) {
//     return Card(
//       elevation: 2,
//       margin: const EdgeInsets.only(bottom: 12),
//       child: ListTile(
//         leading: const CircleAvatar(
//           backgroundColor: Colors.green,
//           child: Icon(Icons.recycling, color: Colors.white),
//         ),
//         title: Text(name, style: const TextStyle(fontWeight: FontWeight.bold)),
//         subtitle: Text("$address\nHours: $hours"),
//         trailing: ElevatedButton(
//           onPressed: () {
//             // Implement Directions functionality here
//           },
//           style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
//           child: const Text("Directions"),
//         ),
//       ),
//     );
//   }
}
