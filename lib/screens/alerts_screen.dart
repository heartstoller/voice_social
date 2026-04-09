import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/app_theme_provider.dart';
import '../screens/settings_screen.dart';

class AlertsScreen extends StatelessWidget {
  const AlertsScreen({super.key});

  ThemeColors _c(BuildContext context) => ThemeColorsProvider.of(context);

  List<Map<String, dynamic>> _allAlerts(BuildContext context) {
    final colors = _c(context);
    return [
      {
        'type': 'like',
        'username': 'Analog_Dreamer',
        'action': 'liked your tape',
        'icon': Icons.favorite,
        'color': colors.primary,
        'time': '2m ago',
      },
      {
        'type': 'retape',
        'username': 'Master_Control',
        'action': 're-taped your post',
        'icon': Icons.replay,
        'color': colors.primary,
        'time': '15m ago',
      },
      {
        'type': 'comment',
        'username': 'Vocal_Cord',
        'action': 'replied to your tape',
        'icon': Icons.chat_bubble,
        'color': colors.secondary,
        'time': '1h ago',
      },
      {
        'type': 'follow',
        'username': 'Tube_Amplifier',
        'action': 'started following you',
        'color': colors.tertiary,
        'time': '3h ago',
      },
      {
        'type': 'like',
        'username': 'Cassette_Kid',
        'action': 'liked your tape',
        'icon': Icons.favorite,
        'color': colors.primary,
        'time': '5h ago',
      },
      {
        'type': 'comment',
        'username': 'Synth_Pioneer',
        'action': 'replied to your tape',
        'icon': Icons.chat_bubble,
        'color': colors.secondary,
        'time': '8h ago',
      },
    ];
  }

  List<Map<String, dynamic>> _likesAlerts(BuildContext context) {
    final colors = _c(context);
    return [
      {
        'type': 'like',
        'username': 'Analog_Dreamer',
        'action': 'liked your tape',
        'icon': Icons.favorite,
        'color': colors.primary,
        'time': '2m ago',
      },
      {
        'type': 'like',
        'username': 'Cassette_Kid',
        'action': 'liked your tape',
        'icon': Icons.favorite,
        'color': colors.primary,
        'time': '5h ago',
      },
      {
        'type': 'like',
        'username': 'Vinyl_Junkie',
        'action': 'liked your tape',
        'icon': Icons.favorite,
        'color': colors.primary,
        'time': '12h ago',
      },
    ];
  }

  List<Map<String, dynamic>> _followsAlerts(BuildContext context) {
    final colors = _c(context);
    return [
      {
        'type': 'follow',
        'username': 'Tube_Amplifier',
        'action': 'started following you',
        'color': colors.tertiary,
        'time': '3h ago',
      },
      {
        'type': 'follow',
        'username': 'Reel_To_Reel',
        'action': 'started following you',
        'color': colors.tertiary,
        'time': '1d ago',
      },
    ];
  }

  @override
  Widget build(BuildContext context) {
    final colors = _c(context);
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
                      _buildAlertsList(
                        _allAlerts(context),
                        'All Activity',
                        context,
                      ),
                      _buildAlertsList(_likesAlerts(context), 'Likes', context),
                      _buildAlertsList(
                        _followsAlerts(context),
                        'Follows',
                        context,
                      ),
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
              _NotificationBadge(context),
              const SizedBox(width: 8),
              GestureDetector(
                onTap: () {},
                child: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: colors.surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: colors.outlineVariant.withAlpha(51),
                    ),
                  ),
                  child: const Icon(Icons.more_vert, size: 20),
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
    List<Map<String, dynamic>> alerts,
    String emptyMessage,
    BuildContext context,
  ) {
    final colors = _c(context);
    if (alerts.isEmpty) {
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
              'No $emptyMessage yet',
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
      itemCount: alerts.length,
      itemBuilder: (context, index) =>
          _AlertItem(alert: alerts[index], onTap: () {}),
    );
  }
}

class _NotificationBadge extends StatelessWidget {
  const _NotificationBadge(BuildContext context);

  @override
  Widget build(BuildContext context) {
    final colors = ThemeColorsProvider.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: colors.primaryContainer,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        '12 new',
        style: GoogleFonts.spaceGrotesk(
          fontSize: 10,
          fontWeight: FontWeight.w600,
          color: colors.onPrimaryContainer,
          letterSpacing: 0.5,
        ),
      ),
    );
  }
}

class _AlertItem extends StatefulWidget {
  final Map<String, dynamic> alert;
  final VoidCallback? onTap;

  const _AlertItem({required this.alert, this.onTap});

  @override
  State<_AlertItem> createState() => _AlertItemState();
}

class _AlertItemState extends State<_AlertItem> {
  bool _isRead = false;

  ThemeColors get _c => ThemeColorsProvider.of(context);

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        setState(() => _isRead = true);
        widget.onTap?.call();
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
              color: _isRead
                  ? Colors.transparent
                  : (widget.alert['color'] as Color),
              width: 3,
            ),
          ),
          boxShadow: [
            BoxShadow(
              color: _isRead
                  ? Colors.transparent
                  : (widget.alert['color'] as Color).withAlpha(26),
              blurRadius: 8,
              spreadRadius: -2,
            ),
          ],
        ),
        child: Row(
          children: [
            _buildAvatar(),
            const SizedBox(width: 12),
            Expanded(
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
                          text: widget.alert['username'],
                          style: GoogleFonts.spaceGrotesk(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        TextSpan(text: ' ${widget.alert['action']}'),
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
                        widget.alert['time'],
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
            _buildTrailing(),
          ],
        ),
      ),
    );
  }

  Widget _buildAvatar() {
    final type = widget.alert['type'] as String;

    return Container(
      width: 44,
      height: 44,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: _c.surfaceContainerLowest,
        border: Border.all(
          color: (widget.alert['color'] as Color).withAlpha(153),
          width: 2,
        ),
        boxShadow: [
          BoxShadow(
            color: (widget.alert['color'] as Color).withAlpha(51),
            blurRadius: 5,
          ),
        ],
      ),
      child: ClipOval(
        child: Container(
          color: _c.surfaceContainerHighest,
          child: Icon(
            type == 'follow'
                ? Icons.person_add
                : widget.alert['icon'] as IconData,
            color: widget.alert['color'] as Color,
            size: 18,
          ),
        ),
      ),
    );
  }

  Widget _buildTrailing() {
    final type = widget.alert['type'] as String;

    if (type == 'follow') {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: _c.primaryContainer,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Text(
          'Follow',
          style: GoogleFonts.spaceGrotesk(
            fontSize: 10,
            fontWeight: FontWeight.w600,
            color: _c.onPrimaryContainer,
            letterSpacing: 0.5,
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
