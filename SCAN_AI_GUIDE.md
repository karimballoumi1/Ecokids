# Guide d'utilisation - Scan avec Conseils AI

## 🎯 Fonctionnalité

Le système de scan intègre maintenant l'intelligence artificielle pour fournir des conseils personnalisés après chaque détection de plante ou maladie.

## 📱 Comment utiliser

### 1. Scanner une plante
- Ouvrez l'onglet **Scan** dans l'application
- Choisissez entre:
  - 📷 **Caméra**: Prendre une nouvelle photo
  - 🖼️ **Galerie**: Sélectionner une photo existante

### 2. Analyse automatique
L'application effectue automatiquement:
1. **Détection locale** (TensorFlow Lite)
   - Identification de la classe
   - Calcul du niveau de confiance
   
2. **Génération de conseils AI**
   - Analyse approfondie par l'IA
   - Conseils personnalisés de traitement

### 3. Résultats affichés

```
📊 Résultat du scan

🏷️ Classe détectée: [Nom de la maladie/plante]
📈 Confiance: [X.X]%
✅ Haute confiance

━━━━━━━━━━━━━━━━━━━━
🤖 CONSEILS AI
━━━━━━━━━━━━━━━━━━━━

🔍 Identification: ...
📋 Symptômes: ...
💊 Traitement recommandé: ...
🛡️ Prévention: ...
⚠️ Précautions: ...
```

## ⚙️ Configuration

### Prérequis
1. **Modèle TensorFlow Lite**
   - Fichier: `lib/im/model.tflite`
   - Labels: `lib/im/labels.txt`

2. **Serveur AI Backend**
   - URL par défaut: `http://localhost:8000`
   - Endpoint requis: `POST /chat`

### Personnaliser l'URL du serveur

Modifiez dans `scan_tab.dart`:

```dart
final TreatmentAdvisor _advisor = TreatmentAdvisor(
  aiService: AIService(baseUrlOverride: "http://votre-ip:8000")
);
```

## 🔧 Niveaux de confiance

| Niveau | Seuil | Signification |
|--------|-------|---------------|
| ✅ Haute | > 70% | Détection très fiable |
| ⚠️ Moyenne | 40-70% | Détection probable |
| ❌ Faible | < 40% | Détection incertaine |

## 💡 Conseils fournis par l'IA

### 1. 🔍 Identification
Confirmation et détails sur la classe détectée

### 2. 📋 Symptômes
Signes caractéristiques à observer sur la plante

### 3. 💊 Traitement recommandé
- Solutions biologiques (naturelles)
- Solutions chimiques (si nécessaire)
- Dosages et fréquences

### 4. 🛡️ Prévention
Mesures pour éviter le problème à l'avenir

### 5. ⚠️ Précautions
Points importants à surveiller

## 🚨 Gestion des erreurs

### Si l'IA n'est pas disponible
Le système fournit automatiquement des **conseils de secours** génériques:
- Observation de la plante
- Actions recommandées de base
- Conseils de prévention généraux

### Messages d'erreur possibles
- ❌ **Erreur de connexion**: Vérifiez l'URL du serveur
- ⏱️ **Timeout**: Le serveur met trop de temps à répondre
- 🔌 **Serveur indisponible**: Le backend AI n'est pas accessible

## 📊 Flux de traitement

```mermaid
graph TD
    A[Photo sélectionnée] --> B[Analyse TensorFlow Lite]
    B --> C[Résultat: Classe + Confiance]
    C --> D[Affichage résultat]
    D --> E[Appel API AI]
    E --> F{Succès?}
    F -->|Oui| G[Conseils personnalisés]
    F -->|Non| H[Conseils de secours]
    G --> I[Affichage final]
    H --> I
```

## 🎨 Interface

### Zone gauche
- Aperçu de l'image scannée
- Redimensionnement automatique

### Zone droite
- Résultat de la détection
- Indicateur de chargement (⏳)
- Conseils AI détaillés

## 🔄 Améliorations futures

- [ ] Historique des scans
- [ ] Export PDF des conseils
- [ ] Mode streaming (affichage progressif)
- [ ] Partage sur réseaux sociaux
- [ ] Traduction multilingue
- [ ] Mode hors ligne avec cache

## 📞 Support

En cas de problème:
1. Vérifiez que le serveur AI est démarré
2. Vérifiez l'URL dans la configuration
3. Consultez les logs de l'application
4. Vérifiez la connexion réseau

## 🎓 Exemple de prompt envoyé à l'IA

```
Tu es un expert en agriculture et en santé des plantes. 

J'ai scanné une plante et mon système de détection a identifié: "Mildiou"
Niveau de confiance de la détection: 85.3%

Fournis-moi des conseils détaillés et pratiques sur:
1. 🔍 Identification: Confirme ce que représente cette classe détectée
2. 📋 Symptômes: Quels sont les signes caractéristiques à observer
3. 💊 Traitement recommandé: Solutions biologiques et chimiques si nécessaire
4. 🛡️ Prévention: Comment éviter ce problème à l'avenir
5. ⚠️ Précautions: Points importants à surveiller

Sois concis mais complet. Utilise des emojis pour rendre la lecture agréable.
```

## 📚 Fichiers modifiés/créés

### Nouveaux fichiers
- `lib/JsonModels/treatment_advice_model.dart`
- `lib/services/treatment_advisor.dart`
- `INTEGRATION_AI_SCAN.md`
- `SCAN_AI_GUIDE.md`

### Fichiers modifiés
- `lib/Views/tabs/scan_tab.dart`

## ✅ Checklist de déploiement

- [ ] Modèle TensorFlow Lite présent
- [ ] Labels.txt configuré
- [ ] Serveur AI démarré
- [ ] URL correcte dans la config
- [ ] Test avec plusieurs images
- [ ] Gestion des erreurs vérifiée
