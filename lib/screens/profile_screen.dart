import 'dart:math';

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:audioplayers/audioplayers.dart';
import '../models/post.dart';
import '../models/user.dart';
import '../services/auth_provider.dart';
import '../services/follow_service.dart';
import '../services/post_service.dart';
import '../supabase/supabase_config.dart';
import '../theme/app_theme_provider.dart';
import '../screens/settings_screen.dart';
import '../widgets/analog_post_card.dart';
import '../screens/comment_screen.dart';

class ProfileScreen extends StatefulWidget {
  final VoidCallback? onBack;
  final String? targetUserId;

  const ProfileScreen({super.key, this.onBack, this.targetUserId});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  bool get _isOwnProfile => widget.targetUserId == null;
  final FollowService _followService = FollowService();
  final PostService _postService = PostService();
  AppUser? _viewUser;
  bool _isFollowing = false;
  bool _isLoadingUser = false;
  List<Post> _userPosts = [];
  bool _isLoadingPosts = true;

  final AudioPlayer _player = AudioPlayer();
  String? _playingPostId;
  final ValueNotifier<double> _playProgressNotifier = ValueNotifier(0.0);
  Duration? _playerDuration;
  DateTime _lastPositionUpdate = DateTime.now();
  Set<String> _likedPostIds = {};
  Set<String> _repostedPostIds = {};

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    if (!_isOwnProfile) {
      _loadTargetUser();
    } else {
      context.read<AuthProvider>().refreshUser();
    }
    _loadUserPosts();
    _initPlayer();
  }

  void _initPlayer() {
    _player.onDurationChanged.listen((duration) {
      _playerDuration = duration;
    });
    _player.onPositionChanged.listen((position) {
      final now = DateTime.now();
      if (now.difference(_lastPositionUpdate).inMilliseconds < 120) return;
      _lastPositionUpdate = now;
      final duration = _playerDuration;
      if (duration != null && duration > Duration.zero) {
        _playProgressNotifier.value =
            position.inMilliseconds / duration.inMilliseconds;
      }
    });
    _player.onPlayerComplete.listen((_) {
      _playProgressNotifier.value = 0.0;
      if (mounted) setState(() => _playingPostId = null);
    });
  }

  Future<void> _loadTargetUser() async {
    if (widget.targetUserId == null) return;
    setState(() => _isLoadingUser = true);
    try {
      final client = SupabaseConfig.client;
      final response = await client
          .from('users')
          .select()
          .eq('id', widget.targetUserId!)
          .maybeSingle();
      if (response != null && mounted) {
        _viewUser = AppUser.fromSupabase(response);
        _loadFollowState();
      }
    } catch (_) {}
    if (mounted) setState(() => _isLoadingUser = false);
  }

  Future<void> _toggleFollow() async {
    final auth = context.read<AuthProvider>();
    final currentId = auth.user?.id;
    final targetId = widget.targetUserId;
    if (currentId == null || targetId == null) return;

    setState(() => _isFollowing = !_isFollowing);
    try {
      if (_isFollowing) {
        await _followService.follow(currentId, targetId);
      } else {
        await _followService.unfollow(currentId, targetId);
      }
      auth.refreshUser();
    } catch (_) {
      setState(() => _isFollowing = !_isFollowing);
    }
  }

  Future<void> _loadFollowState() async {
    final auth = context.read<AuthProvider>();
    final currentId = auth.user?.id;
    if (currentId == null || widget.targetUserId == null) return;
    try {
      final following = await _followService.isFollowing(
        currentId,
        widget.targetUserId!,
      );
      if (mounted) setState(() => _isFollowing = following);
    } catch (_) {}
  }

  Future<void> _loadUserPosts() async {
    final auth = context.read<AuthProvider>();
    final userId = widget.targetUserId ?? auth.user?.id;
    if (userId == null) return;
    try {
      final posts = await _postService.getUserPosts(userId);
      if (mounted)
        setState(() {
          _userPosts = posts;
          _isLoadingPosts = false;
        });
    } catch (_) {
      if (mounted) setState(() => _isLoadingPosts = false);
    }
  }

  @override
  void dispose() {
    _tabController.dispose();
    _player.dispose();
    super.dispose();
  }

  ThemeColors _c(BuildContext context) => ThemeColorsProvider.of(context);

  @override
  Widget build(BuildContext context) {
    final colors = _c(context);
    context.watch<AuthProvider>();
    return Scaffold(
      backgroundColor: colors.surface,
      body: NestedScrollView(
        key: ValueKey('profile_${_displayUser?.id}_${_displayUser?.photoUrl}'),
        headerSliverBuilder: (context, innerBoxIsScrolled) => [
          SliverAppBar(
            backgroundColor: colors.surface,
            elevation: 0,
            pinned: true,
            expandedHeight: 340,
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
                      onPressed: _toggleFollow,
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
                  Tab(text: 'POSTS'),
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
          children: [_buildPostsTab(), _buildLikesTab(), _buildAboutTab()],
        ),
      ),
    );
  }

  Widget _buildProfileHeader() {
    final colors = _c(context);
    if (!_isOwnProfile && _isLoadingUser) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.only(top: 80),
          child: CircularProgressIndicator(color: colors.primary),
        ),
      );
    }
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
            const SizedBox(height: 24),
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

  AppUser? get _displayUser => _viewUser ?? context.read<AuthProvider>().user;

  Widget _buildAvatarSection() {
    final colors = _c(context);
    final user = _displayUser;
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
            child: user?.photoUrl != null
                ? Image.network(user!.photoUrl!, fit: BoxFit.cover)
                : Container(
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
    final user = _displayUser;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        children: [
          Text(
            user?.displayName ?? 'User',
            style: GoogleFonts.spaceGrotesk(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: colors.onSurface,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            '@${user?.username ?? 'username'}',
            style: GoogleFonts.spaceGrotesk(
              fontSize: 12,
              color: colors.secondary.withAlpha(179),
              letterSpacing: 0.5,
            ),
          ),
          if ((user?.bio ?? '').isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(
              user!.bio!,
              textAlign: TextAlign.center,
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
              style: GoogleFonts.inter(
                fontSize: 12,
                color: colors.onSurfaceVariant,
                height: 1.4,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildStatsRow() {
    final colors = _c(context);
    final user = _displayUser;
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
          _StatColumn(value: '${user?.postCount ?? 0}', label: 'POSTS'),
          _buildStatDivider(),
          _StatColumn(
            value: '${user?.followingCount ?? 0}',
            label: 'FOLLOWING',
          ),
          _buildStatDivider(),
          _StatColumn(value: '${user?.followerCount ?? 0}', label: 'FOLLOWERS'),
          _buildStatDivider(),
          _StatColumn(value: '0', label: 'LIKES'),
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
      child: SizedBox(
        width: double.infinity,
        child: ElevatedButton(
          onPressed: _toggleFollow,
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
    );
  }

  void _togglePlayback(Post post) async {
    if (_playingPostId == post.id) {
      await _player.stop();
      _playProgressNotifier.value = 0.0;
      setState(() => _playingPostId = null);
      return;
    }
    await _player.stop();
    _playProgressNotifier.value = 0.0;
    setState(() => _playingPostId = post.id);
    await _player.play(UrlSource(post.downloadUrl));
  }

  Future<void> _toggleLike(Post post) async {
    final auth = context.read<AuthProvider>();
    final userId = auth.user?.id;
    if (userId == null) return;
    try {
      await _postService.toggleLike(post.id, userId);
      final isLiked = await _postService.isLiked(post.id, userId);
      setState(() {
        if (isLiked) {
          _likedPostIds.add(post.id);
        } else {
          _likedPostIds.remove(post.id);
        }
      });
    } catch (_) {}
  }

  Future<void> _toggleRepost(Post post) async {
    final auth = context.read<AuthProvider>();
    final userId = auth.user?.id;
    if (userId == null) return;
    try {
      await _postService.toggleRepost(post.id, userId);
      final isReposted = await _postService.isReposted(post.id, userId);
      setState(() {
        if (isReposted) {
          _repostedPostIds.add(post.id);
        } else {
          _repostedPostIds.remove(post.id);
        }
      });
    } catch (_) {}
  }

  Widget _buildPostsTab() {
    if (_isLoadingPosts) {
      return Center(
        child: CircularProgressIndicator(
          color: ThemeColorsProvider.of(context).primary,
        ),
      );
    }
    if (_userPosts.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Text(
            'No posts yet. Create your first post!',
            style: GoogleFonts.inter(
              fontSize: 13,
              color: ThemeColorsProvider.of(context).onSurfaceVariant,
            ),
          ),
        ),
      );
    }
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
      children: _userPosts.map((post) {
        final rng = Random(post.id.hashCode);
        final waveform = List.generate(26, (_) => 0.1 + rng.nextDouble() * 0.9);
        final diff = DateTime.now().difference(post.createdAt);
        String timeAgo;
        if (diff.inMinutes < 1)
          timeAgo = 'now';
        else if (diff.inMinutes < 60)
          timeAgo = '${diff.inMinutes}m ago';
        else if (diff.inHours < 24)
          timeAgo = '${diff.inHours}h ago';
        else
          timeAgo = '${diff.inDays}d ago';

        return Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: AnalogPostCard(
            username: '@${post.userUsername ?? 'unknown'}',
            handle: post.userUsername ?? 'unknown',
            timeAgo: timeAgo,
            photoUrl: post.userPhotoUrl,
            content: post.caption,
            waveformAmplitudes: waveform,
            visualizerLabel: '${post.durationSeconds}s',
            duration: post.durationSeconds,
            commentCount: post.commentCount,
            repostCount: post.repostCount,
            likeCount: post.likeCount,
            isLiked: _likedPostIds.contains(post.id),
            isReposted: _repostedPostIds.contains(post.id),
            showFollow: false,
            isPlaying: _playingPostId == post.id,
            playProgressNotifier: _playingPostId == post.id
                ? _playProgressNotifier
                : null,
            onPlayTap: () => _togglePlayback(post),
            onCommentTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) =>
                      CommentScreen(postId: post.id, postUserId: post.userId),
                ),
              );
            },
            onRepostTap: () => _toggleRepost(post),
            onLikeTap: () => _toggleLike(post),
            onProfileTap: () {},
          ),
        );
      }).toList(),
    );
  }

  Widget _buildLikesTab() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Text(
          'No liked posts yet',
          style: GoogleFonts.inter(
            fontSize: 13,
            color: ThemeColorsProvider.of(context).onSurfaceVariant,
          ),
        ),
      ),
    );
  }

  Widget _buildAboutTab() {
    final user = _displayUser;
    final joined = user?.createdAt != null
        ? _formatMonthYear(user!.createdAt)
        : 'Unknown';
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (_isOwnProfile || (user?.bio ?? '').isNotEmpty)
            _AboutSection(title: 'BIO', content: user?.bio ?? 'No bio yet.'),
          if (!_isOwnProfile) ...[
            const SizedBox(height: 16),
            _AboutSection(title: 'JOINED', content: joined),
          ],
          if (_isOwnProfile) ...[
            const SizedBox(height: 16),
            _AboutSection(title: 'JOINED', content: joined),
          ],
        ],
      ),
    );
  }

  String _formatMonthYear(DateTime date) {
    const months = [
      'January',
      'February',
      'March',
      'April',
      'May',
      'June',
      'July',
      'August',
      'September',
      'October',
      'November',
      'December',
    ];
    return '${months[date.month - 1]} ${date.year}';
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
