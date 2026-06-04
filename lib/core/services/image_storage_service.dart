import 'dart:io';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:injectable/injectable.dart';
import 'package:path/path.dart' as p;

@lazySingleton
class ImageStorageService {
  final FirebaseStorage _storage = FirebaseStorage.instance;

  Future<String> uploadImage({
    required File file,
    required String path,
    Map<String, String>? metadata,
  }) async {
    final fileName = '${DateTime.now().millisecondsSinceEpoch}${p.extension(file.path)}';
    final ref = _storage.ref().child(path).child(fileName);
    
    final uploadTask = ref.putFile(
      file,
      SettableMetadata(customMetadata: metadata),
    );

    final snapshot = await uploadTask;
    return await snapshot.ref.getDownloadURL();
  }

  Future<void> deleteImage(String url) async {
    final ref = _storage.refFromURL(url);
    await ref.delete();
  }
}
