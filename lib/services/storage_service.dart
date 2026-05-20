import 'dart:io';

import 'package:firebase_storage/firebase_storage.dart';
import 'package:image_picker/image_picker.dart';

import '../core/constants/app_constants.dart';
import '../core/errors/app_exception.dart';

/// Firebase Storage operations for images and documents.
class StorageService {
  StorageService({FirebaseStorage? storage})
      : _storage = storage ?? FirebaseStorage.instance;

  final FirebaseStorage _storage;

  Future<String> uploadProfileImage(String userId, XFile file) async {
    return _uploadFile(
      path: '${AppConstants.profileImagesPath}/$userId/profile.jpg',
      file: file,
    );
  }

  Future<String> uploadProjectDocument(String projectId, XFile file) async {
    final ext = file.name.split('.').last;
    return _uploadFile(
      path: '${AppConstants.projectDocumentsPath}/$projectId/doc_${DateTime.now().millisecondsSinceEpoch}.$ext',
      file: file,
    );
  }

  Future<String> uploadProgressScreenshot(
    String projectId,
    String progressId,
    XFile file,
  ) async {
    return _uploadFile(
      path: '${AppConstants.progressScreenshotsPath}/$projectId/$progressId.jpg',
      file: file,
    );
  }

  Future<String> _uploadFile({required String path, required XFile file}) async {
    try {
      final ref = _storage.ref().child(path);
      final uploadTask = await ref.putFile(File(file.path));
      return await uploadTask.ref.getDownloadURL();
    } catch (e) {
      throw StorageException('Failed to upload file: $e');
    }
  }

  Future<void> deleteFile(String url) async {
    try {
      final ref = _storage.refFromURL(url);
      await ref.delete();
    } catch (_) {
      // File may not exist — ignore
    }
  }
}
