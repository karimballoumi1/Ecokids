# Guide du Jeu "Trouve le Mot"

## 📝 Description

"Trouve le Mot" est un nouveau jeu de lettres passionnant ajouté à l'application. Le joueur doit trouver le mot caché en sélectionnant les bonnes lettres parmi un ensemble de lettres mélangées, le tout contre la montre !

## 🎮 Caractéristiques Principales

### 30 Niveaux Progressifs
Le jeu comprend 30 niveaux avec une difficulté croissante :
- **Niveaux 1-5** : Facile (mots courts, temps généreux 45-55s)
- **Niveaux 6-10** : Facile-Moyen (mots moyens, 60-70s)
- **Niveaux 11-15** : Moyen (mots variés, 55-65s)
- **Niveaux 16-20** : Moyen-Difficile (mots plus longs, 65-80s)
- **Niveaux 21-25** : Difficile (mots complexes, 70-80s)
- **Niveaux 26-30** : Très Difficile (mots très longs, 85-95s)

### Chronomètre Adaptatif
Chaque niveau a un temps limite adapté à sa difficulté :
- Les mots courts ont moins de temps
- Les mots longs ont plus de temps
- Le chronomètre change de couleur selon l'urgence :
  - 🟢 Vert : Plus de 20 secondes
  - 🟠 Orange : Entre 10 et 20 secondes
  - 🔴 Rouge : Moins de 10 secondes

### Système de Score
- **Points de niveau** : 50 points × numéro du niveau
- **Bonus de temps** : 10 points × secondes restantes
- Score cumulatif sur tous les niveaux

### Système d'Indices
- Bouton "Indice" disponible à tout moment
- Coût : -10 secondes sur le chronomètre
- Affiche une description du mot à trouver

## 🎯 Comment Jouer

1. **Démarrage** : Cliquez sur "COMMENCER" pour lancer le niveau
2. **Sélection** : Tapez sur les lettres dans le bon ordre pour former le mot
3. **Effacer** : Utilisez le bouton "Effacer" pour recommencer votre sélection
4. **Indice** : Cliquez sur "Indice" si vous êtes bloqué (pénalité de -10s)
5. **Validation** : Le mot est automatiquement vérifié quand vous avez sélectionné assez de lettres
6. **Progression** : Passez au niveau suivant après avoir trouvé le mot

## 📊 Interface Utilisateur

### Écran Principal
- **Compteur de niveau** : Affiche le niveau actuel (1-30)
- **Nombre de lettres** : Indique combien de lettres compose le mot
- **Chronomètre** : Temps restant avec code couleur
- **Zone de mot** : Affiche les lettres sélectionnées
- **Grille de lettres** : Lettres mélangées à sélectionner (4 colonnes)
- **Boutons d'action** : Effacer et Indice

### Écran de Démarrage
- Numéro du niveau
- Temps alloué
- Bouton "COMMENCER"

### Dialogues
- **Niveau Réussi** : Affiche le mot, les points gagnés, le temps restant
- **Temps Écoulé** : Affiche le mot correct, option de réessayer
- **Jeu Terminé** : Félicitations et score final

## 🎨 Design

- **Couleur principale** : Violet profond (deepPurple)
- **Dégradé d'arrière-plan** : Du violet clair au blanc
- **Animations** : Transitions fluides sur les sélections de lettres
- **Ombres** : Effets d'élévation sur les cartes et boutons

## 📱 Intégration

Le jeu est accessible depuis :
- **Page d'accueil** : Section "Jeux" avec une carte dédiée
- **Badge "NOUVEAU"** : Indique qu'il s'agit d'un nouveau jeu
- **Icône** : `Icons.text_fields` pour représenter les lettres

## 🔧 Fichiers Techniques

### Fichier Principal
- `lib/pages/find_word_game_page.dart` : Page complète du jeu

### Intégration
- `lib/Views/widgets/games_section.dart` : Ajout de la carte du jeu dans la section jeux

## 🎯 Mots Inclus (Exemples)

- **Facile** : CHAT, FLEUR, SOLEIL, MAISON, ARBRE
- **Moyen** : JARDIN, NATURE, RIVIERE, MONTAGNE, PAPILLON
- **Difficile** : ELEPHANT, CROCODILE, TOURNESOL, CASCADE, VOLCAN
- **Très Difficile** : CHRYSANTHEME, RHINOCEROS, HIPPOPOTAME, BOUGAINVILLIER

## 🚀 Améliorations Futures Possibles

1. **Sauvegarde de progression** : Sauvegarder le niveau atteint
2. **Classement** : Tableau des meilleurs scores
3. **Thèmes** : Différentes catégories de mots (animaux, plantes, etc.)
4. **Multijoueur** : Mode compétition entre joueurs
5. **Récompenses** : Badges et trophées pour les accomplissements
6. **Niveaux bonus** : Niveaux secrets à débloquer
7. **Sons** : Effets sonores pour les actions
8. **Vibrations** : Retour haptique sur les interactions

## 📝 Notes de Développement

- Le jeu utilise `Timer` pour le chronomètre
- Les lettres sont mélangées avec `shuffle()`
- Des lettres supplémentaires sont ajoutées pour augmenter la difficulté
- Le nombre de lettres supplémentaires augmente avec le niveau
- Tous les textes sont en français
- Le jeu est entièrement responsive

## 🎮 Conseils pour les Joueurs

1. Lisez bien l'indice avant de commencer à sélectionner
2. Utilisez l'indice stratégiquement (coûte du temps)
3. Les niveaux faciles vous permettent d'accumuler des points
4. Restez calme même quand le chronomètre devient rouge
5. Effacez et recommencez si vous n'êtes pas sûr
6. Mémorisez les mots pour améliorer votre temps

Bon jeu ! 🎉
