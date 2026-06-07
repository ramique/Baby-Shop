import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:uuid/uuid.dart';

class ProductReviewServices {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  /// ADD OR UPDATE REVIEW
  Future addReview({
    required String productId,
    required String userId,
    required String userName,
    required int rating,
    required String review,
  }) async {
    try {
      String productreviewId = Uuid().v1();
      await _db.collection('product_reviews').doc(productreviewId).set({
        "id": productreviewId,
        "productId": productId,
        "userId": userId,
        "userName": userName,
        "rating": rating,
        "review": review,
        'createdAt': FieldValue.serverTimestamp(),
      });

      await _updateProductRating(productId);
    } catch (e) {
      throw e.toString();
    }
  }

  /// GET REVIEWS OF A PRODUCT
  Stream<List<Map<String, dynamic>>> getProductReviews(String productId) {
    return FirebaseFirestore.instance
        .collection('product_reviews')
        .where('productId', isEqualTo: productId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs.map((doc) => doc.data()).toList());
  }

  /// CALCULATE AVG RATING
  Future _updateProductRating(String productId) async {
    var snapshot = await _db
        .collection('product_reviews')
        .where("productId", isEqualTo: productId)
        .get();

    if (snapshot.docs.isEmpty) return;

    double total = 0;
    for (var doc in snapshot.docs) {
      total += doc['rating'];
    }

    double avgRating = total / snapshot.docs.length;

    await _db.collection('products').doc(productId).update({
      "avgRating": avgRating,
      "totalReviews": snapshot.docs.length,
    });
  }
}
