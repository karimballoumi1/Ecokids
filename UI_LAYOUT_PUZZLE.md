# 🎨 Guide Visuel de l'Interface - Jeu de Puzzle Nature

## 📱 Vue d'Ensemble de l'Interface

### 1. Onglet Home (Écran Principal)

```
┌─────────────────────────────────────┐
│  ☰  Notes                        ⚙️ │ ← AppBar
├─────────────────────────────────────┤
│                                     │
│  ┌───────────────────────────────┐ │
│  │  🔍  Search                   │ │ ← Barre de recherche
│  └───────────────────────────────┘ │
│                                     │
│  🎮 Jeux de Puzzle Nature          │ ← Titre de section
│  Résolvez des puzzles inspirés     │ ← Sous-titre
│  de la nature                       │
│                                     │
│  ┌──────┐ ┌──────┐ ┌──────┐       │
│  │ LVL1 │ │ LVL2 │ │ LVL3 │  →    │ ← Liste horizontale
│  │ 🦋   │ │ 🌊   │ │ ⛰️   │       │   de niveaux
│  │ 2x2  │ │ 2x2  │ │ 3x3  │       │
│  └──────┘ └──────┘ └──────┘       │
│                                     │
│  📝 Vos Notes                       │ ← Section notes
│  ┌───────────────────────────────┐ │
│  │ Note 1                    🗑️  │ │
│  │ Date: 10/11/2025             │ │
│  └───────────────────────────────┘ │
│  ┌───────────────────────────────┐ │
│  │ Note 2                    🗑️  │ │
│  │ Date: 09/11/2025             │ │
│  └───────────────────────────────┘ │
│                                     │
├─────────────────────────────────────┤
│  🏠  📷  🤖  🎬                    │ ← Bottom Navigation
└─────────────────────────────────────┘
         ⬆️ Vous êtes ici
```

---

## 🎮 Cartes de Niveau (Détail)

### Carte de Niveau (Vue Détaillée)

```
┌──────────────────────────┐
│ ┌──────┐                 │
│ │Niveau│                 │ ← Badge de niveau
│ │  1   │                 │
│ └──────┘                 │
│                          │
│         🦋               │ ← Icône thématique
│                          │
│  Butterfly Garden        │ ← Titre du niveau
│                          │
│  🔲 2x2  ⭐ Très Facile │ ← Info (Grille + Difficulté)
└──────────────────────────┘
```

### Dégradés de Couleurs par Niveau

```
Niveau 1-2:  🟢🟢 Vert
Niveau 3:    🔵🔵 Teal
Niveau 4:    🔵🔵 Bleu
Niveau 5:    🟢🟢 Vert clair
Niveau 6:    🟡🟠 Cyan
Niveau 7:    🟠🟠 Ambre-Orange
Niveau 8:    🟢🟢 Vert foncé
Niveau 9:    🟣🟣 Violet
Niveau 10:   🔵🔵 Indigo
```

---

## 🧩 Page de Jeu (Écran de Puzzle)

### Layout Complet

```
┌─────────────────────────────────────┐
│  ←  Butterfly Garden           ↻    │ ← AppBar avec Retour et Rafraîchir
├─────────────────────────────────────┤
│                                     │
│  ┌────────┐ ┌────────┐ ┌────────┐ │
│  │   ⭐   │ │   👆   │ │   🔲   │ │ ← Cartes d'information
│  │   1    │ │   0    │ │  2x2   │ │
│  │ Niveau │ │Mouvmts │ │ Grille │ │
│  └────────┘ └────────┘ └────────┘ │
│                                     │
│         ┌─────────────────┐        │
│         │ ┌─────┬─────┐   │        │
│         │ │ 🌿1 │ 🌸2 │   │        │ ← Grille de puzzle
│         │ ├─────┼─────┤   │        │   (2x2 dans cet exemple)
│         │ │ 🌊3 │     │   │        │
│         │ └─────┴─────┘   │        │
│         └─────────────────┘        │
│                                     │
│  Déplacez les tuiles pour          │ ← Instructions
│  reconstituer l'ordre numérique    │
│                                     │
└─────────────────────────────────────┘
```

### Tuile (Vue Détaillée)

```
┌──────────┐
│          │
│    🌿    │ ← Icône nature
│          │
│    1     │ ← Numéro
│          │
└──────────┘
  Couleur de fond
```

