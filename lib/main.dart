import 'screens/farmer/farmer_orders_screen.dart';
import 'providers/product_provider.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'screens/customer/profile_screen.dart';
import 'screens/farmer/farmer_profile_screen.dart';
import 'screens/farmer/farmer_setup_screen.dart';
import 'providers/auth_provider.dart';
import 'providers/cart_provider.dart';
import 'providers/farmer_product_provider.dart';
import 'screens/auth/forgot_password_screen.dart';
import 'theme/app_theme.dart';

import 'screens/auth/splash_screen.dart';
import 'screens/auth/login_screen.dart';
import 'screens/auth/signup_screen.dart';

import 'screens/customer/home_screen.dart';
import 'screens/customer/product_detail_screen.dart';
import 'screens/customer/vendor_profile_screen.dart';
import 'screens/customer/search_filter_screen.dart';
import 'screens/customer/cart_screen.dart';
import 'screens/customer/checkout_screen.dart';
import 'screens/customer/orders_screen.dart';
import 'screens/farmer/farmer_home_screen.dart';
import 'screens/farmer/add_product_screen.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  await Supabase.initialize(
    url: 'https://xwtrybgixkifvhfzbxby.supabase.co',
    anonKey: 'sb_publishable_J6GmuR_inugLasYMorQPEA_mGPKi8zk',
  );

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => CartProvider()),
        ChangeNotifierProvider(create: (_) => FarmerProductProvider()),
        ChangeNotifierProvider(create: (_) => ProductProvider()),
      ],
      child: const FreshRouteApp(),
    ),
  );
}
class FreshRouteApp extends StatelessWidget {
  const FreshRouteApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'FreshRoute',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      initialRoute: '/',
      routes: {
        '/': (context) => const SplashScreen(),
        '/login': (context) => const LoginScreen(),
        '/signup': (context) => const SignupScreen(),
        '/home': (context) => const HomeScreen(),
        '/search': (context) => const SearchFilterScreen(),
        '/cart': (context) => const CartScreen(),
        '/checkout': (context) => const CheckoutScreen(),
        '/product-detail': (context) => const ProductDetailScreen(),
        '/vendor-profile': (context) => const VendorProfileScreen(),
        '/profile': (context) => const ProfileScreen(),
        '/farmer-home': (context) => const FarmerHomeScreen(),
        '/add-product': (context) => const AddProductScreen(),
        '/farmer-profile': (context) => const FarmerProfileScreen(),
        '/farmer-setup': (context) => const FarmerSetupScreen(),
        '/farmer-orders': (context) => const FarmerOrdersScreen(),
        '/orders': (context) => const OrdersScreen(),
        '/forgot-password': (context) => const ForgotPasswordScreen(),
      },
    );
  }
}