import 'package:baby_shop/controllers/cart_controller.dart';
import 'package:baby_shop/models/product_model.dart';
import 'package:baby_shop/services/product_services.dart';
import 'package:baby_shop/widget/product_card.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class CategorywiseProducts extends StatelessWidget {
  CategorywiseProducts({super.key, required this.categoryName});
  final String categoryName;

  final ProductServices _productServices = ProductServices();
  var cartController = Get.put(CartController());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.green.shade50,
      appBar: AppBar(
        title: Text(categoryName),
        centerTitle: true,
        backgroundColor: Colors.green,
        foregroundColor: Colors.white,
      ),

      body: Padding(
        padding: const EdgeInsets.all(9.0),
        child: SingleChildScrollView(
          child: Column(
            spacing: 15,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(10.0),
                child: Image.asset("images/mainbanner.jpeg"),
              ),

              Text("Products",style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20),),
              
              StreamBuilder(
                stream: _productServices.getProductsByCategory(categoryName),
                builder: (context, result) {
                  if (result.connectionState == ConnectionState.waiting) {
                    return Center(child: CircularProgressIndicator());
                  } else if (result.hasError) {
                    return Center(child: Text(result.error.toString()));
                  } else if (result.data!.isEmpty) {
                    return Center(child: Text("No Product Found"));
                  } else {
                    return GridView.builder(
                      shrinkWrap: true,
                      physics: NeverScrollableScrollPhysics(),
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        childAspectRatio: 0.7,
                      ),
                      itemCount: result.data!.length,
                      itemBuilder: (context, index) {
                        var productData = result.data![index];
                        return Padding(
                          padding: const EdgeInsets.all(5.0),
                          child: ProductCard(
                            product: productData,
                            onAddToCart: () {
                              cartController.addToCart(
                                ProductModel(
                                  id: productData['id'],
                                  title: productData['title'],
                                  price: productData['price'],
                                  stock: productData['stock'],
                                  imageUrl: productData['imageUrl'],
                                  description: productData['description'],
                                  category: productData['category'],
                                ),
                              );
                            },
                          ),
                        );
                      },
                    );
                  }
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
