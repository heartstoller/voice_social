import 'dart:io';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';

class AudioStorageService {
  final FirebaseAuth _auth;
  final FirebaseStorage _storage;

  AudioStorageService({FirebaseAuth? auth, FirebaseStorage? storage})
    : _auth = auth ?? FirebaseAuth.instance,
      _storage = storage ?? FirebaseStorage.instance;

  Future<UploadedAudio> uploadRecording({
    required String localFilePath,
    required int durationSeconds,
  }) async {
    final user = _auth.currentUser;
    if (user == null) {
      throw StateError('You must be signed in to upload audio.');
    }

    final file = File(localFilePath);
    if (!await file.exists()) {
      throw FileSystemException('Recording file not found', localFilePath);
    }

    final fileName = localFilePath.split('/').last;
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    final storagePath = 'recordings/${user.uid}/$timestamp-$fileName';

    final ref = _storage.ref().child(storagePath);
    final metadata = SettableMetadata(
      contentType: 'audio/m4a',
      customMetadata: {
        'uploadedBy': user.uid,
        'durationSeconds': durationSeconds.toString(),
      },
    );

    final uploadTask = ref.putFile(file, metadata);
    final snapshot = await uploadTask;
    final downloadUrl = await snapshot.ref.getDownloadURL();

    return UploadedAudio(storagePath: storagePath, downloadUrl: downloadUrl);
  }
}

class UploadedAudio {
  final String storagePath;
  final String downloadUrl;

  UploadedAudio({required this.storagePath, required this.downloadUrl});
}
