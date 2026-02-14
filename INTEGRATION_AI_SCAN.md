# Intégration AI avec le Scan de Plantes

## 📋 Vue d'ensemble

Ce document explique comment le système de scan de plantes a été intégré avec l'intelligence artificielle pour fournir des conseils personnalisés de traitement.

## 🏗️ Architecture

### Composants créés

1. **TreatmentAdviceModel** (`lib/JsonModels/treatment_advice_model.dart`)
   - Modèle de données pour stocker les conseils de traitement
   - Contient: classe détectée, niveau de confiance, conseils AI, timestamp

2. **TreatmentAdvisor** (`lib/services/treatment_advisor.dart`)
   - Service qui génère des conseils personnalisés via l'IA
   - Utilise `AIService` pour communiquer avec le backend
   - Fournit des conseils de secours en cas d'erreur

3. **ScanTab** (modifié - `lib/Views/tabs/scan_tab.dart`)
   - Interface utilisateur pour le scan
   - Intègre le flux complet: scan → détection → conseils AI

## 🔄 Flux de fonctionnement

```
1. Utilisateur sélectionne/prend une photo
   ↓
2. TMClassifier analyse l'image (TensorFlow Lite)
   ↓
3. Résultat de détection affiché (classe + confiance)
   ↓
4. TreatmentAdvisor génère des conseils via AI
   ↓
5. Conseils affichés à l'utilisateur
```

## 💡 Fonctionnalités

### Détection automatique
- Après la sélection d'une image, l'analyse démarre automatiquement
- Le modèle TensorFlow Lite identifie la classe de la plante/maladie
- Affichage du niveau de confiance (Haute/Moyenne/Faible)

### Conseils AI personnalisés
Les conseils générés incluent:
- 🔍 **Identification**: Confirmation de la classe détectée
- 📋 **Symptômes**: Signes caractéristiques à observer
- 💊 **Traitement**: Solutions biologiques et chimiques
- 🛡️ **Prévention**: Comment éviter le problème
- ⚠️ **Précautions**: Points importants à surveiller

### Gestion des erreurs
- Conseils de secours si l'API AI est indisponible
- Messages d'erreur clairs pour l'utilisateur
- Indicateur de chargement pendant la génération

## 🔧 Configuration requise

### Backend AI
Le système nécessite un serveur FastAPI avec les endpoints:
- `POST /chat` - Pour les conseils textuels
- `POST /analyze_image` - Pour l'analyse d'images (optionnel)

### Configuration de l'URL
Dans `TreatmentAdvisor`, l'URL du serveur est configurée via `AIService`:
```dart
final TreatmentAdvisor _advisor = TreatmentAdvisor();
// Utilise l'URL par défaut de AIService

// Ou avec URL personnalisée:
final TreatmentAdvisor _advisor = TreatmentAdvisor(
  aiService: AIService(baseUrlOverride: "http://votre-serveur:8000")
);
```

## 📝 Exemple d'utilisation

```dart
// Dans scan_tab.dart
final result = await _tm.classifyImageFromFile(path);

// Génération automatique des conseils
_getAIAdvice(result.label, result.confidence);
```

## 🎨 Interface utilisateur

L'interface est divisée en deux parties:
- **Gauche**: Aperçu de l'image scannée
- **Droite**: Résultats et conseils
  - Résultat de détection
  - Indicateur de chargement
  - Conseils AI détaillés

## 🚀 Améliorations futures possibles

1. **Historique des scans**
   - Sauvegarder les conseils dans une base de données
   - Permettre de consulter l'historique

2. **Mode streaming**
   - Afficher les conseils token par token
   - Utiliser `getAdviceStream()` au lieu de `getAdviceForDetection()`

3. **Personnalisation**
   - Adapter les conseils selon la région de l'utilisateur
   - Préférences bio/chimique pour les traitements

4. **Partage**
   - Exporter les conseils en PDF
   - Partager sur les réseaux sociaux

## 🔍 Débogage

### Vérifier la connexion AI
```dart
try {
  final advice = await _advisor.getAdviceForDetection(
    detectedClass: "test",
    confidence: 0.9,
  );
  print("Connexion OK: ${advice.aiAdvice}");
} catch (e) {
  print("Erreur de connexion: $e");
}
```

### Logs importants
- Vérifier que le modèle TensorFlow se charge correctement
- Vérifier l'URL du serveur AI dans les logs
- Surveiller les timeouts (120s pour l'analyse d'image)

## 📚 Dépendances

- `tflite_flutter`: Modèle de détection local
- `http`: Communication avec le serveur AI
- `image_picker`: Sélection/capture d'images
- `image`: Traitement d'images

## ⚙️ Variables d'environnement

Le système s'adapte automatiquement selon la plateforme:
- **Web**: `http://localhost:8000`
- **Android**: `http://10.0.2.2:8000`
- **iOS/Desktop**: `http://localhost:8000`

Pour personnaliser, utilisez `baseUrlOverride` dans `AIService`.
