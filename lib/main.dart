import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'config/supabase_config.dart';
import 'screens/phone_login_screen.dart';
import 'screens/email_login_screen.dart';
import 'screens/home_screen.dart';
import 'screens/splash_screen.dart';
import 'screens/permission_request_screen.dart';
import 'services/auth_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Supabase
  await Supabase.initialize(
    url: SupabaseConfig.supabaseUrl,
    anonKey: SupabaseConfig.supabaseAnonKey,
  );

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'SafePath Mobile',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        useMaterial3: true,
      ),
      home: const AuthWrapper(),
      routes: {
        '/phone-login': (context) => const PhoneLoginScreen(),
        '/email-login': (context) => const EmailLoginScreen(),
        '/home': (context) => const HomeScreen(),
      },
    );
  }
}

class AuthWrapper extends StatefulWidget {
  const AuthWrapper({super.key});

  @override
  State<AuthWrapper> createState() => _AuthWrapperState();
}

class _AuthWrapperState extends State<AuthWrapper> {
  bool _permissionChecked = false;

  @override
  void initState() {
    super.initState();
    _checkPermission();
  }

  Future<void> _checkPermission() async {
    // Check if permission was already handled
    final prefs = await SharedPreferences.getInstance();
    final hasAsked = prefs.getBool('location_permission_asked') ?? false;
    
    setState(() {
      _permissionChecked = hasAsked;
    });
  }

  Future<void> _onPermissionHandled() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('location_permission_asked', true);
    
    setState(() {
      _permissionChecked = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (!_permissionChecked) {
      return PermissionRequestScreen(
        onPermissionGranted: _onPermissionHandled,
      );
    }

    final authService = AuthService();

    return StreamBuilder<AuthState>(
      stream: authService.authStateChanges,
      builder: (context, snapshot) {
        // Show splash screen while loading
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const SplashScreen();
        }

        if (snapshot.hasData) {
          final session = snapshot.data?.session;
          if (session != null) {
            return const HomeScreen();
          }
        }
        return const PhoneLoginScreen();
      },
    );
  }
}
