import 'package:baby_shop/controllers/cart_controller.dart';
import 'package:baby_shop/models/product_model.dart';
import 'package:baby_shop/screens/categorywise_products.dart';
import 'package:baby_shop/services/product_services.dart';
import 'package:baby_shop/widget/cart.dart';
import 'package:baby_shop/widget/my_drawer.dart';
import 'package:baby_shop/widget/product_card.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class Home extends StatefulWidget {
  Home({super.key});

  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> {
  final ProductServices _productServices = ProductServices();
  var cartController = Get.put(CartController());

  String searchText = "";

  @override
  Widget build(BuildContext context) {
    return Scaffold(
       backgroundColor: Colors.green.shade50,
      appBar: AppBar(
        title: Text(
          "Baby Shop",
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.bold,
            color: Colors.green.shade800,
          ),
        ),
        foregroundColor: Colors.green.shade800,
        elevation: 0,
        actions: [CartScreen()],
        backgroundColor: Colors.white,
      ),
      drawer: MyDrawer(),
      body: Padding(
        padding: const EdgeInsets.all(12.0),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(15),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.grey.withOpacity(0.15),
                      blurRadius: 8,
                      offset: Offset(0, 4),
                    ),
                  ],
                  border: Border.all(color: Colors.green.shade200, width: 1),
                ),
                child: TextField(
                  decoration: InputDecoration(
                    hintText: "Search products...",
                    prefixIcon: Icon(
                      Icons.search,
                      color: Colors.green.shade700,
                    ),
                    border: InputBorder.none,
                    contentPadding: EdgeInsets.symmetric(vertical: 18),
                    hintStyle: TextStyle(
                      color: Colors.grey.shade500,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  style: TextStyle(
                    fontSize: 16,
                    color: Colors.black87,
                    fontWeight: FontWeight.w500,
                  ),
                  onChanged: (value) {
                    setState(() => searchText = value.toLowerCase());
                  },
                ),
              ),

              SizedBox(height: 15),

              ClipRRect(
                borderRadius: BorderRadius.circular(15),
                child: Image.asset("images/mainbanner.jpeg"),
              ),
              SizedBox(height: 15),

              Padding(
                padding: const EdgeInsets.symmetric(
                  vertical: 12.0,
                  horizontal: 4,
                ),
                child: Row(
                  children: [
                    Container(width: 4, height: 22, color: Colors.deepOrange),
                    SizedBox(width: 8),
                    Text(
                      "Categories",
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                        color: Colors.deepOrange.shade700,
                      ),
                    ),
                    SizedBox(width: 8),
                    Expanded(
                      child: Divider(
                        color: Colors.deepOrange.withOpacity(0.3),
                        thickness: 1.5,
                      ),
                    ),
                  ],
                ),
              ),

              SizedBox(
                height: 45,
                child: FutureBuilder(
                  future: _productServices.getcategories(),
                  builder: (context, result) {
                    if (result.connectionState == ConnectionState.waiting) {
                      return Center(child: CircularProgressIndicator());
                    }
                    return SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: List.generate(result.data!.length, (index) {
                          return Padding(
                            padding: const EdgeInsets.only(right: 8),
                            child: ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.deepOrange,
                                foregroundColor: Colors.white,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                padding: EdgeInsets.symmetric(horizontal: 18),
                                textStyle: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                              onPressed: () {
                                Get.to(
                                  CategorywiseProducts(
                                    categoryName: result.data![index],
                                  ),
                                );
                              },
                              child: Text(result.data![index]),
                            ),
                          );
                        }),
                      ),
                    );
                  },
                ),
              ),
              SizedBox(height: 15),

              Padding(
                padding: const EdgeInsets.symmetric(
                  vertical: 12.0,
                  horizontal: 4,
                ),
                child: Row(
                  children: [
                    Container(
                      width: 4,
                      height: 22,
                      color: Colors.green.shade700,
                    ),
                    SizedBox(width: 8),
                    Text(
                      "Products",
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                        color: Colors.green.shade700,
                      ),
                    ),
                    SizedBox(width: 8),
                    Expanded(
                      child: Divider(
                        color: Colors.green.shade700.withOpacity(0.3),
                        thickness: 1.5,
                      ),
                    ),
                  ],
                ),
              ),

              StreamBuilder(
                stream: _productServices.getproduct(),
                builder: (context, result) {
                  if (result.connectionState == ConnectionState.waiting) {
                    return Center(child: CircularProgressIndicator());
                  }

                  List productList = result.data ?? [];
                  List filteredProducts = productList.where((product) {
                    String title = product['title'].toString().toLowerCase();
                    return title.contains(searchText);
                  }).toList();

                  if (filteredProducts.isEmpty) {
                    return Center(
                      child: Padding(
                        padding: const EdgeInsets.all(20.0),
                        child: Text(
                          "No Product Found",
                          style: TextStyle(fontSize: 16, color: Colors.grey),
                        ),
                      ),
                    );
                  }

                  return GridView.builder(
                    shrinkWrap: true,
                    physics: NeverScrollableScrollPhysics(),
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      childAspectRatio: 0.65,
                      crossAxisSpacing: 10,
                      mainAxisSpacing: 10,
                    ),
                    itemCount: filteredProducts.length,
                    itemBuilder: (context, index) {
                      var p = filteredProducts[index];
                      return ProductCard(
                        product: p,
                        onAddToCart: () {
                          cartController.addToCart(
                            ProductModel(
                              id: p['id'],
                              title: p['title'],
                              price: p['price'],
                              stock: p['stock'],
                              imageUrl: p['imageUrl'],
                              description: p['description'],
                              category: p['category'],
                            ),
                          );
                        },
                      );
                    },
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
