# 🔧 Solution: Erreur de Connexion "No route to host"

## ❌ Problème
L'application affiche: **"Exception: Erreur de connexion: No route to host"**

## ✅ Cause
Le serveur FastAPI (serveur IA) n'est **pas démarré** ou n'est **pas accessible**.

## 🚀 Solution Rapide

### Étape 1: Démarrer le Serveur FastAPI

Ouvrez PowerShell et exécutez:

```powershell
cd C:\Users\karim\OneDrive\Desktop\dev_mobile_flutter\projet\fastapi_server
python main.py
```

**Vous devriez voir:**
```
Démarrage du serveur FastAPI...
Chargement du modèle GGUF...
✓ Modèle chargé avec succès!
INFO:     Uvicorn running on http://0.0.0.0:8000
```

### Étape 2: Vérifier la Connexion

Dans un autre terminal PowerShell:

```powershell
curl http://192.168.1.14:8000/
```

**Ou** ouvrez dans votre navigateur:
```
http://192.168.1.14:8000/docs
```

### Étape 3: Tester l'Application

1. Relancez l'application Flutter
2. Allez dans l'onglet **"Assistant IA"**
3. Envoyez un message: "Bonjour"
4. Attendez la réponse (peut prendre 10-30 secondes la première fois)

## 🔍 Vérifications Supplémentaires

### 1. Vérifier que le serveur existe

```powershell
dir C:\Users\karim\OneDrive\Desktop\dev_mobile_flutter\projet\fastapi_server\main.py
```

Si le fichier n'existe pas, le serveur n'a pas été créé.

### 2. Vérifier votre adresse IP

```powershell
ipconfig
```

Cherchez **"Adresse IPv4"** (exemple: 192.168.1.14)

### 3. Vérifier le pare-feu

Autorisez le port 8000:

```powershell
netsh advfirewall firewall add rule name="FastAPI_IA" dir=in action=allow protocol=TCP localport=8000
```

### 4. Vérifier que le téléphone est sur le même WiFi

- Le téléphone doit être sur le **même réseau WiFi** que votre PC
- Pas de données mobiles, uniquement WiFi

## 📱 Configuration de l'Application

L'adresse IP est configurée dans:
```
lib/services/ai_service.dart
```

Si votre IP a changé, modifiez:

```dart
// Pour Android
if (Platform.isAndroid) {
  return "http://VOTRE_IP:8000";  // Remplacez VOTRE_IP
}
```

## 🎯 Ordre de Démarrage Correct

1. **D'abord**: Démarrer le serveur FastAPI
2. **Ensuite**: Lancer l'application Flutter
3. **Enfin**: Tester le chat IA

## ⚠️ Erreurs Courantes

### "python: command not found"
Python n'est pas installé ou pas dans le PATH.

**Solution:**
```powershell
# Vérifier Python
python --version

# Si pas installé, télécharger depuis python.org
```

### "No module named 'fastapi'"
Les dépendances ne sont pas installées.

**Solution:**
```powershell
cd C:\Users\karim\OneDrive\Desktop\dev_mobile_flutter\projet\fastapi_server
pip install -r requirements.txt
```

### "Port 8000 already in use"
Le port est déjà utilisé.

**Solution:**
```powershell
# Trouver le processus
netstat -ano | findstr :8000

# Tuer le processus (remplacez PID par le numéro trouvé)
taskkill /PID <PID> /F
```

## 🔄 Alternative: Utiliser une IP Différente

Si `192.168.1.14` ne fonctionne pas:

1. Trouvez votre vraie IP:
```powershell
ipconfig
```

2. Modifiez `lib/services/ai_service.dart`:
```dart
if (Platform.isAndroid) {
  return "http://VOTRE_VRAIE_IP:8000";
}
```

3. Redémarrez l'application

## 📝 Checklist de Dépannage

- [ ] Le serveur FastAPI est démarré
- [ ] Le serveur affiche "Uvicorn running on http://0.0.0.0:8000"
- [ ] L'adresse IP dans ai_service.dart est correcte
- [ ] Le téléphone est sur le même WiFi que le PC
- [ ] Le pare-feu autorise le port 8000
- [ ] Vous pouvez accéder à http://VOTRE_IP:8000/docs dans le navigateur

## 🎉 Test de Fonctionnement

Une fois le serveur démarré, testez avec curl:

```powershell
curl -X POST http://192.168.1.14:8000/chat -H "Content-Type: application/json" -d "{\"prompt\":\"Bonjour\",\"stream\":false}"
```

Vous devriez recevoir une réponse JSON avec le message de l'IA.

---

**Si le problème persiste après ces étapes, vérifiez:**
1. Que le dossier `fastapi_server` existe
2. Que le fichier `main.py` existe dans ce dossier
3. Que Python et les dépendances sont installés
