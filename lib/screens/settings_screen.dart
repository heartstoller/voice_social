import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import '../services/auth_provider.dart';
import '../services/haptic_provider.dart';
import '../theme/app_theme_provider.dart';

class SettingsScreen extends StatefulWidget {
  final VoidCallback? onBack;

  const SettingsScreen({super.key, this.onBack});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  bool _notificationsEnabled = true;
  bool _soundEnabled = true;
  bool _vibrationEnabled = true;
  bool _autoPlayAudio = true;
  bool _showLiveIndicator = true;
  bool _privateAccount = false;
  bool _showOnlineStatus = true;
  bool _allowMentions = true;
  bool _showReadReceipts = true;
  bool _dataSaverMode = false;
  bool _highQualityUpload = true;

  String _displayName = '';
  String _username = '';
  String _bio = '';
  String _email = '';
  String _phone = '+1 234 567 8900';

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
    final user = context.read<AuthProvider>().user;
    if (user != null) {
      _displayName = user.displayName;
      _username = user.username;
      _bio = user.bio ?? '';
      _email = user.email;
    }
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  ThemeColors get _colors => ThemeColorsProvider.of(context);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _colors.surface,
      appBar: AppBar(
        backgroundColor: _colors.surface,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: _colors.onSurface),
          onPressed: () {
            widget.onBack?.call();
            Navigator.pop(context);
          },
        ),
        title: Text(
          'Settings',
          style: GoogleFonts.spaceGrotesk(
            color: _colors.primary,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
      ),
      body: Column(
        children: [
          _buildTabBar(),
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                _buildAccountTab(),
                _buildAppearanceTab(),
                _buildNotificationsTab(),
                _buildPrivacyTab(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTabBar() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: _colors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: _colors.outlineVariant.withAlpha(51)),
      ),
      child: TabBar(
        controller: _tabController,
        indicator: BoxDecoration(
          color: _colors.primaryContainer,
          borderRadius: BorderRadius.circular(6),
        ),
        indicatorSize: TabBarIndicatorSize.tab,
        indicatorPadding: const EdgeInsets.all(4),
        labelColor: _colors.onPrimaryContainer,
        unselectedLabelColor: _colors.onSurfaceVariant,
        labelStyle: GoogleFonts.spaceGrotesk(
          fontSize: 10,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.5,
        ),
        unselectedLabelStyle: GoogleFonts.spaceGrotesk(
          fontSize: 10,
          fontWeight: FontWeight.w500,
          letterSpacing: 0.5,
        ),
        dividerColor: Colors.transparent,
        isScrollable: true,
        tabAlignment: TabAlignment.start,
        tabs: const [
          Tab(text: 'ACCOUNT'),
          Tab(text: 'APPEARANCE'),
          Tab(text: 'NOTIFICATIONS'),
          Tab(text: 'PRIVACY'),
        ],
      ),
    );
  }

  Widget _buildProfilePictureSection() {
    final colors = _colors;
    final user = context.watch<AuthProvider>().user;
    return Center(
      child: GestureDetector(
        onTap: _pickAndUploadProfilePhoto,
        child: Stack(
          children: [
            Container(
              width: 96,
              height: 96,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: colors.surfaceContainerLowest,
                border: Border.all(color: colors.primary, width: 2),
              ),
              child: ClipOval(
                child: user?.photoUrl != null
                    ? Image.network(user!.photoUrl!, fit: BoxFit.cover)
                    : Icon(
                        Icons.person,
                        color: colors.onSurfaceVariant,
                        size: 42,
                      ),
              ),
            ),
            Positioned(
              right: 0,
              bottom: 0,
              child: Container(
                width: 30,
                height: 30,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: colors.primary,
                  border: Border.all(color: colors.surface, width: 2),
                ),
                child: Icon(
                  Icons.camera_alt,
                  color: colors.onPrimary,
                  size: 16,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _pickAndUploadProfilePhoto() async {
    final picker = ImagePicker();
    final selected = await picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 80,
      maxWidth: 1200,
    );
    if (selected == null) return;

    final auth = context.read<AuthProvider>();
    final photoUrl = await auth.uploadProfilePhoto(selected.path);
    if (photoUrl == null && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(auth.error ?? 'Failed to upload photo'),
          backgroundColor: _colors.error,
        ),
      );
    }
  }

  Widget _buildAccountTab() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _buildProfilePictureSection(),
        const SizedBox(height: 20),
        _SectionHeader(title: 'Profile Information'),
        _SettingsCard(
          children: [
            _SettingsTile(
              icon: Icons.person_outline,
              title: 'Display Name',
              subtitle: _displayName,
              onTap: () =>
                  _showEditDialog('Display Name', _displayName, (value) {
                    setState(() => _displayName = value);
                  }),
            ),
            _buildDivider(),
            _SettingsTile(
              icon: Icons.alternate_email,
              title: 'Username',
              subtitle: '@$_username',
              onTap: () => _showEditDialog('Username', _username, (value) {
                setState(() => _username = value);
              }),
            ),
            _buildDivider(),
            _SettingsTile(
              icon: Icons.info_outline,
              title: 'Bio',
              subtitle: _bio,
              onTap: () => _showEditDialog('Bio', _bio, (value) {
                setState(() => _bio = value);
              }, maxLines: 3),
            ),
          ],
        ),
        const SizedBox(height: 24),
        _SectionHeader(title: 'Contact Information'),
        _SettingsCard(
          children: [
            _SettingsTile(
              icon: Icons.email_outlined,
              title: 'Email',
              subtitle: _email,
              onTap: () => _showEditDialog('Email', _email, (value) {
                setState(() => _email = value);
              }),
            ),
            _buildDivider(),
            _SettingsTile(
              icon: Icons.phone_outlined,
              title: 'Phone Number',
              subtitle: _phone,
              onTap: () => _showEditDialog('Phone', _phone, (value) {
                setState(() => _phone = value);
              }),
            ),
          ],
        ),
        const SizedBox(height: 24),
        _SectionHeader(title: 'Account Management'),
        _SettingsCard(
          children: [
            _SettingsTile(
              icon: Icons.lock_outline,
              title: 'Change Password',
              subtitle: 'Last changed 30 days ago',
              onTap: () {},
            ),
            _buildDivider(),
            _SettingsTile(
              icon: Icons.security,
              title: 'Two-Factor Authentication',
              subtitle: 'Disabled',
              trailing: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: _colors.error.withAlpha(26),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  'OFF',
                  style: GoogleFonts.spaceGrotesk(
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    color: _colors.error,
                  ),
                ),
              ),
              onTap: () {},
            ),
            _buildDivider(),
            _SettingsTile(
              icon: Icons.link,
              title: 'Linked Accounts',
              subtitle: 'Connect social accounts',
              onTap: () {},
            ),
            _buildDivider(),
            _SettingsTile(
              icon: Icons.logout,
              title: 'Sign Out',
              subtitle: 'Sign out of your account',
              onTap: () => _showSignOutDialog(),
            ),
          ],
        ),
        const SizedBox(height: 24),
        _DangerButton(
          title: 'Delete Account',
          onTap: () => _showDeleteAccountDialog(),
        ),
        const SizedBox(height: 100),
      ],
    );
  }

  Widget _buildAppearanceTab() {
    final themeProvider = context.watch<AppThemeProvider>();
    final hapticProvider = context.watch<HapticProvider>();
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _SectionHeader(title: 'App Theme'),
        _SettingsCard(children: [_buildThemeSelector(themeProvider)]),
        const SizedBox(height: 24),
        _SectionHeader(title: 'Display'),
        _SettingsCard(
          children: [
            _SettingsSwitchTile(
              icon: Icons.high_quality,
              title: 'High Quality Uploads',
              subtitle: 'Upload audio in highest quality',
              value: _highQualityUpload,
              onChanged: (value) => setState(() => _highQualityUpload = value),
            ),
            _buildDivider(),
            _SettingsSwitchTile(
              icon: Icons.data_saver_off,
              title: 'Data Saver',
              subtitle: 'Reduce data usage',
              value: _dataSaverMode,
              onChanged: (value) => setState(() => _dataSaverMode = value),
            ),
          ],
        ),
        const SizedBox(height: 24),
        _SectionHeader(title: 'Audio & Playback'),
        _SettingsCard(
          children: [
            _SettingsSwitchTile(
              icon: Icons.play_circle_outline,
              title: 'Auto-play Audio',
              subtitle: 'Play waveforms automatically',
              value: _autoPlayAudio,
              onChanged: (value) => setState(() => _autoPlayAudio = value),
            ),
            _buildDivider(),
            _SettingsSwitchTile(
              icon: Icons.visibility,
              title: 'Show Live Indicator',
              subtitle: 'Display live badge on active recordings',
              value: _showLiveIndicator,
              onChanged: (value) => setState(() => _showLiveIndicator = value),
            ),
          ],
        ),
        const SizedBox(height: 24),
        _SectionHeader(title: 'Feedback'),
        _SettingsCard(
          children: [
            _SettingsSwitchTile(
              icon: Icons.vibration,
              title: 'Haptic Feedback',
              subtitle: 'Vibrate on interactions',
              value: hapticProvider.enabled,
              onChanged: (value) => hapticProvider.setEnabled(value),
            ),
          ],
        ),
        const SizedBox(height: 100),
      ],
    );
  }

  Widget _buildThemeSelector(AppThemeProvider themeProvider) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: _ThemeOption(
                  name: 'Dark',
                  theme: AppThemeType.dark,
                  themeColors: ThemeColorsProvider.darkColors,
                  isSelected: themeProvider.currentTheme == AppThemeType.dark,
                  onTap: () => themeProvider.setTheme(AppThemeType.dark),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _ThemeOption(
                  name: 'Light',
                  theme: AppThemeType.light,
                  themeColors: ThemeColorsProvider.lightColors,
                  isSelected: themeProvider.currentTheme == AppThemeType.light,
                  onTap: () => themeProvider.setTheme(AppThemeType.light),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _ThemeOption(
                  name: 'Midnight',
                  theme: AppThemeType.midnight,
                  themeColors: ThemeColorsProvider.midnightColors,
                  isSelected:
                      themeProvider.currentTheme == AppThemeType.midnight,
                  onTap: () => themeProvider.setTheme(AppThemeType.midnight),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _ThemeOption(
                  name: 'Sunset',
                  theme: AppThemeType.sunset,
                  themeColors: ThemeColorsProvider.sunsetColors,
                  isSelected: themeProvider.currentTheme == AppThemeType.sunset,
                  onTap: () => themeProvider.setTheme(AppThemeType.sunset),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildNotificationsTab() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _SectionHeader(title: 'Push Notifications'),
        _SettingsCard(
          children: [
            _SettingsSwitchTile(
              icon: Icons.notifications_active,
              title: 'Enable Notifications',
              subtitle: 'Receive push notifications',
              value: _notificationsEnabled,
              onChanged: (value) =>
                  setState(() => _notificationsEnabled = value),
            ),
          ],
        ),
        const SizedBox(height: 16),
        if (_notificationsEnabled) ...[
          _SectionHeader(title: 'Notification Types'),
          _SettingsCard(
            children: [
              _SettingsSwitchTile(
                icon: Icons.favorite,
                title: 'Likes',
                subtitle: 'When someone likes your post',
                value: true,
                onChanged: (value) {},
              ),
              _buildDivider(),
              _SettingsSwitchTile(
                icon: Icons.replay,
                title: 'Reposts',
                subtitle: 'When someone reposts your post',
                value: true,
                onChanged: (value) {},
              ),
              _buildDivider(),
              _SettingsSwitchTile(
                icon: Icons.chat_bubble,
                title: 'Comments',
                subtitle: 'When someone replies to your post',
                value: true,
                onChanged: (value) {},
              ),
              _buildDivider(),
              _SettingsSwitchTile(
                icon: Icons.person_add,
                title: 'New Followers',
                subtitle: 'When someone follows you',
                value: true,
                onChanged: (value) {},
              ),
            ],
          ),
          const SizedBox(height: 24),
        ],
        _SectionHeader(title: 'Sound & Haptics'),
        _SettingsCard(
          children: [
            _SettingsSwitchTile(
              icon: Icons.volume_up,
              title: 'Sound Effects',
              subtitle: 'Play sounds for notifications',
              value: _soundEnabled,
              onChanged: (value) => setState(() => _soundEnabled = value),
            ),
            _buildDivider(),
            _SettingsSwitchTile(
              icon: Icons.vibration,
              title: 'Vibration',
              subtitle: 'Vibrate for notifications',
              value: _vibrationEnabled,
              onChanged: (value) => setState(() => _vibrationEnabled = value),
            ),
          ],
        ),
        const SizedBox(height: 24),
        _SectionHeader(title: 'Quiet Hours'),
        _SettingsCard(
          children: [
            _SettingsTile(
              icon: Icons.bedtime,
              title: 'Do Not Disturb',
              subtitle: '10:00 PM - 8:00 AM',
              onTap: () {},
            ),
          ],
        ),
        const SizedBox(height: 100),
      ],
    );
  }

  Widget _buildPrivacyTab() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _SectionHeader(title: 'Account Privacy'),
        _SettingsCard(
          children: [
            _SettingsSwitchTile(
              icon: Icons.lock,
              title: 'Private Account',
              subtitle: 'Only approved followers can see your posts',
              value: _privateAccount,
              onChanged: (value) => setState(() => _privateAccount = value),
            ),
          ],
        ),
        const SizedBox(height: 24),
        _SectionHeader(title: 'Activity'),
        _SettingsCard(
          children: [
            _SettingsSwitchTile(
              icon: Icons.circle,
              title: 'Show Online Status',
              subtitle: 'Let others see when you\'re active',
              value: _showOnlineStatus,
              onChanged: (value) => setState(() => _showOnlineStatus = value),
            ),
            _buildDivider(),
            _SettingsSwitchTile(
              icon: Icons.tag,
              title: 'Allow Mentions',
              subtitle: 'Let others mention you in their posts',
              value: _allowMentions,
              onChanged: (value) => setState(() => _allowMentions = value),
            ),
            _buildDivider(),
            _SettingsSwitchTile(
              icon: Icons.done_all,
              title: 'Read Receipts',
              subtitle: 'Show when you\'ve read messages',
              value: _showReadReceipts,
              onChanged: (value) => setState(() => _showReadReceipts = value),
            ),
          ],
        ),
        const SizedBox(height: 24),
        _SectionHeader(title: 'Blocked Users'),
        _SettingsCard(
          children: [
            _SettingsTile(
              icon: Icons.block,
              title: 'Blocked Accounts',
              subtitle: 'Manage blocked users',
              onTap: () {},
            ),
          ],
        ),
        const SizedBox(height: 24),
        _SectionHeader(title: 'Data'),
        _SettingsCard(
          children: [
            _SettingsTile(
              icon: Icons.download,
              title: 'Download Your Data',
              subtitle: 'Get a copy of your account data',
              onTap: () {},
            ),
            _buildDivider(),
            _SettingsTile(
              icon: Icons.history,
              title: 'Watch History',
              subtitle: 'Manage your listening history',
              onTap: () {},
            ),
          ],
        ),
        const SizedBox(height: 24),
        _SectionHeader(title: 'Security'),
        _SettingsCard(
          children: [
            _SettingsTile(
              icon: Icons.verified_user,
              title: 'Login Activity',
              subtitle: 'See where you\'re logged in',
              onTap: () {},
            ),
            _buildDivider(),
            _SettingsTile(
              icon: Icons.password,
              title: 'Change Password',
              subtitle: 'Update your password',
              onTap: () {},
            ),
          ],
        ),
        const SizedBox(height: 100),
      ],
    );
  }

  Widget _buildDivider() {
    return Divider(
      height: 1,
      indent: 56,
      color: _colors.outlineVariant.withAlpha(51),
    );
  }

  void _showEditDialog(
    String title,
    String initialValue,
    Function(String) onSave, {
    int maxLines = 1,
  }) {
    final controller = TextEditingController(text: initialValue);
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: _colors.surfaceContainerHigh,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        title: Text(
          'Edit $title',
          style: GoogleFonts.spaceGrotesk(
            color: _colors.onSurface,
            fontWeight: FontWeight.bold,
          ),
        ),
        content: TextField(
          controller: controller,
          maxLines: maxLines,
          style: GoogleFonts.workSans(color: _colors.onSurface),
          decoration: InputDecoration(
            filled: true,
            fillColor: _colors.surfaceContainerLowest,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide.none,
            ),
            hintStyle: GoogleFonts.workSans(
              color: _colors.onSurfaceVariant.withAlpha(128),
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              'Cancel',
              style: GoogleFonts.spaceGrotesk(color: _colors.secondary),
            ),
          ),
          ElevatedButton(
            onPressed: () {
              onSave(controller.text);
              Navigator.pop(context);
            },
            child: Text(
              'Save',
              style: GoogleFonts.spaceGrotesk(
                color: _colors.onPrimaryContainer,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showDeleteAccountDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: _colors.surfaceContainerHigh,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        title: Text(
          'Delete Account?',
          style: GoogleFonts.spaceGrotesk(
            color: _colors.error,
            fontWeight: FontWeight.bold,
          ),
        ),
        content: Text(
          'This action cannot be undone. All your data will be permanently deleted.',
          style: GoogleFonts.workSans(color: _colors.onSurfaceVariant),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              'Cancel',
              style: GoogleFonts.spaceGrotesk(color: _colors.secondary),
            ),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context),
            style: ElevatedButton.styleFrom(backgroundColor: _colors.error),
            child: Text(
              'Delete',
              style: GoogleFonts.spaceGrotesk(
                color: _colors.onError,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showSignOutDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: _colors.surfaceContainerHigh,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        title: Text(
          'Sign Out?',
          style: GoogleFonts.spaceGrotesk(
            color: _colors.onSurface,
            fontWeight: FontWeight.bold,
          ),
        ),
        content: Text(
          'You will need to sign in again to access your account.',
          style: GoogleFonts.workSans(color: _colors.onSurfaceVariant),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              'Cancel',
              style: GoogleFonts.spaceGrotesk(color: _colors.secondary),
            ),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              context.read<AuthProvider>().signOut();
              Navigator.of(context).popUntil((route) => route.isFirst);
            },
            style: ElevatedButton.styleFrom(backgroundColor: _colors.primary),
            child: Text(
              'Sign Out',
              style: GoogleFonts.spaceGrotesk(
                color: _colors.onPrimary,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class ThemeColorsProvider extends InheritedWidget {
  final ThemeColors colors;

  const ThemeColorsProvider({
    super.key,
    required this.colors,
    required super.child,
  });

  @override
  bool updateShouldNotify(ThemeColorsProvider oldWidget) {
    return colors != oldWidget.colors;
  }

  static ThemeColors of(BuildContext context) {
    final provider = context
        .dependOnInheritedWidgetOfExactType<ThemeColorsProvider>();
    return provider?.colors ??
        const ThemeColors(
          primary: Color(0xFFffb786),
          primaryContainer: Color(0xFFd37b38),
          onPrimary: Color(0xFF502400),
          onPrimaryContainer: Color(0xFF461f00),
          secondary: Color(0xFFd4c78f),
          secondaryContainer: Color(0xFF4f471b),
          onSecondary: Color(0xFF383006),
          onSecondaryContainer: Color(0xFFc2b57f),
          tertiary: Color(0xFFffba38),
          tertiaryContainer: Color(0xFFc08600),
          onTertiary: Color(0xFF432c00),
          onTertiaryContainer: Color(0xFF3a2600),
          surface: Color(0xFF1a1209),
          surfaceBright: Color(0xFF42372d),
          surfaceContainer: Color(0xFF271e15),
          surfaceContainerHigh: Color(0xFF32281f),
          surfaceContainerHighest: Color(0xFF3e3329),
          surfaceContainerLow: Color(0xFF231a11),
          surfaceContainerLowest: Color(0xFF150c05),
          surfaceDim: Color(0xFF1a1209),
          surfaceVariant: Color(0xFF3e3329),
          onSurface: Color(0xFFf2dfd1),
          onSurfaceVariant: Color(0xFFdbc2b0),
          onBackground: Color(0xFFf2dfd1),
          outline: Color(0xFFa38c7c),
          outlineVariant: Color(0xFF554336),
          error: Color(0xFFffb4ab),
          errorContainer: Color(0xFF93000a),
          onError: Color(0xFF690005),
          onErrorContainer: Color(0xFFffdad6),
          inverseSurface: Color(0xFFf2dfd1),
          inverseOnSurface: Color(0xFF392e25),
          inversePrimary: Color(0xFF944a05),
          background: Color(0xFF1a1209),
          brightness: Brightness.dark,
        );
  }

  static const darkColors = ThemeColors(
    primary: Color(0xFFffb786),
    primaryContainer: Color(0xFFd37b38),
    onPrimary: Color(0xFF502400),
    onPrimaryContainer: Color(0xFF461f00),
    secondary: Color(0xFFd4c78f),
    secondaryContainer: Color(0xFF4f471b),
    onSecondary: Color(0xFF383006),
    onSecondaryContainer: Color(0xFFc2b57f),
    tertiary: Color(0xFFffba38),
    tertiaryContainer: Color(0xFFc08600),
    onTertiary: Color(0xFF432c00),
    onTertiaryContainer: Color(0xFF3a2600),
    surface: Color(0xFF1a1209),
    surfaceBright: Color(0xFF42372d),
    surfaceContainer: Color(0xFF271e15),
    surfaceContainerHigh: Color(0xFF32281f),
    surfaceContainerHighest: Color(0xFF3e3329),
    surfaceContainerLow: Color(0xFF231a11),
    surfaceContainerLowest: Color(0xFF150c05),
    surfaceDim: Color(0xFF1a1209),
    surfaceVariant: Color(0xFF3e3329),
    onSurface: Color(0xFFf2dfd1),
    onSurfaceVariant: Color(0xFFdbc2b0),
    onBackground: Color(0xFFf2dfd1),
    outline: Color(0xFFa38c7c),
    outlineVariant: Color(0xFF554336),
    error: Color(0xFFffb4ab),
    errorContainer: Color(0xFF93000a),
    onError: Color(0xFF690005),
    onErrorContainer: Color(0xFFffdad6),
    inverseSurface: Color(0xFFf2dfd1),
    inverseOnSurface: Color(0xFF392e25),
    inversePrimary: Color(0xFF944a05),
    background: Color(0xFF1a1209),
    brightness: Brightness.dark,
  );

  static const lightColors = ThemeColors(
    primary: Color(0xFF8b6914),
    primaryContainer: Color(0xFFd4c78f),
    onPrimary: Color(0xFFffffff),
    onPrimaryContainer: Color(0xFF2b2000),
    secondary: Color(0xFF5c5c4a),
    secondaryContainer: Color(0xFFe2e1c9),
    onSecondary: Color(0xFF2e2e1f),
    onSecondaryContainer: Color(0xFF191910),
    tertiary: Color(0xFF3b6552),
    tertiaryContainer: Color(0xFFbdecd5),
    onTertiary: Color(0xFFffffff),
    onTertiaryContainer: Color(0xFF002116),
    surface: Color(0xFFf5f0e8),
    surfaceBright: Color(0xFFfefcf7),
    surfaceContainer: Color(0xFFefe9df),
    surfaceContainerHigh: Color(0xFFe9e3d6),
    surfaceContainerHighest: Color(0xFFe3ddd0),
    surfaceContainerLow: Color(0xFFf2ece3),
    surfaceContainerLowest: Color(0xFFfdfbf8),
    surfaceDim: Color(0xFFd9d4ca),
    surfaceVariant: Color(0xFFe3ddd0),
    onSurface: Color(0xFF1e1b16),
    onSurfaceVariant: Color(0xFF4a4640),
    onBackground: Color(0xFF1e1b16),
    outline: Color(0xFF7b7669),
    outlineVariant: Color(0xFFccc6ba),
    error: Color(0xFFba1a1a),
    errorContainer: Color(0xFFffdad6),
    onError: Color(0xFFffffff),
    onErrorContainer: Color(0xFF410002),
    inverseSurface: Color(0xFF33302d),
    inverseOnSurface: Color(0xFFf8f0e6),
    inversePrimary: Color(0xFFf6be66),
    background: Color(0xFFf5f0e8),
    brightness: Brightness.light,
  );

  static const midnightColors = ThemeColors(
    primary: Color(0xFF6366f1),
    primaryContainer: Color(0xFF4338ca),
    onPrimary: Color(0xFFffffff),
    onPrimaryContainer: Color(0xFFe0e0ff),
    secondary: Color(0xFFa5b4fc),
    secondaryContainer: Color(0xFF3b4568),
    onSecondary: Color(0xFF0c1464),
    onSecondaryContainer: Color(0xFFe0e1ff),
    tertiary: Color(0xFF22d3ee),
    tertiaryContainer: Color(0xFF0891b2),
    onTertiary: Color(0xFF003644),
    onTertiaryContainer: Color(0xFFcff5ff),
    surface: Color(0xFF0a0a15),
    surfaceBright: Color(0xFF16162a),
    surfaceContainer: Color(0xFF101020),
    surfaceContainerHigh: Color(0xFF1a1a2e),
    surfaceContainerHighest: Color(0xFF242440),
    surfaceContainerLow: Color(0xFF0c0c18),
    surfaceContainerLowest: Color(0xFF050508),
    surfaceDim: Color(0xFF0a0a15),
    surfaceVariant: Color(0xFF242440),
    onSurface: Color(0xFFe0e0f0),
    onSurfaceVariant: Color(0xFFa0a0c0),
    onBackground: Color(0xFFe0e0f0),
    outline: Color(0xFF6060a0),
    outlineVariant: Color(0xFF303060),
    error: Color(0xFFf87171),
    errorContainer: Color(0xFF991b1b),
    onError: Color(0xFF1a0505),
    onErrorContainer: Color(0xFFfee2e2),
    inverseSurface: Color(0xFFe0e0f0),
    inverseOnSurface: Color(0xFF0a0a15),
    inversePrimary: Color(0xFF4338ca),
    background: Color(0xFF0a0a15),
    brightness: Brightness.dark,
  );

  static const sunsetColors = ThemeColors(
    primary: Color(0xFFf97316),
    primaryContainer: Color(0xFFc2410c),
    onPrimary: Color(0xFFffffff),
    onPrimaryContainer: Color(0xFFffccb0),
    secondary: Color(0xFFfbbf24),
    secondaryContainer: Color(0xFF92400e),
    onSecondary: Color(0xFF3d2300),
    onSecondaryContainer: Color(0xFFfeddb3),
    tertiary: Color(0xFFec4899),
    tertiaryContainer: Color(0xFF9d1749),
    onTertiary: Color(0xFFffffff),
    onTertiaryContainer: Color(0xFFfce7f3),
    surface: Color(0xFF1f1110),
    surfaceBright: Color(0xFF3d2420),
    surfaceContainer: Color(0xFF2a1818),
    surfaceContainerHigh: Color(0xFF352222),
    surfaceContainerHighest: Color(0xFF422c2a),
    surfaceContainerLow: Color(0xFF221515),
    surfaceContainerLowest: Color(0xFF150a08),
    surfaceDim: Color(0xFF1f1110),
    surfaceVariant: Color(0xFF422c2a),
    onSurface: Color(0xFFf5e6e0),
    onSurfaceVariant: Color(0xFFd4c0b8),
    onBackground: Color(0xFFf5e6e0),
    outline: Color(0xFFa08078),
    outlineVariant: Color(0xFF5a3f38),
    error: Color(0xFFfca5a5),
    errorContainer: Color(0xFF991b1b),
    onError: Color(0xFF1a0505),
    onErrorContainer: Color(0xFFfee2e2),
    inverseSurface: Color(0xFFf5e6e0),
    inverseOnSurface: Color(0xFF1f1110),
    inversePrimary: Color(0xFFc2410c),
    background: Color(0xFF1f1110),
    brightness: Brightness.dark,
  );
}

class _SectionHeader extends StatelessWidget {
  final String title;

  const _SectionHeader({required this.title});

  @override
  Widget build(BuildContext context) {
    final colors = ThemeColorsProvider.of(context);
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 8),
      child: Text(
        title,
        style: GoogleFonts.spaceGrotesk(
          fontSize: 12,
          fontWeight: FontWeight.bold,
          color: colors.primary,
          letterSpacing: 1,
        ),
      ),
    );
  }
}

class _SettingsCard extends StatelessWidget {
  final List<Widget> children;

  const _SettingsCard({required this.children});

  @override
  Widget build(BuildContext context) {
    final colors = ThemeColorsProvider.of(context);
    return Container(
      decoration: BoxDecoration(
        color: colors.surfaceContainer,
        borderRadius: BorderRadius.circular(12),
        border: Border(left: BorderSide(color: colors.primary, width: 3)),
      ),
      child: Column(children: children),
    );
  }
}

class _SettingsTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final Widget? trailing;
  final VoidCallback? onTap;

  const _SettingsTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    this.trailing,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colors = ThemeColorsProvider.of(context);
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: colors.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(icon, color: colors.primary, size: 20),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: GoogleFonts.spaceGrotesk(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: colors.onSurface,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: GoogleFonts.workSans(
                      fontSize: 12,
                      color: colors.onSurfaceVariant,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            trailing ??
                Icon(
                  Icons.chevron_right,
                  color: colors.onSurfaceVariant,
                  size: 20,
                ),
          ],
        ),
      ),
    );
  }
}

