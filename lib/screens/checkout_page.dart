import 'dart:async';
import 'package:baby_shop/controllers/cart_controller.dart';
import 'package:baby_shop/screens/address.dart';
import 'package:baby_shop/screens/user_orders_screen.dart';
import 'package:baby_shop/services/address_services.dart';
import 'package:baby_shop/services/order_services.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/services.dart';

class CheckoutPage extends StatefulWidget {
  CheckoutPage({super.key});

  @override
  State<CheckoutPage> createState() => _CheckoutPageState();
}

class _CheckoutPageState extends State<CheckoutPage> {
  final AddressServices addressServices = AddressServices();

  String? selectedAddressId;

  final cartController = Get.find<CartController>();
  final orderService = OrderServices();

  int currentStep = 0;
  bool isProcessingPayment = false;

  String selectedPaymentMethod = "cod";

  final TextEditingController nameCtrl = TextEditingController();
  final TextEditingController phoneCtrl = TextEditingController();
  final TextEditingController addressCtrl = TextEditingController();

  @override
  Widget build(BuildContext context) {
    double total = cartController.cartList.fold(
      0,
      (sum, item) => sum + (item.price * item.qty),
    );

    double shippingCharges = 200;
    double tax = total * 0.10;
    double grandTotal = total + shippingCharges + tax;

    final cartItems = cartController.cartList.map((item) {
      return {
        "productId": item.id,
        "title": item.title,
        "price": item.price,
        "qty": item.qty,
        "image": item.imageUrl,
      };
    }).toList();

    return Scaffold(
      backgroundColor: Colors.green.shade50,
      appBar: AppBar(
        title: Text("Checkout"),
        backgroundColor: Colors.green,
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Obx(() {
          return SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (currentStep == 0) ...[
                  Text(
                    "Order Review",
                    style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                  ),
                  Divider(),
                  ListView.builder(
                    shrinkWrap: true,
                    physics: NeverScrollableScrollPhysics(),
                    itemCount: cartController.cartList.length,
                    itemBuilder: (context, index) {
                      var item = cartController.cartList[index];
                      return ListTile(
                        leading: CircleAvatar(
                          backgroundImage: NetworkImage(item.imageUrl),
                        ),
                        title: Text(item.title),
                        subtitle: Text("Qty: ${item.qty}"),
                        trailing: Text("Rs. ${item.price * item.qty}"),
                      );
                    },
                  ),
                  SizedBox(height: 10),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        "Subtotal",
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      Text(
                        "Rs. ${total.toStringAsFixed(2)}",
                        style: TextStyle(fontSize: 16),
                      ),
                    ],
                  ),
                  SizedBox(height: 6),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        "Shipping Charges",
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      Text(
                        "Rs. ${shippingCharges.toStringAsFixed(0)}",
                        style: TextStyle(fontSize: 16),
                      ),
                    ],
                  ),
                  SizedBox(height: 6),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        "Tax (10%)",
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      Text(
                        "Rs. ${tax.toStringAsFixed(2)}",
                        style: TextStyle(fontSize: 16),
                      ),
                    ],
                  ),
                  Divider(thickness: 1.5),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        "Total Bill",
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        "Rs. ${grandTotal.toStringAsFixed(2)}",
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: Colors.green,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 30),
                  Text(
                    "Payment Method",
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  Divider(),
                  RadioListTile<String>(
                    value: "cod",
                    groupValue: selectedPaymentMethod,
                    onChanged: (value) {
                      setState(() {
                        selectedPaymentMethod = value!;
                      });
                    },
                    title: Text("Cash on Delivery"),
                    subtitle: Text("Pay when order is delivered"),
                  ),
                  RadioListTile<String>(
                    value: "easypaisa",
                    groupValue: selectedPaymentMethod,
                    onChanged: (value) {
                      setState(() {
                        selectedPaymentMethod = value!;
                      });
                    },
                    title: Text("Easypaisa"),
                    subtitle: Text("Pay using Easypaisa wallet"),
                  ),
                  RadioListTile<String>(
                    value: "jazzcash",
                    groupValue: selectedPaymentMethod,
                    onChanged: (value) {
                      setState(() {
                        selectedPaymentMethod = value!;
                      });
                    },
                    title: Text("JazzCash"),
                    subtitle: Text("Pay using JazzCash wallet"),
                  ),
                  SizedBox(height: 20),
                  Text(
                    "Shipping Details",
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  Divider(),
                  TextField(
                    controller: nameCtrl,
                    decoration: InputDecoration(
                      labelText: "Full Name",
                      border: OutlineInputBorder(),
                    ),
                  ),
                  SizedBox(height: 10),
                  TextField(
                    controller: phoneCtrl,
                    keyboardType: TextInputType.phone,
                    inputFormatters: [
                      FilteringTextInputFormatter.digitsOnly,
                      LengthLimitingTextInputFormatter(11),
                    ],
                    decoration: InputDecoration(
                      labelText: "Phone Number",
                      hintText: "03XXXXXXXXX",
                      border: OutlineInputBorder(),
                    ),
                  ),

                  SizedBox(height: 10),
                  StreamBuilder<List<Map<String, dynamic>>>(
                    stream: addressServices.getUserAddresses(),
                    builder: (context, snapshot) {
                      if (snapshot.connectionState == ConnectionState.waiting) {
                        return const CircularProgressIndicator();
                      }

                      if (!snapshot.hasData || snapshot.data!.isEmpty) {
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              "No address found",
                              style: TextStyle(color: Colors.red),
                            ),
                            const SizedBox(height: 8),
                            ElevatedButton.icon(
                              onPressed: () {
                                Get.to(() => AddressScreen());
                              },
                              icon: const Icon(Icons.add_location),
                              label: const Text("Add Address"),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.green,
                              ),
                            ),
                          ],
                        );
                      }

                      final addresses = snapshot.data!;

                      return DropdownButtonFormField<String>(
                        decoration: const InputDecoration(
                          labelText: "Select Delivery Address",
                          border: OutlineInputBorder(),
                        ),
                        value: selectedAddressId,

                        // 🔥 DROPDOWN ITEMS
                        items: addresses.map((addr) {
                          return DropdownMenuItem<String>(
                            value: addr['id'],
                            child: Text(
                              "${addr['house']}, ${addr['street']}, ${addr['city']},${addr['state']}",
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(color: Colors.black),
                            )
                          );
                        }).toList(),

                        selectedItemBuilder: (context) {
                          return addresses.map((addr) {
                            return Text(
                              "${addr['house']}, ${addr['street']}, ${addr['city']},${addr['state']}",
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(color: Colors.black),
                            );
                          }).toList();
                        },

                        onChanged: (value) {
                          setState(() {
                            selectedAddressId = value;

                            final selected = addresses.firstWhere(
                              (a) => a['id'] == value,
                            );

                            addressCtrl.text =
                                "${selected['house']}, ${selected['street']}, "
                                "${selected['city']}, ${selected['state']}";
                          });
                        },
                      );
                    },
                  ),

                  SizedBox(height: 20),

                  ElevatedButton(
                    onPressed: () async {
                      if (nameCtrl.text.trim().isEmpty) {
                        Get.snackbar(
                          "Required",
                          "Full Name is required",
                          backgroundColor: Colors.red.shade100,
                        );
                        return;
                      }

                      if (phoneCtrl.text.trim().isEmpty) {
                        Get.snackbar(
                          "Required",
                          "Phone Number is required",
                          backgroundColor: Colors.red.shade100,
                        );
                        return;
                      }

                      if (phoneCtrl.text.length != 11) {
                        Get.snackbar(
                          "Invalid Phone Number",
                          "Phone number must be exactly 11 digits",
                          backgroundColor: Colors.red.shade100,
                        );
                        return;
                      }

                      if (selectedAddressId == null) {
                        Get.snackbar(
                          "Required",
                          "Please select delivery address",
                          backgroundColor: Colors.red.shade100,
                        );
                        return;
                      }

                      await orderService.placeOrder(
                        userId: FirebaseAuth.instance.currentUser!.uid,
                        items: cartItems,
                        subtotal: total,
                        shipping: shippingCharges,
                        tax: tax,
                        totalBill: grandTotal,
                        paymentMethod: selectedPaymentMethod,
                        name: nameCtrl.text,
                        phone: phoneCtrl.text,
                        address: addressCtrl.text,
                      );

                      cartController.cartList.clear();

                      setState(() => currentStep = 1);
                      _processPayment();
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green,
                      foregroundColor: Colors.white,
                      minimumSize: Size(double.infinity, 50),
                    ),
                    child: Text("Proceed to Payment"),
                  ),
                ],

                if (currentStep == 1) ...[
                  SizedBox(height: 50),
                  Center(
                    child: Column(
                      children: [
                        isProcessingPayment
                            ? Column(
                                children: [
                                  CircularProgressIndicator(
                                    color: Colors.green,
                                  ),
                                  SizedBox(height: 15),
                                  Text(
                                    "Processing Payment...",
                                    style: TextStyle(fontSize: 18),
                                  ),
                                ],
                              )
                            : Column(
                                children: [
                                  Icon(
                                    Icons.check_circle,
                                    color: Colors.green,
                                    size: 80,
                                  ),
                                  SizedBox(height: 10),
                                  Text(
                                    "Payment Successful!",
                                    style: TextStyle(
                                      fontSize: 22,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  SizedBox(height: 20),
                                  ElevatedButton(
                                    onPressed: () {
                                      setState(() => currentStep = 2);
                                    },
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: Colors.green,
                                      foregroundColor: Colors.white,
                                      minimumSize: Size(200, 48),
                                    ),
                                    child: Text("Continue"),
                                  ),
                                ],
                              ),
                      ],
                    ),
                  ),
                ],

                if (currentStep == 2) ...[
                  SizedBox(height: 50),
                  Center(
                    child: Column(
                      children: [
                        Icon(
                          Icons.check_circle,
                          color: Colors.green,
                          size: 100,
                        ),
                        SizedBox(height: 20),
                        Text(
                          "Your Order is Confirmed!",
                          style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        SizedBox(height: 10),
                        Text(
                          "Order ID: ${DateTime.now().millisecondsSinceEpoch}",
                          style: TextStyle(fontSize: 18, color: Colors.black54),
                        ),
                        SizedBox(height: 20),
                        Text(
                          "Thank you for shopping with us!",
                          style: TextStyle(fontSize: 16),
                        ),
                        SizedBox(height: 30),
                        ElevatedButton(
                          onPressed: () {
                            Get.to(UserOrdersScreen());
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.green,
                            foregroundColor: Colors.white,
                            minimumSize: Size(double.infinity, 50),
                          ),
                          child: Text("View Your Orders"),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          );
        }),
      ),
    );
  }

  _processPayment() {
    setState(() => isProcessingPayment = true);
    Timer(Duration(seconds: 3), () {
      setState(() => isProcessingPayment = false);
    });
  }
}
