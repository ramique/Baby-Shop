import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:uuid/uuid.dart';

class OrderServices {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Future<void> placeOrder({
    required String userId,
    required List<Map<String, dynamic>> items,
    required double subtotal,
    required double shipping,
    required double tax,
    required double totalBill,
    required String paymentMethod,
    required String name,
    required String phone,
    required String address,
  }) async {
    String ordertId = Uuid().v1();
    await _firestore.collection("orders").doc(ordertId).set({
      "id": ordertId,
      "userId": userId,
      "items": items,
      "subtotal": subtotal,
      "shipping": shipping,
      "tax": tax,
      "totalBill": totalBill,
      "name": name,
      "phone": phone,
      "address": address,
      "paymentMethod": paymentMethod,
      "status": "pending",
      "createdAt": Timestamp.now(),
    });
  }

  Stream<QuerySnapshot> getUserOrders(String userId) {
    return _firestore
        .collection("orders")
        .where("userId", isEqualTo: userId)
        .orderBy("createdAt", descending: true)
        .snapshots();
  }
}
