import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:permission_handler/permission_handler.dart';
import '../theme/app_theme_provider.dart';
import '../services/audio_recorder_service.dart';
import '../widgets/waveform_visualizer.dart';
import 'settings_screen.dart';

class RecordScreen extends StatefulWidget {
  final VoidCallback? onBack;
  final VoidCallback? onComplete;
  final String? recordingPath;

  const RecordScreen({
    super.key,
    this.onBack,
    this.onComplete,
    this.recordingPath,
  });

  @override
  State<RecordScreen> createState() => _RecordScreenState();
}

class _RecordScreenState extends State<RecordScreen>
    with TickerProviderStateMixin {
  final AudioRecorderService _recorderService = AudioRecorderService();

  bool _isRecording = false;
  bool _isPaused = false;
  bool _hasPermission = false;
  int _recordingSeconds = 0;
  Timer? _timer;
  String? _savedRecordingPath;

  late AnimationController _pulseController;
  late Animation<double> _pulseAnimation;
  late AnimationController _waveController;
  late List<double> _liveWaveform;

  StreamSubscription<double>? _amplitudeSubscription;
  final List<List<double>> _waveformHistory = [];
  static const int _maxWaveformBars = 20;

  ThemeColors get _c => ThemeColorsProvider.of(context);

  @override
  void initState() {
    super.initState();
    _liveWaveform = List.generate(_maxWaveformBars, (_) => 0.1);
    _checkPermissions();

    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    );
    _pulseAnimation = Tween<double>(begin: 1.0, end: 1.15).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );
    _waveController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 150),
    );
  }

  @override
  void dispose() {
    _timer?.cancel();
    _amplitudeSubscription?.cancel();
    _pulseController.dispose();
    _waveController.dispose();
    _recorderService.dispose();
    super.dispose();
  }

  Future<void> _checkPermissions() async {
    final hasPermission = await _recorderService.hasPermission();
    setState(() => _hasPermission = hasPermission);
    if (!hasPermission) {
      _requestPermissions();
    }
  }

  Future<void> _requestPermissions() async {
    final granted = await _recorderService.requestPermissions();
    setState(() => _hasPermission = granted);
  }

  Future<void> _startRecording() async {
    final started = await _recorderService.startRecording();
    if (started) {
      setState(() {
        _isRecording = true;
        _recordingSeconds = 0;
        _waveformHistory.clear();
        _liveWaveform = List.generate(_maxWaveformBars, (_) => 0.1);
      });

      _pulseController.repeat(reverse: true);

      _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
        if (!_isPaused) {
          setState(() {
            _recordingSeconds++;
            _addWaveformSnapshot();
          });
        }
      });

      _amplitudeSubscription = _recorderService.amplitudeStream.listen((
        amplitude,
      ) {
        if (!_isPaused) {
          _updateLiveWaveform(amplitude);
        }
      });
    } else {
      _showPermissionDeniedDialog();
    }
  }

  void _updateLiveWaveform(double amplitude) {
    setState(() {
      for (int i = 0; i < _maxWaveformBars - 1; i++) {
        _liveWaveform[i] = _liveWaveform[i + 1];
      }
      _liveWaveform[_maxWaveformBars - 1] = amplitude.clamp(0.1, 1.0);
    });
  }

  void _addWaveformSnapshot() {
    _waveformHistory.add(List.from(_liveWaveform));
    if (_waveformHistory.length > 50) {
      _waveformHistory.removeAt(0);
    }
  }

  Future<void> _stopRecording() async {
    _timer?.cancel();
    _amplitudeSubscription?.cancel();
    _pulseController.stop();
    _pulseController.reset();

    final path = await _recorderService.stopRecording();
    setState(() {
      _isRecording = false;
      _isPaused = false;
      _savedRecordingPath = path;
    });
  }

  Future<void> _pauseRecording() async {
    await _recorderService.pauseRecording();
    setState(() => _isPaused = true);
  }

  Future<void> _resumeRecording() async {
    await _recorderService.resumeRecording();
    setState(() => _isPaused = false);
  }

  Future<void> _cancelRecording() async {
    _timer?.cancel();
    _amplitudeSubscription?.cancel();
    _pulseController.stop();
    _pulseController.reset();
    await _recorderService.cancelRecording();
    setState(() {
      _isRecording = false;
      _isPaused = false;
      _liveWaveform = List.generate(_maxWaveformBars, (_) => 0.1);
      _waveformHistory.clear();
    });
  }

  void _toggleRecording() async {
    if (_isRecording) {
      await _stopRecording();
    } else {
      await _startRecording();
    }
  }

  String _formatTime(int seconds) {
    final minutes = seconds ~/ 60;
    final secs = seconds % 60;
    return '${minutes.toString().padLeft(2, '0')}:${secs.toString().padLeft(2, '0')}';
  }

  void _postTape() {
    widget.onComplete?.call();
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _c.surface,
      appBar: AppBar(
        backgroundColor: _c.surface,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.close, color: _c.onSurface),
          onPressed: () {
            if (_isRecording) {
              _showDiscardDialog();
            } else {
              widget.onBack?.call();
              Navigator.of(context).pop();
            }
          },
        ),
        title: Text(
          _isRecording
              ? 'Recording...'
              : (_savedRecordingPath != null ? 'Preview' : 'New Tape'),
          style: GoogleFonts.spaceGrotesk(
            color: _c.onSurface,
            fontSize: 18,
            fontWeight: FontWeight.w600,
          ),
        ),
        centerTitle: true,
        actions: [
          if (_isRecording && !_isPaused)
            TextButton(
              onPressed: _pauseRecording,
              child: Text(
                'Pause',
                style: GoogleFonts.spaceGrotesk(
                  color: _c.tertiary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            )
          else if (_isRecording && _isPaused)
            TextButton(
              onPressed: _resumeRecording,
              child: Text(
                'Resume',
                style: GoogleFonts.spaceGrotesk(
                  color: _c.primary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                if (!_hasPermission) _buildPermissionRequest(),
                _buildRecordingVisualizer(),
                const SizedBox(height: 32),
                _buildLiveWaveform(),
                const SizedBox(height: 32),
                _buildControls(),
                const SizedBox(height: 32),
                if (_isRecording && _recordingSeconds > 0)
                  _buildWaveformPreview(),
                if (!_isRecording && _savedRecordingPath == null) ...[
                  const SizedBox(height: 24),
                  _buildRecordingSettings(),
                ],
                if (_savedRecordingPath != null) ...[
                  const SizedBox(height: 24),
                  _buildRecordingPreview(),
                ],
                const SizedBox(height: 32),
                _buildPostButton(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPermissionRequest() {
    return Container(
      margin: const EdgeInsets.only(bottom: 24),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: _c.errorContainer.withAlpha(51),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: _c.error.withAlpha(77)),
      ),
      child: Column(
        children: [
          Icon(Icons.mic_off, color: _c.error, size: 48),
          const SizedBox(height: 12),
          Text(
            'Microphone Access Required',
            style: GoogleFonts.spaceGrotesk(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: _c.error,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'To record voice tapes, we need access to your microphone.',
            textAlign: TextAlign.center,
            style: GoogleFonts.workSans(
              fontSize: 13,
              color: _c.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: _requestPermissions,
            style: ElevatedButton.styleFrom(
              backgroundColor: _c.error,
              foregroundColor: _c.onError,
            ),
            child: const Text('Grant Permission'),
          ),
        ],
      ),
    );
  }

  Widget _buildRecordingVisualizer() {
    return AnimatedBuilder(
      animation: _pulseAnimation,
      builder: (context, child) {
        return Transform.scale(
          scale: _isRecording && !_isPaused ? _pulseAnimation.value : 1.0,
          child: child,
        );
      },
      child: Container(
        width: 180,
        height: 180,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: _c.surfaceContainerHigh,
          border: Border.all(
            color: _isRecording
                ? (_isPaused ? _c.tertiary : _c.primary)
                : _c.outlineVariant,
            width: 4,
          ),
          boxShadow: _isRecording
              ? [
                  BoxShadow(
                    color: (_isPaused ? _c.tertiary : _c.primary).withAlpha(77),
                    blurRadius: 30,
                    spreadRadius: 10,
                  ),
                ]
              : null,
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              _isRecording
                  ? (_isPaused ? Icons.pause : Icons.mic)
                  : (_savedRecordingPath != null
                        ? Icons.check
                        : Icons.mic_none),
              size: 56,
              color: _isRecording
                  ? (_isPaused ? _c.tertiary : _c.primary)
                  : (_savedRecordingPath != null
                        ? _c.secondary
                        : _c.onSurfaceVariant),
            ),
            const SizedBox(height: 8),
            AnimatedDefaultTextStyle(
              duration: const Duration(milliseconds: 200),
              style: GoogleFonts.spaceGrotesk(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: _isRecording
                    ? (_isPaused ? _c.tertiary : _c.primary)
                    : (_savedRecordingPath != null
                          ? _c.secondary
                          : _c.onSurfaceVariant),
              ),
              child: Text(_formatTime(_recordingSeconds)),
            ),
            if (_isRecording)
              AnimatedOpacity(
                opacity: _isPaused ? 1.0 : 0.0,
                duration: const Duration(milliseconds: 200),
                child: Text(
                  'PAUSED',
                  style: GoogleFonts.spaceGrotesk(
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    color: _c.tertiary,
                    letterSpacing: 2,
                  ),
                ),
              ),
            if (_savedRecordingPath != null)
              Text(
                'SAVED',
                style: GoogleFonts.spaceGrotesk(
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                  color: _c.secondary,
                  letterSpacing: 2,
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildLiveWaveform() {
    return Container(
      height: 80,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: _c.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: _c.outlineVariant.withAlpha(51)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x99000000),
            offset: Offset(0, 2),
            blurRadius: 4,
            spreadRadius: -1,
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: List.generate(_maxWaveformBars, (index) {
          final amplitude = _liveWaveform[index];
          final isHigh = amplitude > 0.6;
          return AnimatedContainer(
            duration: const Duration(milliseconds: 100),
            width: 8,
            height: 56 * amplitude.clamp(0.1, 1.0),
            decoration: BoxDecoration(
              color: isHigh
                  ? _c.primary
                  : _c.primary.withAlpha((amplitude * 255).toInt()),
              borderRadius: BorderRadius.circular(4),
              boxShadow: isHigh
                  ? [
                      BoxShadow(
                        color: _c.primary.withAlpha(77),
                        blurRadius: 8,
                        spreadRadius: -2,
                      ),
                    ]
                  : null,
            ),
          );
        }),
      ),
    );
  }

  Widget _buildControls() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (_isRecording) ...[
          _ControlButton(
            icon: Icons.delete_outline,
            label: 'Discard',
            color: _c.error,
            onTap: _showDiscardDialog,
          ),
          const SizedBox(width: 32),
        ],
        if (_savedRecordingPath != null) ...[
          _ControlButton(
            icon: Icons.refresh,
            label: 'Re-record',
            color: _c.tertiary,
            onTap: () {
              setState(() {
                _savedRecordingPath = null;
                _liveWaveform = List.generate(_maxWaveformBars, (_) => 0.1);
                _waveformHistory.clear();
                _recordingSeconds = 0;
              });
            },
          ),
          const SizedBox(width: 32),
        ],
        _MainRecordButton(
          isRecording: _isRecording,
          isPaused: _isPaused,
          onTap: _toggleRecording,
        ),
        if (_isRecording) ...[
          const SizedBox(width: 32),
          _ControlButton(
            icon: _isPaused ? Icons.play_arrow : Icons.pause,
            label: _isPaused ? 'Resume' : 'Pause',
            color: _c.secondary,
            onTap: _isPaused ? _resumeRecording : _pauseRecording,
          ),
        ],
      ],
    );
  }

  Widget _buildWaveformPreview() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Recording Preview',
              style: GoogleFonts.spaceGrotesk(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: _c.secondary,
                letterSpacing: 1,
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: _c.tertiary.withAlpha(26),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                '${_waveformHistory.length} segments',
                style: GoogleFonts.spaceGrotesk(
                  fontSize: 10,
                  color: _c.tertiary,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Container(
          height: 48,
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: _c.surfaceContainerLowest,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Row(
            children: _waveformHistory.take(30).map((waveform) {
              return Expanded(
                child: Container(
                  margin: const EdgeInsets.symmetric(horizontal: 1),
                  child: WaveformVisualizer(
                    amplitudes: waveform,
                    compact: true,
                    height: 32,
                  ),
                ),
              );
            }).toList(),
          ),
        ),
      ],
    );
  }

  Widget _buildRecordingSettings() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: _c.surfaceContainer,
        borderRadius: BorderRadius.circular(12),
        border: Border(left: BorderSide(color: _c.primary, width: 3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'RECORDING SETTINGS',
            style: GoogleFonts.spaceGrotesk(
              fontSize: 10,
              fontWeight: FontWeight.bold,
              color: _c.secondary,
              letterSpacing: 1.5,
            ),
          ),
          const SizedBox(height: 16),
          _SettingRow(
            icon: Icons.high_quality,
            label: 'Format',
            value: 'AAC (M4A)',
          ),
          const SizedBox(height: 12),
          _SettingRow(icon: Icons.speed, label: 'Bit Rate', value: '128 kbps'),
          const SizedBox(height: 12),
          _SettingRow(
            icon: Icons.graphic_eq,
            label: 'Sample Rate',
            value: '44.1 kHz',
          ),
          const SizedBox(height: 12),
          _SettingRow(icon: Icons.mic, label: 'Channels', value: 'Mono'),
        ],
      ),
    );
  }

  Widget _buildRecordingPreview() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: _c.surfaceContainer,
        borderRadius: BorderRadius.circular(12),
        border: Border(left: BorderSide(color: _c.secondary, width: 3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.save, color: _c.secondary, size: 18),
              const SizedBox(width: 8),
              Text(
                'Recording Saved',
                style: GoogleFonts.spaceGrotesk(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: _c.secondary,
                  letterSpacing: 1,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Duration',
                      style: GoogleFonts.spaceGrotesk(
                        fontSize: 10,
                        color: _c.onSurfaceVariant,
                      ),
                    ),
                    Text(
                      _formatTime(_recordingSeconds),
                      style: GoogleFonts.spaceGrotesk(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: _c.primary,
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Format',
                      style: GoogleFonts.spaceGrotesk(
                        fontSize: 10,
                        color: _c.onSurfaceVariant,
                      ),
                    ),
                    Text(
                      'AAC / M4A',
                      style: GoogleFonts.spaceGrotesk(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: _c.primary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            'File: ${_savedRecordingPath?.split('/').last ?? 'Unknown'}',
            style: GoogleFonts.spaceGrotesk(
              fontSize: 10,
              color: _c.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPostButton() {
    final canPost =
        (_isRecording && _recordingSeconds > 0) || _savedRecordingPath != null;
    return Column(
      children: [
        SizedBox(
          width: double.infinity,
          height: 52,
          child: ElevatedButton(
            onPressed: canPost ? _postTape : null,
            style: ElevatedButton.styleFrom(
              backgroundColor: _c.primaryContainer,
              disabledBackgroundColor: _c.surfaceContainerHighest,
              foregroundColor: _c.onPrimaryContainer,
              disabledForegroundColor: _c.onSurfaceVariant.withAlpha(128),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              elevation: canPost ? 4 : 0,
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.send,
                  size: 20,
                  color: canPost
                      ? _c.onPrimaryContainer
                      : _c.onSurfaceVariant.withAlpha(128),
                ),
                const SizedBox(width: 8),
                Text(
                  'Post Tape',
                  style: GoogleFonts.spaceGrotesk(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1,
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        Text(
          canPost
              ? 'Your tape will be visible to followers'
              : 'Record something to post',
          style: GoogleFonts.workSans(
            fontSize: 12,
            color: _c.onSurfaceVariant.withAlpha(179),
          ),
        ),
      ],
    );
  }

  void _showDiscardDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: _c.surfaceContainerHigh,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        title: Text(
          'Discard Recording?',
          style: GoogleFonts.spaceGrotesk(
            color: _c.onSurface,
            fontWeight: FontWeight.bold,
          ),
        ),
        content: Text(
          'Your recording will be lost. This action cannot be undone.',
          style: GoogleFonts.workSans(color: _c.onSurfaceVariant),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              'Cancel',
              style: GoogleFonts.spaceGrotesk(color: _c.secondary),
            ),
          ),
          ElevatedButton(
            onPressed: () async {
              final navigator = Navigator.of(context);
              navigator.pop();
              await _cancelRecording();
              widget.onBack?.call();
              navigator.pop();
            },
            style: ElevatedButton.styleFrom(backgroundColor: _c.error),
            child: Text(
              'Discard',
              style: GoogleFonts.spaceGrotesk(
                color: _c.onError,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showPermissionDeniedDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: _c.surfaceContainerHigh,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        title: Text(
          'Permission Denied',
          style: GoogleFonts.spaceGrotesk(
            color: _c.error,
            fontWeight: FontWeight.bold,
          ),
        ),
        content: Text(
          'Microphone access is required to record voice tapes. Please enable it in your device settings.',
          style: GoogleFonts.workSans(color: _c.onSurfaceVariant),
        ),
        actions: [
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              openAppSettings();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: _c.primaryContainer,
            ),
            child: Text(
              'Open Settings',
              style: GoogleFonts.spaceGrotesk(
                color: _c.onPrimaryContainer,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _MainRecordButton extends StatefulWidget {
  final bool isRecording;
  final bool isPaused;
  final VoidCallback onTap;

  const _MainRecordButton({
    required this.isRecording,
    required this.isPaused,
    required this.onTap,
  });

  @override
  State<_MainRecordButton> createState() => _MainRecordButtonState();
}

class _MainRecordButtonState extends State<_MainRecordButton>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 100),
    );
    _scaleAnimation = Tween<double>(
      begin: 1.0,
      end: 0.95,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => _controller.forward(),
      onTapUp: (_) {
        _controller.reverse();
        widget.onTap();
      },
      onTapCancel: () => _controller.reverse(),
      child: AnimatedBuilder(
        animation: _scaleAnimation,
        builder: (context, child) {
          return Transform.scale(scale: _scaleAnimation.value, child: child);
        },
        child: Container(
          width: 72,
          height: 72,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: widget.isRecording
                ? ThemeColorsProvider.of(context).error
                : ThemeColorsProvider.of(context).primaryContainer,
            boxShadow: [
              BoxShadow(
                color:
                    (widget.isRecording
                            ? ThemeColorsProvider.of(context).error
                            : ThemeColorsProvider.of(context).primaryContainer)
                        .withAlpha(128),
                blurRadius: 20,
                spreadRadius: 5,
              ),
            ],
          ),
          child: Icon(
            widget.isRecording ? Icons.stop : Icons.fiber_manual_record,
            size: 36,
            color: widget.isRecording
                ? ThemeColorsProvider.of(context).onError
                : ThemeColorsProvider.of(context).onPrimaryContainer,
          ),
        ),
      ),
    );
  }
}

class _ControlButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _ControlButton({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: color.withAlpha(26),
              border: Border.all(color: color.withAlpha(77)),
            ),
            child: Icon(icon, color: color, size: 24),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: GoogleFonts.spaceGrotesk(
              fontSize: 9,
              color: color,
              letterSpacing: 0.5,
            ),
          ),
        ],
      ),
    );
  }
}

class _SettingRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _SettingRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    final colors = ThemeColorsProvider.of(context);
    return Row(
      children: [
        Icon(icon, color: colors.onSurfaceVariant, size: 18),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            label,
            style: GoogleFonts.workSans(
              fontSize: 13,
              color: colors.onSurfaceVariant,
            ),
          ),
        ),
        Text(
          value,
          style: GoogleFonts.spaceGrotesk(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: colors.primary,
          ),
        ),
      ],
    );
  }
}
