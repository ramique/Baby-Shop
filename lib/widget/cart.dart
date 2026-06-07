import 'package:baby_shop/controllers/cart_controller.dart';
import 'package:baby_shop/screens/checkout_page.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class CartScreen extends StatelessWidget {
  CartScreen({super.key});

  var cartController = Get.put(CartController());

  @override
  Widget build(BuildContext context) {
    return Obx(
      () => Padding(
        padding: const EdgeInsets.only(right: 18),
        child: Badge.count(
          count: cartController.cartList.length,
          child: IconButton(
            onPressed: () {
              _openCartTile(context);
            },
            icon: Icon(Icons.shopping_cart_outlined, size: 25),
          ),
        ),
      ),
    );
  }

  _openCartTile(BuildContext context) {
    showModalBottomSheet(
      showDragHandle: true,
      context: context,
      isScrollControlled: true,
      builder: (context) {
        return Obx(() {
          if (cartController.cartList.isEmpty) {
            return Center(child: Text("Your Cart is Empty"));
          } else {
            return Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                

                Expanded(
                  child: ListView.builder(
                    itemCount: cartController.cartList.length,
                    itemBuilder: (context, index) {
                      var item = cartController.cartList[index];

                      return ListTile(
                        leading: CircleAvatar(
                          backgroundImage: NetworkImage(item.imageUrl),
                        ),
                        title: Text(item.title),
                        subtitle: Text("Price: \Rs. ${item.price * item.qty}"),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              onPressed: () => cartController.inQty(index),
                              icon: Icon(
                                Icons.add_circle,
                                color: Colors.green,
                                size: 27,
                              ),
                            ),
                            Text(
                              item.qty.toString(),
                              style: TextStyle(fontSize: 15),
                            ),
                            IconButton(
                              onPressed: () => cartController.decQty(index),
                              icon: Icon(
                                Icons.remove_circle_outline,
                                color: Colors.green,
                                size: 27,
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),

                
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 20, vertical: 15),
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: Colors.green.withOpacity(.1),
                    border: Border(top: BorderSide(color: Colors.black12)),
                  ),
                  child: Obx(() {
                    double total = cartController.cartList.fold(
                      0,
                      (sum, item) => sum + (item.price * item.qty),
                    );

                    return Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              "Total:",
                              style: TextStyle(
                                color: Colors.deepOrange,
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Text(
                              "\Rs. ${total.toStringAsFixed(2)}",
                              style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                                color: Colors.green,
                              ),
                            ),
                          ],
                        ),

                        SizedBox(height: 5,),

                        ElevatedButton(
                          onPressed: () {
                            Get.to(CheckoutPage());
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.green,
                            foregroundColor: Colors.white,
                            minimumSize: Size(double.infinity, 48),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                          child: Text("Proceed to Checkout"),
                        ),

                        SizedBox(height: 25,),

                      ],
                    );
                  }),
                ),
              ],
            );
          }
        });
      },
    );
  }
}
