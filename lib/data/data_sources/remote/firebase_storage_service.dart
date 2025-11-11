import 'dart:io';
import 'package:firebase_storage/firebase_storage.dart';

class FirebaseStorageService {
  final FirebaseStorage _storage = FirebaseStorage.instance;

  Future<String?> uploadProfilePhoto(String userId, String filePath) async {
    try {
      final file = File(filePath);
      final ref = _storage.ref().child('profile_photos/$userId');
      
      await ref.putFile(file);
      final downloadUrl = await ref.getDownloadURL();
      
      return downloadUrl;
    } catch (e) {
      return null;
    }
  }

  Future<String?> getProfilePhotoUrl(String userId) async {
    try {
      final ref = _storage.ref().child('profile_photos/$userId');
      final downloadUrl = await ref.getDownloadURL();
      return downloadUrl;
    } catch (e) {
      return null;
    }
  }

  Future<void> deleteProfilePhoto(String userId) async {
    try {
      final ref = _storage.ref().child('profile_photos/$userId');
      await ref.delete();
    } catch (e) {
      print('Error deleting profile photo: $e');
    }
  }
}
