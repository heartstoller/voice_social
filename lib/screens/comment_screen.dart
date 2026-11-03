import 'dart:async';
import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../models/comment.dart';
import '../services/auth_provider.dart';
import '../services/comment_service.dart';
import '../services/audio_recorder_service.dart';
import '../services/audio_storage_service.dart';
import '../screens/settings_screen.dart';

class CommentScreen extends StatefulWidget {
  final String postId;
  final String postUserId;

  const CommentScreen({
    super.key,
    required this.postId,
    required this.postUserId,
  });

  @override
  State<CommentScreen> createState() => _CommentScreenState();
}

class _CommentScreenState extends State<CommentScreen> {
  final CommentService _commentService = CommentService();
  final AudioRecorderService _recorderService = AudioRecorderService();
  final AudioPlayer _player = AudioPlayer();

  List<Comment> _comments = [];
  bool _isLoading = true;
  bool _isRecording = false;
  bool _isUploading = false;
  int _recordingSeconds = 0;
  Timer? _timer;
  String? _playingCommentId;

  @override
  void initState() {
    super.initState();
    _loadComments();
    _player.onPlayerComplete.listen((_) {
      if (mounted) setState(() => _playingCommentId = null);
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _recorderService.dispose();
    _player.dispose();
    super.dispose();
  }

  Future<void> _loadComments() async {
    try {
      final comments = await _commentService.getComments(widget.postId);
      if (mounted)
        setState(() {
          _comments = comments;
          _isLoading = false;
        });
    } catch (_) {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _startRecording() async {
    final hasPermission = await _recorderService.hasPermission();
    if (!hasPermission) {
      final granted = await _recorderService.requestPermissions();
      if (!granted) return;
    }

    final started = await _recorderService.startRecording();
    if (started) {
      setState(() {
        _isRecording = true;
        _recordingSeconds = 0;
      });
      _timer = Timer.periodic(const Duration(seconds: 1), (t) {
        if (_recordingSeconds >= 60) {
          _stopRecordingAndUpload();
          return;
        }
        setState(() => _recordingSeconds++);
      });
    }
  }

  Future<void> _stopRecordingAndUpload() async {
    _timer?.cancel();
    final path = await _recorderService.stopRecording();
    if (path == null) return;

    if (_recordingSeconds < 10) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('Recording must be at least 10 seconds'),
            backgroundColor: ThemeColorsProvider.of(context).error,
          ),
        );
      }
      setState(() => _isRecording = false);
      return;
    }

    setState(() {
      _isRecording = false;
      _isUploading = true;
    });

    try {
      final audioService = AudioStorageService();
      final upload = await audioService.uploadRecording(localFilePath: path);

      final auth = context.read<AuthProvider>();
      final userId = auth.user?.id;
      if (userId == null) return;

      await _commentService.addComment(
        postId: widget.postId,
        userId: userId,
        storagePath: upload.storagePath,
        downloadUrl: upload.downloadUrl,
        durationSeconds: _recordingSeconds,
      );

      await _loadComments();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to post comment: $e'),
            backgroundColor: ThemeColorsProvider.of(context).error,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isUploading = false);
    }
  }

  Future<void> _playComment(Comment comment) async {
    if (_playingCommentId == comment.id) {
      await _player.stop();
      setState(() => _playingCommentId = null);
      return;
    }

    setState(() => _playingCommentId = comment.id);
    await _player.stop();
    await _player.play(UrlSource(comment.downloadUrl));
  }

  String _formatDuration(int seconds) {
    final m = (seconds ~/ 60).toString().padLeft(2, '0');
    final s = (seconds % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  @override
  Widget build(BuildContext context) {
    final colors = ThemeColorsProvider.of(context);
    return Scaffold(
      backgroundColor: colors.surface,
      appBar: AppBar(
        backgroundColor: colors.surface,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: colors.onSurface),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Voice Comments',
          style: GoogleFonts.spaceGrotesk(
            color: colors.onSurface,
            fontSize: 18,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: _isLoading
                ? Center(
                    child: CircularProgressIndicator(color: colors.primary),
                  )
                : _comments.isEmpty
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(32),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.chat_bubble_outline,
                            size: 48,
                            color: colors.onSurfaceVariant,
                          ),
                          const SizedBox(height: 12),
                          Text(
                            'No comments yet',
                            style: GoogleFonts.spaceGrotesk(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: colors.onSurface,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Be the first to leave a voice comment',
                            style: GoogleFonts.inter(
                              fontSize: 13,
                              color: colors.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: _comments.length,
                    itemBuilder: (context, index) {
                      final comment = _comments[index];
                      final isPlaying = _playingCommentId == comment.id;
                      return Container(
                        margin: const EdgeInsets.only(bottom: 12),
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: colors.surfaceContainerHigh,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 40,
                              height: 40,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: colors.surfaceContainerLowest,
                              ),
                              child: ClipOval(
                                child: comment.userPhotoUrl != null
                                    ? Image.network(
                                        comment.userPhotoUrl!,
                                        fit: BoxFit.cover,
                                      )
                                    : Icon(
                                        Icons.person,
                                        color: colors.primary,
                                        size: 20,
                                      ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    comment.userDisplayName ??
                                        comment.userUsername ??
                                        'User',
                                    style: GoogleFonts.spaceGrotesk(
                                      fontSize: 13,
                                      fontWeight: FontWeight.bold,
                                      color: colors.onSurface,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Row(
                                    children: [
                                      Icon(
                                        isPlaying
                                            ? Icons.pause_circle_filled
                                            : Icons.play_circle_outline,
                                        size: 20,
                                        color: colors.primary,
                                      ),
                                      const SizedBox(width: 6),
                                      Text(
                                        _formatDuration(
                                          comment.durationSeconds,
                                        ),
                                        style: GoogleFonts.spaceGrotesk(
                                          fontSize: 12,
                                          color: colors.onSurfaceVariant,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                            TextButton(
                              onPressed: () => _playComment(comment),
                              child: Text(
                                isPlaying ? 'Stop' : 'Play',
                                style: GoogleFonts.spaceGrotesk(
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                  color: colors.primary,
                                ),
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
          ),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: colors.surface,
              border: Border(top: BorderSide(color: colors.outlineVariant)),
            ),
            child: SafeArea(
              child: _isUploading
                  ? Center(
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: colors.primary,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            'Posting...',
                            style: GoogleFonts.inter(
                              color: colors.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    )
                  : Row(
                      children: [
                        Expanded(
                          child: Text(
                            _isRecording
                                ? 'Recording... ${_formatDuration(_recordingSeconds)}'
                                : 'Tap mic to leave a voice comment (10-60s)',
                            style: GoogleFonts.inter(
                              fontSize: 13,
                              color: _isRecording
                                  ? colors.primary
                                  : colors.onSurfaceVariant,
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        GestureDetector(
                          onTap: _isRecording
                              ? _stopRecordingAndUpload
                              : _startRecording,
                          child: Container(
                            width: 48,
                            height: 48,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: _isRecording
                                  ? colors.error
                                  : colors.primary,
                            ),
                            child: Icon(
                              _isRecording ? Icons.stop : Icons.mic,
                              color: _isRecording
                                  ? colors.onError
                                  : colors.onPrimary,
                            ),
                          ),
                        ),
                      ],
                    ),
            ),
          ),
        ],
      ),
    );
  }
}
