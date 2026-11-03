import 'dart:async';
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
import '../theme/app_theme_provider.dart';
import '../widgets/analog_post_card.dart';
import '../screens/settings_screen.dart';
import '../screens/profile_screen.dart';
import '../screens/comment_screen.dart';

class DiscoverScreen extends StatefulWidget {
  const DiscoverScreen({super.key});

  @override
  State<DiscoverScreen> createState() => _DiscoverScreenState();
}

class _DiscoverScreenState extends State<DiscoverScreen> {
  final TextEditingController _searchController = TextEditingController();
  final FollowService _followService = FollowService();
  final PostService _postService = PostService();
  Timer? _debounce;

  List<AppUser> _searchResults = [];
  bool _isSearching = false;
  String _togglingUserId = '';
  Set<String> _followingIds = {};

  List<Post> _trendingPosts = [];
  bool _isLoadingTrending = true;

  final AudioPlayer _player = AudioPlayer();
  final ValueNotifier<String?> _playingPostId = ValueNotifier(null);
  final ValueNotifier<double> _playProgressNotifier = ValueNotifier(0.0);
  Duration? _playerDuration;
  DateTime _lastPositionUpdate = DateTime.now();

  ThemeColors _c(BuildContext context) => ThemeColorsProvider.of(context);

  @override
  void initState() {
    super.initState();
    _searchController.addListener(_onSearchChanged);
    _loadTrending();
    _initPlayer();
  }

