import 'package:baby_shop/controllers/wishlist_controller.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:baby_shop/services/productreview_services.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class ProductDetailedPage extends StatelessWidget {
  final Map<dynamic, dynamic> product;
  final VoidCallback? onAddToCart;

  ProductDetailedPage({super.key, required this.product, this.onAddToCart});

  final WishlistController wishlistController = Get.put(WishlistController());
  final ProductReviewServices _reviewServices = ProductReviewServices();
  int selectedRating = 5;
  TextEditingController reviewController = TextEditingController();

  Future<String> getCurrentUserName() async {
    final uid = FirebaseAuth.instance.currentUser!.uid;

    final doc = await FirebaseFirestore.instance
        .collection('users')
        .doc(uid)
        .get();

    return doc.data()?['name'] ?? "User";
  }

  void showReviewDialog(BuildContext context) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) {
        int tempRating = selectedRating;
        bool isSubmitting = false;

        return StatefulBuilder(
          builder: (context, setState) {
            return Dialog(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    /// TITLE
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          "Write a Review",
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.close),
                          onPressed: () => Navigator.pop(context),
                        ),
                      ],
                    ),

                    const SizedBox(height: 10),

                    /// STAR RATING
                    Row(
                      children: List.generate(5, (index) {
                        return IconButton(
                          onPressed: () {
                            setState(() => tempRating = index + 1);
                          },
                          icon: Icon(
                            index < tempRating ? Icons.star : Icons.star_border,
                            color: Colors.orange,
                            size: 30,
                          ),
                        );
                      }),
                    ),

                    const SizedBox(height: 10),

                    /// REVIEW FIELD
                    TextField(
                      controller: reviewController,
                      maxLines: 3,
                      decoration: InputDecoration(
                        hintText: "Write your experience...",
                        filled: true,
                        fillColor: Colors.grey.shade100,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),

                    const SizedBox(height: 20),

                    /// SUBMIT BUTTON
                    SizedBox(
                      width: double.infinity,
                      height: 45,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.green,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        onPressed: isSubmitting
                            ? null
                            : () async {
                                if (reviewController.text.trim().isEmpty) {
                                  Get.snackbar(
                                    "Error",
                                    "Please write a review",
                                  );
                                  return;
                                }

                                setState(() => isSubmitting = true);

                                final userName = await getCurrentUserName();

                                await _reviewServices.addReview(
                                  productId: product['id'],
                                  userId:
                                      FirebaseAuth.instance.currentUser!.uid,
                                  userName: userName,
                                  rating: tempRating,
                                  review: reviewController.text.trim(),
                                );

                                reviewController.clear();
                                selectedRating = tempRating;

                                Navigator.pop(context); // ✅ AUTO CLOSE
                              },
                        child: isSubmitting
                            ? const CircularProgressIndicator(
                                color: Colors.white,
                              )
                            : const Text(
                                "Submit Review",
                                style: TextStyle(fontSize: 16),
                              ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.green.shade50,
      appBar: AppBar(
        title: Text(product['title']),
        backgroundColor: Colors.green,
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          Obx(() {
            bool isFav = wishlistController.isInWishlist(product);
            return IconButton(
              icon: Icon(
                isFav ? Icons.favorite : Icons.favorite_border,
                color: isFav ? Colors.red : Colors.white,
                size: 28,
              ),
              onPressed: () {
                if (isFav) {
                  wishlistController.removeFromWishlist(product);
                } else {
                  wishlistController.addToWishlist(product);
                }
              },
            );
          }),
        ],
      ),

      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              height: 300,
              decoration: BoxDecoration(color: Colors.white),
              child: product['imageUrl'] != null
                  ? Image.network(product['imageUrl'], fit: BoxFit.cover)
                  : Center(
                      child: Icon(Icons.image, size: 80, color: Colors.grey),
                    ),
            ),

            SizedBox(height: 15),

            Container(
              padding: EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(25)),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black12,
                    blurRadius: 10,
                    offset: Offset(0, -3),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    product['title'],
                    style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                  ),
                  SizedBox(height: 10),

                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.green.shade100,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          "Rs. ${product['price']}",
                          style: TextStyle(
                            color: Colors.green.shade800,
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      Text(
                        "Category: ${product['category']}",
                        style: TextStyle(fontSize: 16, color: Colors.black54),
                      ),
                    ],
                  ),
                  SizedBox(height: 12),

                  Text(
                    "Stock: ${product['stock']}",
                    style: TextStyle(fontSize: 16, color: Colors.black54),
                  ),
                  SizedBox(height: 20),

                  Text(
                    "Description",
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  SizedBox(height: 8),

                  Text(
                    product['description'],
                    style: TextStyle(
                      fontSize: 16,
                      height: 1.4,
                      color: Colors.black87,
                    ),
                  ),
                  SizedBox(height: 25),

                  Text(
                    "Reviews",
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),

                  StreamBuilder<List<Map<String, dynamic>>>(
                    stream: _reviewServices.getProductReviews(product['id']),
                    builder: (context, snapshot) {
                      if (snapshot.connectionState == ConnectionState.waiting) {
                        return const Padding(
                          padding: EdgeInsets.all(8.0),
                          child: CircularProgressIndicator(),
                        );
                      }

                      if (!snapshot.hasData || snapshot.data!.isEmpty) {
                        return const Padding(
                          padding: EdgeInsets.all(8.0),
                          child: Text(
                            "No reviews yet",
                            style: TextStyle(color: Colors.grey),
                          ),
                        );
                      }

                      final reviews = snapshot.data!;

                      return SizedBox(
                        height: reviews.length > 6
                            ? 200
                            : null, // 👈 fixed height only if >6
                        child: ListView.builder(
                          shrinkWrap: true,
                          physics: reviews.length > 6
                              ? const BouncingScrollPhysics()
                              : const NeverScrollableScrollPhysics(),
                          itemCount: reviews.length,
                          itemBuilder: (context, index) {
                            final r = reviews[index];

                            return Card(
                              margin: const EdgeInsets.symmetric(vertical: 4),
                              child: ListTile(
                                leading: CircleAvatar(
                                  backgroundColor: Colors.green,
                                  child: Text(
                                    (r['userName'] ?? 'U')
                                        .toString()
                                        .substring(0, 1)
                                        .toUpperCase(),
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                                title: Text(
                                  r['userName'] ?? "User",
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                subtitle: Text(r['review']),
                                trailing: Text("${r['rating']} ⭐"),
                              ),
                            );
                          },
                        ),
                      );
                    },
                  ),

                  SizedBox(height: 15),

                  SizedBox(
                    width: double.infinity,
                    height: 55,
                    child: ElevatedButton.icon(
                      onPressed: onAddToCart,
                      icon: Icon(Icons.add_shopping_cart, size: 22),
                      label: Text(
                        "Add to Cart",
                        style: TextStyle(fontSize: 18),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        elevation: 3,
                      ),
                    ),
                  ),

                  SizedBox(height: 15),

                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: OutlinedButton.icon(
                      onPressed: () => showReviewDialog(context),
                      icon: Icon(Icons.rate_review, color: Colors.green),
                      label: Text(
                        "Write a Review",
                        style: TextStyle(
                          fontSize: 16,
                          color: Colors.green,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      style: OutlinedButton.styleFrom(
                        side: BorderSide(color: Colors.green),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                  ),

                  SizedBox(height: 10),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
