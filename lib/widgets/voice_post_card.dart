import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/app_theme_provider.dart';
import '../screens/settings_screen.dart';
import 'waveform_visualizer.dart';

enum VoicePostType { standard, verified, quote }

class VoicePostCard extends StatefulWidget {
  final String username;
  final String handle;
  final String timeAgo;
  final String? content;
  final List<double> waveformAmplitudes;
  final VoicePostType type;
  final int commentCount;
  final int retapeCount;
  final int likeCount;
  final bool isLive;
  final bool hasStats;
  final int? sampleRate;
  final String? statsLabel;
  final VoidCallback? onPlayTap;
  final VoidCallback? onCommentTap;
  final VoidCallback? onRetapeTap;
  final VoidCallback? onLikeTap;
  final VoidCallback? onShareTap;
  final VoidCallback? onProfileTap;
  final VoidCallback? onMoreTap;

  const VoicePostCard({
    super.key,
    required this.username,
    required this.handle,
    required this.timeAgo,
    this.content,
    required this.waveformAmplitudes,
    this.type = VoicePostType.standard,
    this.commentCount = 0,
    this.retapeCount = 0,
    this.likeCount = 0,
    this.isLive = false,
    this.hasStats = false,
    this.sampleRate,
    this.statsLabel,
    this.onPlayTap,
    this.onCommentTap,
    this.onRetapeTap,
    this.onLikeTap,
    this.onShareTap,
    this.onProfileTap,
    this.onMoreTap,
  });

  @override
  State<VoicePostCard> createState() => _VoicePostCardState();
}

