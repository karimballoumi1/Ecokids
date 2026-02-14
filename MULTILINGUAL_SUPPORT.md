# 🌍 Support Multilingue / Multilingual Support

## ✅ Langues Supportées / Supported Languages

- 🇸🇦 **العربية** (Arabe / Arabic) - Par défaut
- 🇫🇷 **Français** (French)
- 🇬🇧 **English** (Anglais)

## 📦 Fichiers Créés / Files Created

### 1. `lib/providers/language_provider.dart`
Provider principal pour la gestion des langues avec:
- Sauvegarde de la langue sélectionnée dans SharedPreferences
- Base de données de traductions complète
- Méthode `translate()` pour obtenir les traductions

### 2. Modifications dans `lib/main.dart`
- Ajout du `LanguageProvider` avec `MultiProvider`
- Support global de la langue dans toute l'application

### 3. Modifications dans `lib/Views/notes.dart`
- Dialogue de sélection de langue dans le drawer
- Traduction de tous les éléments de l'interface
- Indicateur visuel de la langue actuelle

### 4. Modifications dans `lib/Views/tabs/scan_tab.dart`
- Support complet du multilingue
- Direction RTL automatique pour l'arabe
- Traduction de tous les messages

### 5. Modifications dans `lib/services/treatment_advisor.dart`
- Prompts AI dans les 3 langues
- Conseils de secours multilingues
- Adaptation automatique selon la langue

## 🎨 Interface Utilisateur

### Sélecteur de Langue dans le Drawer

```
┌─────────────────────────────┐
│ Menu                        │
├─────────────────────────────┤
│ 👤 Profile                  │
│ 🌍 Langue                   │
│    🇸🇦 العربية              │
│ 🎨 Couleur du thème         │
│ 🚪 Déconnexion              │
└─────────────────────────────┘
```

### Dialogue de Sélection

```
┌─────────────────────────────┐
│ Choisir la langue           │
├─────────────────────────────┤
│ 🇸🇦 العربية            ✓   │
│ 🇫🇷 Français                │
│ 🇬🇧 English                 │
└─────────────────────────────┘
```

## 📝 Traductions Disponibles

### Navigation
| Clé | العربية | Français | English |
|-----|---------|----------|---------|
| home | الرئيسية | Accueil | Home |
| scan | الفحص | Scanner | Scan |
| ai_chat | الدردشة الذكية | Chat IA | AI Chat |
| shorts | فيديوهات | Vidéos | Shorts |
| menu | القائمة | Menu | Menu |
| profile | الملف الشخصي | Profil | Profile |
| logout | تسجيل الخروج | Déconnexion | Logout |

### Scan
| Clé | العربية | Français | English |
|-----|---------|----------|---------|
| camera | الكاميرا | Caméra | Camera |
| gallery | المعرض | Galerie | Gallery |
| no_image | لا توجد صورة | Aucune image | No image |
| analyzing | جاري التحليل... | Analyse en cours... | Analyzing... |
| scan_result | نتيجة الفحص | Résultat du scan | Scan Result |
| detected_class | الفئة المكتشفة | Classe détectée | Detected Class |
| confidence_level | مستوى الثقة | Niveau de confiance | Confidence Level |
| high_confidence | ثقة عالية | Haute confiance | High Confidence |
| medium_confidence | ثقة متوسطة | Confiance moyenne | Medium Confidence |
| low_confidence | ثقة منخفضة | Faible confiance | Low Confidence |
| ai_advice | نصائح الذكاء الاصطناعي | Conseils IA | AI Advice |

### Paramètres
| Clé | العربية | Français | English |
|-----|---------|----------|---------|
| language | اللغة | Langue | Language |
| choose_language | اختر اللغة | Choisir la langue | Choose Language |
| theme_color | لون التطبيق | Couleur du thème | Theme Color |
| arabic | العربية | Arabe | Arabic |
| french | الفرنسية | Français | French |
| english | الإنجليزية | Anglais | English |

## 🤖 Prompts AI Multilingues

### Arabe (العربية)
```
أنت خبير في الزراعة وصحة النباتات.

لقد قمت بفحص نبات ونظام الكشف الخاص بي حدد: "[الفئة]"
مستوى الثقة في الكشف: [X.X]%

قدم لي نصائح مفصلة وعملية حول:
1. 🔍 التعريف
2. 📋 الأعراض
3. 💊 العلاج الموصى به
4. 🛡️ الوقاية
5. ⚠️ الاحتياطات

اكتب بالعربية.
```

