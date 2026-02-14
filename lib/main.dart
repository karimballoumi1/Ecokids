import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:sqlite_flutter_crud/Authtentication/login.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqlite_flutter_crud/Views/notes.dart';
import 'package:sqlite_flutter_crud/pages/chat_page.dart';
import 'package:sqlite_flutter_crud/pages/plant_scan_page.dart';
import 'package:sqlite_flutter_crud/pages/enhanced_home_page.dart';
import 'package:sqlite_flutter_crud/pages/voice_chat_page.dart';
import 'package:sqlite_flutter_crud/games/flappy_bird/flappy_bird_page.dart';
import 'package:sqlite_flutter_crud/pages/game_launcher_page.dart';
import 'package:provider/provider.dart';
import 'package:sqlite_flutter_crud/providers/theme_provider.dart';
import 'package:sqlite_flutter_crud/providers/language_provider.dart';
import 'package:sqlite_flutter_crud/features/life_robot/presentation/providers/robot_provider.dart';

import 'package:sqlite_flutter_crud/providers/chat_provider.dart';
import 'package:sqlite_flutter_crud/providers/game_progress_provider.dart';
import 'package:sqlite_flutter_crud/config/backend_config.dart';
import 'package:sqlite_flutter_crud/services/local_model_service.dart';
import 'package:sqlite_flutter_crud/providers/music_provider.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await BackendConfig.initialize();

  const backendUrl = String.fromEnvironment('AI_BACKEND_URL', defaultValue: '');
  if (backendUrl.isNotEmpty) {
    BackendConfig.configureBaseUrl(backendUrl);
  }
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarBrightness: Brightness.dark,
    systemNavigationBarColor: Colors.transparent,
    systemNavigationBarDividerColor: Colors.transparent,
    systemNavigationBarIconBrightness: Brightness.dark,
    statusBarIconBrightness: Brightness.dark,
  ));
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => ThemeProvider()),
        ChangeNotifierProvider(create: (_) => LanguageProvider()),
        ChangeNotifierProvider(create: (_) => LocalModelService()),
        ChangeNotifierProvider(create: (_) => ChatProvider()),
        ChangeNotifierProvider(create: (_) => GameProgressProvider()),
        ChangeNotifierProvider(create: (_) => MusicProvider()),
        ChangeNotifierProvider(create: (_) => RobotProvider()),

      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return Consumer<ThemeProvider>(
      builder: (context, themeProvider, child) {
        return MaterialApp(
          debugShowCheckedModeBanner: false,
          title: 'Flutter Demo',
          theme: themeProvider.themeData,
          routes: {
            '/chat': (context) => const ChatPage(),
            '/scan': (context) => const PlantScanPage(),
            '/enhanced_home': (context) => const EnhancedHomePage(),
            '/voice_chat': (context) => const VoiceChatPage(),
            '/flappy_bird': (context) => const FlappyBirdPage(),
            '/games': (context) => const GameLauncherPage(),
          },
          home: FutureBuilder<String?>(
            future: _getSessionUser(),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Scaffold(
                  body: Center(child: CircularProgressIndicator()),
                );
              }
              final user = snapshot.data;
              if (user != null && user.isNotEmpty) {
                return const Notes();
              }
              return const LoginScreen();
            },
          ),
        );
      },
    );
  }
}

Future<String?> _getSessionUser() async {
  final prefs = await SharedPreferences.getInstance();
  return prefs.getString('session_user');
}
