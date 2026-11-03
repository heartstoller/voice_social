import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../services/haptic_provider.dart';
import '../theme/app_theme_provider.dart';
import '../screens/settings_screen.dart';

class AnalogPostCard extends StatefulWidget {
  final String username;
  final String handle;
  final String timeAgo;
  final String? photoUrl;
  final String? location;
  final String? content;
  final List<double> waveformAmplitudes;
  final String? visualizerLabel;
  final int duration;
  final int commentCount;
  final int repostCount;
  final int likeCount;
  final bool isLiked;
  final bool isReposted;
  final bool showFollow;
  final bool isPlaying;
  final ValueNotifier<double>? playProgressNotifier;
  final VoidCallback? onPlayTap;
  final VoidCallback? onCommentTap;
  final VoidCallback? onRepostTap;
  final VoidCallback? onLikeTap;
  final VoidCallback? onShareTap;
  final VoidCallback? onProfileTap;
  final VoidCallback? onFollowTap;
  final VoidCallback? onMoreTap;

  const AnalogPostCard({
    super.key,
    required this.username,
    required this.handle,
    required this.timeAgo,
    this.photoUrl,
    this.location,
    this.content,
    required this.waveformAmplitudes,
    this.visualizerLabel,
    this.duration = 42,
    this.commentCount = 0,
    this.repostCount = 0,
    this.likeCount = 0,
    this.isLiked = false,
    this.isReposted = false,
    this.showFollow = false,
    this.isPlaying = false,
    this.playProgressNotifier,
    this.onPlayTap,
    this.onCommentTap,
    this.onRepostTap,
    this.onLikeTap,
    this.onShareTap,
    this.onProfileTap,
    this.onFollowTap,
    this.onMoreTap,
  });

  @override
  State<AnalogPostCard> createState() => _AnalogPostCardState();
}

class _AnalogPostCardState extends State<AnalogPostCard> {
  late bool _isLiked;
  late bool _isReposted;

  ThemeColors get _c => ThemeColorsProvider.of(context);

  @override
  void initState() {
    super.initState();
    _isLiked = widget.isLiked;
    _isReposted = widget.isReposted;
  }

