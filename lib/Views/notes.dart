import 'package:flutter/material.dart';
import 'dart:math' as math;
import 'package:sqlite_flutter_crud/JsonModels/note_model.dart';
import 'package:sqlite_flutter_crud/SQLite/sqlite.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqlite_flutter_crud/Authtentication/login.dart';
import 'package:sqlite_flutter_crud/Views/tabs/home_notes_tab.dart';
import 'package:sqlite_flutter_crud/Views/tabs/scan_tab.dart';
import 'package:sqlite_flutter_crud/Views/tabs/ai_chat_tab.dart';
import 'package:sqlite_flutter_crud/features/life_robot/presentation/pages/life_robot_page.dart';
import 'package:sqlite_flutter_crud/features/life_robot/presentation/providers/robot_provider.dart';
import 'package:sqlite_flutter_crud/config/life_robot_config.dart';
import 'package:sqlite_flutter_crud/Views/profile.dart';
import 'package:provider/provider.dart';
import 'package:sqlite_flutter_crud/providers/theme_provider.dart';
import 'package:sqlite_flutter_crud/providers/language_provider.dart';
import 'package:sqlite_flutter_crud/providers/music_provider.dart';
import 'package:sqlite_flutter_crud/pages/music_player_page.dart';
import 'package:flutter_colorpicker/flutter_colorpicker.dart';

class Notes extends StatefulWidget {
  const Notes({super.key});

  @override
  State<Notes> createState() => _NotesState();
}

class _NotesState extends State<Notes> with TickerProviderStateMixin {
  late DatabaseHelper handler;
  late Future<List<NoteModel>> notes;
  final db = DatabaseHelper();

  final title = TextEditingController();
  final content = TextEditingController();
  final keyword = TextEditingController();
  int _currentIndex = 0;

