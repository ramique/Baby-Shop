import 'package:baby_shop/controllers/wishlist_controller.dart';
import 'package:baby_shop/widget/product_card.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class FavoritesScreen extends StatelessWidget {
  FavoritesScreen({super.key});
  final WishlistController wishlistController = Get.find();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.green.shade50,
      appBar: AppBar(
        title: Text("Favorites"),
        backgroundColor: Colors.green,
        foregroundColor: Colors.white,
      ),
      body: Obx(() {
        if (wishlistController.wishlistItems.isEmpty) {
          return Center(child: Text("No favorites yet"));
        }
        return GridView.builder(
          padding: EdgeInsets.all(8),
          itemCount: wishlistController.wishlistItems.length,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            childAspectRatio: 0.7,
            crossAxisSpacing: 8,
            mainAxisSpacing: 8,
          ),
          itemBuilder: (context, index) {
            var product = wishlistController.wishlistItems[index];
            return ProductCard(product: product);
          },
        );
      }),
    );
  }
}
