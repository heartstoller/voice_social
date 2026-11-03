import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/haptic_provider.dart';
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
  ThemeColors _c(BuildContext context) => ThemeColorsProvider.of(context);

  @override
  Widget build(BuildContext context) {
    final colors = _c(context);

    return Padding(
      padding: const EdgeInsets.only(left: 16, right: 16, bottom: 16),
      child: SizedBox(
        height: 92,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: Container(
                height: 64,
                decoration: BoxDecoration(
                  color: colors.surfaceContainerLowest.withAlpha(220),
                  borderRadius: BorderRadius.circular(32),
                  border: Border.all(
                    color: colors.onSurface.withAlpha(26),
                    width: 1,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: colors.onSurface.withAlpha(26),
                      blurRadius: 25,
                      offset: const Offset(0, 10),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: _NavIconButton(
                        icon: Icons.home_filled,
                        isActive: widget.activeItem == AnalogNavItem.feed,
                        onTap: () => _onTap(AnalogNavItem.feed),
                        activeColor: colors.primary,
                        inactiveColor: colors.onSurfaceVariant,
                      ),
                    ),
                    Expanded(
                      child: _NavIconButton(
                        icon: Icons.notifications_none,
                        isActive: widget.activeItem == AnalogNavItem.library,
                        onTap: () => _onTap(AnalogNavItem.library),
                        activeColor: colors.primary,
                        inactiveColor: colors.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(width: 86),
                    Expanded(
                      child: _NavIconButton(
                        icon: Icons.favorite,
                        isActive: widget.activeItem == AnalogNavItem.search,
                        onTap: () => _onTap(AnalogNavItem.search),
                        activeColor: colors.primary,
                        inactiveColor: colors.onSurfaceVariant,
                      ),
                    ),
                    Expanded(
                      child: _NavIconButton(
                        icon: Icons.settings,
                        isActive: widget.activeItem == AnalogNavItem.profile,
                        onTap: () => _onTap(AnalogNavItem.profile),
                        activeColor: colors.primary,
                        inactiveColor: colors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Positioned(
              left: 0,
              right: 0,
              top: 0,
              child: Center(
                child: _CenterActionButton(
                  isActive: widget.activeItem == AnalogNavItem.record,
                  onTap: () => _onTap(AnalogNavItem.record),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _onTap(AnalogNavItem item) {
    widget.onItemTap?.call(item);
  }
}

class _NavIconButton extends StatelessWidget {
  final IconData icon;
  final bool isActive;
  final VoidCallback onTap;
  final Color activeColor;
  final Color inactiveColor;

  const _NavIconButton({
    required this.icon,
    required this.isActive,
    required this.onTap,
    required this.activeColor,
    required this.inactiveColor,
  });

  @override
  Widget build(BuildContext context) {
    return InkResponse(
      onTap: onTap,
      radius: 30,
      child: SizedBox(
        height: 64,
        child: Stack(
          alignment: Alignment.center,
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              curve: Curves.easeOut,
              width: isActive ? 52 : 0,
              height: isActive ? 36 : 0,
              decoration: BoxDecoration(
                color: activeColor.withAlpha(38),
                borderRadius: BorderRadius.circular(18),
              ),
            ),
            Icon(icon, size: 34, color: isActive ? activeColor : inactiveColor),
          ],
        ),
      ),
    );
  }
}

class _CenterActionButton extends StatefulWidget {
  final bool isActive;
  final VoidCallback onTap;

  const _CenterActionButton({required this.isActive, required this.onTap});

  @override
  State<_CenterActionButton> createState() => _CenterActionButtonState();
}

class _CenterActionButtonState extends State<_CenterActionButton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulseController;
  late final Animation<double> _pulseAnimation;
  bool _isPressed = false;

  ThemeColors _c(BuildContext context) => ThemeColorsProvider.of(context);

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    )..repeat(reverse: true);
    _pulseAnimation = Tween<double>(begin: 0.88, end: 1.0).animate(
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
      onTapDown: (_) {
        context.read<HapticProvider>().light();
        setState(() => _isPressed = true);
      },
      onTapUp: (_) {
        setState(() => _isPressed = false);
        widget.onTap();
      },
      onTapCancel: () => setState(() => _isPressed = false),
      child: AnimatedScale(
        scale: _isPressed ? 0.93 : 1.0,
        duration: const Duration(milliseconds: 100),
        child: SizedBox(
          width: 112,
          height: 86,
          child: Stack(
            alignment: Alignment.topCenter,
            children: [
              if (widget.isActive)
                AnimatedBuilder(
                  animation: _pulseAnimation,
                  builder: (context, child) {
                    return Container(
                      width: 82 * _pulseAnimation.value,
                      height: 82 * _pulseAnimation.value,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: colors.primary.withAlpha(38),
                      ),
                    );
                  },
                ),
              Container(
                width: 78,
                height: 78,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [colors.primary, colors.primaryContainer],
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: colors.primary.withAlpha(102),
                      blurRadius: 14,
                      spreadRadius: 1,
                    ),
                  ],
                ),
                child: Icon(Icons.mic, size: 42, color: colors.onPrimary),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
