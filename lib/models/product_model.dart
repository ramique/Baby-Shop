class ProductModel {
  String id;
  String title;
  int price;
  int stock;
  String imageUrl;
  String description;
  String category;
  int qty;

  ProductModel({
    required this.id,
    required this.title,
    required this.price,
    required this.stock,
    required this.imageUrl,
    required this.description,
    required this.category,
    this.qty = 1,
  });
}