  @override
  void dispose() {
    _searchController.removeListener(_onSearchChanged);
    _searchController.dispose();
    _debounce?.cancel();
    _player.dispose();
    super.dispose();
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
      _playingPostId.value = null;
    });
  }

  void _onSearchChanged() {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 400), () {
      _performSearch(_searchController.text.trim());
    });
  }

  Future<void> _loadTrending() async {
    try {
      final posts = await _postService.getTrendingPosts(limit: 20);
      if (mounted) {
        setState(() {
          _trendingPosts = posts;
          _isLoadingTrending = false;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _isLoadingTrending = false);
    }
  }

  Future<void> _performSearch(String query) async {
    if (query.isEmpty) {
      setState(() {
        _searchResults = [];
        _isSearching = false;
      });
      return;
    }

    setState(() => _isSearching = true);

    try {
      final supabase = context.read<AuthProvider>();
      final results = await supabase.searchUsers(query);
      if (mounted) {
        setState(() => _searchResults = results);
        _loadFollowStates(results);
      }
    } catch (_) {
      if (mounted) setState(() => _searchResults = []);
    } finally {
      if (mounted) setState(() => _isSearching = false);
    }
  }

  Future<void> _toggleFollow(String userId) async {
    final auth = context.read<AuthProvider>();
    final currentId = auth.user?.id;
    if (currentId == null || currentId == userId) return;

    setState(() => _togglingUserId = userId);
    try {
      final following = _followingIds.contains(userId);
      if (following) {
        await _followService.unfollow(currentId, userId);
        setState(() => _followingIds.remove(userId));
      } else {
        await _followService.follow(currentId, userId);
        setState(() => _followingIds.add(userId));
      }
      auth.refreshUser();
    } catch (_) {}
    if (mounted) setState(() => _togglingUserId = '');
  }

  Future<void> _loadFollowStates(List<AppUser> users) async {
    final auth = context.read<AuthProvider>();
    final currentId = auth.user?.id;
    if (currentId == null) return;
    try {
      final ids = await _followService.getFollowedUserIds(currentId);
      if (mounted) setState(() => _followingIds = ids.toSet());
    } catch (_) {}
  }

  Future<void> _openPostSheet(Post post) async {
    final rng = Random(post.id.hashCode);
    final waveform = List.generate(26, (_) => 0.1 + rng.nextDouble() * 0.9);

    await Navigator.push(
      context,
      PageRouteBuilder(
        opaque: false,
        barrierDismissible: true,
        barrierColor: Colors.black54,
        pageBuilder: (ctx, _, _) => Center(
          child: Container(
            margin: const EdgeInsets.symmetric(horizontal: 24),
            constraints: BoxConstraints(
              maxHeight: MediaQuery.of(ctx).size.height * 0.75,
            ),
            child: Material(
              color: Colors.transparent,
              child: SingleChildScrollView(
                child: ValueListenableBuilder<String?>(
                  valueListenable: _playingPostId,
                  builder: (_, playingId, _) => AnalogPostCard(
                    username: '@${post.userUsername ?? 'unknown'}',
                    handle: post.userUsername ?? 'unknown',
                    timeAgo: _formatTimeAgo(post.createdAt),
                    photoUrl: post.userPhotoUrl,
                    content: post.caption,
                    waveformAmplitudes: waveform,
                    visualizerLabel: '${post.durationSeconds}s',
                    duration: post.durationSeconds,
                    commentCount: post.commentCount,
                    repostCount: post.repostCount,
                    likeCount: post.likeCount,
                    showFollow: false,
                    isPlaying: playingId == post.id,
                    playProgressNotifier: playingId == post.id
                        ? _playProgressNotifier
                        : null,
                    onPlayTap: () => _toggleTrendingPlayback(post),
                    onCommentTap: () {
                      Navigator.pop(ctx);
                      _navigateToTrendingComments(post);
                    },
                    onRepostTap: () => _toggleTrendingRepost(post),
                    onLikeTap: () => _toggleTrendingLike(post),
                    onProfileTap: () {
                      Navigator.pop(ctx);
                      _openUserProfile(post.userId);
                    },
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await _player.stop();
    _playProgressNotifier.value = 0.0;
    _playingPostId.value = null;
  }

  void _toggleTrendingPlayback(Post post) async {
    if (_playingPostId.value == post.id) {
      await _player.stop();
      _playProgressNotifier.value = 0.0;
      _playingPostId.value = null;
      return;
    }
    await _player.stop();
    _playProgressNotifier.value = 0.0;
    _playingPostId.value = post.id;
    await _player.play(UrlSource(post.downloadUrl));
  }

  Future<void> _toggleTrendingLike(Post post) async {
    final auth = context.read<AuthProvider>();
    final userId = auth.user?.id;
    if (userId == null) return;
    try {
      await _postService.toggleLike(post.id, userId);
    } catch (_) {}
  }

  Future<void> _toggleTrendingRepost(Post post) async {
    final auth = context.read<AuthProvider>();
    final userId = auth.user?.id;
    if (userId == null) return;
    try {
      await _postService.toggleRepost(post.id, userId);
    } catch (_) {}
  }

  void _navigateToTrendingComments(Post post) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) =>
            CommentScreen(postId: post.id, postUserId: post.userId),
      ),
    );
  }

  String _formatTimeAgo(DateTime date) {
    final diff = DateTime.now().difference(date);
    if (diff.inMinutes < 1) return 'now';
    if (diff.inMinutes < 60) return '${diff.inMinutes}m';
    if (diff.inHours < 24) return '${diff.inHours}h';
    if (diff.inDays < 7) return '${diff.inDays}d';
    return '${diff.inDays ~/ 7}w';
  }

  void _openUserProfile(dynamic user) {
    final userId = user is AppUser ? user.id : user as String;
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ProfileScreen(targetUserId: userId),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = _c(context);
    return Scaffold(
      backgroundColor: colors.surface,
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(child: _buildSearchBar(context)),
          if (_searchController.text.trim().isNotEmpty)
            _buildSearchResults()
          else ...[
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
                child: Text(
                  'Trending',
                  style: GoogleFonts.spaceGrotesk(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: colors.primary,
                    letterSpacing: -0.5,
                  ),
                ),
              ),
            ),
            if (_isLoadingTrending)
              const SliverFillRemaining(
                child: Center(child: CircularProgressIndicator()),
              )
            else if (_trendingPosts.isEmpty)
              SliverToBoxAdapter(
                child: Center(
                  child: Padding(
                    padding: const EdgeInsets.all(32),
                    child: Text(
                      'No trending posts yet',
                      style: GoogleFonts.inter(color: colors.onSurfaceVariant),
                    ),
                  ),
                ),
              )
            else
              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                sliver: SliverList(
                  delegate: SliverChildBuilderDelegate((context, index) {
                    final post = _trendingPosts[index];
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

                    return GestureDetector(
                      onTap: () => _openPostSheet(post),
                      child: Container(
                        margin: const EdgeInsets.only(bottom: 10),
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: colors.surfaceContainerHigh,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: colors.outlineVariant.withAlpha(77),
                          ),
                        ),
                        child: Row(
                          children: [
                            GestureDetector(
                              onTap: () => _openUserProfile(post.userId),
                              child: Container(
                                width: 44,
                                height: 44,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: colors.surfaceContainerLowest,
                                  border: Border.all(
                                    color: colors.primary.withAlpha(77),
                                    width: 2,
                                  ),
                                ),
                                child: ClipOval(
                                  child: post.userPhotoUrl != null
                                      ? Image.network(
                                          post.userPhotoUrl!,
                                          fit: BoxFit.cover,
                                        )
                                      : Icon(
                                          Icons.person,
                                          color: colors.onSurfaceVariant,
                                          size: 22,
                                        ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  GestureDetector(
                                    onTap: () => _openUserProfile(post.userId),
                                    child: Text(
                                      post.userDisplayName ??
                                          post.userUsername ??
                                          'User',
                                      style: GoogleFonts.spaceGrotesk(
                                        fontSize: 13,
                                        fontWeight: FontWeight.bold,
                                        color: colors.onSurface,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    post.caption ?? 'Untitled',
                                    style: GoogleFonts.inter(
                                      fontSize: 12,
                                      color: colors.onSurfaceVariant,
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
                                        color: colors.onSurfaceVariant
                                            .withAlpha(153),
                                      ),
                                      const SizedBox(width: 4),
                                      Text(
                                        timeAgo,
                                        style: GoogleFonts.spaceGrotesk(
                                          fontSize: 10,
                                          color: colors.onSurfaceVariant
                                              .withAlpha(153),
                                        ),
                                      ),
                                      const SizedBox(width: 12),
                                      Icon(
                                        Icons.favorite,
                                        size: 10,
                                        color: colors.primary.withAlpha(179),
                                      ),
                                      const SizedBox(width: 4),
                                      Text(
                                        '${post.likeCount}',
                                        style: GoogleFonts.spaceGrotesk(
                                          fontSize: 10,
                                          color: colors.primary.withAlpha(179),
                                        ),
                                      ),
                                      const SizedBox(width: 12),
                                      Icon(
                                        Icons.replay,
                                        size: 10,
                                        color: colors.secondary.withAlpha(153),
                                      ),
                                      const SizedBox(width: 4),
                                      Text(
                                        '${post.repostCount}',
                                        style: GoogleFonts.spaceGrotesk(
                                          fontSize: 10,
                                          color: colors.secondary.withAlpha(
                                            153,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                            Icon(
                              Icons.trending_up,
                              color: colors.primary,
                              size: 20,
                            ),
                          ],
                        ),
                      ),
                    );
                  }, childCount: _trendingPosts.length),
                ),
              ),
            const SliverToBoxAdapter(child: SizedBox(height: 100)),
          ],
        ],
      ),
    );
  }

  Widget _buildSearchBar(BuildContext context) {
    final colors = _c(context);
    return Padding(
      padding: EdgeInsets.only(
        left: 16,
        right: 16,
        top: MediaQuery.of(context).padding.top + 88,
        bottom: 16,
      ),
      child: TextField(
        controller: _searchController,
        style: GoogleFonts.inter(color: colors.onSurface, fontSize: 14),
        decoration: InputDecoration(
          hintText: 'Search users...',
          hintStyle: GoogleFonts.inter(
            color: colors.onSurfaceVariant.withAlpha(128),
          ),
          prefixIcon: Icon(Icons.search, color: colors.onSurfaceVariant),
          suffixIcon: _searchController.text.isNotEmpty
              ? IconButton(
                  icon: Icon(Icons.clear, color: colors.onSurfaceVariant),
                  onPressed: () {
                    _searchController.clear();
                    setState(() {
                      _searchResults = [];
                      _isSearching = false;
                    });
                  },
                )
              : null,
          filled: true,
          fillColor: colors.surfaceContainerLowest,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: colors.outlineVariant),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: colors.outlineVariant),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: colors.primary, width: 2),
          ),
        ),
      ),
    );
  }

  Widget _buildSearchResults() {
    if (_isSearching) {
      return SliverFillRemaining(
        child: Center(
          child: CircularProgressIndicator(color: _c(context).primary),
        ),
      );
    }
    if (_searchResults.isEmpty) {
      return SliverFillRemaining(
        child: Center(
          child: Text(
            'No users found',
            style: GoogleFonts.inter(color: _c(context).onSurfaceVariant),
          ),
        ),
      );
    }
    return SliverPadding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      sliver: SliverList(
        delegate: SliverChildBuilderDelegate((context, index) {
          final user = _searchResults[index];
          return _buildUserResult(user, context);
        }, childCount: _searchResults.length),
      ),
    );
  }

  Widget _buildUserResult(AppUser user, BuildContext context) {
    final colors = _c(context);
    final isMe = context.watch<AuthProvider>().user?.id == user.id;

    return GestureDetector(
      onTap: () => _openUserProfile(user),
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: colors.surfaceContainerHigh,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: colors.surfaceContainerLowest,
                border: Border.all(
                  color: colors.primary.withAlpha(77),
                  width: 2,
                ),
              ),
              child: ClipOval(
                child: user.photoUrl != null
                    ? Image.network(user.photoUrl!, fit: BoxFit.cover)
                    : Icon(
                        Icons.person,
                        color: colors.onSurfaceVariant,
                        size: 22,
                      ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    user.displayName,
                    style: GoogleFonts.spaceGrotesk(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: colors.onSurface,
                    ),
                  ),
                  Text(
                    '@${user.username}',
                    style: GoogleFonts.spaceGrotesk(
                      fontSize: 11,
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            if (!isMe)
              TextButton(
                onPressed: _togglingUserId == user.id
                    ? null
                    : () => _toggleFollow(user.id),
                style: TextButton.styleFrom(
                  backgroundColor: _followingIds.contains(user.id)
                      ? colors.surfaceContainerHighest
                      : colors.primaryContainer,
                  foregroundColor: _followingIds.contains(user.id)
                      ? colors.onSurface
                      : colors.onPrimaryContainer,
                  disabledForegroundColor: colors.onSurfaceVariant,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                child: Text(
                  _togglingUserId == user.id
                      ? '...'
                      : _followingIds.contains(user.id)
                      ? 'Following'
                      : 'Follow',
                  style: GoogleFonts.spaceGrotesk(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
