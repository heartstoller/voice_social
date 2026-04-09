import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/app_theme_provider.dart';
import '../screens/settings_screen.dart';
import '../widgets/waveform_visualizer.dart';

class TapesScreen extends StatelessWidget {
  const TapesScreen({super.key});

  ThemeColors _c(BuildContext context) => ThemeColorsProvider.of(context);

  @override
  Widget build(BuildContext context) {
    final colors = _c(context);
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        backgroundColor: colors.surface,
        body: SafeArea(
          top: false,
          child: NestedScrollView(
            headerSliverBuilder: (context, innerBoxIsScrolled) => [
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.only(top: 88),
                  child: _buildHeader(context),
                ),
              ),
              SliverToBoxAdapter(child: _buildStatsBar(context)),
              SliverToBoxAdapter(child: _buildTabBar(context)),
            ],
            body: TabBarView(
              children: [
                _buildTapesList(context, _myTapes, 'No tapes recorded yet'),
                _buildTapesList(context, _likedTapes, 'No liked tapes yet'),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    final colors = _c(context);
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: colors.surfaceContainerLowest,
              border: Border.all(
                color: colors.primary.withAlpha(153),
                width: 2,
              ),
              boxShadow: [
                BoxShadow(
                  color: colors.primary.withAlpha(51),
                  blurRadius: 10,
                  spreadRadius: 2,
                ),
              ],
            ),
            child: ClipOval(
              child: Container(
                color: colors.surfaceContainerHighest,
                child: Icon(Icons.person, color: colors.primary, size: 28),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Your Profile',
                  style: GoogleFonts.inter(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: colors.onSurface,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  '@your_handle',
                  style: GoogleFonts.inter(
                    fontSize: 12,
                    color: colors.secondary.withAlpha(179),
                    letterSpacing: 1,
                  ),
                ),
              ],
            ),
          ),
          Flexible(
            child: GestureDetector(
              onTap: () {},
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: colors.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: colors.outlineVariant.withAlpha(77),
                  ),
                ),
                child: Text(
                  'Edit',
                  style: GoogleFonts.inter(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: colors.onSurface,
                    letterSpacing: 0.5,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatsBar(BuildContext context) {
    final colors = _c(context);
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colors.surfaceContainer,
        borderRadius: BorderRadius.circular(8),
        border: Border(left: BorderSide(color: colors.primary, width: 3)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _StatItem(value: '24', label: 'Tapes'),
          _StatItem(value: '1.2K', label: 'Plays'),
          _StatItem(value: '456', label: 'Likes'),
          _StatItem(value: '89', label: 'Followers'),
        ],
      ),
    );
  }

  Widget _buildTabBar(BuildContext context) {
    final colors = _c(context);
    return Container(
      margin: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: colors.outlineVariant.withAlpha(51)),
      ),
      child: TabBar(
        indicator: BoxDecoration(
          color: colors.primaryContainer,
          borderRadius: BorderRadius.circular(6),
        ),
        indicatorSize: TabBarIndicatorSize.tab,
        indicatorPadding: const EdgeInsets.all(4),
        labelColor: colors.onPrimaryContainer,
        unselectedLabelColor: colors.onSurfaceVariant,
        labelStyle: GoogleFonts.inter(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          letterSpacing: 1,
        ),
        unselectedLabelStyle: GoogleFonts.inter(
          fontSize: 11,
          fontWeight: FontWeight.w500,
          letterSpacing: 0.5,
        ),
        dividerColor: Colors.transparent,
        tabs: const [
          Tab(text: 'MY TAPES'),
          Tab(text: 'LIKED'),
        ],
      ),
    );
  }

  Widget _buildTapesList(
    BuildContext context,
    List<Map<String, dynamic>> tapes,
    String emptyMessage,
  ) {
    final colors = _c(context);
    if (tapes.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.library_music_outlined,
              size: 64,
              color: colors.outlineVariant.withAlpha(128),
            ),
            const SizedBox(height: 16),
            Text(
              emptyMessage,
              style: GoogleFonts.inter(
                fontSize: 16,
                color: colors.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 24),
            GestureDetector(
              onTap: () {},
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 12,
                ),
                decoration: BoxDecoration(
                  color: colors.primaryContainer,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  'Record Your First Tape',
                  style: GoogleFonts.inter(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: colors.onPrimaryContainer,
                    letterSpacing: 0.5,
                  ),
                ),
              ),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      itemCount: tapes.length,
      itemBuilder: (context, index) => _TapeListItem(tape: tapes[index]),
    );
  }
}

