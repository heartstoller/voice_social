import 'dart:math';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:audioplayers/audioplayers.dart';
import '../models/post.dart';
import '../services/auth_provider.dart';
import '../services/haptic_provider.dart';
import '../services/post_service.dart';
import '../services/follow_service.dart';
import '../theme/app_theme_provider.dart';
import '../widgets/analog_bottom_nav_bar.dart';
import '../widgets/analog_post_card.dart';
import '../widgets/analog_top_app_bar.dart';
import 'discover_screen.dart';
import 'alerts_screen.dart';
import 'record_screen.dart';
import 'comment_screen.dart';
import 'profile_screen.dart';
import 'settings_screen.dart';

class FeedScreen extends StatefulWidget {
  const FeedScreen({super.key});

  @override
  State<FeedScreen> createState() => _FeedScreenState();
}

class _FeedScreenState extends State<FeedScreen> {
  AnalogNavItem _activeNavItem = AnalogNavItem.feed;
  final PostService _postService = PostService();
  final FollowService _followService = FollowService();

  List<Post> _feedPosts = [];
  Set<String> _likedPostIds = {};
  Set<String> _repostedPostIds = {};
  Set<String> _followingUserIds = {};
  bool _isFeedLoading = true;
  final Map<String, List<double>> _postWaveforms = {};
  List<Post> _profilePosts = [];
  bool _isProfilePostsLoading = true;

  final AudioPlayer _player = AudioPlayer();
  String? _playingPostId;
  final ValueNotifier<double> _playProgressNotifier = ValueNotifier(0.0);
  Duration? _playerDuration;
  DateTime _lastPositionUpdate = DateTime.now();

  ThemeColors get _c => ThemeColorsProvider.of(context);

