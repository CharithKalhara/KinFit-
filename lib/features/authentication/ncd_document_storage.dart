import 'dart:math';
import 'dart:typed_data';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class NcdDocumentStorage {
  NcdDocumentStorage._();

  static const _url = String.fromEnvironment('SUPABASE_URL');
  static const _publishableKey = String.fromEnvironment(
    'SUPABASE_PUBLISHABLE_KEY',
  );

  static bool get isConfigured => _url.isNotEmpty && _publishableKey.isNotEmpty;

  static Future<String> upload({
    required String uid,
    required String documentType,
    required String extension,
    required String contentType,
    required Uint8List bytes,
  }) async {
    final user = FirebaseAuth.instance.currentUser;
    if (!isConfigured) {
      throw StateError('Supabase Storage has not been configured.');
    }
    if (user == null || user.uid != uid) {
      throw StateError('Sign in again before uploading documents.');
    }
    if (documentType != 'approval-letter' && documentType != 'prescription') {
      throw ArgumentError.value(documentType, 'documentType');
    }
    if (!const {'pdf', 'jpg', 'jpeg', 'png'}.contains(extension)) {
      throw ArgumentError.value(extension, 'extension');
    }

    final nonce = Random.secure()
        .nextInt(0x100000000)
        .toRadixString(16)
        .padLeft(8, '0');
    final filename =
        '${DateTime.now().toUtc().microsecondsSinceEpoch}_$nonce.$extension';
    final path = '$uid/$documentType/$filename';

    await Supabase.instance.client.storage
        .from('kinfit-ncd')
        .uploadBinary(
          path,
          bytes,
          fileOptions: FileOptions(
            cacheControl: '0',
            contentType: contentType,
            upsert: false,
          ),
        );
    return path;
  }
}
