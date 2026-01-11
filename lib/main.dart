import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:food_ninja/screens/debug/auth_debug_screen.dart';
import 'package:provider/provider.dart';
import 'package:firebase_core/firebase_core.dart';
import 'core/services/supabase_service.dart';
import 'core/services/storage_service.dart';
import 'core/theme/app_theme.dart';
import 'providers/auth_provider.dart';
import 'providers/cart_provider.dart';
import 'providers/restaurant_provider.dart';
import 'providers/order_provider.dart';
import 'providers/theme_provider.dart';
import 'screens/auth/login_screen.dart';
import 'screens/auth/signup_screen.dart';
import 'screens/auth/forgot_password_screen.dart';
import 'screens/home/home_screen.dart';
import 'screens/restaurant/restaurant_screen.dart';
import 'screens/menu/menu_item_detail_screen.dart';
import 'screens/cart/cart_screen.dart';
import 'screens/address/address_select_screen.dart';
import 'screens/address/address_add_screen.dart';
import 'screens/address/address_list_screen.dart';
import 'screens/checkout/checkout_screen.dart';
import 'screens/checkout/order_success_screen.dart';
import 'screens/orders/orders_screen.dart';
import 'screens/orders/order_detail_screen.dart';
import 'screens/profile/profile_screen.dart';
import 'models/restaurant_model.dart';
import 'models/menu_item_model.dart';
import 'models/order_model.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Set preferred orientations
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  // Initialize Firebase
  try {
    await Firebase.initializeApp();
    if (kDebugMode) {
      print('✅ Firebase initialized successfully!');
    }
  } catch (e) {
    if (kDebugMode) {
      print('❌ Firebase initialization error: $e');
    }
  }

  // Initialize Storage
  await StorageService.initialize();
  if (kDebugMode) {
    print('✅ Storage initialized');
  }

  // Initialize Supabase
  try {
    await SupabaseService.initialize(
      url: 'https://evjoewwkwwvuiowvvutr.supabase.co',
      anonKey:
          'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6ImV2am9ld3drd3d2dWlvd3Z2dXRyIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NjgxMTEyODEsImV4cCI6MjA4MzY4NzI4MX0.-hJ5Y0vGSGLNmlCJfzNDnrZ2bWWt3aTwVGxEYDRySags',
    );
    if (kDebugMode) {
      print('✅ Supabase initialized');
    }
  } catch (e) {
    if (kDebugMode) {
      print('❌ Supabase initialization error:  $e');
    }
  }

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => ThemeProvider()),
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => CartProvider()),
        ChangeNotifierProvider(create: (_) => RestaurantProvider()),
        ChangeNotifierProvider(create: (_) => OrderProvider()),
        ChangeNotifierProvider<ChangeNotifier>(
          create: (_) => AddressProvider() as ChangeNotifier,
        ),
      ],
      child: Consumer<ThemeProvider>(
        builder: (context, themeProvider, _) {
          return MaterialApp(
            title: 'Food Ninja',
            debugShowCheckedModeBanner: false,
            theme: AppTheme.lightTheme(),
            darkTheme: AppTheme.darkTheme(),
            themeMode: themeProvider.themeMode,
            initialRoute: '/splash',
            onGenerateRoute: _onGenerateRoute,
          );
        },
      ),
    );
  }

  Route<dynamic>? _onGenerateRoute(RouteSettings settings) {
    switch (settings.name) {
      case '/splash':
        return MaterialPageRoute(
          builder: (_) => const SplashScreen(),
        );
      case '/login':
        return MaterialPageRoute(
          builder: (_) => const LoginScreen(),
        );
      case '/signup':
        return MaterialPageRoute(
          builder: (_) => const SignupScreen(),
        );
      case '/forgot-password':
        return MaterialPageRoute(
          builder: (_) => const ForgotPasswordScreen(),
        );
      case '/home':
        return MaterialPageRoute(
          builder: (_) => const HomeScreen(),
        );
      case '/restaurant':
        final restaurant = settings.arguments as RestaurantModel;
        return MaterialPageRoute(
          builder: (_) => RestaurantScreen(restaurant: restaurant),
        );
      case '/menu-item':
        final menuItem = settings.arguments as MenuItemModel;
        return MaterialPageRoute(
          builder: (_) => MenuItemDetailScreen(menuItem: menuItem),
        );
      case '/cart':
        return MaterialPageRoute(
          builder: (_) => const CartScreen(),
        );
      case '/address-select':
        return MaterialPageRoute(
          builder: (_) => const AddressSelectScreen(),
        );
      case '/address-add':
        return MaterialPageRoute(
          builder: (_) => const AddressAddScreen(),
        );
      case '/address-list':
        return MaterialPageRoute(
          builder: (_) => const AddressListScreen(),
        );
      case '/checkout':
        return MaterialPageRoute(
          builder: (_) => const CheckoutScreen(),
        );
      case '/order-success':
        final orderId = settings.arguments as String;
        return MaterialPageRoute(
          builder: (_) => OrderSuccessScreen(orderId: orderId),
        );
      case '/orders':
        return MaterialPageRoute(
          builder: (_) => const OrdersScreen(),
        );
      case '/order-detail':
        final order = settings.arguments as OrderModel;
        return MaterialPageRoute(
          builder: (_) => OrderDetailScreen(order: order),
        );
      case '/profile':
        return MaterialPageRoute(
          builder: (_) => const ProfileScreen(),
        );
      case '/auth-debug':
        return MaterialPageRoute(
          builder: (_) => const AuthDebugScreen(),
        );
      default:
        return null;
    }
  }
}

// Splash Screen
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _navigateToHome();
  }

  Future<void> _navigateToHome() async {
    await Future.delayed(const Duration(seconds: 2));

    if (!mounted) return;

    final authProvider = context.read<AuthProvider>();

    if (authProvider.isAuthenticated) {
      Navigator.of(context).pushReplacementNamed('/home');
    } else {
      Navigator.of(context).pushReplacementNamed('/login');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Add your app logo here
            Text(
              'Food Ninja',
              style: Theme.of(context).textTheme.displayLarge?.copyWith(
                    color: Theme.of(context).primaryColor,
                  ),
            ),
            const SizedBox(height: 24),
            const CircularProgressIndicator(),
          ],
        ),
      ),
    );
  }
}
