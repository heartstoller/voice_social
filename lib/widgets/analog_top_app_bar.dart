import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/app_theme_provider.dart';
import '../screens/settings_screen.dart';

class AnalogTopAppBar extends StatelessWidget implements PreferredSizeWidget {
  final VoidCallback? onSettingsTap;
  final VoidCallback? onProfileTap;

  const AnalogTopAppBar({super.key, this.onSettingsTap, this.onProfileTap});

  ThemeColors _c(BuildContext context) => ThemeColorsProvider.of(context);

  @override
  Widget build(BuildContext context) {
    final colors = _c(context);
    return Container(
      color: colors.surfaceContainerLowest,
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  GestureDetector(
                    onTap: onSettingsTap,
                    child: Icon(
                      Icons.settings_input_component,
                      color: colors.primary,
                      size: 24,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'VOICE SOCIAL',
                    style: GoogleFonts.spaceGrotesk(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: colors.onSurface,
                      letterSpacing: -1,
                    ),
                  ),
                ],
              ),
              GestureDetector(
                onTap: onSettingsTap,
                child: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(shape: BoxShape.circle),
                  child: Icon(
                    Icons.settings,
                    color: colors.onSurfaceVariant,
                    size: 20,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(72);
}
