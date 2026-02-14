# 🤖 Guide Complet - Serveur IA Local avec AceGPT-7B

## ✅ Modèle Téléchargé

Votre modèle AceGPT-7B-chat-GGUF est installé à:
```
C:\Users\karim\OneDrive\Desktop\dev_mobile_flutter\projet\models\abdullah\AceGPT-7B-chat-GGUF\
```

**Fichier principal**: `ggml-model-q5_k_m.gguf` (4.78 GB)

## 🚀 Démarrage Rapide

### Option 1: Script Automatique (Recommandé)

Double-cliquez sur:
```
📁 DEMARRER_SERVEUR_IA.bat
```

### Option 2: Installation Complète

Si c'est la première fois, utilisez:
```
📁 C:\Users\karim\OneDrive\Desktop\dev_mobile_flutter\projet\fastapi_server\INSTALLER_ET_DEMARRER.bat
```

Ce script va:
1. ✅ Vérifier Python
2. ✅ Créer un environnement virtuel
3. ✅ Installer toutes les dépendances
4. ✅ Démarrer le serveur

## 📋 Installation Manuelle (Si nécessaire)

### Étape 1: Installer les Dépendances

```powershell
cd C:\Users\karim\OneDrive\Desktop\dev_mobile_flutter\projet\fastapi_server

# Créer l'environnement virtuel
python -m venv venv

# Activer l'environnement
.\venv\Scripts\Activate.ps1

# Installer les dépendances
pip install -r requirements.txt
```

**⏳ L'installation prend 5-10 minutes** (surtout pour llama-cpp-python)

### Étape 2: Démarrer le Serveur

```powershell
python main.py
```

## 🎯 Ce que Vous Devriez Voir

```
============================================================
🤖 SERVEUR IA - AceGPT-7B-chat
============================================================
📡 API disponible sur: http://0.0.0.0:8000
📚 Documentation: http://0.0.0.0:8000/docs
📂 Modèle: AceGPT-7B-chat-GGUF (Q5_K_M)
============================================================

⚠️  IMPORTANT: Le chargement du modèle peut prendre 10-30 secondes...

============================================================
🚀 Démarrage du serveur FastAPI...
============================================================
📂 Chargement du modèle GGUF depuis:
   C:\Users\karim\OneDrive\Desktop\dev_mobile_flutter\projet\models\abdullah\AceGPT-7B-chat-GGUF\ggml-model-q5_k_m.gguf
⏳ Cela peut prendre quelques secondes...

llama_model_loader: loaded meta data with 20 key-value pairs and 291 tensors from model.gguf
llm_load_tensors: ggml ctx size =    0.15 MiB
llm_load_tensors:        CPU buffer size =  4783.00 MiB

✅ Modèle chargé avec succès!
============================================================
📡 Serveur prêt à recevoir des requêtes
============================================================
INFO:     Started server process [12345]
INFO:     Waiting for application startup.
INFO:     Application startup complete.
INFO:     Uvicorn running on http://0.0.0.0:8000 (Press CTRL+C to quit)
```

## ✅ Vérifications

### 1. Tester dans le Navigateur

Ouvrez: **http://localhost:8000/**

Vous devriez voir:
```json
{
  "message": "API du modèle IA opérationnelle - AceGPT-7B",
  "status": "running",
  "model": "AceGPT-7B-chat-GGUF (Q5_K_M)",
  "model_loaded": true
}
```

### 2. Documentation Interactive

Ouvrez: **http://localhost:8000/docs**

Vous verrez l'interface Swagger pour tester l'API.

### 3. Test avec curl

```powershell
curl -X POST http://localhost:8000/chat -H "Content-Type: application/json" -d "{\"prompt\":\"Bonjour, qui es-tu?\",\"stream\":false}"
```

Réponse attendue:
```json
{
  "response": "Bonjour! Je suis AceGPT, un assistant IA..."
}
```

## 📱 Configuration de l'Application Flutter

### Trouver Votre Adresse IP

```powershell
ipconfig
```

Cherchez **"Adresse IPv4"** (exemple: 192.168.1.14)

### Configurer l'Application

L'adresse IP est déjà configurée dans:
```
lib/services/ai_service.dart
```

Si votre IP a changé, modifiez ligne 23:
```dart
if (Platform.isAndroid) {
  return "http://192.168.1.14:8000";  // Remplacez par votre IP
}
```

## 🎮 Utiliser l'Application

### 1. Démarrer le Serveur

```
📁 DEMARRER_SERVEUR_IA.bat
```

Attendez le message: **"✅ Modèle chargé avec succès!"**

### 2. Lancer l'Application Flutter

```powershell
cd C:\Users\karim\OneDrive\Desktop\dev_mobile_flutter\flutter_sqlite_crud-master
flutter run
```

### 3. Tester le Chat IA

1. Ouvrez l'application sur votre téléphone
2. Allez dans **"Assistant IA"**
3. Tapez: **"Bonjour"**
4. Attendez 5-10 secondes pour la première réponse
5. Les réponses suivantes seront plus rapides!

## 🔧 Configuration Avancée

### Utiliser le GPU (Si disponible)

Modifiez `main.py` ligne 55:
```python
n_gpu_layers=35,  # Nombre de couches sur GPU (0 = CPU uniquement)
```

**Note**: Nécessite une carte NVIDIA avec CUDA

### Ajuster les Performances

Dans `main.py`:

