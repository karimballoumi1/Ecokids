# Architecture du Jeu "Trouve le Mot"

## 📐 Structure Générale

```
Application Flutter
│
├── Page d'Accueil (Notes)
│   └── Section Jeux (GamesSection)
│       ├── Carte "Trouve le Mot" (NOUVEAU) ← Nouveau jeu
│       └── Cartes Puzzle (Existantes)
│
└── FindWordGamePage
    ├── État du Jeu (State Management)
    ├── Interface Utilisateur
    └── Logique de Jeu
```

## 🎮 Composants du Jeu

### 1. État du Jeu (State Variables)

```dart
class _FindWordGamePageState {
  int currentLevel = 1;              // Niveau actuel (1-30)
  int score = 0;                     // Score total
  bool isPlaying = false;            // Jeu en cours?
  Timer? gameTimer;                  // Chronomètre
  int remainingSeconds = 0;          // Temps restant
  String targetWord = '';            // Mot à trouver
  List<String> displayedLetters = []; // Lettres affichées
  List<int> selectedIndices = [];    // Indices sélectionnés
  String currentWord = '';           // Mot en cours
  bool showHint = false;             // Indice affiché?
}
```

### 2. Données des Niveaux

```dart
List<Map<String, dynamic>> levels = [
  {
    'word': 'CHAT',                    // Mot à trouver
    'time': 45,                        // Temps en secondes
    'hint': 'Animal domestique...'     // Indice
  },
  // ... 29 autres niveaux
];
```

## 🔄 Flux de Jeu

```
┌─────────────────┐
│  Démarrage App  │
└────────┬────────┘
         │
         ▼
┌─────────────────┐
│  Page d'Accueil │
└────────┬────────┘
         │
         ▼
┌─────────────────┐
│ Section "Jeux"  │
└────────┬────────┘
         │
         ▼
┌─────────────────────┐
│ Clic sur "Trouve    │
│    le Mot"          │
└──────────┬──────────┘
           │
           ▼
┌──────────────────────┐
│ FindWordGamePage     │
│ (Écran de démarrage) │
└──────────┬───────────┘
           │
           ▼
┌──────────────────────┐
│ Clic "COMMENCER"     │
└──────────┬───────────┘
           │
           ▼
┌──────────────────────┐
│ startLevel()         │
│ - Initialise le mot  │
│ - Mélange lettres    │
│ - Démarre chrono     │
└──────────┬───────────┘
           │
           ▼
┌──────────────────────┐
│ Boucle de Jeu        │
│                      │
│ ┌──────────────────┐ │
│ │ Sélection lettre │ │
│ └────────┬─────────┘ │
│          │           │
│          ▼           │
│ ┌──────────────────┐ │
│ │ Vérification     │ │
│ └────────┬─────────┘ │
│          │           │
│          ▼           │
│ ┌──────────────────┐ │
│ │ Mot correct?     │ │
│ └────────┬─────────┘ │
│          │           │
└──────────┼───────────┘
           │
           ├─── OUI ──► Niveau Suivant
           │
           └─── NON ──► Réessayer
```

## 🎨 Structure de l'Interface

```
┌─────────────────────────────────────┐
│ AppBar                              │
│ ┌─────────────────────────────────┐ │
│ │ "Trouve le Mot"    Score: 1250  │ │
│ └─────────────────────────────────┘ │
├─────────────────────────────────────┤
│ Container (Gradient Background)     │
│                                     │
│ ┌─────────────────────────────────┐ │
│ │ Card - Informations Niveau      │ │
│ │ ┌──────────┐  ┌──────────┐     │ │
│ │ │ Niveau   │  │ Lettres  │     │ │
│ │ │  15/30   │  │    7     │     │ │
│ │ └──────────┘  └──────────┘     │ │
│ └─────────────────────────────────┘ │
│                                     │
│ ┌─────────────────────────────────┐ │
│ │ Chronomètre                     │ │
│ │      ⏱️  45 s                   │ │
│ │   (Couleur adaptative)          │ │
│ └─────────────────────────────────┘ │
│                                     │
│ ┌─────────────────────────────────┐ │
│ │ Zone Mot Actuel                 │ │
│ │    C H A T                      │ │
│ └─────────────────────────────────┘ │
│                                     │
│ ┌─────────────────────────────────┐ │
│ │ Grille de Lettres (4 colonnes) │ │
│ │                                 │ │
│ │  [C] [H] [A] [T]               │ │
│ │  [X] [Y] [Z] [W]               │ │
│ │  [K] [L]                       │ │
│ │                                 │ │
│ └─────────────────────────────────┘ │
│                                     │
│ ┌─────────────────────────────────┐ │
│ │ Boutons d'Action                │ │
│ │ [Effacer] [Indice (-10s)]      │ │
│ └─────────────────────────────────┘ │
│                                     │
│ ┌─────────────────────────────────┐ │
│ │ Zone Indice (si activé)         │ │
│ │ 💡 Animal domestique qui miaule │ │
│ └─────────────────────────────────┘ │
└─────────────────────────────────────┘
```

## 🔧 Méthodes Principales

### Gestion du Jeu

```dart
void startLevel()
  ├─ Initialise targetWord
  ├─ Configure remainingSeconds
  ├─ Mélange les lettres (_shuffleLetters)
  └─ Démarre le timer (_startTimer)

void _selectLetter(int index)
  ├─ Ajoute l'index à selectedIndices
  ├─ Ajoute la lettre à currentWord
  └─ Vérifie si le mot est complet (_checkWord)

void _checkWord()
  ├─ Compare currentWord avec targetWord
  ├─ Si correct: _gameOver(true)
  └─ Si incorrect: Réinitialise la sélection

void _gameOver(bool won)
  ├─ Arrête le timer
  ├─ Calcule le score
  └─ Affiche le dialogue approprié
```

