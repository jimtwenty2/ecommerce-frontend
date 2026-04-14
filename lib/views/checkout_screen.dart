import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_paypal_payment/flutter_paypal_payment.dart';
import '../controllers/auth_controller.dart';
import '../controllers/cart_controller.dart';
import '../services/api_service.dart';

class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({super.key});

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  final CartController cartController = Get.find();
  final AuthController authController = Get.find();

  final TextEditingController addressController = TextEditingController();
  final TextEditingController phoneController = TextEditingController();
  final TextEditingController nameController = TextEditingController();

  @override
  void dispose() {
    addressController.dispose();
    phoneController.dispose();
    nameController.dispose();
    super.dispose();
  }

  // Helper to format cart items for PayPal UI description
  List<Map<String, dynamic>> _getPaypalItems() {
    return cartController.cartItemList.map((item) {
      return {
        "name": item.product.name,
        "quantity": item.quantity.value,
        "price": item.product.price.toStringAsFixed(2),
        "currency": "USD",
      };
    }).toList();
  }

  // Format products for your MongoDB/Node.js backend
  List<Map<String, dynamic>> _getProductsForBackend() {
    return cartController.cartItemList.map((item) {
      return {
        "productId": item.product.id,
        "quantity": item.quantity.value,
        "price": item.product.price,
      };
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F7FF),
      appBar: AppBar(
        title: const Text('Checkout'),
        elevation: 0,
        backgroundColor: const Color(0xFFF4F7FF),
        foregroundColor: const Color(0xFF1D2033),
        centerTitle: false,
      ),
      body: Obx(() {
        if (cartController.cartItemList.isEmpty) {
          return const Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.shopping_cart_outlined,
                  size: 80,
                  color: Colors.grey,
                ),
                SizedBox(height: 16),
                Text(
                  'Your cart is empty',
                  style: TextStyle(fontSize: 18, color: Colors.grey),
                ),
              ],
            ),
          );
        }

        return SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Order Summary Card
              _buildSectionCard(
                title: 'Order Summary',
                child: Column(
                  children: [
                    ...cartController.cartItemList.map(
                      (item) => _OrderItemTile(cartItem: item),
                    ),
                    const Divider(height: 24),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Total',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        Text(
                          '\$${cartController.totalPrice().toStringAsFixed(2)}',
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w800,
                            color: Color(0xFF5462FD),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              // Shipping Info Card
              _buildSectionCard(
                title: 'Shipping Information',
                child: Column(
                  children: [
                    _buildTextField(nameController, 'Full Name'),
                    const SizedBox(height: 16),
                    _buildTextField(
                      phoneController,
                      'Phone Number',
                      isPhone: true,
                    ),
                    const SizedBox(height: 16),
                    _buildTextField(
                      addressController,
                      'Shipping Address',
                      maxLines: 3,
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 32),

              // Payment Button
              SizedBox(
                height: 56,
                child: ElevatedButton(
                  onPressed: () => _startPaymentProcess(context),
                  style: ElevatedButton.styleFrom(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    backgroundColor: const Color(0xFF5462FD),
                    elevation: 0,
                  ),
                  child: const Text(
                    'Pay with PayPal',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 40),
            ],
          ),
        );
      }),
    );
  }

  Future<void> _startPaymentProcess(BuildContext context) async {
    // 1. Validation
    if (nameController.text.isEmpty ||
        phoneController.text.isEmpty ||
        addressController.text.isEmpty) {
      Get.snackbar(
        "Error",
        "Please fill in all shipping fields",
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
      return;
    }

    if (authController.user.value == null) {
      Get.snackbar(
        "Error",
        "You must be logged in to checkout",
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
      return;
    }

    try {
      final double totalAmount = cartController.totalPrice();

      // 2. Create Order on Node backend to get orderID
      final orderResponse = await ApiService.createPaypalOrder(totalAmount);
      final String orderID = orderResponse['orderID'];

      if (!mounted) return;

      // 3. Open PayPal View
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (BuildContext context) => PaypalCheckoutView(
            sandboxMode: true,
            clientId:
                "AfmxltCMbdf2DrTkYLkilB5D0KF2WyzJ3w0RD3pNWdXOhIFYDOgBcEcMA_iaw-6lIzCWePPwyeSn79bH",
            secretKey:
                "EJEaMltgt3bdXI1cyCbafLiGGSRN5bjcBQUklbEb_8m4h8UYdZ9vp_Uc_gY85jq9eICnbkZXNO3kMsas",
            transactions: [
              {
                "amount": {
                  "total": totalAmount.toStringAsFixed(2),
                  "currency": "USD",
                  "details": {
                    "subtotal": totalAmount.toStringAsFixed(2),
                    "shipping": '0',
                    "shipping_discount": 0,
                  },
                },
                "description": "Order for ${nameController.text}",
                "item_list": {
                  "items": _getPaypalItems(),
                  "shipping_address": {
                    "recipient_name": nameController.text,
                    "line1": addressController.text,
                    "city": "Default City",
                    "state": "Default State",
                    "postal_code": "00000",
                    "country_code": "US",
                    "phone": phoneController.text,
                  },
                },
              },
            ],
            note: "Contact us for any questions on your order.",
            onSuccess: (Map params) async {
              // 4. Payment completed by flutter_paypal_payment
              // Now save the order with payment info
              try {
                // Debug: log what we received from PayPal
                print("✅ PayPal Payment Success Params: $params");

                final userId = authController.user.value?.id ?? '';
                final products = _getProductsForBackend();
                final shippingInfo = {
                  "name": nameController.text,
                  "phone": phoneController.text,
                  "address": addressController.text,
                };

                // Log what we're about to send
                print("📊 DEBUG - About to save order:");
                print(
                  "   userId: $userId (${userId.isEmpty ? '❌ EMPTY' : '✓'})",
                );
                print("   products: ${products.length} items");
                print("   products JSON: ${products.toString()}");
                print("   total: $totalAmount");
                print("   shippingInfo: $shippingInfo");

                // Validate data before sending
                if (userId.isEmpty) {
                  throw Exception("User ID is empty - not logged in properly");
                }

                if (products.isEmpty) {
                  throw Exception("Cart is empty");
                }

                if (totalAmount <= 0) {
                  throw Exception("Invalid total amount");
                }

                // Extract payment info from flutter_paypal_payment response
                // This already has the transaction/payment data
                final paymentId =
                    params['paymentId'] ?? params['transactionId'] ?? orderID;

                print("   paymentId: $paymentId");

                if (paymentId.isEmpty) {
                  throw Exception("No payment ID received from PayPal");
                }

                // Call backend to save order
                // Pass paymentId from flutter_paypal_payment instead of trying to capture
                final response = await ApiService.capturePaypalOrder(
                  orderID: paymentId,
                  userId: userId,
                  products: products,
                  total: totalAmount,
                  shippingInfo: shippingInfo,
                );

                print("✅ Backend Response: $response");

                Get.snackbar(
                  "Success",
                  "Payment Successful!",
                  backgroundColor: Colors.green,
                  colorText: Colors.white,
                );
                cartController.clearCart();
                Get.offAllNamed("/home");
              } catch (e) {
                print("❌ Error saving order: $e");
                print("❌ Stack trace: ${e.toString()}");
                Get.snackbar(
                  "Error",
                  "Failed to save order: $e",
                  backgroundColor: Colors.red,
                  colorText: Colors.white,
                );
              }
            },
            onError: (error) => Get.snackbar(
              "PayPal Error",
              error.toString(),
              backgroundColor: Colors.red,
              colorText: Colors.white,
            ),
            onCancel: () => Get.snackbar(
              "Cancelled",
              "Payment was cancelled.",
              backgroundColor: Colors.orange,
              colorText: Colors.white,
            ),
          ),
        ),
      );
    } catch (e) {
      Get.snackbar(
        "Order Error",
        "Failed to initialize transaction: $e",
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    }
  }

  // --- UI Helper Components ---

  Widget _buildSectionCard({required String title, required Widget child}) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 16,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: Color(0xFF1D2033),
            ),
          ),
          const SizedBox(height: 16),
          child,
        ],
      ),
    );
  }

  Widget _buildTextField(
    TextEditingController controller,
    String label, {
    bool isPhone = false,
    int maxLines = 1,
  }) {
    return TextField(
      controller: controller,
      keyboardType: isPhone ? TextInputType.phone : TextInputType.text,
      maxLines: maxLines,
      decoration: InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(color: Color(0xFF8F95A1)),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFF5462FD)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFF5462FD), width: 2),
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 12,
        ),
      ),
    );
  }
}

class _OrderItemTile extends StatelessWidget {
  final dynamic cartItem; // Use your specific CartItem model type here
  const _OrderItemTile({required this.cartItem});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: Image.network(
              cartItem.product.image,
              width: 50,
              height: 50,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => Container(
                width: 50,
                height: 50,
                color: Colors.grey.shade200,
                child: const Icon(Icons.broken_image),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  cartItem.product.name,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  'Qty: ${cartItem.quantity.value}',
                  style: const TextStyle(
                    fontSize: 12,
                    color: Color(0xFF8F95A1),
                  ),
                ),
              ],
            ),
          ),
          Text(
            '\$${(cartItem.product.price * cartItem.quantity.value).toStringAsFixed(2)}',
            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }
}
