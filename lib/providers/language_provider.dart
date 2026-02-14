import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LanguageProvider extends ChangeNotifier {
  String _currentLanguage = 'ar'; // Par défaut: arabe

  String get currentLanguage => _currentLanguage;

  LanguageProvider() {
    _loadLanguage();
  }

  Future<void> _loadLanguage() async {
    final prefs = await SharedPreferences.getInstance();
    _currentLanguage = prefs.getString('language') ?? 'ar';
    notifyListeners();
  }

  Future<void> setLanguage(String language) async {
    _currentLanguage = language;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('language', language);
    notifyListeners();
  }

  // Méthode pour obtenir les traductions
  String translate(String key) {
    return _translations[_currentLanguage]?[key] ?? key;
  }

  // Base de données de traductions
  static const Map<String, Map<String, String>> _translations = {
    'ar': {
      // Navigation
      'home': 'الرئيسية',
      'scan': 'الفحص',
      'ai_chat': 'الدردشة الذكية',
      'shorts': 'فيديوهات',
      'menu': 'القائمة',
      'profile': 'الملف الشخصي',
      'logout': 'تسجيل الخروج',
      'notes': 'الملاحظات',
      
      // Scan
      'camera': 'الكاميرا',
      'gallery': 'المعرض',
      'no_image': 'لا توجد صورة',
      'results_here': 'ستظهر النتائج هنا',
      'analyzing': 'جاري التحليل...',
      'scan_result': 'نتيجة الفحص',
      'detected_class': 'الفئة المكتشفة',
      'confidence_level': 'مستوى الثقة',
      'high_confidence': 'ثقة عالية',
      'medium_confidence': 'ثقة متوسطة',
      'low_confidence': 'ثقة منخفضة',
      'ai_advice': 'نصائح الذكاء الاصطناعي',
      'generating_advice': 'جاري إنشاء النصائح بالذكاء الاصطناعي...',
      'error': 'خطأ',
      'advice_error': 'تعذر الحصول على نصائح الذكاء الاصطناعي',
      
      // Tree Health Analysis
      'tree_health_analysis': 'تحليل صحة الشجرة',
      'scan_tab_description': 'تقوم هذه الواجهة بتحليل حالة الشجرة انطلاقاً من صورة تم مسحها.',
      'scan_tab_role': 'الدور: كشف حالة كرمة العنب وتوليد نصائح مخصصة للعناية.',
      'tree_type': 'نوع الشجرة',
      'health_score': 'مؤشر الصحة',
      'health_status': 'حالة الصحة',
      'detected_issues': 'المشاكل المكتشفة',
      'care_advice': 'نصائح الرعاية',
      'analysis_time': 'وقت التحليل',
      'select_image_to_analyze': 'اختر صورة لتحليلها',
      'error_analyzing_tree': 'خطأ في تحليل الشجرة',
      
      // Settings
      'language': 'اللغة',
      'choose_language': 'اختر اللغة',
      'theme_color': 'لون التطبيق',
      'choose_color': 'اختر لوناً',
      'popular_colors': 'ألوان شائعة',
      'cancel': 'إلغاء',
      'apply': 'تطبيق',
      
      // Languages
      'arabic': 'العربية',
      'french': 'الفرنسية',
      'english': 'الإنجليزية',
      
      // Puzzle Game
      'level': 'المستوى',
      'moves': 'الحركات',
      'time': 'الوقت',
      'congratulations': 'تهانينا',
      'puzzle_completed': 'لقد أكملت اللغز!',
      'back': 'رجوع',
      'next_level': 'المستوى التالي',
      'retry': 'إعادة المحاولة',
      'time_expired': 'انتهى الوقت',
      'time_expired_message': 'انتهى الوقت! حاول مرة أخرى.',
      'show_numbers': 'إظهار الأرقام',
      'hide_numbers': 'إخفاء الأرقام',
      'puzzle_instruction': 'حرك البلاطات لإعادة تكوين صورة الطبيعة',
      'puzzle_games_title': 'ألعاب الألغاز الطبيعية',
      'puzzle_games_subtitle': 'حل الألغاز المستوحاة من الطبيعة',
      
      // Level Titles
      'level1_title': 'فراشة ملونة',
      'level2_title': 'غابة غامضة',
      'level3_title': 'جبل مهيب',
      'level4_title': 'محيط فيروزي',
      'level5_title': 'شاطئ استوائي',
      'level6_title': 'غروب الشمس',
      'level7_title': 'غابة مورقة',
      'level8_title': 'الشفق القطبي',
      'level9_title': 'الشعاب المرجانية',
      'level10_title': 'شلال مهيب',
      
      // Difficulty Levels
      'very_easy': 'سهل جداً',
      'easy': 'سهل',
      'medium': 'متوسط',
      'hard': 'صعب',
      'very_hard': 'صعب جداً',
      'expert': 'خبير',
      
      // Find Word Game
      'find_word_game': 'ابحث عن الكلمة',
      'word_games': 'ألعاب الكلمات',
      'test_vocabulary': 'اختبر مفرداتك وسرعتك',
      'score': 'النقاط',
      'letters': 'الحروف',
      'start': 'ابدأ',
      'clear': 'مسح',
      'hint': 'تلميح',
      'hint_penalty': 'تلميح (-10ث)',
      'select_letters': 'اختر الحروف',
      'find_hidden_word': 'ابحث عن الكلمة المخفية!',
      'time_seconds': 'ث',
      'level_completed': 'المستوى مكتمل!',
      'word_found': 'الكلمة الموجودة',
      'points_earned': 'النقاط المكتسبة',
      'time_remaining': 'الوقت المتبقي',
      'total_score': 'مجموع النقاط',
      'time_up': 'انتهى الوقت!',
      'word_was': 'الكلمة كانت',
      'current_score': 'النقاط الحالية',
      'quit': 'خروج',
      'game_completed': 'اللعبة مكتملة!',
      'all_levels_completed': 'لقد أكملت جميع المستويات!',
      'final_score': 'النقاط النهائية',
      'restart': 'إعادة البدء',
      'incorrect_word': 'كلمة خاطئة! حاول مرة أخرى.',
      'select_letters_order': 'اختر الحروف بالترتيب الصحيح لتشكيل الكلمة',
      'new': 'جديد',
      'levels_count': 'مستوى',
      
      // Picture Matching Game
      'picture_matching_game': 'ابحث عن نفس الصورة',
      'picture_matching_games': 'ألعاب مطابقة الصور',
      'find_matching_pairs': 'ابحث عن الأزواج المتطابقة',
      'theme': 'الموضوع',
      'pairs_found': 'الأزواج التي تم العثور عليها',
      'pause': 'إيقاف مؤقت',
      'find_all_matching_pairs': 'ابحث عن جميع الأزواج المتطابقة',
      'puzzle_games': 'ألعاب الألغاز',
      'your_progress': 'تقدمك',
      
      // Quiz Game
      'quiz_game': 'لعبة الأسئلة',
      'quiz_completed': 'اكتمل الاختبار',
      'your_score': 'نتيجتك',
      'correct_answers': 'الإجابات الصحيحة',
      'play_again': 'العب مرة أخرى',
      'question': 'سؤال',
      'animals': 'حيوانات',
      'nature': 'طبيعة',
      'science': 'علوم',
      'play_and_learn': 'العب وتعلم',
      
      // Recycling Game
      'recycling_game': 'لعبة إعادة التدوير',
      'learn_recycling': 'تعلم إعادة التدوير',
      'lives': 'الأرواح',
      'combo': 'متتالية',
      'paused': 'متوقف مؤقتاً',
      'resume': 'استئناف',
      'back_to_levels': 'العودة للمستويات',
      'time_limit': 'الحد الزمني',
      'target_score': 'الهدف',
      'speed': 'السرعة',
      'max_combo': 'أعلى متتالية',
      
      // Flappy Bird Game
      'flappy_bird_game': 'لعبة الطائر المحلق',
      'flappy_bird_subtitle': 'انقر للطيران عبر 10 مستويات!',
      
      // Authentication
      'login': 'تسجيل الدخول',
      'signup': 'إنشاء حساب',
      'username': 'اسم المستخدم',
      'password': 'كلمة المرور',
      'confirm_password': 'تأكيد كلمة المرور',
      'forgot_password': 'نسيت كلمة المرور؟',
      'welcome_back': 'مرحباً بعودتك! يرجى تسجيل الدخول',
      'create_account': 'أنشئ حسابك للبدء',
      'already_have_account': 'لديك حساب بالفعل؟',
      'dont_have_account': 'ليس لديك حساب؟',
      'username_required': 'اسم المستخدم مطلوب',
      'password_required': 'كلمة المرور مطلوبة',
      'passwords_dont_match': 'كلمات المرور غير متطابقة',
      'photo_required': 'الصورة مطلوبة',
      'select_photo': 'اختر صورة',
      'photo_selected': 'تم اختيار الصورة',
      'no_photo_selected': 'لم يتم اختيار صورة',
      'username_exists': 'اسم المستخدم موجود بالفعل',
      'login_error': 'اسم المستخدم أو كلمة المرور غير صحيحة',
      'add_photo': 'أضف صورة',
    },
    'fr': {
      // Navigation
      'home': 'Accueil',
      'scan': 'Scanner',
      'ai_chat': 'Chat IA',
      'shorts': 'Vidéos',
      'menu': 'Menu',
      'profile': 'Profil',
      'logout': 'Déconnexion',
      'notes': 'Notes',
      
      // Scan
      'camera': 'Caméra',
      'gallery': 'Galerie',
      'no_image': 'Aucune image',
      'results_here': 'Les résultats apparaîtront ici',
      'analyzing': 'Analyse en cours...',
      'scan_result': 'Résultat du scan',
      'detected_class': 'Classe détectée',
      'confidence_level': 'Niveau de confiance',
      'high_confidence': 'Haute confiance',
      'medium_confidence': 'Confiance moyenne',
      'low_confidence': 'Faible confiance',
      'ai_advice': 'Conseils IA',
      'generating_advice': 'Génération des conseils IA...',
      'error': 'Erreur',
      'advice_error': 'Impossible d\'obtenir les conseils IA',
      
      // Tree Health Analysis
      'tree_health_analysis': 'Analyse de Santé des Arbres',
      'scan_tab_description': 'Cette interface analyse l\'état de vos arbres à partir d\'une photo scannée.',
      'scan_tab_role': 'Rôle : détecter l\'état de la vigne et générer des conseils personnalisés.',
      'tree_type': 'Type d\'Arbre',
      'health_score': 'Score de Santé',
      'health_status': 'État de Santé',
      'detected_issues': 'Problèmes Détectés',
      'care_advice': 'Conseils d\'Entretien',
      'analysis_time': 'Heure d\'Analyse',
      'select_image_to_analyze': 'Sélectionnez une image à analyser',
      'error_analyzing_tree': 'Erreur lors de l\'analyse de l\'arbre',
      
      // Settings
      'language': 'Langue',
      'choose_language': 'Choisir la langue',
      'theme_color': 'Couleur du thème',
      'choose_color': 'Choisir une couleur',
      'popular_colors': 'Couleurs populaires',
      'cancel': 'Annuler',
      'apply': 'Appliquer',
      
      // Languages
      'arabic': 'Arabe',
      'french': 'Français',
      'english': 'Anglais',
      
      // Puzzle Game
      'level': 'Niveau',
      'moves': 'Mouvements',
      'time': 'Temps',
      'congratulations': 'Félicitations',
      'puzzle_completed': 'Vous avez terminé le puzzle!',
      'back': 'Retour',
      'next_level': 'Niveau suivant',
      'retry': 'Réessayer',
      'time_expired': 'Temps écoulé',
      'time_expired_message': 'Le temps est écoulé! Réessayez.',
      'show_numbers': 'Afficher les numéros',
      'hide_numbers': 'Masquer les numéros',
      'puzzle_instruction': 'Déplacez les tuiles pour reconstituer l\'image de nature',
      'puzzle_games_title': 'Jeux de Puzzle Nature',
      'puzzle_games_subtitle': 'Résolvez des puzzles inspirés de la nature',
      
      // Level Titles
      'level1_title': 'Papillon Coloré',
      'level2_title': 'Forêt Mystique',
      'level3_title': 'Montagne Majestueuse',
      'level4_title': 'Océan Turquoise',
      'level5_title': 'Plage Tropicale',
      'level6_title': 'Coucher de Soleil',
      'level7_title': 'Jungle Luxuriante',
      'level8_title': 'Aurores Boréales',
      'level9_title': 'Récif Corallien',
      'level10_title': 'Cascade Majestueuse',
      
      // Difficulty Levels
      'very_easy': 'Très Facile',
      'easy': 'Facile',
      'medium': 'Moyen',
      'hard': 'Difficile',
      'very_hard': 'Très Difficile',
      'expert': 'Expert',
      
      // Find Word Game
      'find_word_game': 'Trouve le Mot',
      'word_games': 'Jeux de Mots',
      'test_vocabulary': 'Testez votre vocabulaire et votre rapidité',
      'score': 'Score',
      'letters': 'Lettres',
      'start': 'Commencer',
      'clear': 'Effacer',
      'hint': 'Indice',
      'hint_penalty': 'Indice (-10s)',
      'select_letters': 'Sélectionnez les lettres',
      'find_hidden_word': 'Trouvez le mot caché!',
      'time_seconds': 's',
      'level_completed': 'Niveau Réussi!',
      'word_found': 'Mot trouvé',
      'points_earned': 'Points gagnés',
      'time_remaining': 'Temps restant',
      'total_score': 'Score total',
      'time_up': 'Temps Écoulé!',
      'word_was': 'Le mot était',
      'current_score': 'Score actuel',
      'quit': 'Quitter',
      'game_completed': 'Jeu Terminé!',
      'all_levels_completed': 'Vous avez terminé tous les niveaux!',
      'final_score': 'Score final',
      'restart': 'Recommencer',
      'incorrect_word': 'Mot incorrect! Réessayez.',
      'select_letters_order': 'Sélectionnez les lettres dans le bon ordre pour former le mot',
      'new': 'Nouveau',
      'levels_count': 'niveaux',
      
      // Picture Matching Game
      'picture_matching_game': 'Trouve la même image',
      'picture_matching_games': 'Jeux de correspondance d\'images',
      'find_matching_pairs': 'Trouvez les paires correspondantes',
      'theme': 'Thème',
      'pairs_found': 'Paires trouvées',
      'pause': 'Pause',
      'find_all_matching_pairs': 'Trouvez toutes les paires correspondantes',
      'puzzle_games': 'Jeux de puzzle',
      'your_progress': 'Votre progression',
      
      // Quiz Game
      'quiz_game': 'Jeu de Quiz',
      'quiz_completed': 'Quiz terminé',
      'your_score': 'Votre score',
      'correct_answers': 'Réponses correctes',
      'play_again': 'Rejouer',
      'question': 'Question',
      'animals': 'Animaux',
      'nature': 'Nature',
      'science': 'Science',
      'play_and_learn': 'Jouer et Apprendre',
      
      // Recycling Game
      'recycling_game': 'Jeu de Recyclage',
      'learn_recycling': 'Apprendre le recyclage',
      'lives': 'Vies',
      'combo': 'Combo',
      'paused': 'En pause',
      'resume': 'Reprendre',
      'back_to_levels': 'Retour aux niveaux',
      'time_limit': 'Temps limite',
      'target_score': 'Score cible',
      'speed': 'Vitesse',
      'max_combo': 'Combo max',
      
      // Flappy Bird Game
      'flappy_bird_game': 'Flappy Bird',
      'flappy_bird_subtitle': 'Tapez pour voler à travers 10 niveaux!',
      
      // Authentication
      'login': 'Connexion',
      'signup': 'S\'inscrire',
      'username': 'Nom d\'utilisateur',
      'password': 'Mot de passe',
      'confirm_password': 'Confirmer le mot de passe',
      'forgot_password': 'Mot de passe oublié ?',
      'welcome_back': 'Bon retour ! Connectez-vous à votre compte',
      'create_account': 'Créez votre compte pour commencer',
      'already_have_account': 'Vous avez déjà un compte ?',
      'dont_have_account': 'Vous n\'avez pas de compte ?',
      'username_required': 'Nom d\'utilisateur requis',
      'password_required': 'Mot de passe requis',
      'passwords_dont_match': 'Les mots de passe ne correspondent pas',
      'photo_required': 'La photo est requise',
      'select_photo': 'Choisir une photo',
      'photo_selected': 'Photo sélectionnée',
      'no_photo_selected': 'Aucune photo sélectionnée',
      'username_exists': 'Le nom d\'utilisateur existe déjà',
      'login_error': 'Nom d\'utilisateur ou mot de passe incorrect',
      'add_photo': 'Ajouter photo',
    },
    'en': {
      // Navigation
      'home': 'Home',
      'scan': 'Scan',
      'ai_chat': 'AI Chat',
      'shorts': 'Shorts',
      'menu': 'Menu',
      'profile': 'Profile',
      'logout': 'Logout',
      'notes': 'Notes',
      
      // Scan
      'camera': 'Camera',
      'gallery': 'Gallery',
      'no_image': 'No image',
      'results_here': 'Results will appear here',
      'analyzing': 'Analyzing...',
      'scan_result': 'Scan Result',
      'detected_class': 'Detected Class',
      'confidence_level': 'Confidence Level',
      'high_confidence': 'High Confidence',
      'medium_confidence': 'Medium Confidence',
      'low_confidence': 'Low Confidence',
      'ai_advice': 'AI Advice',
      'generating_advice': 'Generating AI advice...',
      'error': 'Error',
      'advice_error': 'Unable to get AI advice',
      
      // Tree Health Analysis
      'tree_health_analysis': 'Tree Health Analysis',
      'scan_tab_description': 'This interface analyzes your tree\'s condition from a scanned photo.',
      'scan_tab_role': 'Role: detect the grapevine condition and generate tailored care advice.',
      'tree_type': 'Tree Type',
      'health_score': 'Health Score',
      'health_status': 'Health Status',
      'detected_issues': 'Detected Issues',
      'care_advice': 'Care Advice',
      'analysis_time': 'Analysis Time',
      'select_image_to_analyze': 'Select an image to analyze',
      'error_analyzing_tree': 'Error analyzing tree',
      
      // Settings
      'language': 'Language',
      'choose_language': 'Choose Language',
      'theme_color': 'Theme Color',
      'choose_color': 'Choose a color',
      'popular_colors': 'Popular Colors',
      'cancel': 'Cancel',
      'apply': 'Apply',
      
      // Languages
      'arabic': 'Arabic',
      'french': 'French',
      'english': 'English',
      
      // Puzzle Game
      'level': 'Level',
      'moves': 'Moves',
      'time': 'Time',
      'congratulations': 'Congratulations',
      'puzzle_completed': 'You completed the puzzle!',
      'back': 'Back',
      'next_level': 'Next Level',
      'retry': 'Retry',
      'time_expired': 'Time Expired',
      'time_expired_message': 'Time is up! Try again.',
      'show_numbers': 'Show Numbers',
      'hide_numbers': 'Hide Numbers',
      'puzzle_instruction': 'Move the tiles to reconstruct the nature image',
      'puzzle_games_title': 'Nature Puzzle Games',
      'puzzle_games_subtitle': 'Solve puzzles inspired by nature',
      
      // Level Titles
      'level1_title': 'Colorful Butterfly',
      'level2_title': 'Mystic Forest',
      'level3_title': 'Majestic Mountain',
      'level4_title': 'Turquoise Ocean',
      'level5_title': 'Tropical Beach',
      'level6_title': 'Sunset',
      'level7_title': 'Lush Jungle',
      'level8_title': 'Northern Lights',
      'level9_title': 'Coral Reef',
      'level10_title': 'Majestic Waterfall',
      
      // Difficulty Levels
      'very_easy': 'Very Easy',
      'easy': 'Easy',
      'medium': 'Medium',
      'hard': 'Hard',
      'very_hard': 'Very Hard',
      'expert': 'Expert',
      
      // Find Word Game
      'find_word_game': 'Find the Word',
      'word_games': 'Word Games',
      'test_vocabulary': 'Test your vocabulary and speed',
      'score': 'Score',
      'letters': 'Letters',
      'start': 'Start',
      'clear': 'Clear',
      'hint': 'Hint',
      'hint_penalty': 'Hint (-10s)',
      'select_letters': 'Select letters',
      'find_hidden_word': 'Find the hidden word!',
      'time_seconds': 's',
      'level_completed': 'Level Completed!',
      'word_found': 'Word found',
      'points_earned': 'Points earned',
      'time_remaining': 'Time remaining',
      'total_score': 'Total score',
      'time_up': 'Time Up!',
      'word_was': 'The word was',
      'current_score': 'Current score',
      'quit': 'Quit',
      'game_completed': 'Game Completed!',
      'all_levels_completed': 'You completed all levels!',
      'final_score': 'Final score',
      'restart': 'Restart',
      'incorrect_word': 'Incorrect word! Try again.',
      'select_letters_order': 'Select letters in the correct order to form the word',
      'new': 'New',
      'levels_count': 'levels',
      
      // Picture Matching Game
      'picture_matching_game': 'Find the Same Picture',
      'picture_matching_games': 'Picture Matching Games',
      'find_matching_pairs': 'Find matching pairs',
      'theme': 'Theme',
      'pairs_found': 'Pairs found',
      'pause': 'Pause',
      'find_all_matching_pairs': 'Find all matching pairs',
      'puzzle_games': 'Puzzle games',
      'your_progress': 'Your progress',
      
      // Quiz Game
      'quiz_game': 'Quiz Game',
      'quiz_completed': 'Quiz Completed',
      'your_score': 'Your Score',
      'correct_answers': 'Correct Answers',
      'play_again': 'Play Again',
      'question': 'Question',
      'animals': 'Animals',
      'nature': 'Nature',
      'science': 'Science',
      'play_and_learn': 'Play and Learn',
      
      // Recycling Game
      'recycling_game': 'Recycling Game',
      'learn_recycling': 'Learn recycling',
      'lives': 'Lives',
      'combo': 'Combo',
      'paused': 'Paused',
      'resume': 'Resume',
      'back_to_levels': 'Back to Levels',
      'time_limit': 'Time Limit',
      'target_score': 'Target Score',
      'speed': 'Speed',
      'max_combo': 'Max Combo',
      
      // Flappy Bird Game
      'flappy_bird_game': 'Flappy Bird',
      'flappy_bird_subtitle': 'Tap to fly through 10 levels!',
      
      // Authentication
      'login': 'Login',
      'signup': 'Sign Up',
      'username': 'Username',
      'password': 'Password',
      'confirm_password': 'Confirm Password',
      'forgot_password': 'Forgot Password?',
      'welcome_back': 'Welcome Back! Please login to your account',
      'create_account': 'Create your account to get started',
      'already_have_account': 'Already have an account?',
      'dont_have_account': 'Don\'t have an account?',
      'username_required': 'Username is required',
      'password_required': 'Password is required',
      'passwords_dont_match': 'Passwords don\'t match',
      'photo_required': 'Photo is required',
      'select_photo': 'Select Photo',
      'photo_selected': 'Photo Selected',
      'no_photo_selected': 'No photo selected',
      'username_exists': 'Username already exists',
      'login_error': 'Username or password is incorrect',
      'add_photo': 'Add Photo',
    },
  };
}

