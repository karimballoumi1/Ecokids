# 🌿 Jeu de Puzzle Nature - Documentation Complète

## 📋 Table des Matières

1. [Vue d'Ensemble](#vue-densemble)
2. [Installation](#installation)
3. [Utilisation](#utilisation)
4. [Architecture](#architecture)
5. [Personnalisation](#personnalisation)
6. [Documentation Technique](#documentation-technique)
7. [FAQ](#faq)

---

## 🎮 Vue d'Ensemble

Un jeu de puzzle à glissière (sliding puzzle) sur le thème de la nature a été intégré dans l'application Flutter. Le jeu propose **10 niveaux** avec une difficulté progressive, allant de grilles 2×2 à 5×5.

### ✨ Caractéristiques Principales

- 🧩 **10 Niveaux Progressifs**: De "Très Facile" à "Expert"
- 🌳 **Thème Nature**: Chaque niveau est inspiré d'un élément naturel
- 📊 **Compteur de Mouvements**: Suivez vos performances
- 🔄 **Réinitialisation**: Recommencez à tout moment
- 🎨 **Design Coloré**: Dégradés et icônes inspirés de la nature
- 📱 **Responsive**: S'adapte à toutes les tailles d'écran
- ⚡ **Performance**: Optimisé pour une expérience fluide

---

## 🚀 Installation

### Prérequis

- Flutter SDK (version 3.1.1 ou supérieure)
- Dart SDK
- Un IDE (VS Code, Android Studio, ou IntelliJ IDEA)

### Étapes d'Installation

1. **Cloner ou Ouvrir le Projet**
   ```bash
   cd c:\Users\karim\OneDrive\Desktop\dev_mobile_flutter\flutter_sqlite_crud-master
   ```

2. **Installer les Dépendances**
   ```bash
   flutter pub get
   ```

3. **Vérifier l'Installation**
   ```bash
   flutter doctor
   ```

4. **Lancer l'Application**
   ```bash
   flutter run
   ```

### Aucune Dépendance Supplémentaire

Le jeu de puzzle utilise uniquement les packages déjà présents dans le projet:
- `flutter/material.dart` (UI)
- `dart:math` (Génération aléatoire)

---

## 🎯 Utilisation

### Accéder au Jeu

1. **Lancez l'application** et connectez-vous
2. **Naviguez vers l'onglet "Home"** (premier onglet en bas)
3. **Faites défiler vers le bas** pour voir la section "Jeux de Puzzle Nature"
4. **Sélectionnez un niveau** en appuyant sur une carte

### Comment Jouer

#### Objectif
Reconstituer l'ordre numérique des tuiles en les déplaçant.

#### Règles
- Les tuiles sont numérotées de 1 à n-1 (où n = gridSize²)
- Une case reste vide
- Vous pouvez déplacer une tuile adjacente à l'espace vide
- Appuyez sur une tuile pour la déplacer

#### Contrôles
- **Appuyer sur une tuile**: Déplace la tuile vers l'espace vide
- **Bouton ↻ (Rafraîchir)**: Recommence le niveau
- **Bouton ← (Retour)**: Retourne à la liste des niveaux

#### Victoire
Lorsque toutes les tuiles sont dans l'ordre correct, un dialogue s'affiche avec:
- Message de félicitations
- Numéro du niveau
- Nombre de mouvements effectués
- Options: "Retour" ou "Rejouer"

---

## 📊 Les 10 Niveaux

| # | Nom | Thème | Grille | Difficulté | Tuiles |
|---|-----|-------|--------|------------|--------|
| 1 | Butterfly Garden | Papillons | 2×2 | Très Facile | 4 |
| 2 | Forest Stream | Forêt | 2×2 | Facile | 4 |
| 3 | Mountain Sunrise | Montagne | 3×3 | Facile | 9 |
| 4 | Ocean Waves | Océan | 3×3 | Moyen | 9 |
| 5 | Tropical Paradise | Tropiques | 3×3 | Moyen | 9 |
| 6 | Desert Sunset | Désert | 4×4 | Difficile | 16 |
| 7 | Rainforest Canopy | Forêt tropicale | 4×4 | Difficile | 16 |
| 8 | Northern Lights | Aurores boréales | 4×4 | Très Difficile | 16 |
| 9 | Coral Reef | Récif corallien | 5×5 | Très Difficile | 25 |
| 10 | Majestic Waterfall | Cascade | 5×5 | Expert | 25 |

---

## 🏗️ Architecture

### Structure des Fichiers

```
lib/
├── JsonModels/
│   └── puzzle_level_model.dart       # Modèle de données
├── pages/
│   └── puzzle_game_page.dart         # Page de jeu
└── Views/
    ├── tabs/
    │   └── home_notes_tab.dart       # Onglet d'accueil (modifié)
    └── widgets/
        └── games_section.dart        # Section de jeux
```

### Composants Principaux

#### 1. PuzzleLevelModel
Définit la structure des niveaux de puzzle.

```dart
class PuzzleLevel {
  final int level;
  final String title;
  final String imageUrl;
  final int gridSize;
  final int moves;
  final String difficulty;
  final bool isLocked;
}
```

#### 2. GamesSection
Widget qui affiche la liste horizontale des niveaux dans l'onglet d'accueil.

**Fonctionnalités:**
- Liste horizontale défilante
- Cartes avec dégradés colorés
- Icônes thématiques
- Navigation vers le jeu

#### 3. PuzzleGamePage
Page principale du jeu avec toute la logique.

**Fonctionnalités:**
- Mélange intelligent du puzzle
- Détection des mouvements valides
- Vérification de complétion
- Interface utilisateur interactive

---

## 🎨 Personnalisation

### Ajouter de Nouveaux Niveaux

Éditez `lib/JsonModels/puzzle_level_model.dart`:

```dart
PuzzleLevel(
  level: 11,
  title: 'Votre Titre',
  imageUrl: 'assets/puzzles/votre_image.jpg',
  gridSize: 6,  // 6×6 = 36 tuiles
  moves: 0,
  difficulty: 'Extrême',
  isLocked: false,
),
```

### Modifier les Couleurs

Éditez `lib/Views/widgets/games_section.dart`:

```dart
List<Color> _getGradientColors(int level) {
  return [
    Colors.yourColor.shade400,
    Colors.yourColor.shade700,
  ];
}
```

### Changer les Icônes

Éditez `lib/Views/widgets/games_section.dart`:

```dart
IconData _getIconForLevel(int level) {
  final icons = [
    Icons.your_icon_1,
    Icons.your_icon_2,
    // ...
  ];
  return icons[(level - 1) % icons.length];
}
```

### Ajouter des Images Réelles

1. **Placez vos images** dans `lib/assets/puzzles/`
2. **Modifiez** `puzzle_game_page.dart` pour charger les images
3. **Découpez** l'image en morceaux selon la grille

Exemple:
```dart
// Charger l'image
final image = await rootBundle.load(widget.imageUrl);
// Découper en morceaux
// Afficher les morceaux au lieu des tuiles colorées
```

---

## 🔧 Documentation Technique

### Algorithme de Mélange

Le puzzle utilise un algorithme de mélange intelligent qui garantit la résolvabilité:

```dart
void _shufflePuzzle() {
  final random = Random();
  for (int i = 0; i < widget.gridSize * widget.gridSize * 10; i++) {
    final validMoves = _getValidMoves();
    if (validMoves.isNotEmpty) {
      final randomMove = validMoves[random.nextInt(validMoves.length)];
      _moveTile(randomMove, countMove: false);
    }
  }
  setState(() => moves = 0);
}
```

**Pourquoi ça marche?**
- Commence avec un puzzle résolu
- Effectue uniquement des mouvements valides
- Garantit que le puzzle reste résolvable

### Détection des Mouvements Valides

```dart
List<int> _getValidMoves() {
  final validMoves = <int>[];
  final row = emptyTileIndex ~/ widget.gridSize;
  final col = emptyTileIndex % widget.gridSize;

  if (row > 0) validMoves.add(emptyTileIndex - widget.gridSize);  // Haut
  if (row < widget.gridSize - 1) validMoves.add(emptyTileIndex + widget.gridSize);  // Bas
  if (col > 0) validMoves.add(emptyTileIndex - 1);  // Gauche
  if (col < widget.gridSize - 1) validMoves.add(emptyTileIndex + 1);  // Droite

  return validMoves;
}
```

### Vérification de Complétion

```dart
void _checkCompletion() {
  bool completed = true;
  for (int i = 0; i < tiles.length; i++) {
    if (tiles[i] != i) {
      completed = false;
      break;
    }
  }
  if (completed) {
    setState(() => isCompleted = true);
    _showCompletionDialog();
  }
}
```

---

## 🚀 Améliorations Futures

### Fonctionnalités Suggérées

1. **Système de Scores**
   - Enregistrer les meilleurs temps
   - Classement des joueurs
   - Badges et réalisations

2. **Chronomètre**
   - Défi contre la montre
   - Bonus pour temps rapide

3. **Images Réelles**
   - Photos de nature haute qualité
   - Découpage dynamique des images

4. **Animations**
   - Transitions fluides
   - Effets visuels

5. **Sons et Musique**
   - Effets sonores pour les mouvements
   - Musique d'ambiance nature

6. **Système de Déverrouillage**
   - Débloquer les niveaux progressivement
   - Étoiles basées sur les performances

7. **Mode Multijoueur**
   - Compétition en temps réel
   - Partage de scores

8. **Indices et Aide**
   - Système d'indices
   - Solution automatique

### Exemple: Ajouter un Chronomètre

```dart
class _PuzzleGamePageState extends State<PuzzleGamePage> {
  Timer? _timer;
  int _seconds = 0;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(Duration(seconds: 1), (timer) {
      setState(() => _seconds++);
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  String get formattedTime {
    final minutes = _seconds ~/ 60;
    final seconds = _seconds % 60;
    return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }
}
```

---

## ❓ FAQ

### Q: Le jeu fonctionne-t-il sans images?
**R:** Oui! Le jeu utilise des tuiles colorées avec des icônes. Les images sont optionnelles.

### Q: Comment ajouter plus de niveaux?
**R:** Modifiez `puzzle_level_model.dart` et ajoutez de nouveaux objets `PuzzleLevel` à la liste.

### Q: Puis-je changer la difficulté?
**R:** Oui, modifiez le `gridSize` dans le modèle. Plus la grille est grande, plus c'est difficile.

### Q: Le puzzle est-il toujours résolvable?
**R:** Oui! L'algorithme de mélange garantit que chaque puzzle est résolvable.

### Q: Comment sauvegarder les scores?
**R:** Utilisez `shared_preferences` (déjà dans le projet) pour sauvegarder les données localement.

### Q: Puis-je ajouter des animations?
**R:** Oui! Utilisez `AnimatedContainer` ou `Hero` pour des transitions fluides.

### Q: Comment optimiser les performances?
**R:** Le jeu est déjà optimisé avec `GridView.builder` et `const` widgets.

---

## 📚 Ressources Supplémentaires

### Documentation du Projet

- **PUZZLE_GAME_GUIDE.md**: Guide détaillé du jeu
- **PUZZLE_GAME_SUMMARY.md**: Résumé de l'implémentation
- **DEMARRAGE_RAPIDE_PUZZLE.md**: Guide de démarrage rapide
- **ARCHITECTURE_PUZZLE.md**: Architecture technique détaillée

### Documentation Flutter

- [Flutter Documentation](https://flutter.dev/docs)
- [Dart Documentation](https://dart.dev/guides)
- [Material Design](https://material.io/design)

### Tutoriels Recommandés

- [Building Layouts](https://flutter.dev/docs/development/ui/layout)
- [State Management](https://flutter.dev/docs/development/data-and-backend/state-mgmt)
- [Animations](https://flutter.dev/docs/development/ui/animations)

---

## 🤝 Contribution

Pour contribuer au projet:

1. Créez une branche pour votre fonctionnalité
2. Testez vos modifications
3. Documentez votre code
4. Soumettez une pull request

---

## 📄 Licence

Ce projet fait partie de l'application Flutter SQLite CRUD.

---

## 👨‍💻 Support

Pour toute question ou problème:

1. Consultez la documentation
2. Vérifiez les issues existantes
3. Créez une nouvelle issue si nécessaire

---

## 🎉 Conclusion

Le jeu de puzzle nature est maintenant entièrement intégré dans votre application Flutter! Profitez-en et n'hésitez pas à le personnaliser selon vos besoins.

**Amusez-vous bien! 🌿🧩**

---

*Dernière mise à jour: Novembre 2025*
