import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/app_theme_provider.dart';
import '../screens/settings_screen.dart';

enum AnalogNavItem { feed, library, record, search, profile }

class AnalogBottomNavBar extends StatefulWidget {
  final AnalogNavItem activeItem;
  final ValueChanged<AnalogNavItem>? onItemTap;

  const AnalogBottomNavBar({
    super.key,
    this.activeItem = AnalogNavItem.feed,
    this.onItemTap,
  });

  @override
  State<AnalogBottomNavBar> createState() => _AnalogBottomNavBarState();
}

class _AnalogBottomNavBarState extends State<AnalogBottomNavBar> {
  late AnalogNavItem _currentItem;
  final List<GlobalKey> _buttonKeys = List.generate(5, (_) => GlobalKey());

  @override
  void initState() {
    super.initState();
    _currentItem = widget.activeItem;
  }

  @override
  void didUpdateWidget(covariant AnalogBottomNavBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.activeItem != widget.activeItem) {
      _currentItem = widget.activeItem;
    }
  }

  ThemeColors _c(BuildContext context) => ThemeColorsProvider.of(context);

  int get _activeIndex => AnalogNavItem.values.indexOf(_currentItem);

  double _indicatorLeft(double totalWidth) {
    final slotWidth = totalWidth / 5;
    return (slotWidth * _activeIndex) + (slotWidth / 2) - 36;
  }

  @override
  Widget build(BuildContext context) {
    final colors = _c(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 16, left: 16, right: 16),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final totalWidth = constraints.maxWidth;
          return Container(
            height: 64,
            decoration: BoxDecoration(
              color: colors.surfaceContainerLowest.withAlpha(230),
              borderRadius: BorderRadius.circular(32),
              border: Border.all(
                color: colors.onSurface.withAlpha(26),
                width: 1,
              ),
              boxShadow: [
                BoxShadow(
                  color: colors.onSurface.withAlpha(26),
                  blurRadius: 35,
                  offset: const Offset(0, 15),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(32),
              child: Stack(
                children: [
                  AnimatedPositioned(
                    left: _indicatorLeft(totalWidth),
                    top: 12,
                    duration: const Duration(milliseconds: 350),
                    curve: Curves.easeInOutCubic,
                    child: Container(
                      width: 72,
                      height: 40,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(20),
                        color: colors.primary.withAlpha(51),
                        boxShadow: [
                          BoxShadow(
                            color: colors.primary.withAlpha(64),
                            blurRadius: 15,
                            spreadRadius: 0,
                          ),
                        ],
                      ),
                    ),
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _NavButton(
                        key: _buttonKeys[0],
                        icon: Icons.graphic_eq,
                        label: 'Feed',
                        isActive: _currentItem == AnalogNavItem.feed,
                        onTap: () => _onTap(AnalogNavItem.feed),
                      ),
                      _NavButton(
                        key: _buttonKeys[1],
                        icon: Icons.album,
                        label: 'Library',
                        isActive: _currentItem == AnalogNavItem.library,
                        onTap: () => _onTap(AnalogNavItem.library),
                      ),
                      _RecordButton(
                        key: _buttonKeys[2],
                        isActive: _currentItem == AnalogNavItem.record,
                        onTap: () => _onTap(AnalogNavItem.record),
                      ),
                      _NavButton(
                        key: _buttonKeys[3],
                        icon: Icons.search,
                        label: 'Search',
                        isActive: _currentItem == AnalogNavItem.search,
                        onTap: () => _onTap(AnalogNavItem.search),
                      ),
                      _NavButton(
                        key: _buttonKeys[4],
                        icon: Icons.person,
                        label: 'Profile',
                        isActive: _currentItem == AnalogNavItem.profile,
                        onTap: () => _onTap(AnalogNavItem.profile),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  void _onTap(AnalogNavItem item) {
    setState(() => _currentItem = item);
    widget.onItemTap?.call(item);
  }
}

class _NavButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool isActive;
  final VoidCallback onTap;

  const _NavButton({
    super.key,
    required this.icon,
    required this.label,
    this.isActive = false,
    required this.onTap,
  });

  ThemeColors _c(BuildContext context) => ThemeColorsProvider.of(context);

  @override
  Widget build(BuildContext context) {
    final colors = _c(context);
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              color: isActive ? colors.primary : colors.onSurfaceVariant,
              size: 24,
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: GoogleFonts.spaceGrotesk(
                fontSize: 10,
                fontWeight: FontWeight.bold,
                color: isActive ? colors.primary : colors.onSurfaceVariant,
                letterSpacing: 0.5,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _RecordButton extends StatefulWidget {
  final bool isActive;
  final VoidCallback onTap;

  const _RecordButton({super.key, this.isActive = false, required this.onTap});

  @override
  State<_RecordButton> createState() => _RecordButtonState();
}

class _RecordButtonState extends State<_RecordButton>
    with SingleTickerProviderStateMixin {
  late AnimationController _pulseController;
  late Animation<double> _pulseAnimation;
  bool _isPressed = false;

  ThemeColors _c(BuildContext context) => ThemeColorsProvider.of(context);

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..repeat(reverse: true);
    _pulseAnimation = Tween<double>(begin: 0.8, end: 1.0).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = _c(context);
    return GestureDetector(
      onTapDown: (_) => setState(() => _isPressed = true),
      onTapUp: (_) {
        setState(() => _isPressed = false);
        widget.onTap();
      },
      onTapCancel: () => setState(() => _isPressed = false),
      child: AnimatedScale(
        scale: _isPressed ? 0.9 : 1.0,
        duration: const Duration(milliseconds: 100),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Stack(
              alignment: Alignment.center,
              children: [
                if (widget.isActive)
                  AnimatedBuilder(
                    animation: _pulseAnimation,
                    builder: (context, child) {
                      return Container(
                        width: 48 * _pulseAnimation.value,
                        height: 48 * _pulseAnimation.value,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: colors.primary.withAlpha(30),
                        ),
                      );
                    },
                  ),
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: widget.isActive
                        ? LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [colors.primary, colors.primaryContainer],
                          )
                        : null,
                    color: widget.isActive ? null : colors.surfaceContainerHigh,
                    boxShadow: widget.isActive
                        ? [
                            BoxShadow(
                              color: colors.primary.withAlpha(102),
                              blurRadius: 12,
                              spreadRadius: 2,
                            ),
                          ]
                        : [
                            BoxShadow(
                              color: colors.onSurface.withAlpha(26),
                              blurRadius: 8,
                              offset: const Offset(0, 2),
                            ),
                          ],
                  ),
                  child: Icon(
                    Icons.fiber_manual_record,
                    color: widget.isActive ? colors.onPrimary : colors.primary,
                    size: 28,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 1),
            Text(
              'Record',
              style: GoogleFonts.spaceGrotesk(
                fontSize: 9,
                fontWeight: FontWeight.bold,
                color: widget.isActive
                    ? colors.primary
                    : colors.onSurfaceVariant,
                letterSpacing: 0.5,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
