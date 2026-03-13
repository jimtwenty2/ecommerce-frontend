import 'package:get/get.dart';
import '../models/product_model.dart';
import '../services/api_service.dart';

class ProductController extends GetxController {
  // Reactive list of products
  var products = <Product>[].obs;

  // Reactive loading flag
  var isLoading = false.obs; // <-- make sure you keep .obs

  // Fetch products from API
  void fetchProducts() async {
    isLoading.value = true; // <-- use .value
    try {
      final response = await ApiService.getProducts();
      products.value =
          response.map<Product>((json) => Product.fromJson(json)).toList();
    } catch (e) {
      Get.snackbar("Error", "Failed to load products");
    } finally {
      isLoading.value = false;
    }
  }
}