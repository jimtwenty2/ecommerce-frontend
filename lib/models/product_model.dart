import 'package:get/get.dart';

class Product {
  final String id;
  final String name;
  final String image; // URL
  final double price;
  final double rating;
  final int reviews;
  final String description;

  Product({
    required this.id,
    required this.name,
    required this.image,
    required this.price,
    required this.rating,
    required this.reviews,
    required this.description,
  });

  factory Product.fromJson(Map<String, dynamic> json) {
    return Product(
      id: json['_id'],
      name: json['name'],
      image: json['image'],
      price: (json['price'] as num).toDouble(),
      rating: json['rating'] != null ? (json['rating'] as num).toDouble() : 4.4,
      reviews: json['reviews'] != null ? (json['reviews'] as num).toInt() : 128,
      description:
          json['description']?.toString() ??
          'A premium product with high customer satisfaction and fast delivery.',
    );
  }
}

class CartItem {
  final Product product;
  RxInt quantity;

  CartItem({required this.product, int quantity = 1}) : quantity = quantity.obs;

  double get totalPrice => product.price * quantity.value;
}
