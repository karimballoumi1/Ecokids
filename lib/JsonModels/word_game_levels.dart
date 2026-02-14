class WordGameLevel {
  final String wordFr;
  final String wordEn;
  final String wordAr;
  final int time;
  final String hintFr;
  final String hintEn;
  final String hintAr;

  WordGameLevel({
    required this.wordFr,
    required this.wordEn,
    required this.wordAr,
    required this.time,
    required this.hintFr,
    required this.hintEn,
    required this.hintAr,
  });

  String getWord(String language) {
    switch (language) {
      case 'fr':
        return wordFr;
      case 'en':
        return wordEn;
      case 'ar':
        return wordAr;
      default:
        return wordFr;
    }
  }

  String getHint(String language) {
    switch (language) {
      case 'fr':
        return hintFr;
      case 'en':
        return hintEn;
      case 'ar':
        return hintAr;
      default:
        return hintFr;
    }
  }

  static List<WordGameLevel> getLevels() {
    return [
      // Niveaux 1-5: Facile
      WordGameLevel(
        wordFr: 'CHAT',
        wordEn: 'CAT',
        wordAr: 'قطة',
        time: 45,
        hintFr: 'Animal domestique qui miaule',
        hintEn: 'Domestic animal that meows',
        hintAr: 'حيوان أليف يموء',
      ),
      WordGameLevel(
        wordFr: 'FLEUR',
        wordEn: 'FLOWER',
        wordAr: 'زهرة',
        time: 50,
        hintFr: 'Plante colorée du jardin',
        hintEn: 'Colorful garden plant',
        hintAr: 'نبات ملون في الحديقة',
      ),
      WordGameLevel(
        wordFr: 'SOLEIL',
        wordEn: 'SUN',
        wordAr: 'شمس',
        time: 55,
        hintFr: 'Étoile qui brille le jour',
        hintEn: 'Star that shines during the day',
        hintAr: 'نجم يضيء في النهار',
      ),
      WordGameLevel(
        wordFr: 'MAISON',
        wordEn: 'HOUSE',
        wordAr: 'منزل',
        time: 55,
        hintFr: 'Endroit où on habite',
        hintEn: 'Place where we live',
        hintAr: 'مكان نعيش فيه',
      ),
      WordGameLevel(
        wordFr: 'ARBRE',
        wordEn: 'TREE',
        wordAr: 'شجرة',
        time: 50,
        hintFr: 'Plante avec des branches',
        hintEn: 'Plant with branches',
        hintAr: 'نبات له فروع',
      ),

      // Niveaux 6-10: Facile-Moyen
      WordGameLevel(
        wordFr: 'JARDIN',
        wordEn: 'GARDEN',
        wordAr: 'حديقة',
        time: 60,
        hintFr: 'Espace vert avec des plantes',
        hintEn: 'Green space with plants',
        hintAr: 'مساحة خضراء بها نباتات',
      ),
      WordGameLevel(
        wordFr: 'NATURE',
        wordEn: 'NATURE',
        wordAr: 'طبيعة',
        time: 60,
        hintFr: 'Environnement naturel',
        hintEn: 'Natural environment',
        hintAr: 'البيئة الطبيعية',
      ),
      WordGameLevel(
        wordFr: 'RIVIERE',
        wordEn: 'RIVER',
        wordAr: 'نهر',
        time: 65,
        hintFr: 'Cours d\'eau naturel',
        hintEn: 'Natural watercourse',
        hintAr: 'مجرى مائي طبيعي',
      ),
      WordGameLevel(
        wordFr: 'MONTAGNE',
        wordEn: 'MOUNTAIN',
        wordAr: 'جبل',
        time: 70,
        hintFr: 'Relief élevé',
        hintEn: 'High elevation',
        hintAr: 'ارتفاع عالي',
      ),
      WordGameLevel(
        wordFr: 'PAPILLON',
        wordEn: 'BUTTERFLY',
        wordAr: 'فراشة',
        time: 70,
        hintFr: 'Insecte avec des ailes colorées',
        hintEn: 'Insect with colorful wings',
        hintAr: 'حشرة بأجنحة ملونة',
      ),

      // Niveaux 11-15: Moyen
      WordGameLevel(
        wordFr: 'FORET',
        wordEn: 'FOREST',
        wordAr: 'غابة',
        time: 55,
        hintFr: 'Grande étendue d\'arbres',
        hintEn: 'Large area of trees',
        hintAr: 'مساحة كبيرة من الأشجار',
      ),
      WordGameLevel(
        wordFr: 'OCEAN',
        wordEn: 'OCEAN',
        wordAr: 'محيط',
        time: 55,
        hintFr: 'Grande étendue d\'eau salée',
        hintEn: 'Large body of salt water',
        hintAr: 'مساحة كبيرة من الماء المالح',
      ),
      WordGameLevel(
        wordFr: 'NUAGE',
        wordEn: 'CLOUD',
        wordAr: 'سحابة',
        time: 55,
        hintFr: 'Masse blanche dans le ciel',
        hintEn: 'White mass in the sky',
        hintAr: 'كتلة بيضاء في السماء',
      ),
      WordGameLevel(
        wordFr: 'ETOILE',
        wordEn: 'STAR',
        wordAr: 'نجمة',
        time: 60,
        hintFr: 'Point lumineux dans le ciel',
        hintEn: 'Bright point in the sky',
        hintAr: 'نقطة مضيئة في السماء',
      ),
      WordGameLevel(
        wordFr: 'PLANETE',
        wordEn: 'PLANET',
        wordAr: 'كوكب',
        time: 65,
        hintFr: 'Corps céleste comme la Terre',
        hintEn: 'Celestial body like Earth',
        hintAr: 'جسم سماوي مثل الأرض',
      ),

      // Niveaux 16-20: Moyen-Difficile
      WordGameLevel(
        wordFr: 'ELEPHANT',
        wordEn: 'ELEPHANT',
        wordAr: 'فيل',
        time: 75,
        hintFr: 'Grand mammifère avec une trompe',
        hintEn: 'Large mammal with a trunk',
        hintAr: 'ثدي كبير له خرطوم',
      ),
      WordGameLevel(
        wordFr: 'CROCODILE',
        wordEn: 'CROCODILE',
        wordAr: 'تمساح',
        time: 80,
        hintFr: 'Reptile des rivières',
        hintEn: 'River reptile',
        hintAr: 'زاحف النهر',
      ),
      WordGameLevel(
        wordFr: 'TOURNESOL',
        wordEn: 'SUNFLOWER',
        wordAr: 'دوار الشمس',
        time: 80,
        hintFr: 'Fleur jaune qui suit le soleil',
        hintEn: 'Yellow flower that follows the sun',
        hintAr: 'زهرة صفراء تتبع الشمس',
      ),
      WordGameLevel(
        wordFr: 'CASCADE',
        wordEn: 'WATERFALL',
        wordAr: 'شلال',
        time: 70,
        hintFr: 'Chute d\'eau',
        hintEn: 'Water falling from height',
        hintAr: 'سقوط الماء من ارتفاع',
      ),
      WordGameLevel(
        wordFr: 'VOLCAN',
        wordEn: 'VOLCANO',
        wordAr: 'بركان',
        time: 65,
        hintFr: 'Montagne qui crache du feu',
        hintEn: 'Mountain that spits fire',
        hintAr: 'جبل يقذف النار',
      ),

      // Niveaux 21-25: Difficile
      WordGameLevel(
        wordFr: 'ORCHIDEE',
        wordEn: 'ORCHID',
        wordAr: 'أوركيد',
        time: 75,
        hintFr: 'Fleur tropicale élégante',
        hintEn: 'Elegant tropical flower',
        hintAr: 'زهرة استوائية أنيقة',
      ),
      WordGameLevel(
        wordFr: 'PAPYRUS',
        wordEn: 'PAPYRUS',
        wordAr: 'بردي',
        time: 70,
        hintFr: 'Plante des bords du Nil',
        hintEn: 'Plant from the Nile banks',
        hintAr: 'نبات من ضفاف النيل',
      ),
      WordGameLevel(
        wordFr: 'SEQUOIA',
        wordEn: 'SEQUOIA',
        wordAr: 'سيكويا',
        time: 70,
        hintFr: 'Arbre géant de Californie',
        hintEn: 'Giant tree from California',
        hintAr: 'شجرة عملاقة من كاليفورنيا',
      ),
      WordGameLevel(
        wordFr: 'COLIBRI',
        wordEn: 'HUMMINGBIRD',
        wordAr: 'طائر طنان',
        time: 70,
        hintFr: 'Petit oiseau qui vole sur place',
        hintEn: 'Small bird that hovers',
        hintAr: 'طائر صغير يحوم في مكانه',
      ),
      WordGameLevel(
        wordFr: 'LIBELLULE',
        wordEn: 'DRAGONFLY',
        wordAr: 'يعسوب',
        time: 80,
        hintFr: 'Insecte volant près de l\'eau',
        hintEn: 'Flying insect near water',
        hintAr: 'حشرة طائرة بالقرب من الماء',
      ),

      // Niveaux 26-30: Très Difficile
      WordGameLevel(
        wordFr: 'CHRYSANTHEME',
        wordEn: 'CHRYSANTHEMUM',
        wordAr: 'أقحوان',
        time: 90,
        hintFr: 'Fleur d\'automne',
        hintEn: 'Autumn flower',
        hintAr: 'زهرة الخريف',
      ),
      WordGameLevel(
        wordFr: 'RHINOCEROS',
        wordEn: 'RHINOCEROS',
        wordAr: 'وحيد القرن',
        time: 85,
        hintFr: 'Mammifère avec une corne',
        hintEn: 'Mammal with a horn',
        hintAr: 'ثدي له قرن',
      ),
      WordGameLevel(
        wordFr: 'HIPPOPOTAME',
        wordEn: 'HIPPOPOTAMUS',
        wordAr: 'فرس النهر',
        time: 90,
        hintFr: 'Gros mammifère des rivières',
        hintEn: 'Large river mammal',
        hintAr: 'ثدي كبير في الأنهار',
      ),
      WordGameLevel(
        wordFr: 'TOURTERELLE',
        wordEn: 'TURTLEDOVE',
        wordAr: 'يمامة',
        time: 90,
        hintFr: 'Oiseau symbole de paix',
        hintEn: 'Bird symbol of peace',
        hintAr: 'طائر رمز السلام',
      ),
      WordGameLevel(
        wordFr: 'BOUGAINVILLIER',
        wordEn: 'BOUGAINVILLEA',
        wordAr: 'جهنمية',
        time: 95,
        hintFr: 'Plante grimpante colorée',
        hintEn: 'Colorful climbing plant',
        hintAr: 'نبات متسلق ملون',
      ),
    ];
  }
}
