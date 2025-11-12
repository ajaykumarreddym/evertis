// Flutter imports
// Package imports
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';

// Project imports
import 'controllers/login_controller.dart';
import 'firebase_options.dart';
import 'screens/chat_screen.dart';
import 'screens/edit_profile_screen.dart';
import 'screens/home_screen.dart';
import 'screens/login_screen.dart';
import 'screens/otp_screen.dart';
import 'screens/profile_screen.dart';
import 'screens/recycle_centers_screen.dart';
import 'screens/splash_screen.dart';
import 'screens/sustainable_cooking_screen.dart';
import 'screens/user_info_screen.dart';

/// Entry point of the Evertis application.
///
/// Initializes Firebase and runs the app.
/// Entry point of the Evertis application.
///
/// Initializes Firebase and runs the app.
void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(const EvertiseApp());
}

/// Root widget of the Evertis application.
///
/// Configures the app theme, routes, and global dependencies.
class EvertiseApp extends StatelessWidget {
  const EvertiseApp({super.key});

  @override
  Widget build(BuildContext context) {
    // Initialize the LoginController globally
    Get.put(LoginController());

    return GetMaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Evertis',
      theme: ThemeData(
        primarySwatch: Colors.green,
        fontFamily: 'Poppins',
        textTheme: GoogleFonts.poppinsTextTheme(),
      ),
      initialRoute: '/',
      getPages: _buildRoutes(),
    );
  }

  /// Builds and returns the list of application routes.
  List<GetPage> _buildRoutes() {
    return [
      GetPage(
        name: '/',
        page: () => SplashScreen(),
      ),
      GetPage(
        name: '/login',
        page: () => LoginScreen(),
      ),
      GetPage(
        name: '/otp',
        page: () => OtpScreen(),
      ),
      GetPage(
        name: '/userinfo',
        page: () => UserInfoScreen(),
      ),
      GetPage(
        name: '/home',
        page: () => HomeScreen(),
      ),
      GetPage(
        name: '/profile',
        page: () => ProfileScreen(),
      ),
      GetPage(
        name: '/recycle_centers',
        page: () => RecycleCentersScreen(),
      ),
      GetPage(
        name: '/chatbot',
        page: () => const ChatScreen(),
      ),
      GetPage(
        name: '/sustainable_cooking',
        page: () => const SustainableCookingPage(),
      ),
      GetPage(
        name: '/edit-profile',
        page: () => EditProfileScreen(),
      ),
    ];
  }
}
