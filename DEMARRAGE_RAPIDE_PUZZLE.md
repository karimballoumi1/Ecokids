# 🎮 Démarrage Rapide - Jeu de Puzzle Nature

## 🚀 Lancement de l'Application

### Option 1: Ligne de Commande
```bash
cd c:\Users\karim\OneDrive\Desktop\dev_mobile_flutter\flutter_sqlite_crud-master
flutter run
```

### Option 2: VS Code
1. Ouvrez le projet dans VS Code
2. Appuyez sur `F5` ou cliquez sur "Run" > "Start Debugging"
3. Sélectionnez votre appareil (Chrome, Android, iOS, etc.)

### Option 3: Android Studio
1. Ouvrez le projet dans Android Studio
2. Cliquez sur le bouton "Run" (▶️)
3. Sélectionnez votre appareil ou émulateur

## 📱 Navigation vers le Jeu

1. **Lancez l'application**
2. **Connectez-vous** (ou créez un compte si nécessaire)
3. **Allez à l'onglet "Home"** (premier onglet en bas)
4. **Faites défiler vers le bas** pour voir la section "Jeux de Puzzle Nature"
5. **Choisissez un niveau** en appuyant sur une carte
6. **Jouez!** Déplacez les tuiles pour résoudre le puzzle

## 🎯 Comment Jouer

### Objectif
Reconstituer l'ordre numérique des tuiles (1, 2, 3, 4, ...) en les déplaçant.

### Règles
- Une tuile peut être déplacée uniquement si elle est adjacente à l'espace vide
- Appuyez sur une tuile pour la déplacer
- La dernière case reste toujours vide
- Moins de mouvements = meilleur score!

### Contrôles
- **Appuyer sur une tuile**: Déplace la tuile vers l'espace vide
- **Bouton Rafraîchir (↻)**: Recommence le niveau
- **Bouton Retour (←)**: Retourne à la liste des niveaux

## 📊 Niveaux Disponibles

| Niveau | Nom | Grille | Difficulté |
|--------|-----|--------|------------|
| 1 | Butterfly Garden | 2x2 | Très Facile |
| 2 | Forest Stream | 2x2 | Facile |
| 3 | Mountain Sunrise | 3x3 | Facile |
| 4 | Ocean Waves | 3x3 | Moyen |
| 5 | Tropical Paradise | 3x3 | Moyen |
| 6 | Desert Sunset | 4x4 | Difficile |
| 7 | Rainforest Canopy | 4x4 | Difficile |
| 8 | Northern Lights | 4x4 | Très Difficile |
| 9 | Coral Reef | 5x5 | Très Difficile |
| 10 | Majestic Waterfall | 5x5 | Expert |

## 💡 Astuces

1. **Commencez par les niveaux faciles** pour comprendre la mécanique
2. **Planifiez vos mouvements** avant de déplacer les tuiles
3. **Utilisez le bouton rafraîchir** si vous êtes bloqué
4. **Observez les numéros** pour savoir où chaque tuile doit aller
5. **Pratiquez!** Plus vous jouez, plus vous devenez rapide

## 🔧 Dépannage

### L'application ne se lance pas
```bash
flutter clean
flutter pub get
flutter run
```

### Erreurs de compilation
```bash
flutter doctor
flutter pub upgrade
```

### La section de jeux n'apparaît pas
- Assurez-vous d'être sur l'onglet "Home"
- Faites défiler vers le bas
- Redémarrez l'application si nécessaire

## 📸 Captures d'Écran

### Onglet Home avec Section Jeux
La section "Jeux de Puzzle Nature" apparaît sous la barre de recherche avec une liste horizontale de cartes colorées.

### Page de Jeu
- En haut: Informations (Niveau, Mouvements, Grille)
- Au centre: Grille de puzzle interactive
- En bas: Instructions

### Écran de Victoire
Affiche:
- Message de félicitations
- Niveau complété
- Nombre de mouvements
- Boutons "Retour" et "Rejouer"

## 🎨 Personnalisation

### Modifier les Couleurs
Éditez `lib/Views/widgets/games_section.dart`:
```dart
List<Color> _getGradientColors(int level) {
  // Vos couleurs personnalisées ici
}
```

### Ajouter des Niveaux
Éditez `lib/JsonModels/puzzle_level_model.dart`:
```dart
PuzzleLevel(
  level: 11,
  title: 'Votre Niveau',
  imageUrl: 'assets/puzzles/votre_image.jpg',
  gridSize: 6,
  moves: 0,
  difficulty: 'Personnalisé',
  isLocked: false,
),
```

## 📚 Documentation Complète

Pour plus de détails, consultez:
- **PUZZLE_GAME_GUIDE.md**: Guide complet du jeu
- **PUZZLE_GAME_SUMMARY.md**: Résumé de l'implémentation
- **lib/assets/puzzles/README.md**: Instructions pour les assets

## 🆘 Support

Si vous rencontrez des problèmes:
1. Vérifiez la documentation Flutter
2. Exécutez `flutter doctor` pour diagnostiquer
3. Consultez les fichiers de documentation du projet

## ✨ Amusez-vous bien!

Profitez du jeu de puzzle nature et essayez de battre vos propres records! 🌿🧩
