import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/app_theme_provider.dart';
import '../screens/settings_screen.dart';
import '../widgets/waveform_visualizer.dart';

class ProfileScreen extends StatefulWidget {
  final String? username;
  final VoidCallback? onBack;

  const ProfileScreen({super.key, this.username, this.onBack});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final bool _isOwnProfile = true;
  bool _isFollowing = false;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  ThemeColors _c(BuildContext context) => ThemeColorsProvider.of(context);

  @override
  Widget build(BuildContext context) {
    final colors = _c(context);
    return Scaffold(
      backgroundColor: colors.surface,
      body: NestedScrollView(
        headerSliverBuilder: (context, innerBoxIsScrolled) => [
          SliverAppBar(
            backgroundColor: colors.surface,
            elevation: 0,
            pinned: true,
            expandedHeight: 280,
            leading: IconButton(
              icon: Icon(Icons.arrow_back, color: colors.onSurface),
              onPressed: () {
                widget.onBack?.call();
                Navigator.pop(context);
              },
            ),
            actions: [
              if (_isOwnProfile)
                IconButton(
                  icon: Icon(Icons.settings, color: colors.onSurface),
                  onPressed: () {},
                )
              else
                Row(
                  children: [
                    IconButton(
                      icon: Icon(
                        _isFollowing ? Icons.person_remove : Icons.person_add,
                        color: colors.primary,
                      ),
                      onPressed: () {
                        setState(() => _isFollowing = !_isFollowing);
                      },
                    ),
                    IconButton(
                      icon: Icon(Icons.more_vert, color: colors.onSurface),
                      onPressed: () {},
                    ),
                  ],
                ),
            ],
            flexibleSpace: FlexibleSpaceBar(background: _buildProfileHeader()),
          ),
          SliverPersistentHeader(
            pinned: true,
            delegate: _SliverTabBarDelegate(
              TabBar(
                controller: _tabController,
                indicatorColor: colors.primary,
                indicatorWeight: 3,
                labelColor: colors.primary,
                unselectedLabelColor: colors.onSurfaceVariant,
                labelStyle: GoogleFonts.spaceGrotesk(
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1,
                ),
                unselectedLabelStyle: GoogleFonts.spaceGrotesk(
                  fontSize: 11,
                  fontWeight: FontWeight.w500,
                  letterSpacing: 0.5,
                ),
                tabs: const [
                  Tab(text: 'TAPES'),
                  Tab(text: 'LIKES'),
                  Tab(text: 'ABOUT'),
                ],
              ),
              colors.surface,
            ),
          ),
        ],
        body: TabBarView(
          controller: _tabController,
          children: [_buildTapesTab(), _buildLikesTab(), _buildAboutTab()],
        ),
      ),
    );
  }

