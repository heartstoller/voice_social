import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/auth_provider.dart';
import 'login_screen.dart';
import 'signup_screen.dart';
import 'profile_setup_screen.dart';
import 'feed_screen.dart';
import 'settings_screen.dart';

class AuthWrapper extends StatefulWidget {
  const AuthWrapper({super.key});

  @override
  State<AuthWrapper> createState() => _AuthWrapperState();
}

class _AuthWrapperState extends State<AuthWrapper> {
  int _currentIndex = 0;

  void _toggleAuthScreen() {
    setState(() => _currentIndex = _currentIndex == 0 ? 1 : 0);
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<AuthProvider>(
      builder: (context, auth, child) {
        if (auth.isLoading) {
          return _buildLoadingScreen();
        }

        if (auth.isAuthenticated && auth.needsProfileSetup) {
          return const ProfileSetupScreen();
        }

        if (auth.isAuthenticated) {
          return const FeedScreen();
        }

        return AnimatedSwitcher(
          duration: const Duration(milliseconds: 600),
          child: _currentIndex == 0
              ? LoginScreen(
                  key: const ValueKey('login'),
                  onSignUpTap: _toggleAuthScreen,
                  onForgotPassword: () {},
                )
              : SignupScreen(
                  key: const ValueKey('signup'),
                  onLoginTap: _toggleAuthScreen,
                ),
        );
      },
    );
  }

  Widget _buildLoadingScreen() {
    final colors = ThemeColorsProvider.of(context);
    return Scaffold(
      backgroundColor: colors.surface,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 64,
              height: 64,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: colors.primaryContainer,
                border: Border.all(color: colors.primary, width: 2),
              ),
              child: Icon(
                Icons.mic,
                color: colors.onPrimaryContainer,
                size: 32,
              ),
            ),
            const SizedBox(height: 24),
            const CircularProgressIndicator(),
          ],
        ),
      ),
    );
  }
}
