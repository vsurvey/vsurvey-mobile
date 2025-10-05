import 'dart:convert';
import 'dart:typed_data';
import 'package:file_picker/file_picker.dart';

class ImageService {
  static Future<String?> pickAndConvertImage() async {
    try {
      print('Starting image picker...');
      
      // Pick image file
      FilePickerResult? result = await FilePicker.platform.pickFiles(
        type: FileType.image,
        allowMultiple: false,
        withData: true,
      );

      if (result != null && result.files.isNotEmpty) {
        PlatformFile file = result.files.first;
        Uint8List? fileBytes = file.bytes;
        String fileName = file.name;
        
        print('File selected: $fileName, size: ${fileBytes?.length} bytes');

        if (fileBytes != null) {
          // Check file size (limit to 2MB)
          if (fileBytes.length > 2 * 1024 * 1024) {
            throw Exception('Image size must be less than 2MB');
          }
          
          // Convert to base64 data URL
          String base64String = base64Encode(fileBytes);
          String fileExtension = fileName.split('.').last.toLowerCase();
          String dataUrl = 'data:image/$fileExtension;base64,$base64String';
          
          print('Image converted to data URL, length: ${dataUrl.length}');
          return dataUrl;
        }
      }
      
      print('No file selected');
      return null;
    } catch (e) {
      print('Error picking image: $e');
      throw Exception('Failed to select image: ${e.toString()}');
    }
  }
}