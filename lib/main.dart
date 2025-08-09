import 'package:flutter/material.dart';
import 'package:quickpass/theme.dart';
import 'package:quickpass/screens/onboarding_screen.dart';
import 'package:quickpass/screens/login_screen.dart';
import 'package:quickpass/screens/home_screen.dart';
import 'package:quickpass/screens/merchant_home_screen.dart';
import 'package:quickpass/services/storage_service.dart';
import 'package:quickpass/services/payment_service.dart';
import 'package:quickpass/models/user.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize payment services
  await PaymentService.initialize();
  
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'QuickPass',
      debugShowCheckedModeBanner: false,
      theme: lightTheme,
      darkTheme: darkTheme,
      themeMode: ThemeMode.system,
      home: const AuthWrapper(),
    );
  }
}

class AuthWrapper extends StatefulWidget {
  const AuthWrapper({super.key});

  @override
  State<AuthWrapper> createState() => _AuthWrapperState();
}

class _AuthWrapperState extends State<AuthWrapper> {
  bool _isLoading = true;
  bool _isLoggedIn = false;
  bool _onboardingCompleted = false;
  User? _currentUser;

  @override
  void initState() {
    super.initState();
    _checkAuthStatus();
  }

  Future<void> _checkAuthStatus() async {
    final isLoggedIn = await StorageService.isUserLoggedIn();
    final onboardingCompleted = await StorageService.isOnboardingCompleted();
    final user = await StorageService.getUser();
    
    setState(() {
      _isLoggedIn = isLoggedIn;
      _onboardingCompleted = onboardingCompleted;
      _currentUser = user;
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        body: Center(
          child: CircularProgressIndicator(),
        ),
      );
    }
    
    if (!_onboardingCompleted) {
      return const OnboardingScreen();
    }
    
    if (!_isLoggedIn) {
      return const LoginScreen();
    }
    
    if (_currentUser?.userType == UserType.merchant) {
      return const MerchantHomeScreen();
    }
    
    return const HomeScreen();
  }
}
