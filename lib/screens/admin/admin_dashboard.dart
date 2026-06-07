import 'package:baby_shop/screens/admin/Order/order.dart';
import 'package:baby_shop/screens/admin/Review/reviews.dart';
import 'package:baby_shop/screens/admin/User/user_screen.dart';
import 'package:baby_shop/screens/admin/products/product_screen.dart';
import 'package:baby_shop/screens/login.dart';
import 'package:baby_shop/services/auth_services.dart';
import 'package:flutter/material.dart';

class AdminDashboard extends StatelessWidget {
  AdminDashboard({super.key});

  final AuthServices _authServices = AuthServices();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.green.shade50,
      appBar: AppBar(
        title: Text("Admin Dashboard"),
        backgroundColor: Colors.green,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            onPressed: () => showSignoutDialog(context),
            icon: Icon(Icons.logout),
          ),
        ],
      ),

      body: Padding(
        padding: const EdgeInsets.all(16),
        child: GridView(
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            mainAxisSpacing: 16,
            crossAxisSpacing: 16,
            childAspectRatio: 1,
          ),
          children: [
            DashboardCard(
              title: "Manage Users",
              icon: Icons.person,
              color: Colors.green.shade200,
              onClick: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => UserScreen()),
                );
              },
            ),
            DashboardCard(
              title: "Manage Products",
              icon: Icons.shopping_cart,
              color: Colors.green.shade300,
              onClick: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => ProductScreen()),
                );
              },
            ),
            DashboardCard(
              title: "Manage Orders",
              icon: Icons.receipt_long,
              color: Colors.green.shade400,
              onClick: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => Order()),
                );
              },
            ),

            DashboardCard(
              title: "Manage Reviews",
              icon: Icons.rate_review,
              color: Colors.green.shade400,
              onClick: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => ReviewsScreen()),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  void showSignoutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          title: Text("Sign Out"),
          content: Text("Are you sure you want to sign out?"),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text("Cancel"),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
              onPressed: () {
                _authServices
                    .logoutUser()
                    .then((value) {
                      Navigator.pushAndRemoveUntil(
                        context,
                        MaterialPageRoute(builder: (context) => LoginScreen()),
                        (route) => false,
                      );
                    })
                    .catchError((error) => print(error));
              },
              child: Text("Yes"),
            ),
          ],
        );
      },
    );
  }
}

class DashboardCard extends StatelessWidget {
  final String title;
  final IconData icon;
  final Color color;
  final VoidCallback? onClick;

  const DashboardCard({
    super.key,
    required this.title,
    required this.icon,
    required this.color,
    this.onClick,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onClick,
      borderRadius: BorderRadius.circular(20),
      child: Card(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        elevation: 5,
        shadowColor: Colors.green.shade200,
        color: color,
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 50, color: Colors.green.shade900),
              SizedBox(height: 15),
              Text(
                title,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.green.shade900,
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