### Méthodes Utilitaires

```dart
List<String> _shuffleLetters(String word)
  ├─ Sépare le mot en lettres
  ├─ Ajoute des lettres supplémentaires
  └─ Mélange aléatoirement

Color _getTimerColor()
  ├─ > 20s: Vert
  ├─ 10-20s: Orange
  └─ < 10s: Rouge

void _useHint()
  ├─ Affiche l'indice
  └─ Déduit 10 secondes
```

## 📊 Calcul du Score

```
┌─────────────────────────────────┐
│ Calcul du Score par Niveau      │
├─────────────────────────────────┤
│                                 │
│ Points de Niveau                │
│   = Numéro du Niveau × 50       │
│                                 │
│ Bonus de Temps                  │
│   = Secondes Restantes × 10     │
│                                 │
│ Total du Niveau                 │
│   = Points + Bonus              │
│                                 │
│ Score Global                    │
│   = Somme de tous les niveaux   │
│                                 │
└─────────────────────────────────┘

Exemple:
  Niveau 10, 25s restantes
  
  Points = 10 × 50 = 500
  Bonus  = 25 × 10 = 250
  Total  = 750 points
```

## 🎯 Progression des Niveaux

```
Niveau 1-5: Facile
├─ Mots: 4-6 lettres
├─ Temps: 45-55s
└─ Lettres extra: 2-3

Niveau 6-10: Facile-Moyen
├─ Mots: 6-8 lettres
├─ Temps: 60-70s
└─ Lettres extra: 3-4

Niveau 11-15: Moyen
├─ Mots: 5-7 lettres
├─ Temps: 55-65s
└─ Lettres extra: 4-5

Niveau 16-20: Moyen-Difficile
├─ Mots: 7-9 lettres
├─ Temps: 65-80s
└─ Lettres extra: 5-6

Niveau 21-25: Difficile
├─ Mots: 7-9 lettres
├─ Temps: 70-80s
└─ Lettres extra: 6-7

Niveau 26-30: Très Difficile
├─ Mots: 10-14 lettres
├─ Temps: 85-95s
└─ Lettres extra: 7-8
```

## 🔄 Cycle de Vie du Timer

```
┌──────────────┐
│ startLevel() │
└──────┬───────┘
       │
       ▼
┌──────────────┐
│ _startTimer()│
└──────┬───────┘
       │
       ▼
┌────────────────────────┐
│ Timer.periodic(1s)     │
│                        │
│ Chaque seconde:        │
│ ├─ remainingSeconds--  │
│ ├─ setState()          │
│ └─ Si 0: _gameOver()   │
└────────────────────────┘
```

## 📱 Responsive Design

```
Écran
  ├─ AppBar (fixe)
  ├─ SafeArea
  │   └─ Column
  │       ├─ Niveau Info (Card)
  │       ├─ Timer (Container)
  │       ├─ Mot Actuel (Container)
  │       ├─ Grille Lettres (Expanded + GridView)
  │       ├─ Boutons Action (Row)
  │       └─ Indice (Conditionnel)
  └─ Gradient Background
```

## 🎨 Thème Visuel

```
Couleurs Principales:
├─ deepPurple.shade400
├─ deepPurple.shade700
└─ deepPurple.shade100 (background)

Couleurs du Timer:
├─ green (> 20s)
├─ orange (10-20s)
└─ red (< 10s)

Couleurs des Boutons:
├─ orange (Effacer)
└─ amber (Indice)

Effets:
├─ Gradient backgrounds
├─ BoxShadow (élévation)
├─ BorderRadius (arrondis)
└─ AnimatedContainer (transitions)
```

## 🔌 Intégration

```
lib/Views/widgets/games_section.dart
│
├─ Import FindWordGamePage
│
├─ _buildFindWordGameCard()
│   ├─ GestureDetector
│   │   └─ Navigator.push(FindWordGamePage)
│   │
│   └─ Container (Card Design)
│       ├─ Badge "NOUVEAU"
│       ├─ Icône text_fields
│       ├─ Titre "Trouve le Mot"
│       └─ Info "30 niveaux"
│
└─ ListView (Horizontal)
    ├─ FindWordGameCard (Nouveau)
    └─ PuzzleGameCards (Existants)
```

## 📦 Dépendances

```yaml
# Aucune dépendance externe supplémentaire requise
# Le jeu utilise uniquement:
- flutter/material.dart (UI)
- dart:async (Timer)
- dart:math (Random)
```

## 🚀 Performance

- **Optimisations**:
  - setState() uniquement quand nécessaire
  - Timer annulé dans dispose()
  - GridView avec itemCount fixe
  - Pas de rebuild inutile

- **Mémoire**:
  - Liste de niveaux statique
  - Pas de chargement d'images
  - Minimal state management

## 🎯 Points d'Extension Futurs

```
Possibilités d'amélioration:
│
├─ Persistance
│   ├─ Sauvegarder progression
│   ├─ Sauvegarder meilleur score
│   └─ Historique des parties
│
├─ Fonctionnalités
│   ├─ Catégories de mots
│   ├─ Mode multijoueur
│   ├─ Classement en ligne
│   └─ Récompenses/Badges
│
├─ Audio/Visuel
│   ├─ Effets sonores
│   ├─ Musique de fond
│   ├─ Animations avancées
│   └─ Particules de victoire
│
└─ Gameplay
    ├─ Mode contre-la-montre
    ├─ Mode sans limite de temps
    ├─ Indices progressifs
    └─ Jokers spéciaux
```

---

**Architecture** : Clean et modulaire
**Maintenabilité** : Excellente
**Extensibilité** : Facile à étendre
**Performance** : Optimisée
