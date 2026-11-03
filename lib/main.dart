import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'supabase/supabase_config.dart';
import 'services/auth_provider.dart';
import 'services/haptic_provider.dart';
import 'theme/app_theme_provider.dart';
import 'screens/auth_wrapper.dart';
import 'screens/settings_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
      systemNavigationBarColor: Color(0xFFfcf8f7),
      systemNavigationBarIconBrightness: Brightness.dark,
    ),
  );

  try {
    await SupabaseConfig.initialize();
    AuthProvider.setSupabaseReady(true);
  } catch (e) {
    debugPrint('Supabase initialization failed: $e');
  }

  runApp(const VoiceSocialApp());
}

class VoiceSocialApp extends StatelessWidget {
  const VoiceSocialApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => AppThemeProvider()..setTheme(AppThemeType.analog),
        ),
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => HapticProvider()),
      ],
      child: Consumer<AppThemeProvider>(
        builder: (context, themeProvider, child) {
          final colors = HifiThemeData.getColors(themeProvider.currentTheme);
          return ThemeColorsProvider(
            colors: colors,
            child: MaterialApp(
              title: 'VOICE SOCIAL',
              debugShowCheckedModeBanner: false,
              theme: HifiThemeData.getTheme(themeProvider.currentTheme),
              home: const AuthWrapper(),
            ),
          );
        },
      ),
    );
  }
}
