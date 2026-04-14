import 'package:flutter/material.dart';
import 'package:get/get.dart';

// Screens
import 'views/home_screen.dart';
import 'views/product_detail.dart';
import 'views/cart_screen.dart';
import 'views/checkout_screen.dart';
import 'views/profile_screen.dart';
import 'views/login_screen.dart';

// Controllers
import 'controllers/auth_controller.dart';
import 'controllers/cart_controller.dart';
import 'controllers/product_controller.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize GetX controllers
  Get.put(AuthController());
  Get.put(ProductController());
  Get.put(CartController());

  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: 'Flutter E-Commerce',
      debugShowCheckedModeBanner: false,
      initialRoute: "/login", // Start with login screen
      getPages: [
        GetPage(name: "/login", page: () => LoginScreen()),
        GetPage(name: "/products", page: () => HomeScreen()),
        GetPage(name: "/product-detail", page: () => ProductDetailScreen()),
        GetPage(name: "/cart", page: () => CartScreen()),
        GetPage(name: "/checkout", page: () => CheckoutScreen()),
        GetPage(name: "/profile", page: () => ProfileScreen()),
      ],
    );
  }
}
