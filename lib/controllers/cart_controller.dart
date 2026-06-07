import 'package:baby_shop/models/product_model.dart';
import 'package:get/get.dart';

class CartController extends GetxController {
  //cartList
  var cartList = <ProductModel>[].obs;

  //add to cart
  void addToCart(ProductModel product) {
    int index = cartList.indexWhere((item) => item.id == product.id);

    if (index == -1) {
      cartList.add(product);
      Get.snackbar("Added", "Item Added Successfully");
    } else {
      Get.snackbar("Error", "Item Already Exist");
    }
  }

  //remove from cart
  removeFromCart(int index) {
    cartList.removeAt(index);
    cartList.refresh();
  }

  //increment
  void inQty(int index) {
    cartList[index].qty++;
    cartList.refresh();
  }

  //decrement
  void decQty(int index) {
    if (cartList[index].qty > 1) {
      cartList[index].qty--;
      cartList.refresh();
    } else {
      removeFromCart(index);
      cartList.refresh();
    }
  }

  //Total Price
  int getTotalPrice() {
    int totalPrice = 0;

    for (var item in cartList) {
      totalPrice += item.price * item.qty;
    }
    return totalPrice;
  }
}
