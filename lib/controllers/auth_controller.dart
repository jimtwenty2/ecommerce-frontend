import 'package:get/get.dart';
import '../services/api_service.dart';

class User {
  final String id;
  final String name;
  final String email;

  User({
    required this.id,
    required this.name,
    required this.email,
  });
}

class AuthController extends GetxController {
  // Reactive user and token
  var user = Rxn<User>();
  var token = "".obs;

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

      return true;
    } catch (e) {
      Get.snackbar("Error", "Login failed");
      return false;
    }
  }

  // Logout method
  void logout() {
    token.value = "";
    user.value = null;
    Get.snackbar("Logout", "You have been logged out");
  }
}