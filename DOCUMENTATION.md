# Voice Social - Analog Soul Application Documentation

## Table of Contents
1. [Project Overview](#project-overview)
2. [Architecture & Structure](#architecture--structure)
3. [File-by-File Explanation](#file-by-file-explanation)
   - [Main Entry Point](#main-entry-point)
   - [Firebase Configuration](#firebase-configuration)
   - [Models](#models)
   - [Services](#services)
   - [Theme System](#theme-system)
   - [Screens](#screens)
   - [Widgets](#widgets)

---

## Project Overview

**Voice Social** (also known as "Analog Soul") is a Flutter-based social media application designed for sharing voice recordings and audio content. The app features an analog/vintage aesthetic with multiple theme options, user authentication, audio recording capabilities, and social features like posts, likes, comments, and following.

### Key Features:
- User authentication (signup/login) with Firebase
- Audio recording with real-time waveform visualization
- Social feed with voice posts
- Profile management
- Multiple theme options (Dark, Light, Midnight, Sunset, Analog)
- Discovery/explore functionality
- Notifications/alerts system

---

## Architecture & Structure

The application follows a clean architecture pattern with proper separation of concerns:

```
lib/
├── main.dart                 # Application entry point
├── firebase/
│   └── config.dart           # Firebase initialization
├── models/
│   └── user.dart             # User data model
├── services/
│   ├── auth_provider.dart    # Authentication service
│   └── audio_recorder_service.dart  # Audio recording service
├── theme/
│   └── app_theme_provider.dart # Theme management
├── screens/                  # All screen widgets
└── widgets/                  # Reusable UI components
```

### Technology Stack:
- **Flutter** - UI framework
- **Firebase** - Authentication & Firestore database
- **Provider** - State management
- **record** package - Audio recording
- **permission_handler** - Microphone permissions
- **path_provider** - File system access

---

## File-by-File Explanation

### Main Entry Point

#### `lib/main.dart`

This is the application entry point that initializes Firebase, sets up the theme system, and launches the app.

```dart
void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Configure system UI overlay style
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
      systemNavigationBarColor: Color(0xFFfcf8f7),
      systemNavigationBarIconBrightness: Brightness.dark,
    ),
  );

  // Initialize Firebase
  try {
    await Firebase.initializeApp();
    AuthProvider.setFirebaseReady(true);
  } catch (e) {
    debugPrint('Firebase initialization failed: $e');
  }

  runApp(const VoiceSocialApp());
}
```

**Key Components:**
- `WidgetsFlutterBinding.ensureInitialized()` - Ensures Flutter bindings are initialized before async operations
- `SystemChrome.setSystemUIOverlayStyle()` - Configures the status bar and navigation bar appearance
- `Firebase.initializeApp()` - Initializes Firebase for the application

The `VoiceSocialApp` widget sets up the provider tree with:
1. `AppThemeProvider` - Manages theme state
2. `AuthProvider` - Manages authentication state
3. `ThemeColorsProvider` - Provides theme colors to all widgets via InheritedWidget

---

### Firebase Configuration

#### `lib/firebase/config.dart`

A simple configuration file that provides Firebase initialization functionality.

```dart
class FirebaseConfig {
  static Future<void> initialize() async {
    await Firebase.initializeApp();
  }
}
```

This is a wrapper around Firebase's initialization. The actual initialization happens in `main.dart`.

---

### Models

#### `lib/models/user.dart`

Defines the `AppUser` class that represents a user in the application. This model handles:

1. **Data Fields:**
   - `id` - Unique user identifier
   - `email` - User's email address
   - `displayName` - User's display name
   - `photoUrl` - Profile picture URL (optional)
   - `createdAt` - Account creation timestamp
   - `lastLoginAt` - Last login timestamp
   - `postCount`, `followerCount`, `followingCount` - Social stats
   - `bio` - User biography
   - `followers`, `following` - Lists of user IDs

2. **Factory Constructor - `fromFirestore()`:**
   Converts a Firestore document snapshot into an `AppUser` object, handling timestamp conversion and default values.

3. **Method - `toFirestore()`:**
   Converts the `AppUser` object to a Map for storing in Firestore.

4. **Method - `copyWith()`:**
   Creates a new `AppUser` instance with optional modified fields, useful for updates.

---

### Services

#### `lib/services/auth_provider.dart`

The `AuthProvider` is a comprehensive authentication service using Firebase Authentication and Firestore. It extends `ChangeNotifier` for state management.

**Key Features:**

1. **Initialization (`_initAuth`):**
   - Listens to Firebase auth state changes
   - Fetches or creates user profile from Firestore

2. **Sign Up (`signUp`):**
   ```dart
   Future<bool> signUp({
     required String email,
     required String password,
     required String displayName,
   })
   ```
   - Creates a new Firebase user with email/password
   - Updates the user's display name
   - Creates a user document in Firestore

3. **Sign In (`signIn`):**
   ```dart
   Future<bool> signIn({required String email, required String password})
   ```
   - Authenticates user with Firebase
   - Updates last login timestamp

4. **Sign Out (`signOut`):**
   - Signs out from Firebase
   - Clears local user state

5. **Profile Update (`updateProfile`):**
   - Updates display name, bio, and photo URL
   - Syncs changes to both Firebase Auth and Firestore

6. **Error Handling:**
   - `_getAuthErrorMessage()` converts Firebase error codes to user-friendly messages

**State Properties:**
- `user` - Current authenticated user (AppUser)
- `isLoading` - Loading state
- `isAuthenticated` - Boolean auth status
- `error` - Error message if any

---

#### `lib/services/audio_recorder_service.dart`

Handles audio recording functionality with real-time amplitude monitoring.

**Key Components:**

1. **Recording Control:**
   - `startRecording()` - Starts a new recording session
     - Requests microphone permission
     - Creates a recordings directory
     - Generates unique filename with UUID
     - Uses AAC encoder at 128kbps, 44.1kHz, mono
   - `stopRecording()` - Stops and saves the recording
   - `pauseRecording()` / `resumeRecording()` - Pause/resume functionality
   - `cancelRecording()` - Discards the current recording

2. **Amplitude Monitoring:**
   - Uses a stream to monitor audio amplitude in real-time
   - Normalizes amplitude values (0.0 to 1.0)
   - Enables live waveform visualization

3. **Recording Management:**
   - `getAllRecordings()` - Lists all saved recordings
   - `deleteRecording()` - Deletes a recording file

4. **Helper Class - `RecordingInfo`:**
   Stores metadata about recordings:
   - `path`, `fileName`, `createdAt`, `size`, `duration`
   - Helper getters: `formattedSize`, `formattedDuration`

**Configuration:**
- Format: AAC (M4A)
- Bit Rate: 128,000 bps
- Sample Rate: 44,100 Hz
- Channels: Mono

---

### Theme System

#### `lib/theme/app_theme_provider.dart`

Comprehensive theme management system with multiple predefined themes.

**Components:**

1. **Enum - `AppThemeType`:**
   Defines available theme options:
   - `dark` - Dark warm theme
   - `light` - Light warm theme
   - `midnight` - Blue-purple dark theme
   - `sunset` - Orange-red dark theme
   - `analog` - Default warm analog theme (light)

2. **Class - `ThemeColors`:**
   Defines a complete color scheme with:
   - Primary colors (primary, primaryContainer, onPrimary, onPrimaryContainer)
   - Secondary colors
   - Tertiary colors
   - Surface colors (multiple levels)
   - Error colors
   - Outline colors
   - Inverse colors
   - Brightness setting

3. **Class - `AppThemeProvider` (ChangeNotifier):**
   - Manages current theme state
   - `setTheme(AppThemeType)` - Changes the active theme

4. **Class - `HifiThemeData`:**
   - `getColors(AppThemeType)` - Returns ThemeColors for a theme
   - `getTheme(AppThemeType)` - Returns complete Flutter ThemeData
   - `_buildTheme()` - Constructs the Flutter ThemeData object
   - `_textTheme()` - Defines typography using Space Grotesk and Inter fonts

5. **Predefined Themes:**
   - `_darkTheme` - Warm dark tones (orange/gold primary)
   - `_lightTheme` - Cream/paper-like light theme
   - `_midnightTheme` - Deep blue/purple dark theme
   - `_sunsetTheme` - Orange/red gradient-inspired theme
   - `_analogTheme` - Default theme mimicking analog equipment (cream background, warm orange accents)

---

### Screens

#### `lib/screens/auth_wrapper.dart`

The main authentication wrapper that determines what to show based on auth state.

**Logic:**
- Shows loading screen while checking auth state
- Shows login/signup screens if not authenticated
- Shows main feed screen if authenticated

**Key Feature:**
- `_toggleAuthScreen()` - Switches between login and signup screens
- Uses `AnimatedSwitcher` for smooth transitions

---

#### `lib/screens/login_screen.dart`

User login interface with email/password authentication.

**Components:**
1. **Header Section:**
   - App logo (microphone icon in circle)
   - "ANALOG SOUL" title
   - "Sign in to your account" subtitle

2. **Form Section:**
   - Email TextField with validation
   - Password TextField with visibility toggle
   - Form validation using GlobalKey<FormState>

3. **Actions:**
   - "Forgot Password?" link
   - Sign In button with loading state
   - "Don't have an account? Sign Up" link

4. **Helper Methods:**
   - `_buildTextField()` - Custom styled text field
   - `_handleLogin()` - Processes login attempt

---

#### `lib/screens/signup_screen.dart`

New user registration interface.

**Components:**
1. **Header Section:**
   - App logo
   - "CREATE ACCOUNT" title
   - "Join the analog community" subtitle

2. **Form Fields:**
   - Display Name (min 3 characters)
   - Email
   - Password (min 6 characters)
   - Confirm Password (must match)

3. **Terms Acceptance:**
   - Checkbox for Terms of Service agreement
   - Required before signup

4. **Actions:**
   - Create Account button
   - "Already have an account? Sign In" link

---

#### `lib/screens/feed_screen.dart`

The main social feed displaying voice posts.

**Key Sections:**

1. **Top App Bar:**
   - App title "ANALOG SOUL"
   - Settings icon
   - Profile icon

2. **Feed Header:**
   - "Signal Processing" label
   - "LIVE FEED" title
   - "MASTER ON" status indicator

3. **Post Cards:**
   - Uses `AnalogPostCard` widget
   - Displays username, handle, time, location
   - Text content
   - Waveform visualizer
   - Interactive controls (like, retape, comment, play)

4. **Profile Tab:**
   - Profile avatar with glow effect
   - Display name and handle
   - Bio
   - Stats row (Tapes, Plays, Likes, Followers)
   - Highlights section
   - User's posts

5. **Navigation:**
   - Uses `AnalogBottomNavBar` for tab navigation
   - Handles navigation to Record, Profile, Settings screens

---

#### `lib/screens/record_screen.dart`

Audio recording interface with real-time visualization.

**Key Features:**

1. **Recording Visualization:**
   - Large circular button with pulse animation
   - Timer display (MM:SS format)
   - Recording status indicator

2. **Live Waveform:**
   - Real-time amplitude visualization
   - 20-bar waveform display
   - Color-coded amplitude (higher = brighter)

3. **Controls:**
   - Main record button (starts/stops recording)
   - Pause/Resume button
   - Discard button
   - Re-record button (after stopping)

4. **Recording Settings Display:**
   - Format: AAC (M4A)
   - Bit Rate: 128 kbps
   - Sample Rate: 44.1 kHz
   - Channels: Mono

5. **Preview Section:**
   - Shows after recording stops
   - Recording duration
   - File format
   - Filename

6. **Post Button:**
   - Enabled when recording exists
   - "Post Tape" action

**State Management:**
- Uses `AnimationController` for pulse effect
- Stream subscription for amplitude monitoring
- Timer for recording duration

---

#### `lib/screens/discover_screen.dart`

Explore/trending content screen.

**Sections:**

1. **Trending Tapes:**
   - Featured posts with avatar, username, handle
   - Time since posted
   - Play count badge
   - Content preview
   - Mini waveform visualization

2. **Categories:**
   - Horizontal chip list
   - Categories: Vintage Gear, Recording, Vinyl, Synths, Ambient, Field Rec

3. **Recent Activity:**
   - Recent voice posts
   - Using `VoicePostCard` widget

---

#### `lib/screens/profile_screen.dart`

User profile display with tabs.

**Tabs:**

1. **TAPES Tab:**
   - User's posted voice recordings
   - Shows title, time, plays
   - Waveform preview
   - Engagement stats (likes, comments, retapes)

2. **LIKES Tab:**
   - Posts the user has liked

3. **ABOUT Tab:**
   - Bio section
   - Gear list
   - Favorite artists
   - Join date
   - Followers preview

**Profile Header:**
- Large avatar with glow
- Display name with verified badge
- Handle (@username)
- Bio text
- Location and link
- Stats row (Tapes, Plays, Likes, Followers)
- Follow button (for other users)

---

#### `lib/screens/tapes_screen.dart`

Library screen showing user's recordings.

**Sections:**

1. **Profile Header:**
   - User avatar
   - Username and handle
   - Edit button

2. **Stats Bar:**
   - Tapes count
   - Plays count
   - Likes count
   - Followers count

3. **Tabs:**
   - MY TAPES - User's recordings
   - LIKED - Liked tapes

4. **Tape List Items:**
   - Tape icon
   - Title
   - Time posted
   - Play count
   - Mini waveform
   - Engagement buttons (like, comment, retape)
   - Privacy badge (Public/Private)
   - More options menu (edit, delete, share)

---

#### `lib/screens/settings_screen.dart`

Comprehensive settings interface with 4 tabs.

**1. ACCOUNT Tab:**
- Profile Information:
  - Display Name
  - Username
  - Bio
- Contact Information:
  - Email
  - Phone Number
- Account Management:
  - Change Password
  - Two-Factor Authentication
  - Linked Accounts
  - Sign Out
- Danger Zone:
  - Delete Account

**2. APPEARANCE Tab:**
- Theme Selector:
  - Dark, Light, Midnight, Sunset, Analog themes
  - Visual preview of each theme
- Display Options:
  - High Quality Uploads
  - Data Saver
- Audio & Playback:
  - Auto-play Audio
  - Show Live Indicator

**3. NOTIFICATIONS Tab:**
- Push Notifications:
  - Enable/Disable notifications
  - Likes, Re-tapes, Comments, New Followers toggles
- Sound & Haptics:
  - Sound Effects
  - Vibration
- Quiet Hours:
  - Do Not Disturb schedule

**4. PRIVACY Tab:**
- Account Privacy:
  - Private Account toggle
- Activity:
  - Show Online Status
  - Allow Mentions
  - Read Receipts
- Blocked Users
- Data:
  - Download Your Data
  - Watch History
- Security:
  - Login Activity
  - Change Password

**Helper Widgets (also define `ThemeColorsProvider`):**
- `_SectionHeader` - Section title
- `_SettingsCard` - Container for settings groups
- `_SettingsTile` - Clickable setting item
- `_SettingsSwitchTile` - Toggle setting item
- `_ThemeOption` - Theme preview card
- `_DangerButton` - Delete account button

---

#### `lib/screens/alerts_screen.dart`

Notifications/alerts screen.

**Sections:**

1. **Header:**
   - "Alerts" title
   - "12 new" badge
   - More options button

2. **Tabs:**
   - ALL - All notifications
   - LIKES - Like notifications
   - FOLLOWS - Follow notifications

**Alert Item:**
- Avatar with colored border
- Username (bold) + action text
- Time since
- Follow button (for follow alerts)
- Unread indicator dot

---

### Widgets

#### `lib/widgets/analog_bottom_nav_bar.dart`

Custom bottom navigation bar with analog/vintage styling.

**Navigation Items (enum):**
- `feed` - Home/feed icon
- `library` - Album/library icon
- `record` - Record button (center, prominent)
- `search` - Search/discover icon
- `profile` - Profile icon

**Features:**
- Animated indicator that slides between items
- Pulsing record button with gradient
- Custom styling matching app theme

**Components:**
- `_NavButton` - Regular navigation button
- `_RecordButton` - Center record button with pulse animation

---

#### `lib/widgets/analog_top_app_bar.dart`

Custom top app bar with settings and title.

**Features:**
- Left: Settings icon + "ANALOG SOUL" title
- Right: Settings icon
- Uses SafeArea for proper notch handling

---

#### `lib/widgets/analog_post_card.dart`

Main post card widget for displaying voice posts in the feed.

**Props:**
- `username`, `handle`, `timeAgo`, `location`
- `content` - Post text
- `waveformAmplitudes` - Waveform data
- `visualizerLabel` - Label on waveform
- `duration` - Audio duration in seconds
- `commentCount`, `retapeCount`, `likeCount`
- `isLiked`, `isRetaped` - State
- `showFollow` - Show follow button
- Various callback functions

**Components:**
- `_buildHeader()` - User info, time, duration
- `_buildVisualizer()` - LED-style waveform bars
- `_buildControls()` - Action buttons (like, retape, comment, play)
- `_LEDBar` - Individual waveform bar with glow effect
- `_RecessedActionButton` - Button with 3D pressed effect

---

#### `lib/widgets/waveform_visualizer.dart`

Reusable waveform visualization component.

**Classes:**

1. **WaveformVisualizer:**
   - Standard waveform display
   - Props: `amplitudes`, `compact`, `height`
   - Renders horizontal bars representing audio amplitudes

2. **CompactWaveformVisualizer:**
   - Smaller variant for tighter spaces
   - Fixed smaller padding

3. **MiniWaveformVisualizer:**
   - Smallest variant
   - For use in lists

**Helper - `_WaveformBar`:**
- Single bar component
- Height based on amplitude
- Color changes based on amplitude level
- Glow effect for high amplitudes

---

#### `lib/widgets/voice_post_card.dart`

Alternative voice post card with different styling.

**Types (enum):**
- `standard` - Regular post
- `verified` - Verified user post
- `quote` - Quote/reshare post

**Props:**
- Similar to AnalogPostCard
- Additional: `type`, `isLive`, `hasStats`, `sampleRate`, `statsLabel`

**Features:**
- Stats display (sample rate, bit rate)
- Live indicator
- Different avatar styling per type
- Animated like button with scale effect
- Multiple waveform size variants

**Components:**
- `_buildHeader()` - User info with type-specific badges
- `_buildAvatar()` - Avatar with type-specific styling
- `_buildStats()` - Audio quality stats display
- `_buildActions()` - Interactive buttons
- `_ActionButton` - Reusable action button with count

---

## Data Flow

### Authentication Flow:
1. App starts → `main.dart` initializes Firebase
2. `AuthWrapper` checks auth state via `AuthProvider`
3. If not authenticated → Show login/signup screens
4. User submits credentials → `AuthProvider` calls Firebase Auth
5. On success → Create/fetch user from Firestore
6. Update state → `AuthWrapper` shows main feed

### Recording Flow:
1. User taps record button → Request microphone permission
2. Permission granted → Start recording via `AudioRecorderService`
3. Real-time amplitude → Stream to UI → Update waveform display
4. User taps stop → Save file, show preview
5. User taps "Post Tape" → Upload to server, create post

### Theme Flow:
1. App starts → `AppThemeProvider` loads default theme (Analog)
2. User goes to Settings → Appearance tab
3. User selects new theme → `setTheme()` called
4. `notifyListeners()` → All `Consumer<AppThemeProvider>` widgets rebuild
5. New colors applied throughout app

---

## Summary

This Flutter application implements a complete social media platform with voice recording capabilities. The architecture uses Provider for state management, Firebase for backend services, and maintains a consistent analog/vintage aesthetic throughout the UI. The code is well-organized with clear separation between models, services, screens, and reusable widgets.

The theme system allows for multiple visual experiences while maintaining consistency, and the various post card and waveform widgets enable rich audio content visualization. The authentication system integrates seamlessly with Firebase, and the audio recording service provides real-time feedback during recording sessions.
