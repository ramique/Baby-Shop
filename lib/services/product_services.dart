import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:uuid/uuid.dart';

class ProductServices {
  final FirebaseFirestore _database = FirebaseFirestore.instance;

  //upload product

  Future addproduct(
    String imageUrl,
    String title,
    int price,
    int stock,
    String category,
    String description,
  ) async {
    try {
      String productId = Uuid().v1();
      await _database.collection('products').doc(productId).set({
        "id": productId,
        "imageUrl": imageUrl,
        "title": title,
        "price": price,
        "stock": stock,
        "category": category,
        "description": description,
      });
    } catch (e) {
      throw e.toString();
    }
  }

  Stream<List<Map>> getproduct() {
    return _database.collection('products').snapshots().map((snapshot) {
      return snapshot.docs.map((doc) {
        return doc.data();
      }).toList();
    });
  }

  Future deleteProduct(String productId) async {
    try {
      await _database.collection('products').doc(productId).delete();
    } catch (e) {
      throw e.toString();
    }
  }

  Future updateProduct(
    String productId,
    String imageUrl,
    String title,
    int price,
    int stock,
    String category,
    String description,
  ) async {
    try {
      await _database.collection('products').doc(productId).update({
        "id": productId,
        "imageUrl": imageUrl,
        "title": title,
        "price": price,
        "stock": stock,
        "category": category,
        "description": description,
      });
    } catch (e) {
      throw e.toString();
    }
  }

  Future<List<String>> getcategories() async {
    try {
      var result = await _database.collection('products').get();
      Set<String> categories = {};
      for (var doc in result.docs) {
        categories.add(doc.data()['category']);
      }
      return categories.toList();
    } on FirebaseException catch (e) {
      throw e.message ?? "Something went wrong";
    }
  }

  Stream<List<Map>> getProductsByCategory(String categoryName) {
    return _database
    .collection('products')
    .where("category",isEqualTo: categoryName)
    .snapshots()
    .map((snapshot) {
      
      return snapshot.docs.map((doc) {
        return doc.data();
      }).toList();
    });
  }


}
