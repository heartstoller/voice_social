import 'dart:io';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../supabase/supabase_config.dart';

class AudioStorageService {
  final SupabaseClient _client;

  AudioStorageService({SupabaseClient? client})
    : _client = client ?? SupabaseConfig.client;

  Future<UploadedAudio> uploadRecording({
    required String localFilePath,
    required int durationSeconds,
  }) async {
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
          .from('Recordings')
          .upload(
            storagePath,
            file,
            fileOptions: const FileOptions(contentType: 'audio/m4a'),
          );

      final downloadUrl = _client.storage
          .from('Recordings')
          .getPublicUrl(storagePath);

      final response = await _client
          .from('recordings')
          .insert({
            'user_id': user.id,
            'storage_path': storagePath,
            'download_url': downloadUrl,
            'duration_seconds': durationSeconds,
            'file_name': fileName,
            'created_at': DateTime.now().toIso8601String(),
          })
          .select('id')
          .single();

      return UploadedAudio(
        storagePath: storagePath,
        downloadUrl: downloadUrl,
        recordingId: response['id'],
      );
    } catch (e) {
      throw StateError('Upload failed: $e');
    }
  }
}

class UploadedAudio {
  final String storagePath;
  final String downloadUrl;
  final String? recordingId;

  UploadedAudio({
    required this.storagePath,
    required this.downloadUrl,
    this.recordingId,
  });
}
