import 'dart:convert';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:image/image.dart' as img;
import 'package:image_picker/image_picker.dart';

class StorageDataSource {
  final FirebaseAuth _auth;
  final FirebaseFirestore _db;

  StorageDataSource({
    FirebaseAuth? auth,
    FirebaseFirestore? db,
  })  : _auth = auth ?? FirebaseAuth.instance,
        _db = db ?? FirebaseFirestore.instance;

  /// Resizes the picked image to 200×200 px, encodes it as base64,
  /// and persists it in the users/{uid} Firestore document.
  /// Stays well within the 1 MB per-document Firestore limit.
  Future<String> uploadProfilePhoto(XFile xfile) async {
    final user = _auth.currentUser;
    if (user == null) throw Exception('Not authenticated');

    final bytes = await xfile.readAsBytes();
    if (bytes.isEmpty) throw Exception('Selected image file is empty');

    final decoded = img.decodeImage(bytes);
    if (decoded == null) throw Exception('Could not decode image');

    final resized = img.copyResize(decoded, width: 200);
    final resizedBytes = img.encodeJpg(resized, quality: 70);

    final base64String = base64Encode(resizedBytes);

    await _db.collection('users').doc(user.uid).set(
      {
        'photoBase64': base64String,
        'displayName': user.displayName ?? '',
        'email': user.email ?? '',
        'updatedAt': FieldValue.serverTimestamp(),
      },
      SetOptions(merge: true),
    );

    return base64String;
  }
}
