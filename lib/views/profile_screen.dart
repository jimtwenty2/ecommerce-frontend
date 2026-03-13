import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/auth_controller.dart';

class ProfileScreen extends StatelessWidget {
  final AuthController authController = Get.find();

  ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final user = authController.user.value;

    return Scaffold(
      appBar: AppBar(title: const Text("Profile")),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            const CircleAvatar(
              radius: 40,
              child: Icon(Icons.person, size: 40),
            ),
            const SizedBox(height: 20),

            Text(
              user?.name ?? "",
              style: const TextStyle(fontSize: 22),
            ),

            const SizedBox(height: 10),

            Text(user?.email ?? ""),

            const SizedBox(height: 30),

            ElevatedButton(
              onPressed: () {
                authController.logout();
                Get.offAllNamed("/login");
              },
              child: const Text("Logout"),
            )
          ],
        ),
      ),
    );
  }
}