  @override
  void didUpdateWidget(AnalogPostCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isLiked != oldWidget.isLiked) {
      _isLiked = widget.isLiked;
    }
    if (widget.isReposted != oldWidget.isReposted) {
      _isReposted = widget.isReposted;
    }
  }

  void _handleLike() {
    context.read<HapticProvider>().light();
    setState(() => _isLiked = !_isLiked);
    widget.onLikeTap?.call();
  }

  void _handleRepost() {
    context.read<HapticProvider>().medium();
    setState(() => _isReposted = !_isReposted);
    widget.onRepostTap?.call();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: _c.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: _c.onSurface.withAlpha(13),
            blurRadius: 30,
            offset: const Offset(0, 10),
          ),
          BoxShadow(
            color: _c.onSurface.withAlpha(5),
            blurRadius: 3,
            offset: const Offset(0, 1),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildHeader(),
          if (widget.content != null) ...[
            const SizedBox(height: 16),
            Text(
              widget.content!,
              style: GoogleFonts.inter(
                color: _c.onSurface,
                fontSize: 14,
                height: 1.6,
              ),
            ),
          ],
          const SizedBox(height: 24),
          _buildVisualizer(),
          const SizedBox(height: 20),
          _buildControls(),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        GestureDetector(
          onTap: widget.onProfileTap,
          child: Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: _c.surfaceVariant, width: 2),
              color: _c.surfaceContainerHighest,
            ),
            child: ClipOval(
              child: widget.photoUrl != null
                  ? Image.network(widget.photoUrl!, fit: BoxFit.cover)
                  : Icon(Icons.person, color: _c.onSurfaceVariant, size: 24),
            ),
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  GestureDetector(
                    onTap: widget.onProfileTap,
                    child: Text(
                      widget.username,
                      style: GoogleFonts.spaceGrotesk(
                        fontWeight: FontWeight.bold,
                        color: _c.onSurface,
                        fontSize: 16,
                        letterSpacing: -0.5,
                      ),
                    ),
                  ),
                  if (widget.showFollow) ...[
                    const SizedBox(width: 8),
                    GestureDetector(
                      onTap: widget.onFollowTap,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          border: Border.all(color: _c.onSurface.withAlpha(26)),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          'Follow',
                          style: GoogleFonts.spaceGrotesk(
                            fontSize: 9,
                            fontWeight: FontWeight.bold,
                            color: _c.onSurfaceVariant,
                            letterSpacing: 1,
                          ),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 2),
              Text(
                '${widget.timeAgo} ago${widget.location != null ? ' • ${widget.location}' : ''}',
                style: GoogleFonts.spaceGrotesk(
                  fontSize: 10,
                  color: _c.onSurfaceVariant,
                  letterSpacing: 0.5,
                ),
              ),
            ],
          ),
        ),
        Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              '0:${widget.duration.toString().padLeft(2, '0')}s',
              style: GoogleFonts.spaceGrotesk(
                fontSize: 10,
                color: _c.onSurfaceVariant,
              ),
            ),
            // if (widget.onMoreTap != null) ...[
            //   const SizedBox(height: 6),
            //   GestureDetector(
            //     onTap: widget.onMoreTap,
            //     child: Icon(
            //       Icons.more_horiz,
            //       color: _c.onSurfaceVariant,
            //       size: 18,
            //     ),
            //   ),
            // ],
          ],
        ),
      ],
    );
  }

  Widget _buildVisualizer() {
    final amplitudes = widget.waveformAmplitudes;

    Widget buildBars(double progress) {
      final playedCount = widget.isPlaying
          ? (amplitudes.length * progress).round().clamp(0, amplitudes.length)
          : 0;
      return Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: List.generate(amplitudes.length, (i) {
          final isPlayed = i < playedCount;
          return _LEDBar(
            amplitude: amplitudes[i],
            color: isPlayed ? _c.primaryContainer : _c.primary,
            isPlayed: isPlayed,
          );
        }),
      );
    }

    return SizedBox(
      height: 96,
      child: Stack(
        children: [
          if (widget.playProgressNotifier != null)
            ValueListenableBuilder<double>(
              valueListenable: widget.playProgressNotifier!,
              builder: (_, value, __) => buildBars(value),
            )
          else
            buildBars(0.0),
          Positioned(
            right: 0,
            bottom: 0,
            child: Text(
              widget.visualizerLabel ?? '',
              style: GoogleFonts.spaceGrotesk(
                fontSize: 9,
                color: _c.primary.withAlpha(102),
                letterSpacing: 3,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildControls() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          children: [
            _RecessedActionButton(
              icon: _isLiked ? Icons.favorite : Icons.favorite_border,
              color: _isLiked ? const Color(0xFFef4444) : _c.outline,
              onTap: _handleLike,
            ),
            const SizedBox(width: 12),
            _RecessedActionButton(
              icon: Icons.sync,
              color: _isReposted ? _c.primary : _c.outline,
              onTap: _handleRepost,
            ),
            const SizedBox(width: 12),
            _RecessedActionButton(
              icon: Icons.chat_bubble,
              color: _c.outline,
              onTap: widget.onCommentTap,
            ),
            const SizedBox(width: 12),
            _RecessedActionButton(
              icon: Icons.more_horiz,
              color: _c.outline,
              onTap: widget.onMoreTap,
            ),
          ],
        ),
        GestureDetector(
          onTap: widget.onPlayTap,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: widget.isPlaying
                    ? [_c.error, _c.error.withAlpha(179)]
                    : [_c.primary, _c.primaryContainer],
              ),
              boxShadow: [
                BoxShadow(
                  color: widget.isPlaying
                      ? _c.error.withAlpha(51)
                      : _c.primary.withAlpha(51),
                  blurRadius: 8,
                ),
              ],
            ),
            child: Row(
              children: [
                Icon(
                  widget.isPlaying ? Icons.stop : Icons.play_arrow,
                  color: _c.onPrimary,
                  size: 18,
                ),
                const SizedBox(width: 4),
                Text(
                  widget.isPlaying ? 'STOP' : 'LISTEN',
                  style: GoogleFonts.spaceGrotesk(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: _c.onPrimary,
                    letterSpacing: 1,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _LEDBar extends StatelessWidget {
  final double amplitude;
  final Color color;
  final bool isPlayed;

  const _LEDBar({
    required this.amplitude,
    required this.color,
    this.isPlayed = false,
  });

  @override
  Widget build(BuildContext context) {
    final height = 48 * amplitude.clamp(0.1, 1.0);
    final opacity = amplitude < 0.3
        ? 0.3
        : amplitude < 0.5
        ? 0.5
        : 1.0;

    return Container(
      width: 6,
      height: height,
      decoration: BoxDecoration(
        color: isPlayed ? color : null,
        gradient: isPlayed
            ? null
            : LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  color.withAlpha((opacity * 51).toInt()),
                  color.withAlpha((opacity * 255).toInt()),
                ],
              ),
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(1),
          topRight: Radius.circular(1),
        ),
        boxShadow: amplitude > 0.6
            ? [BoxShadow(color: color.withAlpha(77), blurRadius: 8)]
            : null,
      ),
    );
  }
}

class _RecessedActionButton extends StatefulWidget {
  final IconData icon;
  final Color color;
  final VoidCallback? onTap;

  const _RecessedActionButton({
    required this.icon,
    required this.color,
    this.onTap,
  });

  @override
  State<_RecessedActionButton> createState() => _RecessedActionButtonState();
}

class _RecessedActionButtonState extends State<_RecessedActionButton> {
  bool _isPressed = false;

  ThemeColors get _c => ThemeColorsProvider.of(context);

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => setState(() => _isPressed = true),
      onTapUp: (_) {
        setState(() => _isPressed = false);
        widget.onTap?.call();
      },
      onTapCancel: () => setState(() => _isPressed = false),
      child: AnimatedScale(
        scale: _isPressed ? 0.9 : 1.0,
        duration: const Duration(milliseconds: 100),
        child: Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [_c.surfaceContainerLow, _c.surfaceContainerLowest],
            ),
            boxShadow: _isPressed
                ? [
                    BoxShadow(
                      color: _c.onSurface.withAlpha(26),
                      blurRadius: 4,
                      offset: const Offset(0, 1),
                    ),
                  ]
                : [
                    BoxShadow(
                      color: Colors.white.withAlpha(204),
                      offset: const Offset(1, 1),
                      blurRadius: 2,
                    ),
                    BoxShadow(
                      color: _c.onSurface.withAlpha(26),
                      offset: const Offset(-1, -1),
                      blurRadius: 3,
                    ),
                  ],
          ),
          child: Icon(widget.icon, color: widget.color, size: 18),
        ),
      ),
    );
  }
}
