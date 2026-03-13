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
}
