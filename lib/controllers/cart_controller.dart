import 'package:get/get.dart';
import '../models/product_model.dart';

class CartController extends GetxController {
  var cartItems = <Product>[].obs;

  void addToCart(Product product) {
    cartItems.add(product);
    Get.snackbar("Cart", "${product.name} added");
  }

  void removeFromCart(Product product) {
    cartItems.remove(product);
    Get.snackbar("Cart", "${product.name} removed");
  }

  void clearCart() {
    cartItems.clear();
  }

  double totalPrice() {
    return cartItems.fold(0, (sum, item) => sum + item.price);
  }
}