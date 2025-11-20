import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:firebase_core/firebase_core.dart';
import 'pages/login_page.dart';
import 'pages/register_page.dart';
import 'pages/admin_register_page.dart';
import 'pages/forgot_password_page.dart';
import 'pages/admin_home_page.dart';
import 'pages/user_home_page.dart';
import 'pages/admin_orders_page.dart';
import 'pages/user_orders_page.dart';
import 'pages/user_profile_page.dart';
import 'pages/cart_page.dart';
import 'pages/notification_settings_page.dart';
import 'models/user.dart';
import 'providers/theme_provider.dart';
import 'services/notification_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Firebase (optional - will work without real Firebase for demo)
  try {
    await Firebase.initializeApp();
  } catch (e) {
    // Firebase initialization failed - continue without Firebase
    print('Firebase initialization failed: $e');
  }

  // Initialize notifications
  await NotificationService().initialize();

  runApp(
    ChangeNotifierProvider(
      create: (context) => ThemeProvider(),
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<ThemeProvider>(
      builder: (context, themeProvider, child) {
        return MaterialApp(
          debugShowCheckedModeBanner: false,
          title: 'E-Telur App',
          theme: ThemeData(
            useMaterial3: true,
            colorSchemeSeed: const Color(0xFFFFD700), // Egg yolk yellow
            scaffoldBackgroundColor: const Color(0xFFFFFBF7), // Egg white cream
            secondaryHeaderColor: const Color(0xFFFFF8DC), // Cream color
          ),
          darkTheme: ThemeData(
            useMaterial3: true,
            colorSchemeSeed: const Color(0xFFFFD700),
            brightness: Brightness.dark,
            scaffoldBackgroundColor: const Color(0xFF121212),
          ),
          themeMode: themeProvider.themeMode,
          // Halaman awal aplikasi
          initialRoute: '/login',
          routes: {
            '/login': (context) => const LoginPage(),
            '/register': (context) => const RegisterPage(),
            '/admin_register': (context) => const AdminRegisterPage(),
            '/forgot': (context) => const ForgotPasswordPage(),
            '/admin_home': (context) => const AdminHomePage(),
            '/user_home': (context) => UserHomePage(user: ModalRoute.of(context)!.settings.arguments as User),
            '/cart': (context) => CartPage(user: ModalRoute.of(context)!.settings.arguments as User),
            '/admin_orders': (context) => const AdminOrdersPage(),
            '/user_orders': (context) => UserOrdersPage(user: ModalRoute.of(context)!.settings.arguments as User),
            '/user_profile': (context) => UserProfilePage(user: ModalRoute.of(context)!.settings.arguments as User),
            '/notification_settings': (context) => NotificationSettingsPage(),
          },
        );
      },
    );
  }
}
