import 'dart:typed_data';

import 'package:firebase_storage/firebase_storage.dart';

class StorageService {
  StorageService({FirebaseStorage? storage})
      : _storage = storage ?? FirebaseStorage.instance;

  final FirebaseStorage _storage;

  Future<String> getDownloadUrl(String path) {
    return _storage.ref(path).getDownloadURL();
  }

  Future<String> uploadBytes({
    required String path,
    required Uint8List bytes,
    SettableMetadata? metadata,
  }) async {
    final Reference ref = _storage.ref(path);
    await ref.putData(bytes, metadata);
    return ref.getDownloadURL();
  }

  Future<void> deleteFile(String path) {
    return _storage.ref(path).delete();
  }
}
