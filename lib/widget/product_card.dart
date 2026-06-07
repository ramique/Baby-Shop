import 'package:baby_shop/controllers/wishlist_controller.dart';
import 'package:baby_shop/screens/admin/products/edit_products.dart';
import 'package:baby_shop/screens/product_detailedpage.dart';
import 'package:baby_shop/services/product_services.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class ProductCard extends StatelessWidget {
  ProductCard({
    super.key,
    required this.product,
    this.isAdmin = false,
    this.onAddToCart,
  });

  final Map<dynamic, dynamic> product;
  final bool isAdmin;
  final ProductServices _productServices = ProductServices();
  final VoidCallback? onAddToCart;

  final WishlistController wishlistController = Get.put(WishlistController());

  void showConfirmationDialogue(BuildContext context, String productId) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        title: Text("Delete"),
        content: Text("Are you sure you want to delete this product?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text("Cancel", style: TextStyle(color: Colors.green)),
          ),
          TextButton(
            onPressed: () async {
              await _productServices.deleteProduct(productId);
              Navigator.pop(context);
            },
            child: Text("Confirm", style: TextStyle(color: Colors.green)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 10,
            spreadRadius: 2,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => ProductDetailedPage(
                product: product,
                onAddToCart: onAddToCart,
              ),
            ),
          );
        },
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ---------- IMAGE ----------
            ClipRRect(
              borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
              child: Stack(
                children: [
                  CachedNetworkImage(
                    imageUrl: product['imageUrl'],
                    height: 140,
                    width: double.infinity,
                    fit: BoxFit.cover,
                    placeholder: (context, url) => Center(
                      child: Icon(Icons.image, size: 40, color: Colors.grey),
                    ),
                    errorWidget: (context, url, error) =>
                        Center(child: Icon(Icons.error)),
                  ),

                  // Wishlist button
                  Positioned(
                    top: 10,
                    right: 10,
                    child: Obx(() {
                      bool isFav = wishlistController.isInWishlist(product);
                      return CircleAvatar(
                        radius: 18,
                        backgroundColor: Colors.white.withOpacity(0.9),
                        child: IconButton(
                          padding: EdgeInsets.zero,
                          icon: Icon(
                            isFav ? Icons.favorite : Icons.favorite_border,
                            color: Colors.pink,
                            size: 20,
                          ),
                          onPressed: () {
                            if (isFav) {
                              wishlistController.removeFromWishlist(product);
                            } else {
                              wishlistController.addToWishlist(product);
                            }
                          },
                        ),
                      );
                    }),
                  ),
                ],
              ),
            ),

            // ---------- DETAILS ----------
            Padding(
              padding: const EdgeInsets.all(10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Title
                  Text(
                    product['title'],
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: Colors.black87,
                    ),
                  ),
                  SizedBox(height: 6),

                  // Price + Add to cart
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        "Rs. ${product['price']}",
                        style: TextStyle(
                          color: Colors.green.shade700,
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      InkWell(
                        onTap: onAddToCart,
                        child: Container(
                          padding: EdgeInsets.all(6),
                          decoration: BoxDecoration(
                            color: Colors.green,
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                color: Colors.green.withOpacity(0.4),
                                blurRadius: 6,
                              )
                            ],
                          ),
                          child: Icon(Icons.add, color: Colors.white, size: 20),
                        ),
                      )
                    ],
                  ),
                ],
              ),
            ),

            // ---------- ADMIN CONTROLS ----------
            if (isAdmin)
              Column(
                children: [
                  Divider(),
                  Padding(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        IconButton(
                          icon: Icon(Icons.delete, color: Colors.red),
                          onPressed: () =>
                              showConfirmationDialogue(context, product['id']),
                        ),
                        IconButton(
                          icon: Icon(Icons.edit, color: Colors.blue),
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => EditProductsScreen(
                                  existingProduct: product,
                                ),
                              ),
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}
