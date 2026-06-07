import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

const List<String> orderStatuses = [
  "pending",
  "shipped",
  "on the way",
  "delivered",
];

class Order extends StatefulWidget {
  const Order({Key? key}) : super(key: key);

  @override
  State<Order> createState() => _OrderState();
}

class _OrderState extends State<Order> {
  String searchText = "";

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Manage Orders"),
        backgroundColor: Colors.green,
        foregroundColor: Colors.white,
      ),
      body: Column(
        children: [
        
          Padding(
            padding: const EdgeInsets.all(12),
            child: TextField(
              decoration: InputDecoration(
                hintText: "Search by Order ID or Phone",
                prefixIcon: const Icon(Icons.search),
                filled: true,
                fillColor: Colors.green.shade50,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
              ),
              onChanged: (value) {
                setState(() {
                  searchText = value.toLowerCase();
                });
              },
            ),
          ),

          
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance
                  .collection('orders')
                  .orderBy('createdAt', descending: true)
                  .snapshots(),
              builder: (context, snapshot) {
                if (!snapshot.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }

                final orders = snapshot.data!.docs.where((doc) {
                  final data = doc.data() as Map<String, dynamic>;
                  final phone =
                      (data['phone'] ?? "").toString().toLowerCase();
                  return doc.id.toLowerCase().contains(searchText) ||
                      phone.contains(searchText);
                }).toList();

                if (orders.isEmpty) {
                  return const Center(child: Text("No Orders Found"));
                }

                return ListView.builder(
                  padding: const EdgeInsets.all(12),
                  itemCount: orders.length,
                  itemBuilder: (context, index) {
                    final doc = orders[index];
                    final order = doc.data() as Map<String, dynamic>;
                    final List items = order['items'] ?? [];

                    return Card(
                      elevation: 3,
                      margin: const EdgeInsets.symmetric(vertical: 8),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: ExpansionTile(
                        backgroundColor: Colors.green.shade50,
                        collapsedBackgroundColor: Colors.green.shade100,
                        tilePadding: const EdgeInsets.all(16),
                        childrenPadding: const EdgeInsets.all(16),

                        title: Text(
                          "Order #${doc.id}",
                          style: const TextStyle(
                              fontWeight: FontWeight.bold),
                        ),

                        subtitle: Row(
                          children: [
                            Text(
                              "Rs. ${order['totalBill'] ?? 0}",
                              style: const TextStyle(
                                  fontWeight: FontWeight.w600),
                            ),
                            const SizedBox(width: 10),
                            Chip(
                              label: Text(
                                order['status']
                                    .toString()
                                    .toUpperCase(),
                                style:
                                    const TextStyle(color: Colors.white),
                              ),
                              backgroundColor:
                                  order['status'] == "pending"
                                      ? Colors.orange
                                      : Colors.green,
                            ),
                          ],
                        ),

                        children: [
                       
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Row(
                              children: [
                                const Icon(Icons.sync,
                                    color: Colors.green),
                                const SizedBox(width: 10),
                                const Text(
                                  "Order Status",
                                  style: TextStyle(
                                      fontWeight: FontWeight.w600),
                                ),
                                const Spacer(),
                                DropdownButtonHideUnderline(
                                  child: DropdownButton<String>(
                                    value: order['status'],
                                    items: orderStatuses
                                        .map(
                                          (status) => DropdownMenuItem(
                                            value: status,
                                            child: Text(
                                                status.toUpperCase()),
                                          ),
                                        )
                                        .toList(),
                                    onChanged: (value) {
                                      FirebaseFirestore.instance
                                          .collection('orders')
                                          .doc(doc.id)
                                          .update({'status': value});
                                    },
                                  ),
                                ),
                              ],
                            ),
                          ),

                          const SizedBox(height: 16),

                         
                          const Text(
                            "Ordered Items",
                            style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 8),

                          ...items.map((item) {
                            final product =
                                Map<String, dynamic>.from(item);
                            final double price =
                                (product['price']?.toDouble() ?? 0) *
                                    (product['qty']?.toDouble() ?? 0);

                            return Card(
                              elevation: 1,
                              margin:
                                  const EdgeInsets.symmetric(vertical: 6),
                              child: ListTile(
                                leading: ClipRRect(
                                  borderRadius:
                                      BorderRadius.circular(6),
                                  child: Image.network(
                                    product['image'] ?? '',
                                    width: 45,
                                    height: 45,
                                    fit: BoxFit.cover,
                                    errorBuilder: (_, __, ___) =>
                                        const Icon(Icons.image),
                                  ),
                                ),
                                title: Text(
                                  product['title'] ?? '',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                subtitle:
                                    Text("Qty: ${product['qty']}"),
                                trailing: Text(
                                  "Rs. ${price.toStringAsFixed(0)}",
                                  style: const TextStyle(
                                      fontWeight: FontWeight.w600),
                                ),
                              ),
                            );
                          }).toList(),

                          const SizedBox(height: 16),

                       
                          const Text(
                            "Payment Summary",
                            style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 8),

                          summaryRow("Subtotal", order['subtotal']),
                          summaryRow("Tax", order['tax']),
                          summaryRow("Shipping", order['shipping']),
                          const Divider(),
                          summaryRow(
                            "Total",
                            order['totalBill'],
                            bold: true,
                            color: Colors.green,
                          ),

                          const SizedBox(height: 16),

                        
                          const Text(
                            "Customer Details",
                            style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 8),

                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Column(
                              crossAxisAlignment:
                                  CrossAxisAlignment.start,
                              children: [
                                detailRow(Icons.person, "Name",
                                    order['name']),
                                detailRow(Icons.phone, "Phone",
                                    order['phone']),
                                detailRow(Icons.location_on,
                                    "Address", order['address']),
                              ],
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

/// 🔹 HELPERS
Widget summaryRow(String label, dynamic value,
    {bool bold = false, Color? color}) {
  return Padding(
    padding: const EdgeInsets.symmetric(vertical: 4),
    child: Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label),
        Text(
          "Rs. ${value ?? 0}",
          style: TextStyle(
            fontWeight: bold ? FontWeight.bold : FontWeight.normal,
            color: color,
          ),
        ),
      ],
    ),
  );
}

Widget detailRow(IconData icon, String label, dynamic value) {
  return Padding(
    padding: const EdgeInsets.symmetric(vertical: 4),
    child: Row(
      children: [
        Icon(icon, size: 18, color: Colors.green),
        const SizedBox(width: 8),
        Text("$label: ",
            style: const TextStyle(fontWeight: FontWeight.w600)),
        Expanded(child: Text(value?.toString() ?? "N/A")),
      ],
    ),
  );
}
