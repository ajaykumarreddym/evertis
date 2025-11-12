import 'package:carousel_slider/carousel_slider.dart';
import 'package:evertis/controllers/login_controller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';

import '../controllers/home_controller.dart';

class HomeScreen extends StatelessWidget {
  final HomeController homeController = Get.put(HomeController());
  final LoginController loginController = Get.find<LoginController>();

  HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.green.shade50,
      appBar: _buildAppBar(),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildGreeting(),
                Expanded(
                  child: SingleChildScrollView(
                    child: Column(
                      children: [
                        _buildCarouselBanner(),
                        _buildFeatureGrid(constraints),
                      ],
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
      bottomNavigationBar: _buildBottomNavigationBar(),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      backgroundColor: Colors.green.shade100,
      elevation: 0,
      toolbarHeight: 70.0,
      leading: Padding(
        padding: const EdgeInsets.all(8.0),
        child: _buildProfileAvatar(),
      ),
      title: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: Image.asset(
              'assets/evertis_logo_green.png',
              width: 40,
              height: 40,
            ),
          ),
          const SizedBox(width: 8),
          Text(
            'Evertis',
            style: GoogleFonts.poppins(
              color: Colors.green.shade800,
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProfileAvatar() {
    return Container(
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(
          color: Colors.green.shade900,
          width: 2.0,
        ),
      ),
      child: Obx(() {
        final profilePic =
            homeController.userCollections['profile_pic'] as String? ?? '';
        final username =
            homeController.userCollections['username'] as String? ?? '';
        return CircleAvatar(
          radius: 24,
          backgroundColor: Colors.green.shade200,
          backgroundImage:
              profilePic.isNotEmpty ? NetworkImage(profilePic) : null,
          child: profilePic.isEmpty
              ? Text(
                  username.isNotEmpty ? username[0].toUpperCase() : '',
                  style: TextStyle(
                    fontSize: 20,
                    color: Colors.green.shade800,
                    fontWeight: FontWeight.bold,
                  ),
                )
              : null,
        );
      }),
    );
  }

  Widget _buildGreeting() {
    String getGreeting() {
      var hour = DateTime.now().hour;
      if (hour < 12) {
        return 'Good morning  🌤️';
      } else if (hour < 17) {
        return 'Good afternoon 🌞 ';
      } else {
        return 'Good evening 🌜 ';
      }
    }

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 0),
      child: Obx(() {
        final username =
            homeController.userCollections['username'] as String? ?? 'User';
        return RichText(
          text: TextSpan(
            style: GoogleFonts.poppins(
              fontSize: 25,
              fontWeight: FontWeight.w600,
              color: Colors.black,
            ),
            children: [
              TextSpan(
                text: '${getGreeting()}, ',
                style: const TextStyle(
                  color: Colors.black,
                  fontSize: 20,
                  fontWeight: FontWeight.w400,
                ),
              ),
              TextSpan(
                text: '$username 🤝 ',
              ),
            ],
          ),
        );
      }),
    );
  }

  Widget _buildCarouselBanner() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 16.0),
      child: CarouselSlider(
        options: CarouselOptions(
          height: 180.0,
          autoPlay: true,
          enlargeCenterPage: true,
          viewportFraction: 0.9,
          aspectRatio: 2.0,
          initialPage: 0,
        ),
        items: homeController.carouselItems.map((item) {
          return Builder(
            builder: (BuildContext context) {
              return Container(
                width: MediaQuery.of(context).size.width,
                margin: const EdgeInsets.symmetric(horizontal: 5.0),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(15),
                  image: DecorationImage(
                    image: AssetImage(item),
                    fit: BoxFit.cover,
                  ),
                ),
              );
            },
          );
        }).toList(),
      ),
    );
  }

  Widget _buildFeatureGrid(BoxConstraints constraints) {
    return Padding(
      padding: const EdgeInsets.all(20.0),
      child: GridView.count(
        crossAxisCount: constraints.maxWidth > 500 ? 3 : 2,
        mainAxisSpacing: 16,
        crossAxisSpacing: 16,
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        children: [
          _buildFeatureCard(
            icon: Icons.local_dining,
            label: 'Sustainable Cooking',
            onTap: homeController.navigateToSustainableCooking,
          ),
          _buildFeatureCard(
            icon: Icons.recycling,
            label: 'Recycle Material',
            onTap: homeController.navigateToRecycleDetails,
          ),
          _buildFeatureCard(
            imagePath: 'assets/everton_chatbot_logo.png',
            label: 'Everton Chatbot',
            onTap: homeController.navigateToChatbot,
          ),
          _buildFeatureCard(
            icon: Icons.map,
            label: 'Recycle Centers',
            onTap: homeController.navigateToRecycleCenters,
          ),
        ],
      ),
    );
  }

  Widget _buildFeatureCard({
    IconData? icon,
    String? imagePath,
    required String label,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Card(
        elevation: 4,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
        ),
        color: Colors.white,
        child: Container(
          padding: const EdgeInsets.all(10),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (icon != null)
                Icon(icon, size: 48, color: Colors.green.shade900)
              else if (imagePath != null)
                ClipRRect(
                  borderRadius: BorderRadius.circular(
                      10), // Set the corner radius for the image
                  child: Image.asset(
                    imagePath,
                    width: 48,
                    height: 48,
                    fit: BoxFit.cover,
                  ),
                ),
              const SizedBox(height: 10),
              Text(
                label,
                textAlign: TextAlign.center,
                style: GoogleFonts.poppins(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.black,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBottomNavigationBar() {
    return BottomNavigationBar(
      selectedItemColor: Colors.green.shade900,
      unselectedItemColor: Colors.grey,
      backgroundColor: Colors.white,
      items: const [
        BottomNavigationBarItem(
          icon: Icon(Icons.home),
          label: 'Home',
        ),
        BottomNavigationBarItem(
          icon: ImageIcon(AssetImage('assets/account_circle_logo.png')),
          label: 'Account',
        ),
      ],
      onTap: (index) {
        if (index == 0) {
          Get.toNamed('/home');
        } else if (index == 1) {
          homeController.navigateToProfile();
        }
      },
    );
  }
}