  Widget _buildProfileHeader() {
    final colors = _c(context);
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [colors.surfaceContainerHigh, colors.surface],
        ),
      ),
      child: SafeArea(
        bottom: false,
        child: Column(
          children: [
            const SizedBox(height: 8),
            _buildAvatarSection(),
            const SizedBox(height: 8),
            _buildProfileInfo(),
            const SizedBox(height: 8),
            _buildStatsRow(),
            if (!_isOwnProfile) ...[
              const SizedBox(height: 8),
              _buildFollowButton(),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildAvatarSection() {
    final colors = _c(context);
    return Stack(
      children: [
        Container(
          width: 72,
          height: 72,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: colors.surfaceContainerLowest,
            border: Border.all(color: colors.primary, width: 2),
            boxShadow: [
              BoxShadow(
                color: colors.primary.withAlpha(77),
                blurRadius: 16,
                spreadRadius: 4,
              ),
            ],
          ),
          child: ClipOval(
            child: Container(
              color: colors.surfaceContainerHighest,
              child: Icon(Icons.person, color: colors.primary, size: 36),
            ),
          ),
        ),
        if (_isOwnProfile)
          Positioned(
            bottom: 0,
            right: 0,
            child: Container(
              width: 24,
              height: 24,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: colors.primaryContainer,
                border: Border.all(color: colors.surface, width: 2),
              ),
              child: Icon(
                Icons.camera_alt,
                color: colors.onPrimaryContainer,
                size: 12,
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildProfileInfo() {
    final colors = _c(context);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                'Analog_Dreamer',
                style: GoogleFonts.spaceGrotesk(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: colors.onSurface,
                ),
              ),
              const SizedBox(width: 6),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                decoration: BoxDecoration(
                  color: colors.tertiary.withAlpha(26),
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(color: colors.tertiary.withAlpha(77)),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.verified, color: colors.tertiary, size: 10),
                    const SizedBox(width: 2),
                    Text(
                      'VERIFIED',
                      style: GoogleFonts.spaceGrotesk(
                        fontSize: 7,
                        fontWeight: FontWeight.bold,
                        color: colors.tertiary,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 2),
          Text(
            '@tape_hiss',
            style: GoogleFonts.spaceGrotesk(
              fontSize: 12,
              color: colors.secondary.withAlpha(179),
              letterSpacing: 0.5,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Chasing the warmth of analog. Vintage gear enthusiast. Audio engineer by day, tape collector by night.',
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: GoogleFonts.inter(
              fontSize: 12,
              color: colors.onSurfaceVariant,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _InfoChip(icon: Icons.location_on, text: 'Portland, OR'),
              const SizedBox(width: 8),
              _InfoChip(icon: Icons.link, text: 'analogdreamer.io'),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatsRow() {
    final colors = _c(context);
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
      decoration: BoxDecoration(
        color: colors.surfaceContainer,
        borderRadius: BorderRadius.circular(12),
        border: Border(left: BorderSide(color: colors.primary, width: 3)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _StatColumn(value: '247', label: 'TAPES'),
          _buildStatDivider(),
          _StatColumn(value: '12.4K', label: 'PLAYS'),
          _buildStatDivider(),
          _StatColumn(value: '8.2K', label: 'LIKES'),
          _buildStatDivider(),
          _StatColumn(value: '1.5K', label: 'FOLLOWERS'),
        ],
      ),
    );
  }

  Widget _buildStatDivider() {
    final colors = _c(context);
    return Container(
      width: 1,
      height: 32,
      color: colors.outlineVariant.withAlpha(77),
    );
  }

  Widget _buildFollowButton() {
    final colors = _c(context);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Row(
        children: [
          Expanded(
            child: ElevatedButton(
              onPressed: () {
                setState(() => _isFollowing = !_isFollowing);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: _isFollowing
                    ? colors.surfaceContainerHighest
                    : colors.primaryContainer,
                foregroundColor: _isFollowing
                    ? colors.onSurface
                    : colors.onPrimaryContainer,
                padding: const EdgeInsets.symmetric(vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              child: Text(
                _isFollowing ? 'Following' : 'Follow',
                style: GoogleFonts.spaceGrotesk(
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1,
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Container(
            decoration: BoxDecoration(
              color: colors.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: colors.outlineVariant.withAlpha(51)),
            ),
            child: IconButton(
              icon: Icon(Icons.message, color: colors.onSurface),
              onPressed: () {},
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTapesTab() {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
      children: [
        _TapeCard(
          title: 'Morning Tube Warmup',
          time: '2h ago',
          plays: '1.2K',
          waveform: [0.5, 0.7, 0.9, 0.8, 0.6, 0.4, 0.5, 0.7, 0.9, 0.8],
          likes: 89,
          comments: 12,
          retapes: 5,
        ),
        _TapeCard(
          title: 'Late Night Synth Jam',
          time: '1d ago',
          plays: '3.4K',
          waveform: [0.3, 0.5, 0.7, 0.9, 1.0, 0.8, 0.6, 0.4, 0.5, 0.7],
          likes: 234,
          comments: 45,
          retapes: 28,
        ),
        _TapeCard(
          title: 'Vintage Marantz Demo',
          time: '3d ago',
          plays: '8.9K',
          waveform: [0.4, 0.6, 0.8, 0.9, 1.0, 0.9, 0.8, 0.7, 0.5, 0.6],
          likes: 567,
          comments: 89,
          retapes: 102,
        ),
      ],
    );
  }

  Widget _buildLikesTab() {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
      children: [
        _TapeCard(
          title: 'The Warmth of Analog',
          time: '5h ago',
          plays: '2.4K',
          waveform: [0.2, 0.4, 0.6, 0.8, 1.0, 0.8, 0.6, 0.4, 0.2, 0.3],
          likes: 892,
          comments: 124,
          retapes: 156,
          isLiked: true,
        ),
        _TapeCard(
          title: 'Cassette Hiss Appreciation',
          time: '1d ago',
          plays: '1.8K',
          waveform: [0.3, 0.5, 0.4, 0.6, 0.8, 0.7, 0.5, 0.6, 0.9, 0.8],
          likes: 445,
          comments: 67,
          retapes: 89,
          isLiked: true,
        ),
      ],
    );
  }

  Widget _buildAboutTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _AboutSection(
            title: 'BIO',
            content:
                'Audio engineer & vintage gear collector. I believe in the warmth of analog and the soul of tape.',
          ),
          const SizedBox(height: 16),
          _AboutSection(
            title: 'GEAR',
            content:
                '• Studer A80 Reel-to-Reel\n• Nakamichi Dragon\n• Marantz 2270\n• Technics SL-1200G\n• Apollo Twin X Interface',
          ),
          const SizedBox(height: 16),
          _AboutSection(
            title: 'FAVORITE ARTISTS',
            content:
                'Pink Floyd, Led Zeppelin, Steely Dan, Tame Impala, Khruangbin',
          ),
          const SizedBox(height: 16),
          _AboutSection(title: 'JOINED', content: 'March 2024'),
          const SizedBox(height: 24),
          _buildFollowersSection(),
        ],
      ),
    );
  }

  Widget _buildFollowersSection() {
    final colors = _c(context);
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colors.surfaceContainer,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'FOLLOWERS',
                style: GoogleFonts.spaceGrotesk(
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                  color: colors.secondary,
                  letterSpacing: 1.5,
                ),
              ),
              TextButton(
                onPressed: () {},
                child: Text(
                  'See all',
                  style: GoogleFonts.spaceGrotesk(
                    fontSize: 11,
                    color: colors.primary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 80,
            child: ListView(
              scrollDirection: Axis.horizontal,
              children: [
                _FollowerAvatar(name: 'Master_Control'),
                _FollowerAvatar(name: 'Cassette_Kid'),
                _FollowerAvatar(name: 'Vinyl_Junkie'),
                _FollowerAvatar(name: 'Tube_Amplifier'),
                _FollowerAvatar(name: 'Synth_Pioneer'),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SliverTabBarDelegate extends SliverPersistentHeaderDelegate {
  final TabBar tabBar;
  final Color backgroundColor;

  _SliverTabBarDelegate(this.tabBar, this.backgroundColor);

  @override
  double get minExtent => tabBar.preferredSize.height;

  @override
  double get maxExtent => tabBar.preferredSize.height;

  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) {
    return Container(color: backgroundColor, child: tabBar);
  }

  @override
  bool shouldRebuild(_SliverTabBarDelegate oldDelegate) {
    return false;
  }
}

class _InfoChip extends StatelessWidget {
  final IconData icon;
  final String text;

  const _InfoChip({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    final colors = ThemeColorsProvider.of(context);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 12, color: colors.secondary.withAlpha(153)),
        const SizedBox(width: 4),
        Text(
          text,
          style: GoogleFonts.inter(
            fontSize: 11,
            color: colors.secondary.withAlpha(179),
          ),
        ),
      ],
    );
  }
}

class _StatColumn extends StatelessWidget {
  final String value;
  final String label;

  const _StatColumn({required this.value, required this.label});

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

class _TapeCard extends StatelessWidget {
  final String title;
  final String time;
  final String plays;
  final List<double> waveform;
  final int likes;
  final int comments;
  final int retapes;
  final bool isLiked;

  const _TapeCard({
    required this.title,
    required this.time,
    required this.plays,
    required this.waveform,
    required this.likes,
    required this.comments,
    required this.retapes,
    this.isLiked = false,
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
                  isLiked ? Icons.favorite : Icons.favorite_border,
                  color: isLiked ? colors.primary : colors.onSurfaceVariant,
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

class _AboutSection extends StatelessWidget {
  final String title;
  final String content;

  const _AboutSection({required this.title, required this.content});

  @override
  Widget build(BuildContext context) {
    final colors = ThemeColorsProvider.of(context);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colors.surfaceContainer,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: GoogleFonts.spaceGrotesk(
              fontSize: 10,
              fontWeight: FontWeight.bold,
              color: colors.secondary,
              letterSpacing: 1.5,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            content,
            style: GoogleFonts.inter(
              fontSize: 13,
              color: colors.onSurfaceVariant,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }
}

class _FollowerAvatar extends StatelessWidget {
  final String name;

  const _FollowerAvatar({required this.name});

  @override
  Widget build(BuildContext context) {
    final colors = ThemeColorsProvider.of(context);
    return Padding(
      padding: const EdgeInsets.only(right: 12),
      child: Column(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: colors.surfaceContainerLowest,
              border: Border.all(color: colors.primary.withAlpha(77), width: 2),
            ),
            child: ClipOval(
              child: Container(
                color: colors.surfaceContainerHighest,
                child: Icon(
                  Icons.person,
                  color: colors.onSurfaceVariant,
                  size: 24,
                ),
              ),
            ),
          ),
          const SizedBox(height: 4),
          SizedBox(
            width: 56,
            child: Text(
              name,
              style: GoogleFonts.spaceGrotesk(
                fontSize: 9,
                color: colors.onSurfaceVariant,
              ),
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
            ),
          ),
        ],
      ),
    );
  }
}
