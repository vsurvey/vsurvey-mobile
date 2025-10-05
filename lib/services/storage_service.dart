import 'dart:typed_data';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:file_picker/file_picker.dart';

class StorageService {
  static final FirebaseStorage _storage = FirebaseStorage.instance;

  static Future<String?> uploadProfilePhoto(String userId) async {
    try {
      print('Starting photo upload for user: $userId');
      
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
          // Create reference to Firebase Storage
          String fileExtension = fileName.split('.').last.toLowerCase();
          Reference ref = _storage
              .ref()
              .child('profile_photos')
              .child('${userId}_${DateTime.now().millisecondsSinceEpoch}.$fileExtension');

          print('Uploading to Firebase Storage path: ${ref.fullPath}');

          // Upload file with progress tracking
          UploadTask uploadTask = ref.putData(
            fileBytes,
            SettableMetadata(
              contentType: 'image/$fileExtension',
            ),
          );

          // Listen to upload progress
          uploadTask.snapshotEvents.listen((TaskSnapshot snapshot) {
            double progress = snapshot.bytesTransferred / snapshot.totalBytes;
            print('Upload progress: ${(progress * 100).toStringAsFixed(1)}%');
          });

          // Wait for upload to complete with timeout
          TaskSnapshot snapshot = await uploadTask.timeout(
            const Duration(minutes: 2),
            onTimeout: () {
              throw Exception('Upload timeout - please check your internet connection');
            },
          );
          
          print('Upload completed, state: ${snapshot.state}');
          
          if (snapshot.state == TaskState.success) {
            // Get download URL
            String downloadUrl = await snapshot.ref.getDownloadURL();
            print('Download URL obtained: $downloadUrl');
            return downloadUrl;
          } else {
            throw Exception('Upload failed with state: ${snapshot.state}');
          }
        } else {
          print('File bytes are null');
        }
      } else {
        print('No file selected');
      }
      return null;
    } catch (e) {
      print('Error uploading profile photo: $e');
      throw Exception('Failed to upload profile photo: ${e.toString()}');
    }
  }

  static Future<void> deleteProfilePhoto(String photoUrl) async {
    try {
      Reference ref = _storage.refFromURL(photoUrl);
      await ref.delete();
    } catch (e) {
      print('Error deleting profile photo: $e');
    }
  }
}