---

## 🎯 Différentes Tailles de Grille

### Grille 2×2 (Niveaux 1-2)
```
┌─────┬─────┐
│  1  │  2  │
├─────┼─────┤
│  3  │     │ ← Case vide
└─────┴─────┘
4 tuiles
```

### Grille 3×3 (Niveaux 3-5)
```
┌────┬────┬────┐
│ 1  │ 2  │ 3  │
├────┼────┼────┤
│ 4  │ 5  │ 6  │
├────┼────┼────┤
│ 7  │ 8  │    │ ← Case vide
└────┴────┴────┘
9 tuiles
```

### Grille 4×4 (Niveaux 6-8)
```
┌───┬───┬───┬───┐
│ 1 │ 2 │ 3 │ 4 │
├───┼───┼───┼───┤
│ 5 │ 6 │ 7 │ 8 │
├───┼───┼───┼───┤
│ 9 │10 │11 │12 │
├───┼───┼───┼───┤
│13 │14 │15 │   │ ← Case vide
└───┴───┴───┴───┘
16 tuiles
```

### Grille 5×5 (Niveaux 9-10)
```
┌──┬──┬──┬──┬──┐
│1 │2 │3 │4 │5 │
├──┼──┼──┼──┼──┤
│6 │7 │8 │9 │10│
├──┼──┼──┼──┼──┤
│11│12│13│14│15│
├──┼──┼──┼──┼──┤
│16│17│18│19│20│
├──┼──┼──┼──┼──┤
│21│22│23│24│  │ ← Case vide
└──┴──┴──┴──┴──┘
25 tuiles
```

---

## 🏆 Dialogue de Victoire

```
┌─────────────────────────────────┐
│                                 │
│         🎉 Félicitations!       │
│                                 │
│  Vous avez terminé le puzzle!   │
│                                 │
│  Niveau: 1                      │
│  Mouvements: 15                 │
│                                 │
│  ┌─────────┐    ┌─────────┐   │
│  │ Retour  │    │ Rejouer │   │
│  └─────────┘    └─────────┘   │
│                                 │
└─────────────────────────────────┘
```

---

## 🎨 Palette de Couleurs

### Couleurs des Tuiles (Nature)

```
🟢 Vert Clair    (Green.shade300)
🟢 Vert Moyen    (Green.shade400)
🟢 Vert Foncé    (Green.shade500)
🔵 Bleu Clair    (Blue.shade300)
🔵 Bleu Moyen    (Blue.shade400)
🟤 Marron        (Brown.shade300)
🔵 Teal          (Teal.shade300)
🟢 Vert Lime     (LightGreen.shade400)
```

### Couleurs des Cartes de Niveau

```
Niveau 1:  🟢 → 🟢 (Green 400 → 700)
Niveau 2:  🔵 → 🔵 (Teal 400 → 700)
Niveau 3:  🔵 → 🔵 (Blue 400 → 700)
Niveau 4:  🟢 → 🟢 (LightGreen 400 → 700)
Niveau 5:  🔵 → 🔵 (Cyan 400 → 700)
Niveau 6:  🟡 → 🟠 (Amber 400 → Orange 700)
Niveau 7:  🟢 → 🟢 (Green 600 → 900)
Niveau 8:  🟣 → 🟣 (Purple 400 → 700)
Niveau 9:  🔵 → 🔵 (Indigo 400 → 700)
Niveau 10: 🔵 → 🔵 (Blue 600 → 900)
```

---

## 📐 Dimensions et Espacements

### Cartes de Niveau
```
Largeur:  160px
Hauteur:  200px
Marge:    6px (horizontal)
Rayon:    16px (coins arrondis)
```

### Grille de Puzzle
```
Taille:   90% de la largeur d'écran
Bordure:  3px (vert foncé)
Rayon:    12px (coins arrondis)
Espacement entre tuiles: 2px
```

### Cartes d'Information
```
Padding:  16px (horizontal), 12px (vertical)
Élévation: 4 (ombre)
```

---

## 🔄 États Visuels

### État Normal (Tuile)
```
┌──────────┐
│          │
│    🌿    │
│          │
│    1     │
│          │
└──────────┘
Couleur: Normale
Bordure: Blanche (1px)
```

### État Vide (Case Vide)
```
┌──────────┐
│          │
│          │
│          │
│          │
│          │
└──────────┘
Couleur: Gris clair
Pas d'icône ni de texte
```

