import 'dart:io';
import 'package:supabase_flutter/supabase_flutter.dart';
// ignore: depend_on_referenced_packages
import 'package:image_picker/image_picker.dart';

class SupabaseService {
  static final SupabaseClient _client = Supabase.instance.client;

  static const String _avatarBucket = 'avatars';
  static const String _foodImagesBucket = 'food_images';

  static String? get instance => null;


  // Initialize Supabase
  static Future<void> initialize({
    required String url,
    required String anonKey,
  }) async {
    await Supabase.initialize(url: url, anonKey: anonKey);
  }

  // Upload avatar
  static Future<String?> uploadAvatar({
    required String userId,
    required XFile file,
  }) async {
    try {
      final bytes = await file.readAsBytes();
      final fileExt = file.path.split('.').last;
      final fileName =
          '$userId-${DateTime.now().millisecondsSinceEpoch}.$fileExt';
      final filePath = '$userId/$fileName';

      await _client.storage
          .from(_avatarBucket)
          .uploadBinary(
            filePath,
            bytes,
            fileOptions: FileOptions(
              contentType: 'image/$fileExt',
              upsert: true,
            ),
          );

      final publicUrl = _client.storage
          .from(_avatarBucket)
          .getPublicUrl(filePath);
      return publicUrl;
    } catch (e) {
      print('Error uploading avatar: $e');
      return null;
    }
  }

  // Upload food image
  static Future<String?> uploadFoodImage({
    required String restaurantId,
    required File file,
  }) async {
    try {
      final bytes = await file.readAsBytes();
      final fileExt = file.path.split('.').last;
      final fileName = '${DateTime.now().millisecondsSinceEpoch}.$fileExt';
      final filePath = '$restaurantId/$fileName';

      await _client.storage
          .from(_foodImagesBucket)
          .uploadBinary(
            filePath,
            bytes,
            fileOptions: FileOptions(contentType: 'image/$fileExt'),
          );

      final publicUrl = _client.storage
          .from(_foodImagesBucket)
          .getPublicUrl(filePath);
      return publicUrl;
    } catch (e) {
      print('Error uploading food image: $e');
      return null;
    }
  }

  // Delete file
  static Future<bool> deleteFile({
    required String bucket,
    required String path,
  }) async {
    try {
      await _client.storage.from(bucket).remove([path]);
      return true;
    } catch (e) {
      print('Error deleting file: $e');
      return false;
    }
  }
}
