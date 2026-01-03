// lib/core/services/image_upload_service.dart

import 'dart:io';
import 'dart:convert';
import 'package:http/http.dart' as http;

/// Service for handling image uploads and avatar generation
class ImageUploadService {
  ImageUploadService._();
  
  // ============================================================================
  // AVATAR GENERATION
  // ============================================================================
  
  /// Generate a DiceBear avatar URL based on user name
  /// This creates a unique avatar using the DiceBear API
  static String generateAvatarUrl(String seed) {
    // Clean the seed to make it URL-safe
    final cleanSeed = Uri.encodeComponent(seed.trim().replaceAll(' ', ''));
    return 'https://api.dicebear.com/7.x/avataaars/svg?seed=$cleanSeed';
  }
  
  /// Convert emoji to avatar URL representation
  /// For simplicity, we'll use the emoji as seed for DiceBear
  static String emojiToAvatarUrl(String emoji) {
    final emojiCode = emoji.codeUnitAt(0).toString();
    return 'https://api.dicebear.com/7.x/avataaars/svg?seed=emoji$emojiCode';
  }
  
  // ============================================================================
  // IMAGE UPLOAD (Optional - if you want to upload actual images)
  // ============================================================================
  
  /// Upload image to server and get URL
  /// Note: This is a placeholder. Implement based on your backend requirements
  static Future<String> uploadImage(File imageFile, String apiEndpoint) async {
    try {
      var request = http.MultipartRequest('POST', Uri.parse(apiEndpoint));
      
      // Add the image file
      request.files.add(
        await http.MultipartFile.fromPath('image', imageFile.path),
      );
      
      // Send request
      var streamedResponse = await request.send();
      var response = await http.Response.fromStream(streamedResponse);
      
      if (response.statusCode == 200 || response.statusCode == 201) {
        final responseData = json.decode(response.body);
        return responseData['url'] ?? responseData['avatar_url'] ?? '';
      } else {
        throw Exception('Failed to upload image: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Image upload failed: ${e.toString()}');
    }
  }
  
  /// Convert local file to base64 (alternative to uploading)
  /// Use this if you want to send images as base64 strings
  static Future<String> fileToBase64(File imageFile) async {
    final bytes = await imageFile.readAsBytes();
    return base64Encode(bytes);
  }
}