### État Appuyé (Feedback Visuel)
```
┌──────────┐
│          │
│    🌿    │ ← Légère animation
│          │   (Flutter gère automatiquement)
│    1     │
│          │
└──────────┘
```

---

## 🎭 Icônes Utilisées

### Icônes de Niveaux
```
Niveau 1:  🦋 (flutter_dash)
Niveau 2:  💧 (water)
Niveau 3:  ⛰️  (terrain)
Niveau 4:  🌊 (waves)
Niveau 5:  🏖️  (beach_access)
Niveau 6:  ☀️  (wb_sunny)
Niveau 7:  🌲 (forest)
Niveau 8:  🌙 (nights_stay)
Niveau 9:  💧 (water_drop)
Niveau 10: 📊 (waterfall_chart)
```

### Icônes de Tuiles (Rotation)
```
🌿 (eco)
🌸 (local_florist)
🏞️  (park)
🌲 (forest)
💧 (water_drop)
☀️  (wb_sunny)
☁️  (cloud)
🐾 (pets)
🐛 (bug_report)
```

### Icônes d'Interface
```
⭐ (star)       - Niveau
👆 (touch_app)  - Mouvements
🔲 (grid_on)    - Grille
↻  (refresh)    - Rafraîchir
←  (arrow_back) - Retour
🔍 (search)     - Recherche
🎮 (games)      - Section jeux
```

---

## 📱 Responsive Design

### Petit Écran (< 400px)
```
Carte de niveau: 140px largeur
Grille de puzzle: 85% largeur écran
Taille icône: 30px
Taille texte: 14px
```

### Écran Moyen (400-600px)
```
Carte de niveau: 160px largeur
Grille de puzzle: 90% largeur écran
Taille icône: 40px
Taille texte: 16px
```

### Grand Écran (> 600px)
```
Carte de niveau: 180px largeur
Grille de puzzle: 80% largeur écran (max 600px)
Taille icône: 50px
Taille texte: 18px
```

---

## 🎬 Animations et Transitions

### Navigation vers le Jeu
```
Carte de Niveau
      ↓
   [Tap]
      ↓
MaterialPageRoute (slide transition)
      ↓
Page de Jeu
```

### Mouvement de Tuile
```
État Initial
      ↓
   [Tap]
      ↓
setState() - Mise à jour instantanée
      ↓
Nouvelle Position
```

### Dialogue de Victoire
```
Puzzle Résolu
      ↓
_checkCompletion()
      ↓
showDialog() - Fade in
      ↓
Dialogue de Victoire
```

---

## 🎨 Thème et Style

### Typographie
```
Titre Section:     22px, Bold
Sous-titre:        14px, Regular, Gris
Titre Niveau:      16px, Bold, Blanc
Info Niveau:       12px, Regular, Blanc 90%
Numéro Tuile:      20% de taille tuile, Bold, Blanc
Instructions:      16px, Italic, Gris 70%
```

### Ombres
```
Carte de Niveau:
  - Couleur: Noir 20%
  - Flou: 8px
  - Offset: (0, 4)

Grille de Puzzle:
  - Couleur: Noir 20%
  - Flou: 10px
  - Offset: (0, 5)

Carte d'Info:
  - Élévation: 4
```

---

## 🔍 Détails Visuels

### Bordures
```
Grille de Puzzle:  3px, Vert foncé
Tuile:             1px, Blanc
Carte de Niveau:   Aucune (dégradé)
```

### Coins Arrondis
```
Carte de Niveau:   16px
Grille de Puzzle:  12px
Barre de Recherche: 8px
Carte d'Info:      4px (par défaut)
```

### Opacité
```
Icône de fond (carte): 10%
Texte info niveau:     90%
Instructions:          70%
```

---

## ✨ Résumé Visuel

L'interface du jeu de puzzle nature est conçue pour être:

- **🎨 Attrayante**: Couleurs vives et dégradés nature
- **📱 Responsive**: S'adapte à toutes les tailles d'écran
- **🎯 Intuitive**: Navigation claire et simple
- **⚡ Fluide**: Transitions et animations douces
- **🌿 Thématique**: Design cohérent avec le thème nature

---

*Guide créé pour faciliter la compréhension et la personnalisation de l'interface utilisateur*