### Français
```
Tu es un expert en agriculture et en santé des plantes.

J'ai scanné une plante et mon système de détection a identifié: "[Classe]"
Niveau de confiance de la détection: [X.X]%

Fournis-moi des conseils détaillés et pratiques sur:
1. 🔍 Identification
2. 📋 Symptômes
3. 💊 Traitement recommandé
4. 🛡️ Prévention
5. ⚠️ Précautions

Écris en français.
```

### English
```
You are an expert in agriculture and plant health.

I scanned a plant and my detection system identified: "[Class]"
Detection confidence level: [X.X]%

Provide me with detailed and practical advice on:
1. 🔍 Identification
2. 📋 Symptoms
3. 💊 Recommended Treatment
4. 🛡️ Prevention
5. ⚠️ Precautions

Write in English.
```

## 🔧 Utilisation / Usage

### Changer la langue / Change Language

1. Ouvrir le menu (drawer)
2. Cliquer sur "🌍 Langue"
3. Sélectionner la langue souhaitée
4. L'interface se met à jour automatiquement

### Dans le code / In Code

```dart
// Obtenir la langue actuelle
final languageProvider = Provider.of<LanguageProvider>(context);
String currentLang = languageProvider.currentLanguage;

// Traduire un texte
String translated = languageProvider.translate('scan_result');

// Changer la langue
await languageProvider.setLanguage('fr'); // ou 'ar', 'en'
```

## 🎯 Direction du Texte / Text Direction

### RTL pour l'arabe / RTL for Arabic
```dart
Text(
  _result,
  textDirection: languageProvider.currentLanguage == 'ar'
      ? TextDirection.rtl
      : TextDirection.ltr,
)
```

L'application détecte automatiquement la langue arabe et applique la direction RTL (right-to-left).

## 📱 Exemple d'Interface / Interface Example

### En Arabe (العربية)
```
📊 نتيجة الفحص

🏷️ الفئة المكتشفة: Mildiou
📈 مستوى الثقة: 85.3%
✅ ثقة عالية

━━━━━━━━━━━━━━━━━━━━
🤖 نصائح الذكاء الاصطناعي
━━━━━━━━━━━━━━━━━━━━
```

### En Français
```
📊 Résultat du scan

🏷️ Classe détectée: Mildiou
📈 Niveau de confiance: 85.3%
✅ Haute confiance

━━━━━━━━━━━━━━━━━━━━
🤖 Conseils IA
━━━━━━━━━━━━━━━━━━━━
```

### In English
```
📊 Scan Result

🏷️ Detected Class: Mildiou
📈 Confidence Level: 85.3%
✅ High Confidence

━━━━━━━━━━━━━━━━━━━━
🤖 AI Advice
━━━━━━━━━━━━━━━━━━━━
```

## 🚀 Fonctionnalités / Features

✅ **Changement de langue en temps réel** - L'interface se met à jour instantanément
✅ **Sauvegarde persistante** - La langue est sauvegardée dans SharedPreferences
✅ **Support RTL** - Direction automatique pour l'arabe
✅ **Prompts AI adaptés** - Les conseils AI sont générés dans la langue sélectionnée
✅ **Interface complète** - Tous les éléments sont traduits
✅ **Drapeaux visuels** - 🇸🇦 🇫🇷 🇬🇧 pour une meilleure UX

## 🔄 Ajouter une Nouvelle Langue / Add New Language

Pour ajouter une nouvelle langue, modifier `language_provider.dart`:

```dart
static const Map<String, Map<String, String>> _translations = {
  'ar': { /* traductions arabes */ },
  'fr': { /* traductions françaises */ },
  'en': { /* traductions anglaises */ },
  'es': { // Nouvelle langue: Espagnol
    'home': 'Inicio',
    'scan': 'Escanear',
    // ... autres traductions
  },
};
```

Puis ajouter l'option dans le dialogue de sélection dans `notes.dart`.

## 📊 Statistiques / Statistics

- **3 langues** supportées
- **40+ traductions** par langue
- **Support RTL** pour l'arabe
- **Prompts AI** dans les 3 langues
- **Sauvegarde** persistante de la préférence

## 🎓 Notes Techniques / Technical Notes

1. **Provider Pattern** - Utilisation de ChangeNotifier pour la réactivité
2. **SharedPreferences** - Sauvegarde locale de la langue
3. **Context-aware** - Traductions accessibles partout via Provider
4. **RTL Support** - Direction automatique selon la langue
5. **AI Integration** - Prompts adaptés à chaque langue

---

**Date de création**: 4 novembre 2025  
**Version**: 3.0 (Multilingual Support)  
**Langues**: العربية | Français | English
