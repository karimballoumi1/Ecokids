# Guide du Jeu de Puzzle Nature

## Vue d'ensemble

Un jeu de puzzle à glissière inspiré de la nature a été ajouté à l'onglet d'accueil de l'application. Le jeu comprend 10 niveaux avec une difficulté croissante.

## Fonctionnalités

### 10 Niveaux de Puzzle
1. **Niveau 1 - Butterfly Garden** (2x2, Très Facile)
2. **Niveau 2 - Forest Stream** (2x2, Facile)
3. **Niveau 3 - Mountain Sunrise** (3x3, Facile)
4. **Niveau 4 - Ocean Waves** (3x3, Moyen)
5. **Niveau 5 - Tropical Paradise** (3x3, Moyen)
6. **Niveau 6 - Desert Sunset** (4x4, Difficile)
7. **Niveau 7 - Rainforest Canopy** (4x4, Difficile)
8. **Niveau 8 - Northern Lights** (4x4, Très Difficile)
9. **Niveau 9 - Coral Reef** (5x5, Très Difficile)
10. **Niveau 10 - Majestic Waterfall** (5x5, Expert)

### Caractéristiques du Jeu

- **Difficulté Progressive**: La taille de la grille augmente de 2x2 à 5x5
- **Thème Nature**: Chaque niveau a un thème inspiré de la nature
- **Compteur de Mouvements**: Suit le nombre de mouvements effectués
- **Mélange Intelligent**: Garantit que chaque puzzle est résolvable
- **Interface Visuelle**: Tuiles colorées avec des icônes nature
- **Bouton Réinitialiser**: Permet de recommencer le niveau à tout moment
- **Écran de Victoire**: Affiche les statistiques à la fin du jeu

## Structure des Fichiers

### Nouveaux Fichiers Créés

1. **lib/JsonModels/puzzle_level_model.dart**
   - Définit le modèle de données pour les niveaux de puzzle
   - Contient la liste des 10 niveaux avec leurs propriétés

2. **lib/pages/puzzle_game_page.dart**
   - Page principale du jeu de puzzle
   - Gère la logique du jeu (mélange, déplacement, vérification)
   - Interface utilisateur interactive

3. **lib/Views/widgets/games_section.dart**
   - Widget de section de jeux pour l'onglet d'accueil
   - Affiche une liste horizontale défilante des niveaux
   - Cartes de niveau avec dégradés colorés

4. **lib/assets/puzzles/README.md**
   - Documentation pour les assets d'images
   - Liste des images requises pour chaque niveau

### Fichiers Modifiés

1. **lib/Views/tabs/home_notes_tab.dart**
   - Ajout de l'import `games_section.dart`
   - Intégration du widget `GamesSection` dans la mise en page

2. **pubspec.yaml**
   - Ajout du répertoire `lib/assets/puzzles/` aux assets

## Comment Jouer

1. **Accéder au Jeu**: Ouvrez l'application et allez à l'onglet "Home"
2. **Sélectionner un Niveau**: Faites défiler horizontalement et appuyez sur une carte de niveau
3. **Résoudre le Puzzle**: 
   - Appuyez sur une tuile adjacente à l'espace vide pour la déplacer
   - Reconstituez l'ordre numérique (1, 2, 3, ...)
   - La dernière case reste vide
4. **Gagner**: Lorsque toutes les tuiles sont dans l'ordre, un dialogue de victoire s'affiche
5. **Rejouer**: Utilisez le bouton "Rejouer" ou l'icône de rafraîchissement

## Logique du Jeu

### Algorithme de Mélange
- Effectue des mouvements valides aléatoires pour garantir la résolvabilité
- Nombre de mouvements: `gridSize * gridSize * 10`

### Mouvements Valides
- Une tuile peut être déplacée si elle est adjacente à l'espace vide
- Vérifications: haut, bas, gauche, droite

### Vérification de Complétion
- Compare la position actuelle de chaque tuile avec sa position cible
- Déclenche l'écran de victoire lorsque toutes les tuiles sont correctement placées

## Personnalisation

### Ajouter de Nouveaux Niveaux
Modifiez `lib/JsonModels/puzzle_level_model.dart`:

```dart
PuzzleLevel(
  level: 11,
  title: 'Nouveau Niveau',
  imageUrl: 'assets/puzzles/nouveau.jpg',
  gridSize: 6,
  moves: 0,
  difficulty: 'Expert+',
  isLocked: false,
),
```

### Modifier les Couleurs
Dans `lib/Views/widgets/games_section.dart`, modifiez la méthode `_getGradientColors()`:

```dart
List<Color> _getGradientColors(int level) {
  // Ajoutez vos propres combinaisons de couleurs
}
```

### Ajouter des Images Réelles
1. Placez les images dans `lib/assets/puzzles/`
2. Modifiez `puzzle_game_page.dart` pour charger et découper les images
3. Remplacez les tuiles colorées par des morceaux d'image

## Dépendances

Aucune nouvelle dépendance n'est requise. Le jeu utilise:
- Flutter Material Design
- Dart standard library (Random, List)

## Performance

- **Optimisé**: Utilise `GridView.builder` pour un rendu efficace
- **Léger**: Pas de chargement d'images lourdes (utilise des couleurs et icônes)
- **Réactif**: Interface utilisateur fluide avec `setState`

## Améliorations Futures

1. **Système de Scores**: Enregistrer les meilleurs scores
2. **Chronomètre**: Ajouter un défi de temps
3. **Images Réelles**: Utiliser de vraies photos de nature
4. **Animations**: Transitions fluides lors des déplacements
5. **Sons**: Effets sonores pour les mouvements et la victoire
6. **Multijoueur**: Mode compétition en ligne
7. **Système de Déverrouillage**: Débloquer les niveaux progressivement
8. **Indices**: Système d'aide pour les joueurs bloqués

## Support

Pour toute question ou problème, consultez la documentation Flutter ou créez une issue dans le dépôt du projet.
