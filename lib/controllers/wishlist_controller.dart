import 'package:get/get.dart';

class WishlistController extends GetxController {
  var wishlistItems = <Map>[].obs;

  void addToWishlist(Map product) {
    if (!wishlistItems.contains(product)) {
      wishlistItems.add(product);
    }
  }

  void removeFromWishlist(Map product) {
    wishlistItems.remove(product);
  }

  bool isInWishlist(Map product) {
    return wishlistItems.contains(product);
  }
}
