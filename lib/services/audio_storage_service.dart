import 'dart:io';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../supabase/supabase_config.dart';

class AudioStorageService {
  final SupabaseClient _client;

  AudioStorageService({SupabaseClient? client})
    : _client = client ?? SupabaseConfig.client;

  Future<UploadedAudio> uploadRecording({required String localFilePath}) async {
    final user = _client.auth.currentUser;
    if (user == null) {
      throw StateError('You must be signed in to upload audio.');
    }

    final file = File(localFilePath);
    if (!await file.exists()) {
      throw FileSystemException('Recording file not found', localFilePath);
    }

    final fileName = localFilePath.split('/').last;
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    final storagePath = 'recordings/${user.id}/$timestamp-$fileName';

    try {
      await _client.storage
          .from('recordings')
          .upload(
            storagePath,
            file,
            fileOptions: const FileOptions(contentType: 'audio/m4a'),
          );

      final downloadUrl = _client.storage
          .from('recordings')
          .getPublicUrl(storagePath);

      return UploadedAudio(storagePath: storagePath, downloadUrl: downloadUrl);
    } catch (e) {
      throw StateError('Upload failed: $e');
    }
  }
}

class UploadedAudio {
  final String storagePath;
  final String downloadUrl;

  UploadedAudio({required this.storagePath, required this.downloadUrl});
}
