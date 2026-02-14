# Guide de Test du Modèle IA dans l'Application

## Étapes pour tester le chat IA

### 1. Démarrer le serveur FastAPI

Ouvrez un terminal PowerShell et exécutez :

```powershell
cd C:\Users\karim\OneDrive\Desktop\dev_mobile_flutter\projet\fastapi_server
python main.py
```

Vous devriez voir :
```
Démarrage du serveur FastAPI...
Chargement du modèle GGUF...
✓ Modèle chargé avec succès!
INFO:     Uvicorn running on http://0.0.0.0:8000
```

### 2. Vérifier la connexion

Dans un autre terminal, testez l'API :

```powershell
curl http://192.168.1.14:8000/
```

Ou ouvrez dans votre navigateur : `http://192.168.1.14:8000/docs`

### 3. Lancer l'application Flutter

```powershell
cd C:\Users\karim\OneDrive\Desktop\dev_mobile_flutter\flutter_sqlite_crud-master
flutter run
```

### 4. Tester le chat

1. Dans l'application, accédez à l'onglet **"AI Chat"**
2. Vous verrez un message de bienvenue de l'assistant
3. Tapez un message dans le champ de texte en bas
4. Appuyez sur le bouton d'envoi (icône ✉️)
5. Attendez la réponse du modèle (cela peut prendre quelques secondes)

### Exemples de messages à tester

- "Bonjour, comment vas-tu ?"
- "Quelle est la capitale de la France ?"
- "Explique-moi ce qu'est l'intelligence artificielle"
- "Raconte-moi une courte histoire"

## Configuration réseau

### Trouver votre adresse IP

**Windows :**
```powershell
ipconfig
```
Cherchez "Adresse IPv4" (ex: 192.168.1.14)

**L'adresse est déjà configurée dans :**
- `lib/services/ai_service.dart` : ligne 8
- Valeur actuelle : `http://192.168.1.14:8000`

### Si vous devez changer l'adresse IP

Modifiez le fichier `lib/services/ai_service.dart` :

```dart
final String baseUrl = "http://VOTRE_NOUVELLE_IP:8000";
```

## Résolution des problèmes

### Erreur : "Erreur de connexion au serveur"

**Causes possibles :**
1. Le serveur FastAPI n'est pas démarré
2. L'adresse IP est incorrecte
3. Le pare-feu bloque la connexion
4. Le téléphone n'est pas sur le même réseau WiFi

**Solutions :**
```powershell
# Vérifier que le serveur est actif
curl http://192.168.1.14:8000/

# Autoriser le port dans le pare-feu Windows
netsh advfirewall firewall add rule name="FastAPI" dir=in action=allow protocol=TCP localport=8000
```

### Erreur : "Délai de connexion dépassé"

Le modèle prend trop de temps à répondre.

**Solutions :**
- Attendez plus longtemps (première requête peut prendre 30-60 secondes)
- Réduisez `max_tokens` dans `main.py` (ligne 88)
- Utilisez un modèle plus petit

### Le serveur plante au démarrage

**Erreur : "Aucun fichier .gguf trouvé"**

Vérifiez que le chemin du modèle est correct dans `main.py` ligne 20 :
```python
MODEL_PATH = r"C:\Users\karim\OneDrive\Desktop\dev_mobile_flutter\projet\models\abdullah\AceGPT-7B-chat-GGUF"
```

### Messages ne s'affichent pas

1. Vérifiez les logs du serveur pour voir si la requête arrive
2. Vérifiez les logs Flutter avec `flutter logs`
3. Testez l'API directement avec curl

## Fonctionnalités de l'interface

### Boutons disponibles

- **Bouton Effacer (🗑️)** : Supprime tout l'historique du chat
- **Bouton Envoyer (✉️)** : Envoie le message au modèle
- **Indicateur de chargement** : S'affiche pendant que le modèle génère la réponse

### Apparence des messages

- **Messages utilisateur** : Bulles vertes alignées à droite
- **Messages assistant** : Bulles grises alignées à gauche
- **Message de bienvenue** : Affiché automatiquement au démarrage

## Performance attendue

### Temps de réponse typiques

- **Première requête** : 30-60 secondes (chargement du modèle)
- **Requêtes suivantes** : 5-20 secondes (selon la longueur)
- **CPU uniquement** : Plus lent
- **Avec GPU** : Beaucoup plus rapide

### Optimisation

Pour améliorer la vitesse, dans `main.py` :

```python
# Réduire le nombre de tokens générés
max_tokens=150,  # au lieu de 300

# Augmenter les threads CPU
n_threads=8,  # au lieu de 4

# Activer le GPU (si disponible)
n_gpu_layers=35,  # au lieu de 0
```

## Commandes utiles

### Redémarrer le serveur
```powershell
# Arrêter avec Ctrl+C puis relancer
python main.py
```

### Voir les logs en temps réel
```powershell
# Dans le terminal du serveur, vous verrez chaque requête
```

### Tester l'API manuellement
```powershell
curl -X POST http://192.168.1.14:8000/chat -H "Content-Type: application/json" -d "{\"prompt\": \"Test\"}"
```

## Prochaines étapes

1. ✅ Configuration du serveur FastAPI
2. ✅ Intégration avec Flutter
3. ✅ Interface de chat fonctionnelle
4. 🔄 Analyse d'images (à implémenter)
5. 🔄 Historique persistant (optionnel)
6. 🔄 Support multi-utilisateurs (optionnel)

## Support

Si vous rencontrez des problèmes :
1. Vérifiez les logs du serveur
2. Vérifiez les logs Flutter
3. Testez l'API avec curl
4. Vérifiez la configuration réseau
