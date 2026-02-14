# Architecture du Jeu de Puzzle Nature

## 📐 Structure du Projet

```
flutter_sqlite_crud-master/
│
├── lib/
│   ├── JsonModels/
│   │   └── puzzle_level_model.dart          ← Modèle de données des niveaux
│   │
│   ├── pages/
│   │   └── puzzle_game_page.dart            ← Page de jeu principale
│   │
│   ├── Views/
│   │   ├── tabs/
│   │   │   └── home_notes_tab.dart          ← Onglet d'accueil (modifié)
│   │   │
│   │   └── widgets/
│   │       └── games_section.dart           ← Widget section de jeux
│   │
│   └── assets/
│       └── puzzles/
│           └── README.md                     ← Documentation des assets
│
├── pubspec.yaml                              ← Configuration (modifié)
├── PUZZLE_GAME_GUIDE.md                      ← Guide complet
├── PUZZLE_GAME_SUMMARY.md                    ← Résumé
└── DEMARRAGE_RAPIDE_PUZZLE.md               ← Démarrage rapide
```

## 🔄 Flux de Navigation

```
Application
    ↓
LoginScreen
    ↓
Notes (Main Screen)
    ↓
BottomNavigationBar
    ↓
[Home Tab] ← VOUS ÊTES ICI
    ↓
HomeNotesTab
    ├── Search Bar
    ├── GamesSection ← NOUVEAU!
    │   └── Horizontal List of Puzzle Levels
    │       └── Level Card (x10)
    │           └── Tap → PuzzleGamePage
    └── Notes List
```

## 🧩 Architecture des Composants

### 1. PuzzleLevelModel (Modèle de Données)
```
PuzzleLevel
├── level: int
├── title: String
├── imageUrl: String
├── gridSize: int
├── moves: int
├── difficulty: String
└── isLocked: bool

PuzzleLevels (Static Class)
└── getLevels() → List<PuzzleLevel>
    └── Returns 10 predefined levels
```

### 2. GamesSection (Widget de Liste)
```
GamesSection (StatelessWidget)
├── build()
│   ├── Header (Title + Icon)
│   ├── Subtitle
│   └── Horizontal ListView
│       └── _buildLevelCard() × 10
│           ├── Gradient Background
│           ├── Level Badge
│           ├── Icon
│           ├── Title
│           └── Info (Grid Size + Difficulty)
│
├── _getGradientColors(level)
└── _getIconForLevel(level)
```

### 3. PuzzleGamePage (Page de Jeu)
```
PuzzleGamePage (StatefulWidget)
│
├── State Variables
│   ├── tiles: List<int>
│   ├── emptyTileIndex: int
│   ├── moves: int
│   └── isCompleted: bool
│
├── Lifecycle Methods
│   ├── initState()
│   │   └── _initializePuzzle()
│   │       ├── Generate tiles
│   │       └── _shufflePuzzle()
│   │
│   └── build()
│       ├── AppBar (Title + Refresh)
│       ├── Info Cards (Level, Moves, Grid)
│       ├── Puzzle Grid
│       │   └── GridView.builder
│       │       └── Tile Widget × (gridSize²)
│       └── Instructions
│
├── Game Logic
│   ├── _shufflePuzzle()
│   │   └── Random valid moves × (gridSize² × 10)
│   │
│   ├── _getValidMoves()
│   │   └── Check: Up, Down, Left, Right
│   │
│   ├── _moveTile(index)
│   │   ├── Validate move
│   │   ├── Swap tiles
│   │   ├── Increment moves
│   │   └── _checkCompletion()
│   │
│   └── _checkCompletion()
│       └── If solved → _showCompletionDialog()
│
└── UI Helpers
    ├── _buildInfoCard()
    ├── _getColorForTile()
    └── _getIconForTile()
```

## 🎨 Hiérarchie des Widgets

```
Scaffold
├── AppBar
│   ├── Title
│   └── Actions
│       └── IconButton (Refresh)
│
└── Column
    ├── Row (Info Cards)
    │   ├── _buildInfoCard (Level)
    │   ├── _buildInfoCard (Moves)
    │   └── _buildInfoCard (Grid)
    │
    ├── Container (Puzzle Grid)
    │   └── GridView.builder
    │       └── GestureDetector × n
    │           └── Container (Tile)
    │               ├── Color
    │               ├── Icon
    │               └── Text (Number)
    │
    └── Text (Instructions)
```

## 🔀 Flux de Données

```
User Action
    ↓
Tap on Level Card
    ↓
Navigator.push(PuzzleGamePage)
    ↓
initState()
    ↓
_initializePuzzle()
    ↓
_shufflePuzzle()
    ↓
Display Shuffled Grid
    ↓
User Taps Tile
    ↓
_moveTile(index)
    ↓
_getValidMoves()
    ↓
Valid? → Swap & Update State
    ↓
_checkCompletion()
    ↓
Completed? → _showCompletionDialog()
    ↓
User Choice: Replay or Back
```

