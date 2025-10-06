import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';

class ImageService {
  // MODIFIED: Returns a raw base64 string.
  static Future<String?> pickAndConvertImage() async {
    try {
      FilePickerResult? result = await FilePicker.platform.pickFiles(
        type: FileType.image,
        withData: true,
      );

      if (result != null && result.files.isNotEmpty) {
        Uint8List? fileBytes = result.files.first.bytes;
        if (fileBytes != null) {
          if (fileBytes.length > 2 * 1024 * 1024) { // 2MB limit
            throw Exception('Image size must be less than 2MB');
          }
          return base64Encode(fileBytes);
        }
      }
      return null;
    } catch (e) {
      throw Exception('Failed to select image: ${e.toString()}');
    }
  }

  // NEW: Helper function to decode a base64 string into an ImageProvider.
  static ImageProvider? decodeBase64Image(String? base64String) {
    if (base64String == null || base64String.isEmpty) {
      return null;
    }
    try {
      return MemoryImage(base64Decode(base64String));
    } catch (e) {
      return null;
    }
  }
}