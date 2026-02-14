class QuizQuestion {
  final int id;
  final String category;
  final Map<String, String> question;
  final Map<String, List<String>> options;
  final int correctAnswerIndex;
  final String difficulty;

  QuizQuestion({
    required this.id,
    required this.category,
    required this.question,
    required this.options,
    required this.correctAnswerIndex,
    required this.difficulty,
  });

  static List<QuizQuestion> getQuestions() {
    return [
      // Questions sur les Animaux (1-10)
      QuizQuestion(
        id: 1,
        category: 'animals',
        question: {
          'ar': 'ما هو أكبر حيوان في العالم؟',
          'fr': 'Quel est le plus grand animal du monde ?',
          'en': 'What is the largest animal in the world?',
        },
        options: {
          'ar': ['الفيل', 'الحوت الأزرق', 'الزرافة', 'القرش'],
          'fr': ['Éléphant', 'Baleine bleue', 'Girafe', 'Requin'],
          'en': ['Elephant', 'Blue Whale', 'Giraffe', 'Shark'],
        },
        correctAnswerIndex: 1,
        difficulty: 'easy',
      ),
      QuizQuestion(
        id: 2,
        category: 'animals',
        question: {
          'ar': 'كم عدد أرجل العنكبوت؟',
          'fr': 'Combien de pattes a une araignée ?',
          'en': 'How many legs does a spider have?',
        },
        options: {
          'ar': ['6', '8', '10', '12'],
          'fr': ['6', '8', '10', '12'],
          'en': ['6', '8', '10', '12'],
        },
        correctAnswerIndex: 1,
        difficulty: 'easy',
      ),
      QuizQuestion(
        id: 3,
        category: 'animals',
        question: {
          'ar': 'ما هو أسرع حيوان بري؟',
          'fr': 'Quel est l\'animal terrestre le plus rapide ?',
          'en': 'What is the fastest land animal?',
        },
        options: {
          'ar': ['الأسد', 'الفهد', 'النمر', 'الذئب'],
          'fr': ['Lion', 'Guépard', 'Tigre', 'Loup'],
          'en': ['Lion', 'Cheetah', 'Tiger', 'Wolf'],
        },
        correctAnswerIndex: 1,
        difficulty: 'easy',
      ),
      QuizQuestion(
        id: 4,
        category: 'animals',
        question: {
          'ar': 'أي حيوان يعيش في القطب الشمالي؟',
          'fr': 'Quel animal vit au pôle Nord ?',
          'en': 'Which animal lives at the North Pole?',
        },
        options: {
          'ar': ['البطريق', 'الدب القطبي', 'الكنغر', 'الباندا'],
          'fr': ['Pingouin', 'Ours polaire', 'Kangourou', 'Panda'],
          'en': ['Penguin', 'Polar Bear', 'Kangaroo', 'Panda'],
        },
        correctAnswerIndex: 1,
        difficulty: 'easy',
      ),
      QuizQuestion(
        id: 5,
        category: 'animals',
        question: {
          'ar': 'ما هو الحيوان الذي يمكنه النوم واقفاً؟',
          'fr': 'Quel animal peut dormir debout ?',
          'en': 'Which animal can sleep standing up?',
        },
        options: {
          'ar': ['القط', 'الحصان', 'الكلب', 'الأرنب'],
          'fr': ['Chat', 'Cheval', 'Chien', 'Lapin'],
          'en': ['Cat', 'Horse', 'Dog', 'Rabbit'],
        },
        correctAnswerIndex: 1,
        difficulty: 'medium',
      ),
      QuizQuestion(
        id: 6,
        category: 'animals',
        question: {
          'ar': 'كم عدد قلوب الأخطبوط؟',
          'fr': 'Combien de cœurs a une pieuvre ?',
          'en': 'How many hearts does an octopus have?',
        },
        options: {
          'ar': ['1', '2', '3', '4'],
          'fr': ['1', '2', '3', '4'],
          'en': ['1', '2', '3', '4'],
        },
        correctAnswerIndex: 2,
        difficulty: 'medium',
      ),
      QuizQuestion(
        id: 7,
        category: 'animals',
        question: {
          'ar': 'ما هو الحيوان الذي لا يشرب الماء أبداً؟',
          'fr': 'Quel animal ne boit jamais d\'eau ?',
          'en': 'Which animal never drinks water?',
        },
        options: {
          'ar': ['الجمل', 'الكنغر الجرذ', 'الفيل', 'الزرافة'],
          'fr': ['Chameau', 'Rat-kangourou', 'Éléphant', 'Girafe'],
          'en': ['Camel', 'Kangaroo Rat', 'Elephant', 'Giraffe'],
        },
        correctAnswerIndex: 1,
        difficulty: 'hard',
      ),
      QuizQuestion(
        id: 8,
        category: 'animals',
        question: {
          'ar': 'أي حيوان له أطول عمر؟',
          'fr': 'Quel animal a la plus longue durée de vie ?',
          'en': 'Which animal has the longest lifespan?',
        },
        options: {
          'ar': ['الفيل', 'السلحفاة', 'الحوت', 'الببغاء'],
          'fr': ['Éléphant', 'Tortue', 'Baleine', 'Perroquet'],
          'en': ['Elephant', 'Tortoise', 'Whale', 'Parrot'],
        },
        correctAnswerIndex: 1,
        difficulty: 'medium',
      ),
      QuizQuestion(
        id: 9,
        category: 'animals',
        question: {
          'ar': 'ما هو الحيوان الذي ينام بعين واحدة مفتوحة؟',
          'fr': 'Quel animal dort avec un œil ouvert ?',
          'en': 'Which animal sleeps with one eye open?',
        },
        options: {
          'ar': ['السمك', 'الدولفين', 'الطائر', 'القط'],
          'fr': ['Poisson', 'Dauphin', 'Oiseau', 'Chat'],
          'en': ['Fish', 'Dolphin', 'Bird', 'Cat'],
        },
        correctAnswerIndex: 1,
        difficulty: 'hard',
      ),
      QuizQuestion(
        id: 10,
        category: 'animals',
        question: {
          'ar': 'كم عدد أسنان القط البالغ؟',
          'fr': 'Combien de dents a un chat adulte ?',
          'en': 'How many teeth does an adult cat have?',
        },
        options: {
          'ar': ['20', '30', '40', '50'],
          'fr': ['20', '30', '40', '50'],
          'en': ['20', '30', '40', '50'],
        },
        correctAnswerIndex: 1,
        difficulty: 'hard',
      ),

      // Questions sur la Nature (11-20)
      QuizQuestion(
        id: 11,
        category: 'nature',
        question: {
          'ar': 'ما هي أطول شجرة في العالم؟',
          'fr': 'Quel est l\'arbre le plus grand du monde ?',
          'en': 'What is the tallest tree in the world?',
        },
        options: {
          'ar': ['البلوط', 'السكويا', 'الصنوبر', 'النخيل'],
          'fr': ['Chêne', 'Séquoia', 'Pin', 'Palmier'],
          'en': ['Oak', 'Sequoia', 'Pine', 'Palm'],
        },
        correctAnswerIndex: 1,
        difficulty: 'medium',
      ),
      QuizQuestion(
        id: 12,
        category: 'nature',
        question: {
          'ar': 'كم عدد ألوان قوس قزح؟',
          'fr': 'Combien de couleurs y a-t-il dans un arc-en-ciel ?',
          'en': 'How many colors are in a rainbow?',
        },
        options: {
          'ar': ['5', '6', '7', '8'],
          'fr': ['5', '6', '7', '8'],
          'en': ['5', '6', '7', '8'],
        },
        correctAnswerIndex: 2,
        difficulty: 'easy',
      ),
      QuizQuestion(
        id: 13,
        category: 'nature',
        question: {
          'ar': 'ما هو أكبر محيط في العالم؟',
          'fr': 'Quel est le plus grand océan du monde ?',
          'en': 'What is the largest ocean in the world?',
        },
        options: {
          'ar': ['الأطلسي', 'الهادئ', 'الهندي', 'المتجمد الشمالي'],
          'fr': ['Atlantique', 'Pacifique', 'Indien', 'Arctique'],
          'en': ['Atlantic', 'Pacific', 'Indian', 'Arctic'],
        },
        correctAnswerIndex: 1,
        difficulty: 'easy',
      ),
      QuizQuestion(
        id: 14,
        category: 'nature',
        question: {
          'ar': 'ما هي أصغر قارة في العالم؟',
          'fr': 'Quel est le plus petit continent du monde ?',
          'en': 'What is the smallest continent in the world?',
        },
        options: {
          'ar': ['أوروبا', 'أستراليا', 'أنتاركتيكا', 'أمريكا الجنوبية'],
          'fr': ['Europe', 'Australie', 'Antarctique', 'Amérique du Sud'],
          'en': ['Europe', 'Australia', 'Antarctica', 'South America'],
        },
        correctAnswerIndex: 1,
        difficulty: 'easy',
      ),
      QuizQuestion(
        id: 15,
        category: 'nature',
        question: {
          'ar': 'ما هو أعلى جبل في العالم؟',
          'fr': 'Quelle est la plus haute montagne du monde ?',
          'en': 'What is the highest mountain in the world?',
        },
        options: {
          'ar': ['كليمنجارو', 'إيفرست', 'ماكينلي', 'مونت بلانك'],
          'fr': ['Kilimandjaro', 'Everest', 'McKinley', 'Mont Blanc'],
          'en': ['Kilimanjaro', 'Everest', 'McKinley', 'Mont Blanc'],
        },
        correctAnswerIndex: 1,
        difficulty: 'easy',
      ),
      QuizQuestion(
        id: 16,
        category: 'nature',
        question: {
          'ar': 'كم عدد الكواكب في النظام الشمسي؟',
          'fr': 'Combien de planètes y a-t-il dans le système solaire ?',
          'en': 'How many planets are in the solar system?',
        },
        options: {
          'ar': ['7', '8', '9', '10'],
          'fr': ['7', '8', '9', '10'],
          'en': ['7', '8', '9', '10'],
        },
        correctAnswerIndex: 1,
        difficulty: 'easy',
      ),
      QuizQuestion(
        id: 17,
        category: 'nature',
        question: {
          'ar': 'ما هي أكبر صحراء في العالم؟',
          'fr': 'Quel est le plus grand désert du monde ?',
          'en': 'What is the largest desert in the world?',
        },
        options: {
          'ar': ['الصحراء الكبرى', 'صحراء أنتاركتيكا', 'صحراء جوبي', 'الصحراء العربية'],
          'fr': ['Sahara', 'Antarctique', 'Gobi', 'Désert d\'Arabie'],
          'en': ['Sahara', 'Antarctic', 'Gobi', 'Arabian Desert'],
        },
        correctAnswerIndex: 1,
        difficulty: 'medium',
      ),
      QuizQuestion(
        id: 18,
        category: 'nature',
        question: {
          'ar': 'ما هو أطول نهر في العالم؟',
          'fr': 'Quel est le plus long fleuve du monde ?',
          'en': 'What is the longest river in the world?',
        },
        options: {
          'ar': ['النيل', 'الأمازون', 'اليانغتسي', 'المسيسيبي'],
          'fr': ['Nil', 'Amazone', 'Yangtsé', 'Mississippi'],
          'en': ['Nile', 'Amazon', 'Yangtze', 'Mississippi'],
        },
        correctAnswerIndex: 0,
        difficulty: 'medium',
      ),
      QuizQuestion(
        id: 19,
        category: 'nature',
        question: {
          'ar': 'ما هي أكبر غابة استوائية في العالم؟',
          'fr': 'Quelle est la plus grande forêt tropicale du monde ?',
          'en': 'What is the largest rainforest in the world?',
        },
        options: {
          'ar': ['غابة الكونغو', 'غابة الأمازون', 'غابة بورنيو', 'غابة الهند'],
          'fr': ['Forêt du Congo', 'Forêt amazonienne', 'Forêt de Bornéo', 'Forêt indienne'],
          'en': ['Congo Forest', 'Amazon Rainforest', 'Borneo Forest', 'Indian Forest'],
        },
        correctAnswerIndex: 1,
        difficulty: 'medium',
      ),
      QuizQuestion(
        id: 20,
        category: 'nature',
        question: {
          'ar': 'ما هو الكوكب الأقرب إلى الشمس؟',
          'fr': 'Quelle est la planète la plus proche du Soleil ?',
          'en': 'Which planet is closest to the Sun?',
        },
        options: {
          'ar': ['الزهرة', 'عطارد', 'المريخ', 'الأرض'],
          'fr': ['Vénus', 'Mercure', 'Mars', 'Terre'],
          'en': ['Venus', 'Mercury', 'Mars', 'Earth'],
        },
        correctAnswerIndex: 1,
        difficulty: 'easy',
      ),

      // Questions sur la Science (21-30)
      QuizQuestion(
        id: 21,
        category: 'science',
        question: {
          'ar': 'كم عدد عظام جسم الإنسان البالغ؟',
          'fr': 'Combien d\'os y a-t-il dans le corps humain adulte ?',
          'en': 'How many bones are in the adult human body?',
        },
        options: {
          'ar': ['186', '206', '226', '246'],
          'fr': ['186', '206', '226', '246'],
          'en': ['186', '206', '226', '246'],
        },
        correctAnswerIndex: 1,
        difficulty: 'medium',
      ),
      QuizQuestion(
        id: 22,
        category: 'science',
        question: {
          'ar': 'ما هو الغاز الذي نتنفسه؟',
          'fr': 'Quel gaz respirons-nous ?',
          'en': 'What gas do we breathe?',
        },
        options: {
          'ar': ['ثاني أكسيد الكربون', 'الأكسجين', 'النيتروجين', 'الهيدروجين'],
          'fr': ['Dioxyde de carbone', 'Oxygène', 'Azote', 'Hydrogène'],
          'en': ['Carbon Dioxide', 'Oxygen', 'Nitrogen', 'Hydrogen'],
        },
        correctAnswerIndex: 1,
        difficulty: 'easy',
      ),
      QuizQuestion(
        id: 23,
        category: 'science',
        question: {
          'ar': 'كم عدد أسنان الإنسان البالغ؟',
          'fr': 'Combien de dents a un adulte ?',
          'en': 'How many teeth does an adult have?',
        },
        options: {
          'ar': ['28', '30', '32', '34'],
          'fr': ['28', '30', '32', '34'],
          'en': ['28', '30', '32', '34'],
        },
        correctAnswerIndex: 2,
        difficulty: 'easy',
      ),
      QuizQuestion(
        id: 24,
        category: 'science',
        question: {
          'ar': 'ما هو أكبر عضو في جسم الإنسان؟',
          'fr': 'Quel est le plus grand organe du corps humain ?',
          'en': 'What is the largest organ in the human body?',
        },
        options: {
          'ar': ['القلب', 'الجلد', 'الكبد', 'الرئة'],
          'fr': ['Cœur', 'Peau', 'Foie', 'Poumon'],
          'en': ['Heart', 'Skin', 'Liver', 'Lung'],
        },
        correctAnswerIndex: 1,
        difficulty: 'medium',
      ),
      QuizQuestion(
        id: 25,
        category: 'science',
        question: {
          'ar': 'ما هي سرعة الضوء؟',
          'fr': 'Quelle est la vitesse de la lumière ?',
          'en': 'What is the speed of light?',
        },
        options: {
          'ar': ['200,000 كم/ث', '300,000 كم/ث', '400,000 كم/ث', '500,000 كم/ث'],
          'fr': ['200 000 km/s', '300 000 km/s', '400 000 km/s', '500 000 km/s'],
          'en': ['200,000 km/s', '300,000 km/s', '400,000 km/s', '500,000 km/s'],
        },
        correctAnswerIndex: 1,
        difficulty: 'hard',
      ),
      QuizQuestion(
        id: 26,
        category: 'science',
        question: {
          'ar': 'ما هو الرمز الكيميائي للماء؟',
          'fr': 'Quel est le symbole chimique de l\'eau ?',
          'en': 'What is the chemical symbol for water?',
        },
        options: {
          'ar': ['H2O', 'CO2', 'O2', 'H2'],
          'fr': ['H2O', 'CO2', 'O2', 'H2'],
          'en': ['H2O', 'CO2', 'O2', 'H2'],
        },
        correctAnswerIndex: 0,
        difficulty: 'easy',
      ),
      QuizQuestion(
        id: 27,
        category: 'science',
        question: {
          'ar': 'كم عدد الكروموسومات في الخلية البشرية؟',
          'fr': 'Combien de chromosomes y a-t-il dans une cellule humaine ?',
          'en': 'How many chromosomes are in a human cell?',
        },
        options: {
          'ar': ['23', '46', '48', '52'],
          'fr': ['23', '46', '48', '52'],
          'en': ['23', '46', '48', '52'],
        },
        correctAnswerIndex: 1,
        difficulty: 'medium',
      ),
      QuizQuestion(
        id: 28,
        category: 'science',
        question: {
          'ar': 'ما هو أصغر جزء في الذرة؟',
          'fr': 'Quelle est la plus petite partie d\'un atome ?',
          'en': 'What is the smallest part of an atom?',
        },
        options: {
          'ar': ['البروتون', 'النيوترون', 'الإلكترون', 'الكوارك'],
          'fr': ['Proton', 'Neutron', 'Électron', 'Quark'],
          'en': ['Proton', 'Neutron', 'Electron', 'Quark'],
        },
        correctAnswerIndex: 3,
        difficulty: 'hard',
      ),
      QuizQuestion(
        id: 29,
        category: 'science',
        question: {
          'ar': 'ما هي درجة غليان الماء؟',
          'fr': 'Quelle est la température d\'ébullition de l\'eau ?',
          'en': 'What is the boiling point of water?',
        },
        options: {
          'ar': ['90°C', '100°C', '110°C', '120°C'],
          'fr': ['90°C', '100°C', '110°C', '120°C'],
          'en': ['90°C', '100°C', '110°C', '120°C'],
        },
        correctAnswerIndex: 1,
        difficulty: 'easy',
      ),
      QuizQuestion(
        id: 30,
        category: 'science',
        question: {
          'ar': 'من اخترع المصباح الكهربائي؟',
          'fr': 'Qui a inventé l\'ampoule électrique ?',
          'en': 'Who invented the light bulb?',
        },
        options: {
          'ar': ['نيكولا تسلا', 'توماس إديسون', 'ألبرت أينشتاين', 'بنجامين فرانكلين'],
          'fr': ['Nikola Tesla', 'Thomas Edison', 'Albert Einstein', 'Benjamin Franklin'],
          'en': ['Nikola Tesla', 'Thomas Edison', 'Albert Einstein', 'Benjamin Franklin'],
        },
        correctAnswerIndex: 1,
        difficulty: 'medium',
      ),
    ];
  }
}
