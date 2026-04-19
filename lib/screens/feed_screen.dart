import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/app_theme_provider.dart';
import '../widgets/analog_bottom_nav_bar.dart';
import '../widgets/analog_post_card.dart';
import '../widgets/analog_top_app_bar.dart';
import '../widgets/waveform_visualizer.dart';
import 'discover_screen.dart';
import 'tapes_screen.dart';
import 'record_screen.dart';
import 'profile_screen.dart';
import 'settings_screen.dart';

class FeedScreen extends StatefulWidget {
  const FeedScreen({super.key});

  @override
  State<FeedScreen> createState() => _FeedScreenState();
}

class _FeedScreenState extends State<FeedScreen> {
  AnalogNavItem _activeNavItem = AnalogNavItem.feed;

  ThemeColors get _c => ThemeColorsProvider.of(context);

  void _navigateToRecord() {
    Navigator.of(
      context,
    ).push(MaterialPageRoute(builder: (context) => const RecordScreen()));
  }

  void _navigateToProfile() {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (context) => ProfileScreen(onBack: () {})),
    );
  }

  void _navigateToSettings() {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (context) => SettingsScreen(onBack: () {})),
    );
  }

  @override
  Widget build(BuildContext context) {
    final pages = _buildPages();
    return Scaffold(
      backgroundColor: _c.surface,
      body: Stack(
        children: [
          IndexedStack(index: _activeNavItem.index, children: pages),
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: AnalogTopAppBar(
              onSettingsTap: _navigateToSettings,
              onProfileTap: _navigateToProfile,
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: AnalogBottomNavBar(
              activeItem: _activeNavItem,
              onItemTap: (item) {
                if (item == AnalogNavItem.record) {
                  _navigateToRecord();
                } else {
                  setState(() => _activeNavItem = item);
                }
              },
            ),
          ),
        ],
      ),
    );
  }

  List<Widget> _buildPages() {
    return [
      _buildFeedContent(),
      const TapesScreen(),
      const SizedBox.shrink(),
      const DiscoverScreen(),
      _buildProfileTab(),
    ];
  }

  Widget _buildProfileTab() {
    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                const SizedBox(height: 88),
                Container(
                  width: 72,
                  height: 72,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: _c.surfaceContainerLowest,
                    border: Border.all(color: _c.primary, width: 2),
                    boxShadow: [
                      BoxShadow(
                        color: _c.primary.withAlpha(77),
                        blurRadius: 16,
                        spreadRadius: 4,
                      ),
                    ],
                  ),
                  child: ClipOval(
                    child: Container(
                      color: _c.surfaceContainerHighest,
                      child: Icon(Icons.person, color: _c.primary, size: 36),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  'Analog_Dreamer',
                  style: GoogleFonts.spaceGrotesk(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: _c.onSurface,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '@tape_hiss',
                  style: GoogleFonts.spaceGrotesk(
                    fontSize: 12,
                    color: _c.secondary.withAlpha(179),
                    letterSpacing: 0.5,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Chasing the warmth of analog. Vintage gear enthusiast.',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.inter(
                    fontSize: 12,
                    color: _c.onSurfaceVariant,
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.symmetric(
                    vertical: 10,
                    horizontal: 12,
                  ),
                  decoration: BoxDecoration(
                    color: _c.surfaceContainer,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: _c.primary, width: 3),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _ProfileStat(value: '247', label: 'TAPES'),
                      _ProfileStat(value: '12.4K', label: 'PLAYS'),
                      _ProfileStat(value: '8.2K', label: 'LIKES'),
                      _ProfileStat(value: '1.5K', label: 'FOLLOWERS'),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        SliverToBoxAdapter(child: _buildHighlights()),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 24, 16, 8),
            child: Text(
              'POSTS',
              style: GoogleFonts.spaceGrotesk(
                fontSize: 10,
                fontWeight: FontWeight.bold,
                color: _c.onSurfaceVariant,
                letterSpacing: 2,
              ),
            ),
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 100),
          sliver: SliverList(
            delegate: SliverChildListDelegate([
              _ProfileTapeCard(
                title: 'Morning Tube Warmup',
                time: '2h ago',
                plays: '1.2K',
                waveform: [0.5, 0.7, 0.9, 0.8, 0.6, 0.4, 0.5, 0.7, 0.9, 0.8],
                likes: 89,
                comments: 12,
                retapes: 5,
              ),
              _ProfileTapeCard(
                title: 'Late Night Synth Jam',
                time: '1d ago',
                plays: '3.4K',
                waveform: [0.3, 0.5, 0.7, 0.9, 1.0, 0.8, 0.6, 0.4, 0.5, 0.7],
                likes: 234,
                comments: 45,
                retapes: 28,
              ),
              _ProfileTapeCard(
                title: 'Vintage Marantz Demo',
                time: '3d ago',
                plays: '8.9K',
                waveform: [0.4, 0.6, 0.8, 0.9, 1.0, 0.9, 0.8, 0.7, 0.5, 0.6],
                likes: 567,
                comments: 89,
                retapes: 102,
              ),
            ]),
          ),
        ),
      ],
    );
  }

  Widget _buildHighlights() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: SizedBox(
        height: 100,
        child: ListView(
          scrollDirection: Axis.horizontal,
          children: [
            _HighlightItem(icon: Icons.favorite, label: 'Best Of', count: 12),
            _HighlightItem(icon: Icons.mic, label: 'Vocals', count: 8),
            _HighlightItem(icon: Icons.piano, label: 'Synths', count: 15),
            _HighlightItem(icon: Icons.album, label: 'Full Tapes', count: 6),
            _HighlightItem(icon: Icons.headset, label: 'Gear', count: 20),
            _HighlightItem(icon: Icons.add, label: 'New', count: 0),
          ],
        ),
      ),
    );
  }

  Widget _buildFeedContent() {
    return SafeArea(
      child: CustomScrollView(
        slivers: [
          const SliverToBoxAdapter(child: SizedBox(height: 88)),
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            sliver: SliverToBoxAdapter(child: _buildFeedHeader()),
          ),
          const SliverToBoxAdapter(child: SizedBox(height: 32)),
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            sliver: _buildFeed(),
          ),
          const SliverToBoxAdapter(child: SizedBox(height: 80)),
        ],
      ),
    );
  }

  Widget _buildFeedHeader() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Signal Processing',
              style: GoogleFonts.spaceGrotesk(
                fontSize: 12,
                color: _c.onSurfaceVariant,
                letterSpacing: 2,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'LIVE FEED',
              style: GoogleFonts.spaceGrotesk(
                fontSize: 32,
                fontWeight: FontWeight.bold,
                color: _c.onSurface,
                letterSpacing: -0.5,
              ),
            ),
          ],
        ),
        Container(
          height: 40,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          decoration: BoxDecoration(
            color: _c.surfaceContainerLowest,
            borderRadius: BorderRadius.circular(8),
            boxShadow: [
              BoxShadow(
                color: _c.onSurface.withAlpha(26),
                blurRadius: 4,
                offset: const Offset(0, 2),
              ),
              BoxShadow(
                color: Colors.white.withAlpha(204),
                offset: const Offset(0, -1),
                blurRadius: 2,
              ),
            ],
          ),
          child: Row(
            children: [
              Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: _c.primary,
                ),
              ),
              const SizedBox(width: 8),
              Text(
                'MASTER ON',
                style: GoogleFonts.spaceGrotesk(
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                  color: _c.primary,
                  letterSpacing: 1,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildFeed() {
    final posts = [
      _FeedPostData(
        username: '@valv_state',
        handle: 'valv_state',
        timeAgo: '2m',
        location: 'Studio A',
        content:
            'Testing the new tube preamp saturation on the vocal chain. Notice the warmth in the mids.',
        waveformAmplitudes: const [
          0.3,
          0.45,
          0.6,
          0.85,
          0.55,
          0.4,
          0.7,
          0.95,
          0.65,
          0.45,
          0.25,
          0.6,
          0.8,
          0.4,
          0.5,
          0.9,
          0.75,
          0.35,
          0.55,
          0.85,
          0.45,
          0.3,
          0.7,
          0.95,
          0.65,
          0.15,
        ],
        visualizerLabel: 'asdasd',
        duration: 42,
        commentCount: 24,
        retapeCount: 12,
        likeCount: 1200,
        showFollow: true,
        onCommentTap: () => _showSnackBar('Open comments'),
        onRetapeTap: () => _showSnackBar('Re-taped!'),
        onLikeTap: () => _showSnackBar('Liked!'),
        onShareTap: () => _showShareSheet(),
        onPlayTap: () => _showSnackBar('Playing audio...'),
        onProfileTap: () => _navigateToUserProfile('valv_state'),
        onFollowTap: () => _showSnackBar('Following @valv_state'),
        onMoreTap: () => _showPostOptions(),
      ),
      _FeedPostData(
        username: '@analog_junkie',
        handle: 'analog_junkie',
        timeAgo: '15m',
        location: 'Field Recording',
        content: 'Rain hitting the tin roof of an abandoned hangar. Pure ASMR.',
        waveformAmplitudes: const [
          0.1,
          0.15,
          0.2,
          0.4,
          0.35,
          0.6,
          0.5,
          0.75,
          0.85,
          0.4,
          0.25,
          0.45,
          0.3,
          0.55,
          0.15,
          0.2,
          0.4,
          0.8,
          0.95,
          0.65,
          0.45,
          0.25,
          0.55,
          0.2,
          0.35,
          0.6,
          0.4,
          0.3,
          0.5,
          0.15,
        ],
        visualizerLabel: 'FIELD MONITOR',
        duration: 18,
        commentCount: 8,
        retapeCount: 3,
        likeCount: 450,
        showFollow: false,
        onCommentTap: () => _showSnackBar('Open comments'),
        onRetapeTap: () => _showSnackBar('Re-taped!'),
        onLikeTap: () => _showSnackBar('Liked!'),
        onShareTap: () => _showShareSheet(),
        onPlayTap: () => _showSnackBar('Playing audio...'),
        onProfileTap: () => _navigateToUserProfile('analog_junkie'),
        onMoreTap: () => _showPostOptions(),
      ),
      _FeedPostData(
        username: 'username',
        handle: 'handle',
        timeAgo: '20m',
        content: 'hello world',
        waveformAmplitudes: const [
          0.1,
          0.15,
          0.2,
          0.4,
          0.35,
          0.6,
          0.5,
          0.75,
          0.85,
          0.4,
          0.25,
          0.45,
          0.3,
          0.55,
          0.15,
          0.2,
          0.4,
          0.8,
          0.95,
          0.65,
          0.45,
          0.25,
          0.55,
          0.2,
          0.35,
          0.6,
          0.4,
          0.3,
          0.5,
          0.15,
        ],
      ),
    ];

    return SliverList.separated(
      itemCount: posts.length,
      itemBuilder: (context, index) {
        final post = posts[index];
        return RepaintBoundary(
          child: AnalogPostCard(
            username: post.username,
            handle: post.handle,
            timeAgo: post.timeAgo,
            location: post.location,
            content: post.content,
            waveformAmplitudes: post.waveformAmplitudes,
            visualizerLabel: post.visualizerLabel,
            duration: post.duration,
            commentCount: post.commentCount,
            retapeCount: post.retapeCount,
            likeCount: post.likeCount,
            showFollow: post.showFollow,
            onCommentTap: post.onCommentTap,
            onRetapeTap: post.onRetapeTap,
            onLikeTap: post.onLikeTap,
            onShareTap: post.onShareTap,
            onPlayTap: post.onPlayTap,
            onProfileTap: post.onProfileTap,
            onFollowTap: post.onFollowTap,
            onMoreTap: post.onMoreTap,
          ),
        );
      },
      separatorBuilder: (context, index) => const SizedBox(height: 12),
    );
  }

  void _showSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        duration: const Duration(seconds: 1),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _showShareSheet() {
    showModalBottomSheet(
      context: context,
      builder: (context) => Container(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.link),
              title: const Text('Copy Link'),
              onTap: () {
                Navigator.pop(context);
                _showSnackBar('Link copied!');
              },
            ),
            ListTile(
              leading: const Icon(Icons.share),
              title: const Text('Share via...'),
              onTap: () {
                Navigator.pop(context);
                _showSnackBar('Opening share menu...');
              },
            ),
          ],
        ),
      ),
    );
  }

  void _showPostOptions() {
    showModalBottomSheet(
      context: context,
      builder: (context) => Container(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.bookmark_border),
              title: const Text('Save Tape'),
              onTap: () {
                Navigator.pop(context);
                _showSnackBar('Tape saved!');
              },
            ),
            ListTile(
              leading: const Icon(Icons.volume_off),
              title: const Text('Mute User'),
              onTap: () {
                Navigator.pop(context);
                _showSnackBar('User muted');
              },
            ),
            ListTile(
              leading: const Icon(Icons.block),
              title: const Text('Block User'),
              onTap: () {
                Navigator.pop(context);
                _showSnackBar('User blocked');
              },
            ),
            ListTile(
              leading: const Icon(Icons.flag),
              title: const Text('Report'),
              onTap: () {
                Navigator.pop(context);
                _showSnackBar('Report submitted');
              },
            ),
          ],
        ),
      ),
    );
  }

  void _navigateToUserProfile(String handle) {
    _showSnackBar('Viewing @$handle profile...');
  }
}