class _SettingsSwitchTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final bool value;
  final ValueChanged<bool>? onChanged;

  const _SettingsSwitchTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.value,
    this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final colors = ThemeColorsProvider.of(context);
    return Padding(
      padding: const EdgeInsets.all(12),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: colors.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, color: colors.primary, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: GoogleFonts.spaceGrotesk(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: colors.onSurface,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: GoogleFonts.workSans(
                    fontSize: 12,
                    color: colors.onSurfaceVariant,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          Switch(
            value: value,
            onChanged: onChanged,
            activeThumbColor: colors.primary,
            activeTrackColor: colors.primaryContainer,
          ),
        ],
      ),
    );
  }
}

class _ThemeOption extends StatelessWidget {
  final String name;
  final AppThemeType theme;
  final ThemeColors themeColors;
  final bool isSelected;
  final VoidCallback onTap;

  const _ThemeOption({
    required this.name,
    required this.theme,
    required this.themeColors,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colors = ThemeColorsProvider.of(context);
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? colors.primary : colors.outlineVariant,
            width: isSelected ? 2 : 1,
          ),
          color: colors.surfaceContainerHigh,
        ),
        child: Column(
          children: [
            Container(
              height: 48,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(8),
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [themeColors.surface, themeColors.primary],
                ),
              ),
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (isSelected)
                  Icon(Icons.check_circle, color: colors.primary, size: 16),
                if (isSelected) const SizedBox(width: 4),
                Text(
                  name,
                  style: GoogleFonts.spaceGrotesk(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: colors.onSurface,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _DangerButton extends StatelessWidget {
  final String title;
  final VoidCallback onTap;

  const _DangerButton({required this.title, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final colors = ThemeColorsProvider.of(context);
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: colors.errorContainer.withAlpha(51),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: colors.error.withAlpha(77)),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.warning_amber, color: colors.error, size: 20),
            const SizedBox(width: 8),
            Text(
              title,
              style: GoogleFonts.spaceGrotesk(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: colors.error,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
