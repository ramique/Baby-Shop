import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../services/order_services.dart';

class UserOrdersScreen extends StatelessWidget {
  final OrderServices orderServices = OrderServices();

  @override
  Widget build(BuildContext context) {
    String userId = FirebaseAuth.instance.currentUser!.uid;

    return Scaffold(
      appBar: AppBar(
        title: const Text("My Orders"),
        backgroundColor: Colors.green,
        foregroundColor: Colors.white,
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: orderServices.getUserOrders(userId),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(child: Text("Error: ${snapshot.error}"));
          }

          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(child: Text("No Orders Found"));
          }

          final orders = snapshot.data!.docs;

          return ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: orders.length,
            itemBuilder: (context, index) {
              final doc = orders[index];
              final order = doc.data() as Map<String, dynamic>;
              final List items = order['items'] ?? [];

              /// DATE FORMAT
              String date = "N/A";
              final Timestamp? createdAt = order['createdAt'];
              if (createdAt != null) {
                final d = createdAt.toDate();
                date =
                    "${d.day.toString().padLeft(2, '0')}-${d.month.toString().padLeft(2, '0')}-${d.year} "
                    "${d.hour.toString().padLeft(2, '0')}:${d.minute.toString().padLeft(2, '0')}";
              }

              final bool isPending = order['status'] == "pending";

              return Card(
                elevation: 3,
                margin: const EdgeInsets.symmetric(vertical: 8),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      /// 🔹 HEADER
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(
                              "Order #${doc.id}",
                              style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 15),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          Chip(
                            label: Text(
                              order['status']
                                  .toString()
                                  .toUpperCase(),
                              style: const TextStyle(
                                  color: Colors.white, fontSize: 12),
                            ),
                            backgroundColor:
                                isPending ? Colors.orange : Colors.green,
                          ),
                        ],
                      ),

                      const SizedBox(height: 6),
                      Text(
                        "Placed on: $date",
                        style: const TextStyle(
                            fontSize: 12, color: Colors.black54),
                      ),

                      const Divider(height: 28),

                      /// 📦 ORDERED ITEMS
                      const Text(
                        "Items",
                        style: TextStyle(
                            fontWeight: FontWeight.bold, fontSize: 16),
                      ),
                      const SizedBox(height: 8),

                      ...items.map((item) {
                        final product =
                            Map<String, dynamic>.from(item);
                        final double price =
                            (product['price']?.toDouble() ?? 0) *
                                (product['qty']?.toDouble() ?? 0);

                        return Padding(
                          padding:
                              const EdgeInsets.symmetric(vertical: 6),
                          child: Row(
                            children: [
                              ClipRRect(
                                borderRadius: BorderRadius.circular(8),
                                child: Image.network(
                                  product['image'] ?? '',
                                  width: 50,
                                  height: 50,
                                  fit: BoxFit.cover,
                                  errorBuilder: (_, __, ___) =>
                                      const Icon(Icons.image, size: 50),
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      product['title'] ?? '',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                          fontWeight: FontWeight.w500),
                                    ),
                                    Text(
                                        "Qty: ${product['qty'] ?? 0}"),
                                  ],
                                ),
                              ),
                              Text(
                                "Rs. ${price.toStringAsFixed(0)}",
                                style: const TextStyle(
                                    fontWeight: FontWeight.w600),
                              ),
                            ],
                          ),
                        );
                      }).toList(),

                      const Divider(height: 28),

                      /// 💰 PAYMENT SUMMARY
                      const Text(
                        "Payment Summary",
                        style: TextStyle(
                            fontWeight: FontWeight.bold, fontSize: 16),
                      ),
                      const SizedBox(height: 8),

                      _summaryRow("Subtotal", order['subtotal']),
                      _summaryRow("Shipping", order['shipping']),
                      _summaryRow("Tax", order['tax']),
                      const Divider(),
                      _summaryRow(
                        "Total",
                        order['totalBill'],
                        isBold: true,
                        color: Colors.green,
                      ),

                      const Divider(height: 28),

                      /// 🚚 SHIPPING DETAILS
                      const Text(
                        "Shipping To",
                        style: TextStyle(
                            fontWeight: FontWeight.bold, fontSize: 16),
                      ),
                      const SizedBox(height: 8),

                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.green.shade50,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _detailRow(
                                Icons.person, order['name']),
                            _detailRow(
                                Icons.phone, order['phone']),
                            _detailRow(
                                Icons.location_on, order['address']),
                          ],
                        ),
                      ),

                      const SizedBox(height: 8),

                      /// 💳 PAYMENT METHOD
                      Text(
                        "Payment Method: ${order['paymentMethod'] ?? 'N/A'}",
                        style: const TextStyle(
                            fontSize: 13, color: Colors.black54),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }

  /// 🔹 HELPERS
  Widget _summaryRow(String label, dynamic value,
      {bool isBold = false, Color? color}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label),
          Text(
            "Rs. ${value ?? 0}",
            style: TextStyle(
              fontWeight:
                  isBold ? FontWeight.bold : FontWeight.normal,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  Widget _detailRow(IconData icon, dynamic value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Icon(icon, size: 18, color: Colors.green),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              value?.toString() ?? 'N/A',
              style: const TextStyle(fontWeight: FontWeight.w500),
            ),
          ),
        ],
      ),
    );
  }
}
