import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class ImageUploadHelper {
  static final _supabase = Supabase.instance.client;
  static final _picker = ImagePicker();

  // Pick image from gallery and upload to Supabase Storage
  static Future<String?> pickAndUpload(BuildContext context, String folder) async {
    try {
      // Pick image
      final XFile? image = await _picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 800,
        maxHeight: 800,
        imageQuality: 80,
      );

      if (image == null) return null;

      // Read image bytes
      final Uint8List bytes = await image.readAsBytes();

      // Generate unique file name
      final String fileName = '${folder}_${DateTime.now().millisecondsSinceEpoch}.jpg';
      final String path = '$folder/$fileName';

      // Upload to Supabase Storage
      await _supabase.storage.from('images').uploadBinary(
        path,
        bytes,
        fileOptions: const FileOptions(contentType: 'image/jpeg'),
      );

      // Get public URL
      final String publicUrl = _supabase.storage
          .from('images')
          .getPublicUrl(path);

      return publicUrl;
    } catch (e) {
      debugPrint('Image upload error: $e');
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Image upload failed: ${e.toString()}'),
            backgroundColor: Colors.red,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
      return null;
    }
  }
}