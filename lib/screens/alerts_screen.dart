import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../models/notification.dart';
import '../services/auth_provider.dart';
import '../services/follow_service.dart';
import '../services/notification_service.dart';
import '../theme/app_theme_provider.dart';
import '../screens/settings_screen.dart';
import '../screens/profile_screen.dart';

class AlertsScreen extends StatefulWidget {
  const AlertsScreen({super.key});

  @override
  State<AlertsScreen> createState() => _AlertsScreenState();
}

class _AlertsScreenState extends State<AlertsScreen> {
  final NotificationService _notificationService = NotificationService();
  List<AppNotification> _notifications = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadNotifications();
  }

  Future<void> _loadNotifications() async {
    final auth = context.read<AuthProvider>();
    final userId = auth.user?.id;
    if (userId == null) return;
    try {
      final notifications = await _notificationService.getNotifications(userId);
      if (mounted)
        setState(() {
          _notifications = notifications;
          _isLoading = false;
        });
    } catch (_) {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  ThemeColors _c(BuildContext context) => ThemeColorsProvider.of(context);

  String _timeAgo(DateTime date) {
    final diff = DateTime.now().difference(date);
    if (diff.inMinutes < 1) return 'now';
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    if (diff.inDays < 7) return '${diff.inDays}d ago';
    return '${diff.inDays ~/ 7}w ago';
  }

  List<AppNotification> get _likes =>
      _notifications.where((n) => n.type == 'like').toList();

  List<AppNotification> get _follows =>
      _notifications.where((n) => n.type == 'follow').toList();

  @override
  Widget build(BuildContext context) {
    final colors = _c(context);

    if (_isLoading) {
      return Scaffold(
        backgroundColor: colors.surface,
        body: Center(child: CircularProgressIndicator(color: colors.primary)),
      );
    }

    return Scaffold(
      backgroundColor: colors.surface,
      body: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.only(top: 88),
          child: DefaultTabController(
            length: 3,
            child: Column(
              children: [
                _buildHeader(context),
                _buildTabBar(context),
                Expanded(
                  child: TabBarView(
                    children: [
                      _buildAlertsList(_notifications, 'activity', context),
                      _buildAlertsList(_likes, 'likes', context),
                      _buildAlertsList(_follows, 'follows', context),
                    ],
                  ),
                ),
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
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            'Alerts',
            style: GoogleFonts.spaceGrotesk(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: colors.primary,
              letterSpacing: -0.5,
            ),
          ),
          Row(
            children: [
              if (_notifications.where((n) => !n.read).isNotEmpty)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: colors.primaryContainer,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    '${_notifications.where((n) => !n.read).length} new',
                    style: GoogleFonts.spaceGrotesk(
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                      color: colors.onPrimaryContainer,
                      letterSpacing: 0.5,
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildTabBar(BuildContext context) {
    final colors = _c(context);
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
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
        labelStyle: GoogleFonts.spaceGrotesk(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          letterSpacing: 1,
        ),
        unselectedLabelStyle: GoogleFonts.spaceGrotesk(
          fontSize: 11,
          fontWeight: FontWeight.w500,
          letterSpacing: 0.5,
        ),
        dividerColor: Colors.transparent,
        tabs: const [
          Tab(text: 'ALL'),
          Tab(text: 'LIKES'),
          Tab(text: 'FOLLOWS'),
        ],
      ),
    );
  }

  Widget _buildAlertsList(
    List<AppNotification> notifications,
    String emptyLabel,
    BuildContext context,
  ) {
    final colors = _c(context);
    if (notifications.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.notifications_none,
              size: 64,
              color: colors.outlineVariant.withAlpha(128),
            ),
            const SizedBox(height: 16),
            Text(
              'No $emptyLabel yet',
              style: GoogleFonts.inter(
                fontSize: 16,
                color: colors.onSurfaceVariant,
              ),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: notifications.length,
      itemBuilder: (context, index) =>
          _AlertItem(notification: notifications[index], timeAgo: _timeAgo),
    );
  }
}

class _AlertItem extends StatefulWidget {
  final AppNotification notification;
  final String Function(DateTime) timeAgo;

  const _AlertItem({required this.notification, required this.timeAgo});

  @override
  State<_AlertItem> createState() => _AlertItemState();
}

class _AlertItemState extends State<_AlertItem> {
  final NotificationService _notificationService = NotificationService();
  final FollowService _followService = FollowService();
  late bool _isRead;
  bool _isFollowingActor = false;
  bool _isFollowLoading = false;

  @override
  void initState() {
    super.initState();
    _isRead = widget.notification.read;
    if (widget.notification.type == 'follow') {
      _loadFollowState();
    }
  }

  Future<void> _loadFollowState() async {
    final auth = context.read<AuthProvider>();
    final currentId = auth.user?.id;
    final actorId = widget.notification.actorId;
    if (currentId == null || actorId.isEmpty) return;
    try {
      final following = await _followService.isFollowing(currentId, actorId);
      if (mounted) setState(() => _isFollowingActor = following);
    } catch (_) {}
  }

  Future<void> _markAsRead() async {
    if (_isRead) return;
    setState(() => _isRead = true);
    await _notificationService.markAsRead(widget.notification.id);
  }

  Future<void> _toggleFollowActor() async {
    final auth = context.read<AuthProvider>();
    final currentId = auth.user?.id;
    final actorId = widget.notification.actorId;
    if (currentId == null || actorId.isEmpty) return;

    setState(() => _isFollowLoading = true);
    try {
      if (_isFollowingActor) {
        await _followService.unfollow(currentId, actorId);
        setState(() => _isFollowingActor = false);
      } else {
        await _followService.follow(currentId, actorId);
        setState(() => _isFollowingActor = true);
      }
      auth.refreshUser();
    } catch (_) {}
    if (mounted) setState(() => _isFollowLoading = false);
  }

  void _openActorProfile() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) =>
            ProfileScreen(targetUserId: widget.notification.actorId),
      ),
    );
  }

  ThemeColors get _c => ThemeColorsProvider.of(context);

  IconData _iconForType(String type) {
    switch (type) {
      case 'like':
        return Icons.favorite;
      case 'retape':
        return Icons.replay;
      case 'comment':
        return Icons.chat_bubble;
      case 'follow':
        return Icons.person_add;
      default:
        return Icons.notifications;
    }
  }

  Color _colorForType(String type) {
    switch (type) {
      case 'like':
        return _c.primary;
      case 'retape':
        return _c.primary;
      case 'comment':
        return _c.secondary;
      case 'follow':
        return _c.tertiary;
      default:
        return _c.onSurfaceVariant;
    }
  }

  String _actionText(String type) {
    switch (type) {
      case 'like':
        return 'liked your post';
      case 'retape':
        return 'reposted your post';
      case 'comment':
        return 'commented on your post';
      case 'follow':
        return 'started following you';
      default:
        return 'interacted with you';
    }
  }

  @override
  Widget build(BuildContext context) {
    final notif = widget.notification;
    final color = _colorForType(notif.type);

    return GestureDetector(
      onTap: () {
        _markAsRead();
        if (notif.type == 'follow') _openActorProfile();
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: _isRead
              ? _c.surfaceContainerHigh
              : _c.surfaceContainerHigh.withAlpha(204),
          borderRadius: BorderRadius.circular(8),
          border: Border(
            left: BorderSide(
              color: _isRead ? Colors.transparent : color,
              width: 3,
            ),
          ),
          boxShadow: [
            BoxShadow(
              color: _isRead ? Colors.transparent : color.withAlpha(26),
              blurRadius: 8,
              spreadRadius: -2,
            ),
          ],
        ),
        child: Row(
          children: [
            GestureDetector(
              onTap: _openActorProfile,
              child: _buildAvatar(color),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: GestureDetector(
                onTap: _openActorProfile,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    RichText(
                      text: TextSpan(
                        style: GoogleFonts.inter(
                          fontSize: 13,
                          color: _c.onSurface,
                        ),
                        children: [
                          TextSpan(
                            text:
                                notif.actorDisplayName ??
                                notif.actorUsername ??
                                'Someone',
                            style: GoogleFonts.spaceGrotesk(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          TextSpan(text: ' ${_actionText(notif.type)}'),
                        ],
                      ),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Icon(
                          Icons.access_time,
                          size: 10,
                          color: _c.onSurfaceVariant.withAlpha(153),
                        ),
                        const SizedBox(width: 4),
                        Text(
                          widget.timeAgo(notif.createdAt),
                          style: GoogleFonts.spaceGrotesk(
                            fontSize: 10,
                            color: _c.onSurfaceVariant.withAlpha(153),
                            letterSpacing: 0.5,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            _buildTrailing(notif.type, color),
          ],
        ),
      ),
    );
  }

  Widget _buildAvatar(Color color) {
    return Container(
      width: 44,
      height: 44,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: _c.surfaceContainerLowest,
        border: Border.all(color: color.withAlpha(153), width: 2),
        boxShadow: [BoxShadow(color: color.withAlpha(51), blurRadius: 5)],
      ),
      child: ClipOval(
        child: widget.notification.actorPhotoUrl != null
            ? Image.network(
                widget.notification.actorPhotoUrl!,
                fit: BoxFit.cover,
              )
            : Container(
                color: _c.surfaceContainerHighest,
                child: Icon(
                  _iconForType(widget.notification.type),
                  color: color,
                  size: 18,
                ),
              ),
      ),
    );
  }

  Widget _buildTrailing(String type, Color color) {
    if (type == 'follow') {
      return GestureDetector(
        onTap: _isFollowLoading ? null : _toggleFollowActor,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: _isFollowingActor
                ? _c.surfaceContainerHighest
                : _c.primaryContainer,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Text(
            _isFollowLoading
                ? '...'
                : _isFollowingActor
                ? 'Following'
                : 'Follow',
            style: GoogleFonts.spaceGrotesk(
              fontSize: 10,
              fontWeight: FontWeight.w600,
              color: _isFollowingActor ? _c.onSurface : _c.onPrimaryContainer,
              letterSpacing: 0.5,
            ),
          ),
        ),
      );
    }

    if (type == 'like' && !_isRead) {
      return Container(
        width: 8,
        height: 8,
        decoration: const BoxDecoration(
          shape: BoxShape.circle,
          color: Colors.amber,
        ),
      );
    }

    return const SizedBox(width: 8, height: 8);
  }
}
