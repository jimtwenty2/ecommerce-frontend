import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/cart_controller.dart';

class CheckoutScreen extends StatelessWidget {
  final CartController cartController = Get.find();

  CheckoutScreen({super.key});

  final TextEditingController addressController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Checkout")),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            TextField(
              controller: addressController,
              decoration: const InputDecoration(
                labelText: "Shipping Address",
              ),
            ),
            const SizedBox(height: 20),

            Obx(() => Text(
                  "Total: \$${cartController.totalPrice()}",
                  style: const TextStyle(fontSize: 22),
                )),

            const SizedBox(height: 30),

            ElevatedButton(
              onPressed: () {
                // later connect to PayPal
                Get.snackbar("Order", "Payment successful");
                cartController.clearCart();
                Get.offAllNamed("/products");
              },
              child: const Text("Pay with PayPal"),
            )
          ],
        ),
      ),
    );
  }
}