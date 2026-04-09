import 'dart:async';
import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'package:record/record.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:uuid/uuid.dart';

class AudioRecorderService {
  final AudioRecorder _recorder = AudioRecorder();
  String? _currentRecordingPath;
  DateTime? _recordingStartTime;
  bool _isRecording = false;
  bool _isPaused = false;

  final _uuid = const Uuid();

  StreamSubscription<Amplitude>? _amplitudeSubscription;
  final _amplitudeController = StreamController<double>.broadcast();
  Stream<double> get amplitudeStream => _amplitudeController.stream;

  bool get isRecording => _isRecording;
  bool get isPaused => _isPaused;
  String? get currentRecordingPath => _currentRecordingPath;

  Duration get recordingDuration {
    if (_recordingStartTime == null) return Duration.zero;
    if (_isPaused) {
      return DateTime.now().difference(_recordingStartTime!);
    }
    return DateTime.now().difference(_recordingStartTime!);
  }

  Future<bool> requestPermissions() async {
    final status = await Permission.microphone.request();
    return status.isGranted;
  }

  Future<bool> hasPermission() async {
    return await Permission.microphone.isGranted;
  }

  Future<bool> startRecording() async {
    try {
      if (!await hasPermission()) {
        final granted = await requestPermissions();
        if (!granted) return false;
      }

      if (await _recorder.hasPermission()) {
        final directory = await getApplicationDocumentsDirectory();
        final recordingsDir = Directory('${directory.path}/recordings');
        if (!await recordingsDir.exists()) {
          await recordingsDir.create(recursive: true);
        }

        final fileName = 'tape_${_uuid.v4()}.m4a';
        _currentRecordingPath = '${recordingsDir.path}/$fileName';

        final config = RecordConfig(
          encoder: AudioEncoder.aacLc,
          bitRate: 128000,
          sampleRate: 44100,
          numChannels: 1,
        );

        await _recorder.start(config, path: _currentRecordingPath!);
        _recordingStartTime = DateTime.now();
        _isRecording = true;
        _isPaused = false;

        _startAmplitudeMonitoring();

        return true;
      }
      return false;
    } catch (e) {
      print('Error starting recording: $e');
      return false;
    }
  }

  void _startAmplitudeMonitoring() {
    _amplitudeSubscription?.cancel();
    _amplitudeSubscription = Stream.periodic(const Duration(milliseconds: 100))
        .asyncMap((_) => _recorder.getAmplitude())
        .listen((amplitude) {
          if (!_isPaused && _isRecording) {
            double normalizedAmplitude = 0.0;
            if (amplitude.current > -60) {
              normalizedAmplitude = (amplitude.current + 60) / 60;
              normalizedAmplitude = normalizedAmplitude.clamp(0.0, 1.0);
            }
            _amplitudeController.add(normalizedAmplitude);
          }
        });
  }

  Future<void> pauseRecording() async {
    if (_isRecording && !_isPaused) {
      await _recorder.pause();
      _isPaused = true;
    }
  }

  Future<void> resumeRecording() async {
    if (_isRecording && _isPaused) {
      await _recorder.resume();
      _isPaused = false;
    }
  }

  Future<String?> stopRecording() async {
    try {
      if (_isRecording) {
        _amplitudeSubscription?.cancel();
        final path = await _recorder.stop();
        _isRecording = false;
        _isPaused = false;
        return path;
      }
      return null;
    } catch (e) {
      print('Error stopping recording: $e');
      return null;
    }
  }

  Future<void> cancelRecording() async {
    try {
      if (_isRecording) {
        _amplitudeSubscription?.cancel();
        await _recorder.stop();
        _isRecording = false;
        _isPaused = false;

        if (_currentRecordingPath != null) {
          final file = File(_currentRecordingPath!);
          if (await file.exists()) {
            await file.delete();
          }
        }
        _currentRecordingPath = null;
      }
    } catch (e) {
      print('Error canceling recording: $e');
    }
  }

  Future<List<RecordingInfo>> getAllRecordings() async {
    try {
      final directory = await getApplicationDocumentsDirectory();
      final recordingsDir = Directory('${directory.path}/recordings');

      if (!await recordingsDir.exists()) {
        return [];
      }

      final files = await recordingsDir.list().toList();
      final recordings = <RecordingInfo>[];

      for (final file in files) {
        if (file is File) {
          final stat = await file.stat();
          final fileName = file.path.split('/').last;
          final duration = await _getAudioDuration(file.path);

          recordings.add(
            RecordingInfo(
              path: file.path,
              fileName: fileName,
              createdAt: stat.modified,
              size: stat.size,
              duration: duration,
            ),
          );
        }
      }

      recordings.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      return recordings;
    } catch (e) {
      print('Error getting recordings: $e');
      return [];
    }
  }

  Future<Duration> _getAudioDuration(String path) async {
    return Duration.zero;
  }

  Future<bool> deleteRecording(String path) async {
    try {
      final file = File(path);
      if (await file.exists()) {
        await file.delete();
        return true;
      }
      return false;
    } catch (e) {
      print('Error deleting recording: $e');
      return false;
    }
  }

  void dispose() {
    _amplitudeSubscription?.cancel();
    _amplitudeController.close();
    _recorder.dispose();
  }
}

class RecordingInfo {
  final String path;
  final String fileName;
  final DateTime createdAt;
  final int size;
  final Duration duration;

  RecordingInfo({
    required this.path,
    required this.fileName,
    required this.createdAt,
    required this.size,
    required this.duration,
  });

  String get formattedSize {
    if (size < 1024) return '$size B';
    if (size < 1024 * 1024) return '${(size / 1024).toStringAsFixed(1)} KB';
    return '${(size / (1024 * 1024)).toStringAsFixed(1)} MB';
  }

  String get formattedDuration {
    final minutes = duration.inMinutes;
    final seconds = duration.inSeconds % 60;
    return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }
}
