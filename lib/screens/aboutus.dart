import 'package:flutter/material.dart';

class Aboutus extends StatelessWidget {
  const Aboutus({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.green.shade50,
      appBar: AppBar(
        title: Text("About Us"),
        centerTitle: true,
        backgroundColor: Colors.green,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildSectionTitle("Introduction"),
              _buildSectionText(
                  "BabyShop is a specially designed mobile application developed to make the lives of parents and caregivers easier. In today's busy world, parents often struggle to find the time and energy to visit multiple stores in search of quality baby products. BabyShop solves this problem by bringing all essential baby items to one convenient and reliable platform."),
              _buildSectionText(
                  "This app is created to meet the daily needs of babies and toddlers by providing access to a wide range of products in just a few taps. From basic essentials to special baby care items, BabyShop ensures that every parent finds exactly what they need for their child without any hassle."),
              _buildSectionText(
                  "We understand that babies require extra care, love, and protection. That is why our platform is focused completely on providing safe, gentle, and high-quality products specially made for infants and young children."),

              _buildSectionTitle("Background and Inspiration"),
              _buildSectionText(
                  "The idea of BabyShop came from observing the increasing demand for baby products in the market and the difficulties faced by parents in finding trusted and suitable items. Many parents are unsure about the quality of products, and visiting crowded markets with a baby can be stressful and tiring."),
              _buildSectionText(
                  "With the advancement in technology and the growing use of smartphones, it became important to create a dedicated platform that is easy to use and designed only for baby shopping. BabyShop was developed to give parents peace of mind, comfort, and confidence while shopping for their little ones."),
              _buildSectionText(
                  "The app is built with a clear understanding of what parents really need: trust, safety, convenience, and affordability."),

              _buildSectionTitle("Our Mission"),
              _buildSectionText(
                  "Our mission is to support parents by making baby shopping simple, safe, and stress-free. We aim to provide a smooth online shopping experience where users can easily browse products, read descriptions, compare prices, and place orders from the comfort of their home."),
              _buildSectionText("At BabyShop, we are committed to:"),
              _buildBullets([
                "Offering trusted and safe baby products",
                "Making the shopping process fast and easy",
                "Providing affordable prices for every family",
                "Ensuring secure payment and reliable delivery",
                "Giving excellent customer support to users",
              ]),

              _buildSectionTitle("Our Vision"),
              _buildSectionText(
                  "Our vision is to become the leading baby shopping application that is trusted by parents everywhere. We want BabyShop to be known as a complete solution for all baby-related needs. In the future, we plan to expand our services, add more product categories, introduce new features, and improve the overall user experience."),

              _buildSectionTitle("What We Offer"),
              _buildSectionText(
                  "BabyShop provides a wide variety of products that cover almost every need of a baby and a growing child. These include:"),
              _buildBullets([
                "Diapers, wipes, and baby hygiene products",
                "Baby food, formulas, and feeding accessories",
                "Clothes, socks, and shoes for babies",
                "Toys for entertainment and learning",
                "Health and care products",
                "Baby lotions, shampoos, and creams",
                "Strollers, cradles, walkers, and other baby equipment",
                "Accessories for babies and toddlers",
              ]),
              _buildSectionText(
                  "All products available on BabyShop are selected carefully, keeping in mind the safety and comfort of babies."),

              _buildSectionTitle("User-Friendly Experience"),
              _buildSectionText(
                  "BabyShop is designed with a simple and clean user interface so that even first-time users can use it easily. The app is organized into different categories to help users find products without confusion."),
              _buildBullets([
                "Easy product browsing and searching",
                "Detailed product information and images",
                "Simple add-to-cart and checkout process",
                "Secure payment options",
                "Order tracking feature",
                "Customer reviews and ratings",
                "Wishlist for saving favorite items",
              ]),

              _buildSectionTitle("Our Values"),
              _buildSectionText(
                  "BabyShop is built on strong values that focus on care, trust, and responsibility. We believe in:"),
              _buildBullets([
                "Putting baby safety first",
                "Maintaining customer trust and satisfaction",
                "Offering only quality products",
                "Being honest and transparent",
                "Supporting parents and families",
              ]),

              _buildSectionTitle("Conclusion"),
              _buildSectionText(
                  "BabyShop is more than just an online store — it is a complete support system for parents and caregivers. With a wide range of products, easy-to-use features, and a strong focus on quality and safety, BabyShop aims to become the first choice for parents when it comes to baby shopping."),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Text(
        text,
        style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.green.shade800),
      ),
    );
  }

  Widget _buildSectionText(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        text,
        style: TextStyle(fontSize: 15, height: 1.5),
      ),
    );
  }

  Widget _buildBullets(List<String> items) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: items
            .map(
              (item) => Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text("• ", style: TextStyle(fontSize: 16, height: 1.5)),
                  Expanded(
                      child: Text(
                    item,
                    style: TextStyle(fontSize: 15, height: 1.5),
                  )),
                ],
              ),
            )
            .toList(),
      ),
    );
  }
}
