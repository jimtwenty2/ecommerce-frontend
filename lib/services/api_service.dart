import 'package:dio/dio.dart';

class ApiService {
  static Dio dio = Dio(BaseOptions(baseUrl: "http://10.0.2.2:5000/api"));

  static Future login(email, password) async {
    var response = await dio.post(
      "/auth/login",
      data: {"email": email, "password": password},
    );

    return response.data;
  }

  static Future getProducts() async {
    var response = await dio.get("/products");

    return response.data;
  }

  static Future createPaypalOrder(double amount) async {
    var response = await dio.post(
      "/orders/create-paypal-order",
      data: {"total": amount},
    );

    return response.data;
  }

  static Future capturePaypalOrder({
    required String orderID,
    required String userId,
    required List<dynamic> products,
    required double total,
    Map<String, dynamic>? shippingInfo,
  }) async {
    try {
      

      // Validate data before sending
      if (userId.isEmpty) {
        throw Exception("userId cannot be empty");
      }
      if (products.isEmpty) {
        throw Exception("products list cannot be empty");
      }
      if (total <= 0) {
        throw Exception("total must be greater than 0");
      }

      // Build request data
      final Map<String, dynamic> requestData = {
        "orderID": orderID,
        "userId": userId,
        "products": products
            .map(
              (p) => {
                "productId": p["productId"],
                "quantity": p["quantity"],
                "price": p["price"],
              },
            )
            .toList(),
        "total": total,
        "shippingInfo": shippingInfo ?? {},
      };

      

      var response = await dio.post(
        "/orders/capture-paypal-order",
        data: requestData,
      );

      if (response.data["success"] != true) {
        throw Exception(
          response.data["message"] ?? "Backend returned success: false",
        );
      }

      return response.data;
    } on DioError catch (dioError) {

      if (dioError.response?.data != null) {
        print("   Response data: ${dioError.response?.data}");
        final errorMsg =
            dioError.response?.data["message"] ??
            dioError.response?.data["error"] ??
            dioError.message;
        throw Exception("Server error: $errorMsg");
      }

      throw Exception("Network error: ${dioError.message}");
    } catch (e) {
      
      throw Exception("Error: $e");
    }
  }
}
