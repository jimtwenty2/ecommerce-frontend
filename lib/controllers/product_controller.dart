import 'package:get/get.dart';
import '../models/product_model.dart';
import '../services/api_service.dart';

class ProductController extends GetxController {
  var products = <Product>[].obs;
  var isLoading = false.obs;

  void fetchProducts() async {
    isLoading.value = true;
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