## 🎯 Algorithme de Résolution

### Mélange Intelligent
```
1. Start with solved puzzle [0, 1, 2, 3, ..., n-1]
2. For i = 0 to (gridSize² × 10):
   a. Get valid moves for empty tile
   b. Choose random valid move
   c. Execute move (without counting)
3. Reset move counter to 0
4. Puzzle is now shuffled but solvable
```

### Validation de Mouvement
```
Given: emptyTileIndex, gridSize

Calculate:
- row = emptyTileIndex ÷ gridSize
- col = emptyTileIndex % gridSize

Valid moves:
- Up: row > 0 → emptyTileIndex - gridSize
- Down: row < gridSize-1 → emptyTileIndex + gridSize
- Left: col > 0 → emptyTileIndex - 1
- Right: col < gridSize-1 → emptyTileIndex + 1
```

### Vérification de Complétion
```
For each tile at index i:
  If tiles[i] ≠ i:
    Return false
Return true
```

## 📊 Diagramme de Classes

```
┌─────────────────────┐
│   PuzzleLevel       │
├─────────────────────┤
│ - level: int        │
│ - title: String     │
│ - imageUrl: String  │
│ - gridSize: int     │
│ - moves: int        │
│ - difficulty: String│
│ - isLocked: bool    │
└─────────────────────┘
         △
         │
         │ uses
         │
┌─────────────────────┐
│  PuzzleLevels       │
├─────────────────────┤
│ + getLevels()       │
└─────────────────────┘
         △
         │
         │ provides data to
         │
┌─────────────────────┐
│   GamesSection      │
├─────────────────────┤
│ + build()           │
│ - _buildLevelCard() │
│ - _getGradientColors│
│ - _getIconForLevel()│
└─────────────────────┘
         │
         │ navigates to
         ↓
┌─────────────────────┐
│  PuzzleGamePage     │
├─────────────────────┤
│ - tiles: List<int>  │
│ - emptyTileIndex    │
│ - moves: int        │
│ - isCompleted: bool │
├─────────────────────┤
│ + initState()       │
│ + build()           │
│ - _initializePuzzle │
│ - _shufflePuzzle()  │
│ - _getValidMoves()  │
│ - _moveTile()       │
│ - _checkCompletion()│
│ - _showCompletion   │
└─────────────────────┘
```

## 🎨 Système de Couleurs

```
Level 1-2:  Green Gradient
Level 3:    Teal Gradient
Level 4:    Blue Gradient
Level 5:    Light Green Gradient
Level 6:    Cyan Gradient
Level 7:    Amber-Orange Gradient
Level 8:    Dark Green Gradient
Level 9:    Purple Gradient
Level 10:   Indigo Gradient
```

## 🔧 Points d'Extension

### Ajouter un Nouveau Niveau
```dart
// Dans puzzle_level_model.dart
PuzzleLevel(
  level: 11,
  title: 'Nouveau Niveau',
  imageUrl: 'assets/puzzles/nouveau.jpg',
  gridSize: 6,
  moves: 0,
  difficulty: 'Expert+',
  isLocked: false,
)
```

### Ajouter un Système de Score
```dart
// Dans PuzzleGamePage
class _PuzzleGamePageState extends State<PuzzleGamePage> {
  int bestScore = 0;
  
  void _checkCompletion() {
    if (completed) {
      if (moves < bestScore || bestScore == 0) {
        bestScore = moves;
        // Sauvegarder dans SharedPreferences
      }
    }
  }
}
```

### Ajouter un Chronomètre
```dart
// Dans PuzzleGamePage
Timer? _timer;
int _seconds = 0;

@override
void initState() {
  super.initState();
  _timer = Timer.periodic(Duration(seconds: 1), (timer) {
    setState(() => _seconds++);
  });
}
```

## 📱 Responsive Design

```
Screen Width
    ↓
Calculate: puzzleSize = screenWidth × 0.9
    ↓
Calculate: tileSize = puzzleSize ÷ gridSize
    ↓
Apply to GridView and Tile Widgets
    ↓
Adapts to any screen size
```

## 🚀 Performance

- **GridView.builder**: Lazy loading des tuiles
- **const Widgets**: Widgets immuables marqués const
- **setState Minimal**: Mise à jour uniquement des données nécessaires
- **No Images**: Utilise des couleurs/icônes (léger)

## 🎯 Résumé

Le jeu de puzzle est conçu avec:
- ✅ Architecture modulaire et extensible
- ✅ Séparation des préoccupations (Model-View)
- ✅ Code réutilisable et maintenable
- ✅ Performance optimisée
- ✅ UI responsive et attrayante