class _FeedPostData {
  final String username;
  final String handle;
  final String timeAgo;
  final String? location;
  final String? content;
  final List<double> waveformAmplitudes;
  final String? visualizerLabel;
  final int duration;
  final int commentCount;
  final int retapeCount;
  final int likeCount;
  final bool showFollow;
  final VoidCallback? onPlayTap;
  final VoidCallback? onCommentTap;
  final VoidCallback? onRetapeTap;
  final VoidCallback? onLikeTap;
  final VoidCallback? onShareTap;
  final VoidCallback? onProfileTap;
  final VoidCallback? onFollowTap;
  final VoidCallback? onMoreTap;

  _FeedPostData({
    required this.username,
    required this.handle,
    required this.timeAgo,
    this.location,
    this.content,
    required this.waveformAmplitudes,
    this.visualizerLabel,
    this.duration = 42,
    this.commentCount = 0,
    this.retapeCount = 0,
    this.likeCount = 0,
    this.showFollow = false,
    this.onPlayTap,
    this.onCommentTap,
    this.onRetapeTap,
    this.onLikeTap,
    this.onShareTap,
    this.onProfileTap,
    this.onFollowTap,
    this.onMoreTap,
  });
}

class _HighlightItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final int count;

  const _HighlightItem({
    required this.icon,
    required this.label,
    required this.count,
  });

  @override
  Widget build(BuildContext context) {
    final colors = ThemeColorsProvider.of(context);
    return Padding(
      padding: const EdgeInsets.only(right: 12),
      child: GestureDetector(
        onTap: () {},
        child: Column(
          children: [
            Container(
              width: 64,
              height: 64,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: count == 0
                    ? colors.surfaceContainer
                    : colors.surfaceContainerLowest,
                border: Border.all(
                  color: count == 0
                      ? colors.outlineVariant
                      : colors.primary.withAlpha(102),
                  width: 2,
                ),
              ),
              child: Icon(
                icon,
                color: count == 0 ? colors.outlineVariant : colors.primary,
                size: 24,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: GoogleFonts.spaceGrotesk(
                fontSize: 10,
                fontWeight: FontWeight.bold,
                color: colors.onSurfaceVariant,
                letterSpacing: 0.5,
              ),
            ),
            if (count > 0)
              Text(
                '$count',
                style: GoogleFonts.spaceGrotesk(
                  fontSize: 9,
                  color: colors.onSurfaceVariant.withAlpha(153),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _ProfileStat extends StatelessWidget {
  final String value;
  final String label;

  const _ProfileStat({required this.value, required this.label});

  @override
  Widget build(BuildContext context) {
    final colors = ThemeColorsProvider.of(context);
    return Column(
      children: [
        Text(
          value,
          style: GoogleFonts.spaceGrotesk(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: colors.primary,
          ),
        ),
        Text(
          label,
          style: GoogleFonts.spaceGrotesk(
            fontSize: 8,
            color: colors.secondary.withAlpha(153),
            letterSpacing: 1,
          ),
        ),
      ],
    );
  }
}

class _ProfileTapeCard extends StatelessWidget {
  final String title;
  final String time;
  final String plays;
  final List<double> waveform;
  final int likes;
  final int comments;
  final int retapes;

  const _ProfileTapeCard({
    required this.title,
    required this.time,
    required this.plays,
    required this.waveform,
    required this.likes,
    required this.comments,
    required this.retapes,
  });

  @override
  Widget build(BuildContext context) {
    final colors = ThemeColorsProvider.of(context);
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colors.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(26),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: GoogleFonts.spaceGrotesk(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        color: colors.onSurface,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Icon(
                          Icons.access_time,
                          size: 12,
                          color: colors.secondary.withAlpha(153),
                        ),
                        const SizedBox(width: 4),
                        Text(
                          time,
                          style: GoogleFonts.spaceGrotesk(
                            fontSize: 11,
                            color: colors.secondary.withAlpha(153),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Icon(
                          Icons.play_circle_outline,
                          size: 12,
                          color: colors.secondary.withAlpha(153),
                        ),
                        const SizedBox(width: 4),
                        Text(
                          plays,
                          style: GoogleFonts.spaceGrotesk(
                            fontSize: 11,
                            color: colors.secondary.withAlpha(153),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              IconButton(
                icon: Icon(
                  Icons.favorite_border,
                  color: colors.onSurfaceVariant,
                ),
                onPressed: () {},
              ),
            ],
          ),
          const SizedBox(height: 12),
          GestureDetector(
            onTap: () {},
            child: Container(
              decoration: BoxDecoration(
                color: colors.surfaceContainerLowest,
                borderRadius: BorderRadius.circular(8),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: WaveformVisualizer(
                  amplitudes: waveform,
                  compact: true,
                  height: 40,
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              _ActionRow(icon: Icons.chat_bubble_outline, count: comments),
              const SizedBox(width: 16),
              _ActionRow(icon: Icons.replay, count: retapes),
              const SizedBox(width: 16),
              _ActionRow(icon: Icons.share, count: 0, isShare: true),
            ],
          ),
        ],
      ),
    );
  }
}

class _ActionRow extends StatelessWidget {
  final IconData icon;
  final int count;
  final bool isShare;

  const _ActionRow({
    required this.icon,
    required this.count,
    this.isShare = false,
  });

  @override
  Widget build(BuildContext context) {
    final colors = ThemeColorsProvider.of(context);
    return Row(
      children: [
        Icon(
          icon,
          size: 16,
          color: isShare
              ? colors.secondary.withAlpha(153)
              : colors.onSurfaceVariant,
        ),
        if (count > 0) ...[
          const SizedBox(width: 4),
          Text(
            count.toString(),
            style: GoogleFonts.spaceGrotesk(
              fontSize: 12,
              color: colors.onSurfaceVariant,
            ),
          ),
        ],
      ],
    );
  }
}
