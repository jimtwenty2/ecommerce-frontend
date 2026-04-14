import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../services/api_service.dart';

class User {
  final String id;
  final String name;
  final String email;

  User({required this.id, required this.name, required this.email});
}

class AuthController extends GetxController {
  // Reactive user and token
  var user = Rxn<User>();
  var token = "".obs;
  var isLoggedIn = false.obs;

  // Login method
  Future<bool> login(String email, String password) async {
    try {
      final data = await ApiService.login(email, password);

      token.value = data['token'];

      // Save user info
      user.value = User(
        id: data['user']['_id'],
        name: data['user']['name'],
        email: data['user']['email'],
      );

      isLoggedIn.value = true;
      return true;
    } catch (e) {
      Get.snackbar("Error", "Login failed: $e");
      return false;
    }
  }

  // Logout method - clears user and cart
  Future<void> logout() async {
    try {
      // Clear user data
      token.value = "";
      user.value = null;
      isLoggedIn.value = false;

      // Clear cart from cart controller if it exists
      try {
        final cartController = Get.find(tag: 'cartController');
        if (cartController != null) {
          cartController.clearCart();
        }
      } catch (e) {
        // Cart controller might not be available, that's okay
        print("Note: Cart controller not found during logout");
      }

      // Navigate to login
      Get.offAllNamed("/login");

      // Show success message
      await Future.delayed(Duration(milliseconds: 300));
      Get.snackbar(
        "Logged Out",
        "You have been successfully logged out",
        backgroundColor: Color(0xFF4CAF50),
        colorText: Colors.white,
        duration: Duration(seconds: 2),
      );
    } catch (e) {
      print("Logout error: $e");
      Get.snackbar("Error", "Logout failed: $e");
    }
  }
}