```python
llm = Llama(
    model_path=MODEL_PATH,
    n_ctx=2048,          # Contexte (augmentez pour plus de mémoire)
    n_threads=4,         # Threads CPU (ajustez selon votre CPU)
    n_gpu_layers=0,      # Couches GPU
    n_batch=512,         # Taille du batch
    verbose=False
)
```

### Paramètres de Génération

Dans la fonction `chat()`:

```python
output = llm(
    prompt,
    max_tokens=512,      # Longueur max de la réponse
    temperature=0.7,     # Créativité (0.1-1.0)
    top_p=0.9,          # Diversité
    repeat_penalty=1.1,  # Éviter les répétitions
    stop=["###", "User:"],
    echo=False
)
```

## 📊 Ressources Système

### Utilisation Typique

- **RAM**: 5-6 GB
- **CPU**: 20-40% (4 threads)
- **Stockage**: 4.78 GB
- **Temps de chargement**: 10-30 secondes
- **Temps de réponse**: 2-10 secondes par message

### Recommandations

- **RAM minimum**: 8 GB
- **RAM recommandée**: 16 GB
- **CPU**: 4 cœurs ou plus
- **Stockage**: SSD recommandé

## 🐛 Résolution des Problèmes

### Erreur: "No module named 'llama_cpp'"

**Solution**:
```powershell
pip install llama-cpp-python
```

### Erreur: "Microsoft Visual C++ 14.0 is required"

**Solution**: Installez Visual Studio Build Tools
https://visualstudio.microsoft.com/visual-cpp-build-tools/

### Erreur: "Cannot find model file"

**Solution**: Vérifiez que le modèle existe:
```powershell
dir "C:\Users\karim\OneDrive\Desktop\dev_mobile_flutter\projet\models\abdullah\AceGPT-7B-chat-GGUF\ggml-model-q5_k_m.gguf"
```

### Le Serveur est Très Lent

**Solutions**:
1. Augmentez `n_threads` dans main.py
2. Réduisez `max_tokens` à 256
3. Fermez les autres applications
4. Utilisez un modèle plus petit (Q4 au lieu de Q5)

### Port 8000 Déjà Utilisé

**Solution**:
```powershell
# Trouver le processus
netstat -ano | findstr :8000

# Tuer le processus (remplacez PID)
taskkill /PID <PID> /F
```

### "Erreur de connexion: No route to host"

**Causes**:
1. Le serveur n'est pas démarré
2. L'IP dans l'app est incorrecte
3. Le téléphone n'est pas sur le même WiFi

**Solutions**:
1. Vérifiez que le serveur affiche "Uvicorn running"
2. Vérifiez l'IP avec `ipconfig`
3. Connectez le téléphone au même WiFi que le PC

### Pare-feu Bloque la Connexion

**Solution** (PowerShell Admin):
```powershell
netsh advfirewall firewall add rule name="FastAPI_AceGPT" dir=in action=allow protocol=TCP localport=8000
```

## 🔄 Mode Streaming vs Non-Streaming

### Non-Streaming (Par défaut)

L'application reçoit la réponse complète d'un coup.

**Avantages**: Simple, fiable
**Inconvénients**: Attente plus longue

### Streaming (Optionnel)

La réponse arrive mot par mot en temps réel.

**Avantages**: Réponse instantanée, meilleure UX
**Inconvénients**: Plus complexe

Pour activer le streaming dans l'app, modifiez `ai_service.dart`:
```dart
"stream": true  // Au lieu de false
```

## 📝 Logs et Débogage

### Voir les Logs du Serveur

Les logs s'affichent dans la console:
```
📨 Requête reçue: Bonjour, qui es-tu?...
✅ Réponse générée: Bonjour! Je suis AceGPT...
```

### Sauvegarder les Logs

```powershell
python main.py 2>&1 | Tee-Object -FilePath "server.log"
```

## 🎯 Endpoints API

### GET /
Vérifier le statut du serveur

### POST /chat
Envoyer un message
```json
{
  "prompt": "Votre message",
  "stream": false
}
```

### POST /analyze_image
Analyser une image
```json
{
  "image": "base64_encoded_image",
  "prompt": "Décris cette image"
}
```

## ✅ Checklist Avant de Démarrer

- [ ] Python 3.9+ installé
- [ ] Modèle GGUF présent (4.78 GB)
- [ ] Dépendances installées
- [ ] Au moins 8 GB de RAM disponible
- [ ] Port 8000 disponible
- [ ] Pare-feu configuré
- [ ] Téléphone sur le même WiFi

## 🎉 Prêt à Utiliser!

Une fois le serveur démarré avec succès:

1. ✅ Le serveur affiche "Modèle chargé avec succès!"
2. ✅ Vous pouvez accéder à http://localhost:8000/
3. ✅ L'application Flutter peut se connecter
4. ✅ Le chat IA fonctionne!

## 📚 Ressources

- **Documentation FastAPI**: https://fastapi.tiangolo.com/
- **llama-cpp-python**: https://github.com/abetlen/llama-cpp-python
- **AceGPT**: https://huggingface.co/FreedomIntelligence/AceGPT-7B-chat

---

**Support**: Si vous rencontrez des problèmes, vérifiez:
1. Les logs dans la console du serveur
2. Que le modèle est bien chargé
3. Que l'IP est correcte dans l'application
4. Que le téléphone est sur le même WiFi
