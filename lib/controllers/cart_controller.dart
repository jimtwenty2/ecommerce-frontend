import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../models/product_model.dart';

class CartController extends GetxController {
  var cartItemList = <CartItem>[].obs;

  @override
  void onInit() {
    super.onInit();
    cartItemList.clear(); // Ensure clean start
  }

  void addToCart(Product product, int quantity) {
    final existingItem = cartItemList.firstWhereOrNull(
      (item) => item.product.id == product.id,
    );
    if (existingItem != null) {
      existingItem.quantity.value += quantity;
    } else {
      cartItemList.add(CartItem(product: product, quantity: quantity));
    }
  }

  void removeFromCart(Product product) {
    final existingItem = cartItemList.firstWhereOrNull(
      (item) => item.product.id == product.id,
    );
    if (existingItem != null) {
      if (existingItem.quantity.value > 1) {
        existingItem.quantity.value--;
      } else {
        cartItemList.remove(existingItem);
        Get.snackbar(
          "Cart",
          "${product.name} removed",
          backgroundColor: Colors.red,
          colorText: Colors.white,
          snackPosition: SnackPosition.TOP,
        );
      }
    }
  }

  void clearCart() {
    cartItemList.clear();
  }

  double totalPrice() {
    return cartItemList.fold(0, (sum, item) => sum + item.totalPrice);
  }

  int totalItems() {
    return cartItemList.length;
  }
}