  @override
  void initState() {
    super.initState();
    _initPlayer();
    _loadFeed();
    _loadProfilePosts();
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
      setState(() => _playingPostId = null);
    });
  }

  @override
  void dispose() {
    _player.dispose();
    super.dispose();
  }

  Future<void> _loadFeed() async {
    setState(() {
      _isFeedLoading = true;
      _likedPostIds.clear();
      _repostedPostIds.clear();
    });
    try {
      final auth = context.read<AuthProvider>();
      final userId = auth.user?.id;
      if (userId != null) {
        _followingUserIds = (await _followService.getFollowedUserIds(
          userId,
        )).toSet();
      }
      _feedPosts = await _postService.getRecentPosts();
      _feedPosts.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      for (final post in _feedPosts) {
        _postWaveforms[post.id] = _randomWaveform();
        if (userId != null) {
          if (await _postService.isLiked(post.id, userId)) {
            _likedPostIds.add(post.id);
          }
          if (await _postService.isReposted(post.id, userId)) {
            _repostedPostIds.add(post.id);
          }
        }
      }
    } catch (_) {}
    if (mounted) setState(() => _isFeedLoading = false);
  }

  Future<void> _loadProfilePosts() async {
    final auth = context.read<AuthProvider>();
    final userId = auth.user?.id;
    if (userId == null) return;
    try {
      final posts = await _postService.getUserPosts(userId);
      for (final post in posts) {
        _postWaveforms[post.id] = _randomWaveform();
        final liked = await _postService.isLiked(post.id, userId);
        final reposted = await _postService.isReposted(post.id, userId);
        if (liked) _likedPostIds.add(post.id);
        if (reposted) _repostedPostIds.add(post.id);
      }
      if (mounted) {
        setState(() {
          _profilePosts = posts;
          _isProfilePostsLoading = false;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _isProfilePostsLoading = false);
    }
  }

  Future<void> _toggleLike(Post post) async {
    context.read<HapticProvider>().light();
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
    context.read<HapticProvider>().medium();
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

  String _formatTimeAgo(DateTime date) {
    final diff = DateTime.now().difference(date);
    if (diff.inMinutes < 1) return 'now';
    if (diff.inMinutes < 60) return '${diff.inMinutes}m';
    if (diff.inHours < 24) return '${diff.inHours}h';
    if (diff.inDays < 7) return '${diff.inDays}d';
    return '${diff.inDays ~/ 7}w';
  }

  List<double> _randomWaveform() {
    final rng = Random();
    return List.generate(26, (_) => 0.1 + rng.nextDouble() * 0.9);
  }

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

  void _navigateToPostComments(Post post) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) =>
            CommentScreen(postId: post.id, postUserId: post.userId),
      ),
    );
  }

  void _navigateToUserProfileFromPost(String userId) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => ProfileScreen(targetUserId: userId),
      ),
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
      const AlertsScreen(),
      const SizedBox.shrink(),
      const DiscoverScreen(),
      _buildProfileTab(),
    ];
  }

  Widget _buildProfileTab() {
    final user = context.watch<AuthProvider>().user;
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
                    child: user?.photoUrl != null
                        ? Image.network(user!.photoUrl!, fit: BoxFit.cover)
                        : Container(
                            color: _c.surfaceContainerHighest,
                            child: Icon(
                              Icons.person,
                              color: _c.primary,
                              size: 36,
                            ),
                          ),
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  user?.displayName ?? 'User',
                  style: GoogleFonts.spaceGrotesk(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: _c.onSurface,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '@${user?.username ?? 'username'}',
                  style: GoogleFonts.spaceGrotesk(
                    fontSize: 12,
                    color: _c.secondary.withAlpha(179),
                    letterSpacing: 0.5,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  user?.bio ?? '',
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
                      _ProfileStat(
                        value: '${user?.postCount ?? 0}',
                        label: 'POSTS',
                      ),
                      _ProfileStat(value: '0', label: 'PLAYS'),
                      _ProfileStat(value: '0', label: 'LIKES'),
                      _ProfileStat(
                        value: '${user?.followerCount ?? 0}',
                        label: 'FOLLOWERS',
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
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
        if (_isProfilePostsLoading)
          const SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.all(32),
              child: Center(child: CircularProgressIndicator()),
            ),
          )
        else if (_profilePosts.isEmpty)
          SliverToBoxAdapter(
            child: Center(
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Text(
                  'No posts yet',
                  style: GoogleFonts.inter(
                    fontSize: 13,
                    color: ThemeColorsProvider.of(context).onSurfaceVariant,
                  ),
                ),
              ),
            ),
          )
        else
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 100),
            sliver: SliverList.separated(
              itemCount: _profilePosts.length,
              separatorBuilder: (context, index) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                final post = _profilePosts[index];
                return AnalogPostCard(
                  username:
                      context.read<AuthProvider>().user?.displayName ?? 'User',
                  handle:
                      context.read<AuthProvider>().user?.username ?? 'unknown',
                  timeAgo: _formatTimeAgo(post.createdAt),
                  photoUrl: context.read<AuthProvider>().user?.photoUrl,
                  content: post.caption,
                  waveformAmplitudes:
                      _postWaveforms[post.id] ?? _randomWaveform(),
                  visualizerLabel: '${post.durationSeconds}s',
                  duration: post.durationSeconds,
                  commentCount: post.commentCount,
                  repostCount: post.repostCount,
                  likeCount: post.likeCount,
                  isLiked: _likedPostIds.contains(post.id),
                  isReposted: _repostedPostIds.contains(post.id),
                  isPlaying: _playingPostId == post.id,
                  playProgressNotifier: _playingPostId == post.id
                      ? _playProgressNotifier
                      : null,
                  onPlayTap: () => _togglePlayback(post),
                  onCommentTap: () => _navigateToPostComments(post),
                  onRepostTap: () => _toggleRepost(post),
                  onLikeTap: () => _toggleLike(post),
                  onShareTap: () => _showShareSheet(),
                  onMoreTap: () => _showPostOptions(),
                );
              },
            ),
          ),
      ],
    );
  }

  Future<void> _onRefresh() async {
    await _loadFeed();
  }

  Widget _buildFeedContent() {
    return SafeArea(
      child: RefreshIndicator(
        onRefresh: _onRefresh,
        color: _c.primary,
        displacement: 80,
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
      ),
    );
  }

  Widget _buildFeedHeader() {
    return Text(
      'LIVE FEED',
      style: GoogleFonts.spaceGrotesk(
        fontSize: 32,
        fontWeight: FontWeight.bold,
        color: _c.onSurface,
        letterSpacing: -0.5,
      ),
    );
  }

  Widget _buildFeed() {
    if (_isFeedLoading) {
      return SliverFillRemaining(
        child: Center(child: CircularProgressIndicator(color: _c.primary)),
      );
    }

    if (_feedPosts.isEmpty) {
      return SliverFillRemaining(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.mic_none, size: 64, color: _c.onSurfaceVariant),
              const SizedBox(height: 16),
              Text(
                'No posts yet',
                style: GoogleFonts.spaceGrotesk(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: _c.onSurface,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Record your first post or follow other users to see their posts here.',
                textAlign: TextAlign.center,
                style: GoogleFonts.inter(
                  fontSize: 13,
                  color: _c.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      );
    }

    return SliverList.separated(
      itemCount: _feedPosts.length,
      itemBuilder: (context, index) {
        final post = _feedPosts[index];
        final auth = context.read<AuthProvider>();
        final currentUserId = auth.user?.id;
        final showFollow =
            currentUserId != null &&
            currentUserId != post.userId &&
            !_followingUserIds.contains(post.userId);

        return RepaintBoundary(
          child: AnalogPostCard(
            username: '@${post.userUsername ?? 'unknown'}',
            handle: post.userUsername ?? 'unknown',
            timeAgo: _formatTimeAgo(post.createdAt),
            photoUrl: post.userPhotoUrl,
            content: post.caption,
            waveformAmplitudes: _postWaveforms[post.id]!,
            visualizerLabel: '${post.durationSeconds}s',
            duration: post.durationSeconds,
            commentCount: post.commentCount,
            repostCount: post.repostCount,
            likeCount: post.likeCount,
            isLiked: _likedPostIds.contains(post.id),
            isReposted: _repostedPostIds.contains(post.id),
            showFollow: showFollow,
            isPlaying: _playingPostId == post.id,
            playProgressNotifier: _playingPostId == post.id
                ? _playProgressNotifier
                : null,
            onPlayTap: () => _togglePlayback(post),
            onCommentTap: () => _navigateToPostComments(post),
            onRepostTap: () => _toggleRepost(post),
            onLikeTap: () => _toggleLike(post),
            onShareTap: () => _showShareSheet(),
            onProfileTap: () => _navigateToUserProfileFromPost(post.userId),
            onFollowTap: () => _showSnackBar('Following...'),
            onMoreTap: () => _showPostOptions(),
          ),
        );
      },
      separatorBuilder: (context, index) => const SizedBox(height: 12),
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
              title: const Text('Save Post'),
              onTap: () {
                Navigator.pop(context);
                _showSnackBar('Post saved!');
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