  Future<void> _logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('session_user');
    if (!mounted) return;
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const LoginScreen()),
      (route) => false,
    );
  }

  void _showColorPicker(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context, listen: false);
    final languageProvider = Provider.of<LanguageProvider>(context, listen: false);
    Color pickerColor = themeProvider.primaryColor;

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(languageProvider.translate('choose_color')),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Color picker avec gradient
                ColorPicker(
                  pickerColor: pickerColor,
                  onColorChanged: (Color color) {
                    pickerColor = color;
                  },
                  colorPickerWidth: 300.0,
                  pickerAreaHeightPercent: 0.7,
                  enableAlpha: false,
                  displayThumbColor: true,
                  paletteType: PaletteType.hsvWithHue,
                  labelTypes: const [],
                  pickerAreaBorderRadius: const BorderRadius.all(Radius.circular(10)),
                ),
                const SizedBox(height: 20),
                // Couleurs prédéfinies
                Text(
                  languageProvider.translate('popular_colors'),
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    _buildColorButton(Colors.deepPurple, () {
                      pickerColor = Colors.deepPurple;
                      themeProvider.setThemeColor(pickerColor);
                      Navigator.of(context).pop();
                    }),
                    _buildColorButton(Colors.blue, () {
                      pickerColor = Colors.blue;
                      themeProvider.setThemeColor(pickerColor);
                      Navigator.of(context).pop();
                    }),
                    _buildColorButton(Colors.green, () {
                      pickerColor = Colors.green;
                      themeProvider.setThemeColor(pickerColor);
                      Navigator.of(context).pop();
                    }),
                    _buildColorButton(Colors.orange, () {
                      pickerColor = Colors.orange;
                      themeProvider.setThemeColor(pickerColor);
                      Navigator.of(context).pop();
                    }),
                    _buildColorButton(Colors.red, () {
                      pickerColor = Colors.red;
                      themeProvider.setThemeColor(pickerColor);
                      Navigator.of(context).pop();
                    }),
                    _buildColorButton(Colors.pink, () {
                      pickerColor = Colors.pink;
                      themeProvider.setThemeColor(pickerColor);
                      Navigator.of(context).pop();
                    }),
                    _buildColorButton(Colors.teal, () {
                      pickerColor = Colors.teal;
                      themeProvider.setThemeColor(pickerColor);
                      Navigator.of(context).pop();
                    }),
                    _buildColorButton(Colors.indigo, () {
                      pickerColor = Colors.indigo;
                      themeProvider.setThemeColor(pickerColor);
                      Navigator.of(context).pop();
                    }),
                  ],
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(languageProvider.translate('cancel')),
            ),
            ElevatedButton(
              onPressed: () {
                themeProvider.setThemeColor(pickerColor);
                Navigator.of(context).pop();
              },
              child: Text(languageProvider.translate('apply')),
            ),
          ],
        );
      },
    );
  }

  Widget _buildColorButton(Color color, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 50,
        height: 50,
        decoration: BoxDecoration(
          color: color,
          shape: BoxShape.circle,
          border: Border.all(color: Colors.grey.shade300, width: 2),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.2),
              blurRadius: 4,
              offset: const Offset(0, 2),
            ),
          ],
        ),
      ),
    );
  }

  // notesBody moved to HomeNotesTab component


  Future<List<NoteModel>> getAllNotes() {
    return handler.getNotes();
  }

  //Search method here
  //First we have to create a method in Database helper class
  Future<List<NoteModel>> searchNote() {
    return handler.searchNotes(keyword.text);
  }

  //Refresh method
  Future<void> _refresh() async {
    setState(() {
      notes = getAllNotes();
    });
  }

  void _showLanguageDialog(BuildContext context) {
    final languageProvider = Provider.of<LanguageProvider>(context, listen: false);
    
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(languageProvider.translate('choose_language')),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Text('🇸🇦', style: TextStyle(fontSize: 24)),
                title: Text(languageProvider.translate('arabic')),
                trailing: languageProvider.currentLanguage == 'ar'
                    ? const Icon(Icons.check, color: Colors.green)
                    : null,
                onTap: () {
                  languageProvider.setLanguage('ar');
                  Navigator.pop(context);
                },
              ),
              ListTile(
                leading: const Text('🇫🇷', style: TextStyle(fontSize: 24)),
                title: Text(languageProvider.translate('french')),
                trailing: languageProvider.currentLanguage == 'fr'
                    ? const Icon(Icons.check, color: Colors.green)
                    : null,
                onTap: () {
                  languageProvider.setLanguage('fr');
                  Navigator.pop(context);
                },
              ),
              ListTile(
                leading: const Text('🇬🇧', style: TextStyle(fontSize: 24)),
                title: Text(languageProvider.translate('english')),
                trailing: languageProvider.currentLanguage == 'en'
                    ? const Icon(Icons.check, color: Colors.green)
                    : null,
                onTap: () {
                  languageProvider.setLanguage('en');
                  Navigator.pop(context);
                },
              ),
            ],
          ),
        );
      },
    );
  }

  // Animation controller pour le titre
  late final AnimationController _controller;
  late final Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    handler = DatabaseHelper();
    notes = handler.getNotes();

    handler.initDB().whenComplete(() {
      notes = getAllNotes();
    });
    
    // Initialisation de l'animation
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);
    
    _animation = Tween<double>(
      begin: 0,
      end: 2 * math.pi,
    ).animate(CurvedAnimation(
      parent: _controller,
      curve: Curves.easeInOut,
    ));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final languageProvider = Provider.of<LanguageProvider>(context);
    final themeProvider = Provider.of<ThemeProvider>(context);
    
    Widget currentBody;
    switch (_currentIndex) {
      case 0:
        currentBody = HomeNotesTab(
          notes: notes,
          keyword: keyword,
          getAllNotes: getAllNotes,
          searchNote: searchNote,
          refresh: _refresh,
          db: db,
          title: title,
          content: content,
          onSearchChanged: (hasKeyword) {
            setState(() {
              notes = hasKeyword ? searchNote() : getAllNotes();
            });
          },
        );
        break;
      case 1:
        currentBody = const ScanTab();
        break;
      case 2:
        currentBody = const MusicPlayerPage();
        break;
      case 3:
        currentBody = const AIChatTab();
        break;
      case 4:
        currentBody = const LifeRobotPage(
            geminiApiKey: LifeRobotConfig.geminiApiKey,
          );
        break;
      default:
        currentBody = const SizedBox.shrink();
    }

    return Scaffold(
      appBar: AppBar(
        title: AnimatedBuilder(
          animation: _animation,
          builder: (context, child) {
            return Transform.translate(
              offset: Offset(0, 5 * math.sin(_animation.value)),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.eco, color: Colors.green, size: 28),
                  const SizedBox(width: 8),
                  ShaderMask(
                    shaderCallback: (bounds) => LinearGradient(
                      colors: [
                        Colors.green,
                        Colors.lightGreen,
                        themeProvider.primaryColor,
                      ],
                      begin: Alignment.centerLeft,
                      end: Alignment.centerRight,
                    ).createShader(bounds),
                    child: Stack(
                      children: [
                        // Bordure noire
                        Text(
                          'EcoKids',
                          style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            foreground: Paint()
                              ..style = PaintingStyle.stroke
                              ..strokeWidth = 3
                              ..color = Colors.black,
                          ),
                        ),
                        // Texte principal
                        Text(
                          'EcoKids',
                          style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          },
        ),
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            bottom: Radius.circular(10),
          ),
        ),
        centerTitle: true,
        elevation: 12,
        shadowColor: Colors.green.withOpacity(0.8),
        scrolledUnderElevation: 12,
        backgroundColor: themeProvider.primaryColor,
      ),
      drawer: Drawer(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            DrawerHeader(
              decoration: BoxDecoration(
                color: Provider.of<ThemeProvider>(context).primaryColor,
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.eco, color: Colors.green, size: 40),
                  const SizedBox(height: 10),
                  ShaderMask(
                    shaderCallback: (bounds) => LinearGradient(
                      colors: [
                        Colors.green,
                        Colors.lightGreen,
                        themeProvider.primaryColor,
                      ],
                      begin: Alignment.centerLeft,
                      end: Alignment.centerRight,
                    ).createShader(bounds),
                    child: const Text(
                      'EcoKids',
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            ListTile(
              leading: const Icon(Icons.person),
              title: Text(languageProvider.translate('profile')),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const ProfileScreen()),
                );
              },
            ),
            ListTile(
              leading: const Icon(Icons.language),
              title: Text(languageProvider.translate('language')),
              subtitle: Text(
                languageProvider.currentLanguage == 'ar'
                    ? '🇸🇦 ${languageProvider.translate('arabic')}'
                    : languageProvider.currentLanguage == 'fr'
                        ? '🇫🇷 ${languageProvider.translate('french')}'
                        : '🇬🇧 ${languageProvider.translate('english')}',
              ),
              onTap: () {
                Navigator.pop(context);
                _showLanguageDialog(context);
              },
            ),
            ListTile(
              leading: const Icon(Icons.color_lens),
              title: Text(languageProvider.translate('theme_color')),
              onTap: () {
                _showColorPicker(context);
              },
            ),
            ListTile(
              leading: const Icon(Icons.logout),
              title: Text(languageProvider.translate('logout')),
              onTap: _logout,
            ),
          ],
        ),
      ),
      extendBody: true,
      body: currentBody,
      bottomNavigationBar: Stack(
        clipBehavior: Clip.none,
        alignment: Alignment.topCenter,
        children: [
          Container(
            margin: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: themeProvider.primaryColor,
              borderRadius: BorderRadius.circular(40),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.1),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(40),
              child: Theme(
                data: Theme.of(context).copyWith(
                  canvasColor: Colors.transparent,
                  bottomNavigationBarTheme: BottomNavigationBarThemeData(
                    backgroundColor: Colors.transparent,
                    elevation: 0,
                  ),
                ),
                child: BottomNavigationBar(
                  type: BottomNavigationBarType.fixed,
                  backgroundColor: Colors.transparent,
                  selectedItemColor: Colors.white,
                  unselectedItemColor: Colors.white.withOpacity(0.7),
                  elevation: 0,
                  showSelectedLabels: true,
                  showUnselectedLabels: true,
                  currentIndex: _currentIndex,
                  onTap: (index) {
                    setState(() {
                      _currentIndex = index;
                    });
                  },
                  items: [
                    BottomNavigationBarItem(
                      icon: const Icon(Icons.home),
                      label: languageProvider.translate('home'),
                    ),
                    BottomNavigationBarItem(
                      icon: const Icon(Icons.document_scanner),
                      label: languageProvider.translate('scan'),
                    ),
                    const BottomNavigationBarItem(
                      icon: SizedBox(width: 40),
                      label: '',
                    ),
                    BottomNavigationBarItem(
                      icon: const Icon(Icons.smart_toy),
                      label: languageProvider.translate('ai_chat'),
                    ),
                    BottomNavigationBarItem(
                      icon: const Icon(Icons.psychology),
                      label: 'Life Robot',
                    ),
                  ],
                ),
              ),
            ),
          ),
          Positioned(
            top: -20,
            child: Consumer<MusicProvider>(
              builder: (context, music, child) {
                return GestureDetector(
                  onTap: () {
                    setState(() {
                      _currentIndex = 2; // Index of Music Player
                    });
                  },
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: themeProvider.primaryColor.withOpacity(0.3),
                          blurRadius: 15,
                          spreadRadius: 2,
                        ),
                      ],
                    ),
                    child: Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: themeProvider.primaryColor,
                        shape: BoxShape.circle,
                      ),
                      child: music.isPlaying 
                        ? TweenAnimationBuilder<double>(
                            tween: Tween(begin: 0, end: 1),
                            duration: const Duration(seconds: 2),
                            builder: (context, value, child) {
                              return Transform.rotate(
                                angle: value * 2 * 3.1415,
                                child: const Icon(Icons.music_note, color: Colors.white, size: 35),
                              );
                            },
                            onEnd: () => setState(() {}),
                          )
                        : const Icon(Icons.music_note, color: Colors.white, size: 35),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
