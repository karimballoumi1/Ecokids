import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'features/life_robot/presentation/pages/life_robot_page.dart';
import 'features/life_robot/presentation/providers/robot_provider.dart';

/// Example of how to integrate Life Robot into your app
/// 
/// Add this to your main app routes or navigation
class LifeRobotExample extends StatelessWidget {
  const LifeRobotExample({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // Replace with your actual Gemini API key
    const String geminiApiKey = 'YOUR_GEMINI_API_KEY_HERE';

    return ChangeNotifierProvider(
      create: (_) => RobotProvider(),
      child: const LifeRobotPage(
        geminiApiKey: geminiApiKey,
      ),
    );
  }
}

// ============================================================================
// How to add to your existing app
// ============================================================================

/// Option 1: Add as a new page in your navigation
/// 
/// In your main navigation or drawer:
/// ```dart
/// ListTile(
///   leading: Icon(Icons.psychology),
///   title: Text('Life Robot'),
///   onTap: () {
///     Navigator.push(
///       context,
///       MaterialPageRoute(
///         builder: (context) => ChangeNotifierProvider(
///           create: (_) => RobotProvider(),
///           child: LifeRobotPage(geminiApiKey: 'YOUR_API_KEY'),
///         ),
///       ),
///     );
///   },
/// ),
/// ```

/// Option 2: Add to your MultiProvider in main.dart
/// 
/// ```dart
/// MultiProvider(
///   providers: [
///     // ... your existing providers
///     ChangeNotifierProvider(create: (_) => RobotProvider()),
///   ],
///   child: MyApp(),
/// )
/// ```

// ============================================================================
// Required Permissions (Android)
// ============================================================================
// Add to android/app/src/main/AndroidManifest.xml:
// 
// <uses-permission android:name="android.permission.RECORD_AUDIO" />
// <uses-permission android:name="android.permission.INTERNET" />
// <uses-permission android:name="android.permission.READ_EXTERNAL_STORAGE" />

// ============================================================================
// Required Permissions (iOS)
// ============================================================================
// Add to ios/Runner/Info.plist (already done based on your existing config):
// 
// <key>NSMicrophoneUsageDescription</key>
// <string>This app needs microphone access for voice commands</string>
// <key>NSSpeechRecognitionUsageDescription</key>
// <string>This app needs speech recognition for voice commands</string>
