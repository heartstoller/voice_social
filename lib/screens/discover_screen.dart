import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/app_theme_provider.dart';
import '../screens/settings_screen.dart';
import '../widgets/voice_post_card.dart';
import '../widgets/waveform_visualizer.dart';

class DiscoverScreen extends StatelessWidget {
  const DiscoverScreen({super.key});

  ThemeColors _c(BuildContext context) => ThemeColorsProvider.of(context);

  @override
  Widget build(BuildContext context) {
    final colors = _c(context);
    return Scaffold(
      backgroundColor: colors.surface,
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 88, 16, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildSectionTitle('Trending Tapes', context),
                    const SizedBox(height: 12),
                  ],
                ),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              sliver: SliverList(
                delegate: SliverChildBuilderDelegate(
                  (context, index) => _buildTrendingCard(
                    _trendingPosts(context)[index],
                    context,
                  ),
                  childCount: _trendingPosts(context).length,
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 16),
                    _buildSectionTitle('Discover Categories', context),
                    const SizedBox(height: 12),
                    _buildCategories(context),
                    const SizedBox(height: 16),
                    _buildSectionTitle('Recent Activity', context),
                    const SizedBox(height: 12),
                  ],
                ),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              sliver: SliverList(
                delegate: SliverChildBuilderDelegate(
                  (context, index) => VoicePostCard(
                    username: _recentPosts(context)[index]['username']!,
                    handle: _recentPosts(context)[index]['handle']!,
                    timeAgo: _recentPosts(context)[index]['time']!,
                    content: _recentPosts(context)[index]['content'],
                    waveformAmplitudes: _recentPosts(
                      context,
                    )[index]['waveform'],
                    commentCount: _recentPosts(context)[index]['comments'],
                    retapeCount: _recentPosts(context)[index]['retapes'],
                    likeCount: _recentPosts(context)[index]['likes'],
                    onPlayTap: () {},
                    onCommentTap: () {},
                    onRetapeTap: () {},
                    onLikeTap: () {},
                  ),
                  childCount: _recentPosts(context).length,
                ),
              ),
            ),
            const SliverToBoxAdapter(child: SizedBox(height: 100)),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title, BuildContext context) {
    final colors = _c(context);
    return Text(
      title,
      style: GoogleFonts.spaceGrotesk(
        fontSize: 20,
        fontWeight: FontWeight.bold,
        color: colors.primary,
        letterSpacing: -0.5,
      ),
    );
  }

  Widget _buildTrendingCard(Map<String, dynamic> post, BuildContext context) {
    final colors = _c(context);
    final avatarColor = post['avatarColor'] as Color;
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [colors.surfaceContainerHigh, colors.surfaceContainerHighest],
        ),
        borderRadius: BorderRadius.circular(8),
        border: Border(top: BorderSide(color: colors.primary, width: 1)),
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
          Row(
            children: [
              _buildAvatar(avatarColor, context),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      post['username'],
                      style: GoogleFonts.spaceGrotesk(
                        fontWeight: FontWeight.bold,
                        color: colors.onSurface,
                        fontSize: 14,
                      ),
                    ),
                    Text(
                      '@${post['handle']} • ${post['time']}',
                      style: GoogleFonts.spaceGrotesk(
                        fontSize: 10,
                        color: colors.secondary.withAlpha(153),
                        letterSpacing: 1,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: colors.tertiary.withAlpha(26),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: colors.tertiary.withAlpha(77)),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.local_fire_department, size: 12),
                    const SizedBox(width: 4),
                    Text(
                      '${post['plays']}',
                      style: GoogleFonts.spaceGrotesk(
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        color: colors.tertiary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (post['content'] != null) ...[
            const SizedBox(height: 12),
            Text(
              post['content'],
              style: GoogleFonts.inter(
                color: colors.onSurfaceVariant,
                fontSize: 14,
                height: 1.4,
              ),
            ),
          ],
          const SizedBox(height: 12),
          GestureDetector(
            onTap: () {},
            child: WaveformVisualizer(
              amplitudes: post['waveform'],
              compact: true,
              height: 36,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAvatar(Color color, BuildContext context) {
    final colors = _c(context);
    return Container(
      width: 40,
      height: 40,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: colors.surfaceContainerLowest,
        border: Border.all(color: color.withAlpha(153), width: 2),
        boxShadow: [BoxShadow(color: color.withAlpha(51), blurRadius: 5)],
      ),
      child: ClipOval(
        child: Container(
          color: colors.surfaceContainerHighest,
          child: Icon(Icons.person, color: color, size: 20),
        ),
      ),
    );
  }

  Widget _buildCategories(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: _categories(
        context,
      ).map((cat) => _buildCategoryChip(cat, context)).toList(),
    );
  }

  Widget _buildCategoryChip(Map<String, dynamic> cat, BuildContext context) {
    final colors = _c(context);
    return GestureDetector(
      onTap: () {},
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          color: colors.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: (cat['color'] as Color).withAlpha(77)),
          boxShadow: const [
            BoxShadow(
              color: Color(0x33000000),
              blurRadius: 4,
              offset: Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              cat['icon'] as IconData,
              color: cat['color'] as Color,
              size: 16,
            ),
            const SizedBox(width: 6),
            Text(
              cat['label'] as String,
              style: GoogleFonts.spaceGrotesk(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: colors.onSurface,
                letterSpacing: 0.5,
              ),
            ),
          ],
        ),
      ),
    );
  }

  List<Map<String, dynamic>> _trendingPosts(BuildContext context) {
    final colors = _c(context);
    return [
      {
        'username': 'Tube_Amplifier',
        'handle': 'warm_sound',
        'time': '1h',
        'content':
            'Just serviced my vintage Marantz. The difference is night and day! Pure Class A magic.',
        'waveform': [
          0.3,
          0.6,
          0.9,
          0.7,
          0.5,
          0.8,
          1.0,
          0.8,
          0.6,
          0.4,
          0.7,
          0.9,
          0.6,
          0.5,
          0.3,
        ],
        'plays': '2.4K',
        'avatarColor': colors.primary,
      },
      {
        'username': 'Cassette_Kid',
        'handle': 'analog_life',
        'time': '2h',
        'content':
            'Found a mint condition TDK SA-X at the flea market today! Type II magic.',
        'waveform': [0.4, 0.5, 0.6, 0.7, 0.8, 0.9, 1.0, 0.8, 0.6, 0.4, 0.3],
        'plays': '1.8K',
        'avatarColor': colors.secondary,
      },
      {
        'username': 'Vinyl_Junkie',
        'handle': 'groovy_tunes',
        'time': '4h',
        'content':
            'The crackle of a first pressing. Nothing beats the real thing.',
        'waveform': [
          0.2,
          0.3,
          0.5,
          0.6,
          0.8,
          0.9,
          1.0,
          0.9,
          0.7,
          0.5,
          0.3,
          0.2,
        ],
        'plays': '3.1K',
        'avatarColor': colors.tertiary,
      },
    ];
  }

  List<Map<String, dynamic>> _recentPosts(BuildContext context) {
    return [
      {
        'username': 'Synth_Pioneer',
        'handle': 'electronic_dreams',
        'time': '30m',
        'content':
            'Modular synth session from this morning. Going deep into the patch.',
        'waveform': [0.5, 0.7, 0.9, 0.8, 0.6, 0.4, 0.5, 0.8, 1.0, 0.7, 0.5],
        'comments': 28,
        'retapes': 15,
        'likes': 342,
      },
      {
        'username': 'Reel_To_Reel',
        'handle': 'tape_master',
        'time': '5h',
        'content':
            'Late night recording session. The Studio Master tapes sound incredible.',
        'waveform': [0.3, 0.5, 0.7, 0.9, 1.0, 0.8, 0.6, 0.4, 0.3],
        'comments': 56,
        'retapes': 23,
        'likes': 891,
      },
    ];
  }

  List<Map<String, dynamic>> _categories(BuildContext context) {
    final colors = _c(context);
    return [
      {'label': 'Vintage Gear', 'icon': Icons.radio, 'color': colors.primary},
      {'label': 'Recording', 'icon': Icons.mic, 'color': colors.secondary},
      {'label': 'Vinyl', 'icon': Icons.album, 'color': colors.tertiary},
      {
        'label': 'Synths',
        'icon': Icons.piano,
        'color': colors.primaryContainer,
      },
      {'label': 'Ambient', 'icon': Icons.spa, 'color': colors.secondary},
      {'label': 'Field Rec', 'icon': Icons.landscape, 'color': colors.tertiary},
    ];
  }
}
