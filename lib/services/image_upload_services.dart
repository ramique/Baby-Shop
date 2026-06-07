import 'dart:typed_data';

import 'package:supabase_flutter/supabase_flutter.dart';

class ImageUploadServices {
  final supabase = Supabase.instance.client;

  Future<String?> uploadImage(Uint8List image, imageName) async {
    try {
      await supabase.storage
          .from('product_images')
          .uploadBinary("images/$imageName", image);

      String imageUrl = supabase.storage
          .from('product_images')
          .getPublicUrl("images/$imageName");

      return imageUrl;
    } catch (e) {
      throw Exception('failed to upload');
    }
  }
}