class _VoicePostCardState extends State<VoicePostCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _likeAnimController;
  late Animation<double> _likeAnimation;
  bool _isLiked = false;
  bool _isRetaped = false;

  ThemeColors get _c => ThemeColorsProvider.of(context);

  @override
  void initState() {
    super.initState();
    _likeAnimController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 200),
    );
    _likeAnimation = Tween<double>(begin: 1.0, end: 1.3).animate(
      CurvedAnimation(parent: _likeAnimController, curve: Curves.elasticOut),
    );
  }

  @override
  void dispose() {
    _likeAnimController.dispose();
    super.dispose();
  }

  void _handleLike() {
    setState(() => _isLiked = !_isLiked);
    if (_isLiked) {
      _likeAnimController.forward().then((_) => _likeAnimController.reverse());
    }
    widget.onLikeTap?.call();
  }

  void _handleRetape() {
    setState(() => _isRetaped = !_isRetaped);
    widget.onRetapeTap?.call();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: _c.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(8),
        border: Border(top: BorderSide(color: _c.outlineVariant, width: 0.5)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x33000000),
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildHeader(),
          if (widget.content != null) ...[
            const SizedBox(height: 8),
            Text(
              widget.content!,
              style: GoogleFonts.workSans(
                color: _c.onSurfaceVariant,
                fontSize: 14,
                height: 1.4,
              ),
            ),
          ],
          if (widget.hasStats && widget.sampleRate != null) ...[
            const SizedBox(height: 12),
            _buildStats(),
          ],
          const SizedBox(height: 12),
          GestureDetector(
            onTap: widget.onPlayTap,
            child: widget.waveformAmplitudes.length > 12
                ? WaveformVisualizer(
                    amplitudes: widget.waveformAmplitudes,
                    compact: true,
                  )
                : widget.waveformAmplitudes.length > 7
                ? CompactWaveformVisualizer(
                    amplitudes: widget.waveformAmplitudes,
                  )
                : MiniWaveformVisualizer(amplitudes: widget.waveformAmplitudes),
          ),
          const SizedBox(height: 12),
          _buildActions(),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        GestureDetector(onTap: widget.onProfileTap, child: _buildAvatar()),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              GestureDetector(
                onTap: widget.onProfileTap,
                child: Row(
                  children: [
                    Text(
                      widget.username,
                      style: GoogleFonts.spaceGrotesk(
                        fontWeight: FontWeight.bold,
                        color: _c.onSurface,
                        fontSize: 14,
                      ),
                    ),
                    if (widget.type == VoicePostType.verified) ...[
                      const SizedBox(width: 4),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 4,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: _c.secondary.withAlpha(26),
                          borderRadius: BorderRadius.circular(4),
                          border: Border.all(color: _c.secondary.withAlpha(51)),
                        ),
                        child: Text(
                          'Verified Link',
                          style: GoogleFonts.spaceGrotesk(
                            fontSize: 8,
                            color: _c.secondary,
                            letterSpacing: 0.5,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 2),
              Text(
                '@${widget.handle} • ${widget.timeAgo}',
                style: GoogleFonts.spaceGrotesk(
                  fontSize: 10,
                  color: _c.secondary.withAlpha(153),
                  letterSpacing: 1,
                ),
              ),
            ],
          ),
        ),
        GestureDetector(
          onTap: widget.onMoreTap,
          child: Icon(Icons.more_horiz, color: _c.outlineVariant, size: 18),
        ),
      ],
    );
  }

  Widget _buildAvatar() {
    final Color borderColor = widget.type == VoicePostType.verified
        ? _c.secondary.withAlpha(102)
        : _c.primary.withAlpha(102);

    return Container(
      width: 40,
      height: 40,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: _c.surfaceContainerLowest,
        border: Border.all(color: borderColor, width: 2),
        boxShadow: [BoxShadow(color: _c.primary.withAlpha(51), blurRadius: 5)],
      ),
      child: ClipOval(
        child: ColorFiltered(
          colorFilter: widget.type == VoicePostType.quote
              ? const ColorFilter.matrix([
                  0.3,
                  0,
                  0,
                  0,
                  0,
                  0,
                  0.3,
                  0,
                  0,
                  0,
                  0,
                  0,
                  0.3,
                  0,
                  0,
                  0,
                  0,
                  0,
                  1,
                  0,
                ])
              : const ColorFilter.mode(Colors.transparent, BlendMode.multiply),
          child: Container(
            color: _c.surfaceContainerHighest,
            child: Icon(Icons.person, color: _c.onSurfaceVariant, size: 20),
          ),
        ),
      ),
    );
  }

  Widget _buildStats() {
    return Row(
      children: [
        Expanded(
          child: Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: _c.surfaceContainerLowest,
              borderRadius: BorderRadius.circular(8),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x99000000),
                  offset: Offset(0, 2),
                  blurRadius: 4,
                  spreadRadius: -1,
                ),
              ],
            ),
            child: Column(
              children: [
                Text(
                  '${widget.sampleRate}',
                  style: GoogleFonts.spaceGrotesk(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: _c.primary,
                  ),
                ),
                Text(
                  'Sample Rate (kHz)',
                  style: GoogleFonts.spaceGrotesk(
                    fontSize: 7,
                    color: _c.secondary,
                    letterSpacing: 1,
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: _c.surfaceContainerLowest,
              borderRadius: BorderRadius.circular(8),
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
              children: [
                Expanded(
                  child: Container(
                    height: 16,
                    decoration: BoxDecoration(
                      color: _c.secondary.withAlpha(26),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Stack(
                      children: [
                        Container(width: 32, color: _c.secondary.withAlpha(77)),
                        Positioned(
                          left: 32,
                          top: 0,
                          bottom: 0,
                          child: Container(width: 1, color: _c.primary),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  widget.statsLabel ?? '',
                  style: GoogleFonts.spaceGrotesk(
                    fontSize: 8,
                    color: _c.secondary,
                    letterSpacing: 0.5,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildActions() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          children: [
            _ActionButton(
              icon: Icons.chat_bubble_outline,
              count: widget.commentCount,
              color: _c.secondary,
              countColor: _c.secondary,
              onTap: widget.onCommentTap,
              label: 'Comment',
            ),
            const SizedBox(width: 12),
            _ActionButton(
              icon: Icons.replay,
              count: widget.retapeCount,
              color: _isRetaped ? _c.tertiary : _c.primary,
              countColor: _isRetaped ? _c.tertiary : _c.primary,
              onTap: _handleRetape,
              label: 'Re-Tape',
            ),
            const SizedBox(width: 12),
            _ActionButton(
              icon: Icons.favorite_border,
              filledIcon: Icons.favorite,
              count: widget.likeCount + (_isLiked ? 1 : 0),
              color: _isLiked ? const Color(0xFFef4444) : _c.primary,
              countColor: _isLiked ? const Color(0xFFef4444) : _c.primary,
              onTap: _handleLike,
              label: 'Like',
              isAnimated: _isLiked,
              animValue: _likeAnimation.value,
            ),
          ],
        ),
        if (widget.isLive)
          Row(
            children: [
              Container(
                width: 6,
                height: 6,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: _c.tertiary,
                ),
              ),
              const SizedBox(width: 4),
              Text(
                'Live',
                style: GoogleFonts.spaceGrotesk(
                  fontSize: 8,
                  color: _c.tertiary,
                  letterSpacing: 1,
                ),
              ),
            ],
          )
        else
          GestureDetector(
            onTap: widget.onShareTap,
            child: Container(
              padding: const EdgeInsets.all(8),
              child: Icon(
                Icons.share,
                color: _c.secondary.withAlpha(77),
                size: 18,
              ),
            ),
          ),
      ],
    );
  }
}

class _ActionButton extends StatelessWidget {
  final IconData icon;
  final IconData? filledIcon;
  final int count;
  final Color color;
  final Color countColor;
  final VoidCallback? onTap;
  final String label;
  final bool isAnimated;
  final double animValue;

  const _ActionButton({
    required this.icon,
    this.filledIcon,
    required this.count,
    required this.color,
    required this.countColor,
    this.onTap,
    required this.label,
    this.isAnimated = false,
    this.animValue = 1.0,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedScale(
        scale: 1.0,
        duration: const Duration(milliseconds: 100),
        child: Row(
          children: [
            Transform.scale(
              scale: isAnimated ? animValue : 1.0,
              child: Icon(
                isAnimated && filledIcon != null ? filledIcon : icon,
                color: color,
                size: 18,
              ),
            ),
            const SizedBox(width: 4),
            Text(
              _formatCount(count),
              style: GoogleFonts.spaceGrotesk(
                fontSize: 9,
                color: countColor,
                letterSpacing: 1,
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _formatCount(int count) {
    if (count >= 1000) {
      return '${(count / 1000).toStringAsFixed(1)}K';
    }
    return count.toString();
  }
}

class CompactActionButtons extends StatelessWidget {
  final int replyCount;
  final int retapeCount;
  final VoidCallback? onReplyTap;
  final VoidCallback? onRetapeTap;

  const CompactActionButtons({
    super.key,
    this.replyCount = 0,
    this.retapeCount = 0,
    this.onReplyTap,
    this.onRetapeTap,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        _CompactButton(label: 'Reply', count: replyCount, onTap: onReplyTap),
        const SizedBox(width: 8),
        _CompactButton(
          label: 'Re-Tape',
          count: retapeCount,
          onTap: onRetapeTap,
        ),
      ],
    );
  }
}

class _CompactButton extends StatefulWidget {
  final String label;
  final int count;
  final VoidCallback? onTap;

  const _CompactButton({required this.label, this.count = 0, this.onTap});

  @override
  State<_CompactButton> createState() => _CompactButtonState();
}

class _CompactButtonState extends State<_CompactButton> {
  bool _isPressed = false;

  @override
  Widget build(BuildContext context) {
    final colors = ThemeColorsProvider.of(context);
    return GestureDetector(
      onTapDown: (_) => setState(() => _isPressed = true),
      onTapUp: (_) {
        setState(() => _isPressed = false);
        widget.onTap?.call();
      },
      onTapCancel: () => setState(() => _isPressed = false),
      child: AnimatedScale(
        scale: _isPressed ? 0.95 : 1.0,
        duration: const Duration(milliseconds: 100),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
          decoration: BoxDecoration(
            color: colors.surfaceContainerHighest,
            borderRadius: BorderRadius.circular(4),
            border: Border.all(color: colors.outlineVariant.withAlpha(51)),
          ),
          child: Text(
            widget.count > 0
                ? '${widget.label} (${widget.count})'
                : widget.label,
            style: GoogleFonts.spaceGrotesk(
              fontSize: 9,
              color: colors.secondary,
              letterSpacing: 1,
            ),
          ),
        ),
      ),
    );
  }
}
