import 'dart:typed_data';
import 'package:baby_shop/services/image_upload_services.dart';
import 'package:baby_shop/services/product_services.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

class EditProductsScreen extends StatefulWidget {
  final Map<dynamic, dynamic> existingProduct;

  const EditProductsScreen({super.key, required this.existingProduct});

  @override
  State<EditProductsScreen> createState() => _EditProductsScreenState();
}

class _EditProductsScreenState extends State<EditProductsScreen> {
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _priceController = TextEditingController();
  final TextEditingController _categoryController = TextEditingController();
  final TextEditingController _stockController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();
  final GlobalKey<FormState> _myFormProductKey = GlobalKey<FormState>();

  String _existingImageUrl = "";
  Uint8List? _image;
  String? _imageName;
  String? _newImageUrl;

  final ImagePicker _picker = ImagePicker();
  final ImageUploadServices _imageUploadServices = ImageUploadServices();
  final ProductServices _productServices = ProductServices();

  @override
  void initState() {
    super.initState();
    _existingImageUrl = widget.existingProduct['imageUrl'] ?? "";
    _titleController.text = widget.existingProduct['title'];
    _priceController.text = widget.existingProduct['price'].toString();
    _stockController.text = widget.existingProduct['stock'].toString();
    _categoryController.text = widget.existingProduct['category'];
    _descriptionController.text = widget.existingProduct['description'];
  }

  void pickImage(ImageSource source) async {
    var pickedImage = await _picker.pickImage(source: source);
    if (pickedImage != null) {
      _image = await pickedImage.readAsBytes();
      _imageName = pickedImage.name;
      setState(() {});
      Navigator.pop(context);
    }
  }

  submit() async {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => AlertDialog(
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircularProgressIndicator(color: Colors.green),
            SizedBox(height: 16),
            Text("Updating Product...", style: TextStyle(fontSize: 16)),
          ],
        ),
      ),
    );

    if (_image != null) {
      _newImageUrl = await _imageUploadServices.uploadImage(
        _image!,
        _imageName,
      );
      widget.existingProduct['imageUrl'] = _newImageUrl;
    }

    await _productServices
        .updateProduct(
          widget.existingProduct['id'],
          widget.existingProduct['imageUrl'],
          _titleController.text,
          int.parse(_priceController.text),
          int.parse(_stockController.text),
          _categoryController.text,
          _descriptionController.text,
        )
        .then((value) {
          Navigator.pop(context);
          Navigator.pop(context);
        })
        .catchError((error) {
          Navigator.pop(context);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text("Error: $error"),
              backgroundColor: Colors.red,
            ),
          );
        });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.green.shade50,
      appBar: AppBar(
        title: Text("Update Product"),
        centerTitle: true,
        backgroundColor: Colors.green,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Form(
            key: _myFormProductKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                GestureDetector(
                  onTap: () => _openPictureTile(context),
                  child: Container(
                    height: 240,
                    decoration: BoxDecoration(
                      color: Colors.green.shade100,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: _image != null
                        ? ClipRRect(
                            borderRadius: BorderRadius.circular(10),
                            child: Image.memory(_image!, fit: BoxFit.cover),
                          )
                        : _existingImageUrl.isNotEmpty
                        ? ClipRRect(
                            borderRadius: BorderRadius.circular(10),
                            child: Image.network(
                              _existingImageUrl,
                              fit: BoxFit.cover,
                            ),
                          )
                        : Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.add_a_photo,
                                size: 70,
                                color: Colors.green,
                              ),
                              SizedBox(height: 8),
                              Text(
                                "Choose Image for your product",
                                style: TextStyle(
                                  fontSize: 16,
                                  color: Colors.green,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                  ),
                ),
                SizedBox(height: 20),

                TextFormField(
                  controller: _titleController,
                  decoration: InputDecoration(
                    labelText: "Title",
                    border: OutlineInputBorder(),
                  ),
                  validator: (input) =>
                      input!.isEmpty ? "This Field is Required" : null,
                ),
                SizedBox(height: 12),

                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _priceController,
                        keyboardType: TextInputType.number,
                        decoration: InputDecoration(
                          labelText: "Price",
                          border: OutlineInputBorder(),
                        ),
                        validator: (input) {
                          if (input!.isEmpty) return "Required";
                          if (!RegExp(r'^[0-9]+$').hasMatch(input))
                            return "Numbers only";
                          return null;
                        },
                      ),
                    ),
                    SizedBox(width: 12),
                    Expanded(
                      child: TextFormField(
                        controller: _stockController,
                        keyboardType: TextInputType.number,
                        decoration: InputDecoration(
                          labelText: "Stock",
                          border: OutlineInputBorder(),
                        ),
                        validator: (input) {
                          if (input!.isEmpty) return "Required";
                          if (!RegExp(r'^[0-9]+$').hasMatch(input))
                            return "Numbers only";
                          return null;
                        },
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 12),

                TextFormField(
                  controller: _categoryController,
                  decoration: InputDecoration(
                    labelText: "Category",
                    border: OutlineInputBorder(),
                  ),
                  validator: (input) =>
                      input!.isEmpty ? "This Field is Required" : null,
                ),
                SizedBox(height: 12),

                TextFormField(
                  controller: _descriptionController,
                  maxLines: 4,
                  decoration: InputDecoration(
                    labelText: "Description",
                    border: OutlineInputBorder(),
                  ),
                  validator: (input) {
                    if (input!.isEmpty) return "This Field is Required";
                    if (input!.length < 10)
                      return "Description must be at least 10 characters";
                    return null;
                  },
                ),
                SizedBox(height: 20),

                SizedBox(
                  height: 50,
                  child: ElevatedButton(
                    onPressed: () {
                      if (_myFormProductKey.currentState!.validate()) {
                        submit();
                      }
                    },
                    child: Text(
                      "Update Product",
                      style: TextStyle(fontSize: 16),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  _openPictureTile(BuildContext context) {
    showModalBottomSheet(
      context: context,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(15)),
      ),
      builder: (_) {
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: Icon(Icons.camera_alt, color: Colors.green),
              title: Text("Capture Image"),
              onTap: () => pickImage(ImageSource.camera),
            ),
            ListTile(
              leading: Icon(Icons.photo, color: Colors.green),
              title: Text("Choose from Gallery"),
              onTap: () => pickImage(ImageSource.gallery),
            ),
          ],
        );
      },
    );
  }
}