class _StatItem extends StatelessWidget {
  final String value;
  final String label;

  const _StatItem({required this.value, required this.label});

  ThemeColors _c(BuildContext context) => ThemeColorsProvider.of(context);

  @override
  Widget build(BuildContext context) {
    final colors = _c(context);
    return Column(
      children: [
        Text(
          value,
          style: GoogleFonts.inter(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: colors.primary,
          ),
        ),
        Text(
          label,
          style: GoogleFonts.inter(
            fontSize: 10,
            color: colors.secondary.withAlpha(179),
            letterSpacing: 1,
          ),
        ),
      ],
    );
  }
}

class _TapeListItem extends StatelessWidget {
  final Map<String, dynamic> tape;

  const _TapeListItem({required this.tape});

  ThemeColors _c(BuildContext context) => ThemeColorsProvider.of(context);

  @override
  Widget build(BuildContext context) {
    final colors = _c(context);
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: colors.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(8),
        border: Border(
          top: BorderSide(color: colors.outlineVariant, width: 0.5),
        ),
        boxShadow: const [
          BoxShadow(
            color: Color(0x33000000),
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                _buildTapeIcon(context),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        tape['title'] as String,
                        style: GoogleFonts.inter(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: colors.onSurface,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          Icon(
                            Icons.access_time,
                            size: 10,
                            color: colors.secondary.withAlpha(153),
                          ),
                          const SizedBox(width: 4),
                          Text(
                            tape['time'] as String,
                            style: GoogleFonts.inter(
                              fontSize: 10,
                              color: colors.secondary.withAlpha(153),
                              letterSpacing: 0.5,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Icon(
                            Icons.play_circle_outline,
                            size: 10,
                            color: colors.secondary.withAlpha(153),
                          ),
                          const SizedBox(width: 4),
                          Text(
                            '${tape['plays']}',
                            style: GoogleFonts.inter(
                              fontSize: 10,
                              color: colors.secondary.withAlpha(153),
                              letterSpacing: 0.5,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                PopupMenuButton<String>(
                  icon: Icon(
                    Icons.more_vert,
                    color: colors.onSurfaceVariant,
                    size: 20,
                  ),
                  color: colors.surfaceContainerHighest,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  onSelected: (value) {},
                  itemBuilder: (context) => [
                    PopupMenuItem(
                      value: 'edit',
                      child: Row(
                        children: [
                          const Icon(Icons.edit, size: 18),
                          const SizedBox(width: 12),
                          Text(
                            'Edit',
                            style: GoogleFonts.inter(color: colors.onSurface),
                          ),
                        ],
                      ),
                    ),
                    PopupMenuItem(
                      value: 'delete',
                      child: Row(
                        children: [
                          Icon(Icons.delete, size: 18, color: colors.error),
                          const SizedBox(width: 12),
                          Text(
                            'Delete',
                            style: GoogleFonts.inter(color: colors.error),
                          ),
                        ],
                      ),
                    ),
                    PopupMenuItem(
                      value: 'share',
                      child: Row(
                        children: [
                          const Icon(Icons.share, size: 18),
                          const SizedBox(width: 12),
                          Text(
                            'Share',
                            style: GoogleFonts.inter(color: colors.onSurface),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          GestureDetector(
            onTap: () {},
            child: Container(
              margin: const EdgeInsets.fromLTRB(12, 0, 12, 12),
              decoration: BoxDecoration(
                color: colors.surfaceContainerLowest,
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
              child: ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: WaveformVisualizer(
                  amplitudes: tape['waveform'],
                  compact: true,
                  height: 32,
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    _ActionChip(
                      icon: Icons.favorite_border,
                      label: '${tape['likes']}',
                      onTap: () {},
                    ),
                    const SizedBox(width: 8),
                    _ActionChip(
                      icon: Icons.chat_bubble_outline,
                      label: '${tape['comments']}',
                      onTap: () {},
                    ),
                    const SizedBox(width: 8),
                    _ActionChip(
                      icon: Icons.replay,
                      label: '${tape['retapes']}',
                      onTap: () {},
                    ),
                  ],
                ),
                if (tape['isPublic'] == true)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: colors.secondary.withAlpha(26),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: colors.secondary.withAlpha(77)),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.public, size: 10, color: colors.secondary),
                        const SizedBox(width: 4),
                        Text(
                          'Public',
                          style: GoogleFonts.inter(
                            fontSize: 8,
                            color: colors.secondary,
                            letterSpacing: 0.5,
                          ),
                        ),
                      ],
                    ),
                  )
                else
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: colors.surfaceContainerHighest,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.lock_outline,
                          size: 10,
                          color: colors.onSurfaceVariant,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          'Private',
                          style: GoogleFonts.inter(
                            fontSize: 8,
                            color: colors.onSurfaceVariant,
                            letterSpacing: 0.5,
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTapeIcon(BuildContext context) {
    final colors = _c(context);
    return Container(
      width: 44,
      height: 44,
      decoration: BoxDecoration(
        color: colors.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: colors.primary.withAlpha(77)),
        boxShadow: [
          BoxShadow(color: colors.primary.withAlpha(26), blurRadius: 5),
        ],
      ),
      child: Icon(Icons.audiotrack, color: colors.primary, size: 22),
    );
  }
}

class _ActionChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback? onTap;

  const _ActionChip({required this.icon, required this.label, this.onTap});

  ThemeColors _c(BuildContext context) => ThemeColorsProvider.of(context);

  @override
  Widget build(BuildContext context) {
    final colors = _c(context);
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          color: colors.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: colors.outlineVariant.withAlpha(51)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 12, color: colors.onSurfaceVariant),
            const SizedBox(width: 4),
            Text(
              label,
              style: GoogleFonts.inter(
                fontSize: 10,
                color: colors.onSurfaceVariant,
                letterSpacing: 0.5,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

final List<Map<String, dynamic>> _myTapes = [
  {
    'title': 'Morning Tube Warmup',
    'time': '10m ago',
    'plays': '24',
    'likes': 5,
    'comments': 2,
    'retapes': 0,
    'isPublic': true,
    'waveform': [
      0.5,
      0.7,
      0.9,
      0.8,
      0.6,
      0.4,
      0.5,
      0.7,
      0.9,
      0.8,
      0.5,
      0.3,
      0.4,
    ],
  },
  {
    'title': 'Late Night Synth Jam',
    'time': '2h ago',
    'plays': '156',
    'likes': 28,
    'comments': 8,
    'retapes': 5,
    'isPublic': true,
    'waveform': [
      0.3,
      0.5,
      0.7,
      0.9,
      1.0,
      0.8,
      0.6,
      0.4,
      0.5,
      0.7,
      0.9,
      0.7,
      0.5,
      0.3,
    ],
  },
  {
    'title': 'Vintage Amp Demo',
    'time': '1d ago',
    'plays': '892',
    'likes': 156,
    'comments': 42,
    'retapes': 23,
    'isPublic': true,
    'waveform': [
      0.4,
      0.6,
      0.8,
      0.9,
      1.0,
      0.9,
      0.8,
      0.7,
      0.5,
      0.6,
      0.8,
      0.7,
      0.5,
    ],
  },
  {
    'title': 'Personal Note to Self',
    'time': '3d ago',
    'plays': '1',
    'likes': 0,
    'comments': 0,
    'retapes': 0,
    'isPublic': false,
    'waveform': [0.6, 0.8, 0.7, 0.5, 0.6, 0.8, 0.7, 0.5],
  },
];

final List<Map<String, dynamic>> _likedTapes = [
  {
    'title': 'The Warmth of Analog',
    'time': '1h ago',
    'plays': '2.4K',
    'likes': 892,
    'comments': 124,
    'retapes': 156,
    'isPublic': true,
    'waveform': [
      0.2,
      0.4,
      0.6,
      0.8,
      1.0,
      0.8,
      0.6,
      0.4,
      0.2,
      0.3,
      0.5,
      0.7,
      0.9,
      0.7,
    ],
  },
  {
    'title': 'Cassette Hiss Appreciation',
    'time': '5h ago',
    'plays': '1.8K',
    'likes': 445,
    'comments': 67,
    'retapes': 89,
    'isPublic': true,
    'waveform': [0.3, 0.5, 0.4, 0.6, 0.8, 0.7, 0.5, 0.6, 0.9, 0.8, 0.6, 0.4],
  },
];
