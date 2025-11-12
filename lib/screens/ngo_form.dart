import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';

import '../controllers/ngo_form_controller.dart';

class NGODetailsUploadScreen extends StatelessWidget {
  NGODetailsUploadScreen({super.key});

  final _formKey = GlobalKey<FormState>();
  final NGODetailsController controller = Get.put(NGODetailsController());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.green.shade50,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.transparent,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: Colors.green.shade800),
          onPressed: () => Get.back(),
        ),
        title: Text(
          'Upload NGO Details',
          style: GoogleFonts.poppins(
            color: Colors.green.shade800,
            fontWeight: FontWeight.bold,
            fontSize: 24,
          ),
        ),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildInfoSection(),
                const SizedBox(height: 40),
                _buildSaveButton(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildInfoSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle('NGO Information'),
        const SizedBox(height: 16),
        _buildTextField(
          icon: Icons.business,
          label: 'NGO Name*',
          onChanged: controller.setName,
          validator: (value) =>
              value?.isEmpty ?? true ? 'Name is required' : null,
        ),
        _buildTextField(
          icon: Icons.info_outline,
          label: 'Brief Info*',
          onChanged: controller.setBriefInfo,
          validator: (value) =>
              value?.isEmpty ?? true ? 'Brief info is required' : null,
        ),
        _buildTextField(
          icon: Icons.email_outlined,
          label: 'Email*',
          onChanged: controller.setEmail,
          validator: (value) {
            if (value == null || value.isEmpty || !GetUtils.isEmail(value)) {
              return 'Please enter a valid email';
            }
            return null;
          },
        ),
        _buildTextField(
          icon: Icons.phone_outlined,
          label: 'Mobile*',
          onChanged: controller.setMobile,
          validator: (value) =>
              value?.isEmpty ?? true ? 'Mobile is required' : null,
        ),
        _buildTextField(
          icon: Icons.location_on_outlined,
          label: 'Location*',
          onChanged: controller.setLocation,
          validator: (value) =>
              value?.isEmpty ?? true ? 'Location is required' : null,
        ),
        _buildTextField(
          icon: Icons.language,
          label: 'Website URL (Optional)',
          onChanged: controller.setWebsiteUrl,
        ),
        _buildTextField(
          icon: Icons.location_searching,
          label: 'Latitude (Optional)',
          onChanged: (value) => controller.setLatitude(double.tryParse(value)),
        ),
        _buildTextField(
          icon: Icons.location_searching,
          label: 'Longitude (Optional)',
          onChanged: (value) => controller.setLongitude(double.tryParse(value)),
        ),
        _buildMultiSelectField(
          icon: Icons.delete_outline,
          label: 'Collected Waste Types*',
          options: [
            'plastic',
            'paper',
            'metal',
            'glass',
            'electronics',
            "e-waste",
            "organic",
            "other's"
          ],
          onChanged: controller.setCollectedWasteTypes,
        ),
      ],
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: GoogleFonts.poppins(
        fontSize: 18,
        fontWeight: FontWeight.w600,
        color: Colors.green.shade800,
      ),
    );
  }

  Widget _buildTextField({
    required IconData icon,
    required String label,
    required Function(String) onChanged,
    String? Function(String?)? validator,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: TextFormField(
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: Icon(icon, color: Colors.green.shade600),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: Colors.green.shade200),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: Colors.green.shade200),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: Colors.green.shade400, width: 2),
          ),
          filled: true,
          fillColor: Colors.white,
        ),
        onChanged: onChanged,
        validator: validator,
      ),
    );
  }

  Widget _buildMultiSelectField({
    required IconData icon,
    required String label,
    required List<String> options,
    required Function(List<String>) onChanged,
  }) {
    return Obx(() => Padding(
          padding: const EdgeInsets.only(bottom: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label,
                  style: TextStyle(fontSize: 16, color: Colors.green.shade800)),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                children: options
                    .map((option) => FilterChip(
                          label: Text(option),
                          selected:
                              controller.collectedWasteTypes.contains(option),
                          onSelected: (isSelected) {
                            List<String> updatedList = [
                              ...controller.collectedWasteTypes
                            ];
                            if (isSelected) {
                              updatedList.add(option);
                            } else {
                              updatedList.remove(option);
                            }
                            onChanged(updatedList);
                          },
                        ))
                    .toList(),
              ),
            ],
          ),
        ));
  }

  Widget _buildSaveButton() {
    return Obx(() => SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            onPressed: controller.isFormValid.value
                ? () async {
                    if (_formKey.currentState!.validate() &&
                        controller.collectedWasteTypes.isNotEmpty) {
                      bool success = await controller.uploadNGOData();
                      if (success) {
                        Get.snackbar(
                          'Success',
                          'NGO details uploaded successfully',
                          snackPosition: SnackPosition.TOP,
                          backgroundColor: Colors.green,
                          colorText: Colors.white,
                        );
                        controller.clearForm();
                        _formKey.currentState!.reset();
                      }
                    }
                  }
                : null,
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.black,
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              elevation: 0,
            ),
            child: Text(
              'Upload NGO Details',
              style: GoogleFonts.poppins(
                fontWeight: FontWeight.bold,
                fontSize: 16,
                color: Colors.white,
              ),
            ),
          ),
        ));
  }
}
