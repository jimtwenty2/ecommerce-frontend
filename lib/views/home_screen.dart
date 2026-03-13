import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/product_controller.dart';

class HomeScreen extends StatelessWidget {
  final controller = Get.put(ProductController());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Shop")),

      body: Obx(
        () => GridView.builder(
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
          ),

          itemCount: controller.products.length,

          itemBuilder: (context, index) {
            var product = controller.products[index];

            return Card(
              child: Column(
                children: [
                  Image.network(product.image.toString()),

                  Text(product.name),

                  Text("\$${product.price}"),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
