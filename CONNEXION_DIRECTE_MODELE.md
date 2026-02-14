# 🎯 Connexion Directe au Modèle GGUF (Sans LM Studio)

## ✅ Solution: Utiliser ctransformers

**ctransformers** est une bibliothèque Python légère qui charge directement les modèles GGUF, **sans compilation complexe**!

---

## 📦 Installation

### Étape 1: Installer ctransformers

Dans PowerShell:

```powershell
cd C:\Users\karim\OneDrive\Desktop\dev_mobile_flutter\projet\fastapi_server
pip install ctransformers
```

⏱️ **Temps d'installation: 1-2 minutes** (beaucoup plus rapide que llama-cpp-python!)

### Étape 2: Vérifier l'Installation

```powershell
python -c "from ctransformers import AutoModelForCausalLM; print('✅ Installation réussie!')"
```

---

## 🚀 Démarrage du Serveur

### Utiliser le Serveur avec ctransformers

```powershell
cd C:\Users\karim\OneDrive\Desktop\dev_mobile_flutter\projet\fastapi_server
python main_ctransformers.py
```

### Ce que Vous Devriez Voir

```
============================================================
🤖 SERVEUR IA - Connexion Directe au Modèle GGUF
============================================================
📡 API: http://0.0.0.0:8000
📚 Documentation: http://0.0.0.0:8000/docs
📂 Modèle: AceGPT-7B-chat-GGUF (Q5_K_M)
🔧 Backend: ctransformers
============================================================

⚠️  Le chargement du modèle peut prendre 10-30 secondes...

============================================================
🚀 Démarrage du serveur FastAPI...
============================================================
📂 Chargement du modèle GGUF depuis:
   C:\Users\karim\OneDrive\Desktop\dev_mobile_flutter\projet\models\abdullah\AceGPT-7B-chat-GGUF\ggml-model-q5_k_m.gguf
⏳ Chargement en cours...

✅ Modèle chargé avec succès!
============================================================
📡 Serveur prêt à recevoir des requêtes
============================================================
INFO:     Uvicorn running on http://0.0.0.0:8000
```

---

## ✅ Vérification

### 1. Tester l'API

Ouvrez: **http://localhost:8000/**

Réponse attendue:
```json
{
  "message": "API du modèle IA opérationnelle - AceGPT-7B Direct",
  "status": "running",
  "model": "AceGPT-7B-chat-GGUF (Q5_K_M)",
  "model_loaded": true,
  "backend": "ctransformers"
}
```

### 2. Tester le Chat

```powershell
curl -X POST http://localhost:8000/chat -H "Content-Type: application/json" -d "{\"prompt\":\"Bonjour, qui es-tu?\",\"stream\":false}"
```

### 3. Documentation Interactive

Ouvrez: **http://localhost:8000/docs**

---

## 📱 Utiliser avec l'Application Flutter

### 1. Démarrer le Serveur

```powershell
cd C:\Users\karim\OneDrive\Desktop\dev_mobile_flutter\projet\fastapi_server
python main_ctransformers.py
```

Attendez: **"✅ Modèle chargé avec succès!"**

### 2. Lancer l'Application

Dans un **nouveau** terminal PowerShell:

```powershell
cd C:\Users\karim\OneDrive\Desktop\dev_mobile_flutter\flutter_sqlite_crud-master
flutter run
```

### 3. Tester le Chat IA

1. Ouvrez l'application sur votre téléphone
2. Allez dans **"Assistant IA"**
3. Envoyez un message: **"Bonjour"**
4. Attendez la réponse (5-10 secondes)

---

## ⚙️ Configuration du Modèle

Dans `main_ctransformers.py`, vous pouvez ajuster:

```python
llm = AutoModelForCausalLM.from_pretrained(
    MODEL_PATH,
    model_type='llama',      # Type de modèle
    gpu_layers=0,            # 0 = CPU, augmentez pour GPU
    context_length=2048,     # Taille du contexte
    threads=4                # Nombre de threads CPU
)
```

### Utiliser le GPU (Si disponible)

```python
gpu_layers=35,  # Nombre de couches sur GPU
```

**Note**: Nécessite une carte NVIDIA avec CUDA

### Ajuster les Performances

```python
threads=8,           # Plus de threads = plus rapide (selon votre CPU)
context_length=4096, # Plus de contexte = plus de mémoire
```

---

## 🔧 Paramètres de Génération

Dans la fonction `chat()`:

```python
response_text = llm(
    prompt,
    max_new_tokens=512,      # Longueur max de la réponse
    temperature=0.7,         # Créativité (0.1-1.0)
    top_p=0.9,              # Diversité
    repetition_penalty=1.1,  # Éviter les répétitions
    stop=["###", "User:"]    # Mots d'arrêt
)
```

---

## 📊 Comparaison des Solutions

| Solution | Installation | Difficulté | Performances |
|----------|-------------|------------|--------------|
| **ctransformers** | 1-2 min | ⭐ Facile | ⭐⭐⭐ Bon |
| llama-cpp-python | 10-15 min | ⭐⭐⭐ Difficile | ⭐⭐⭐⭐ Excellent |
| LM Studio | 2 min | ⭐ Très facile | ⭐⭐⭐ Bon |
| Ollama | 2 min | ⭐ Très facile | ⭐⭐⭐ Bon |

**Recommandation**: **ctransformers** est le meilleur compromis!

---

## 🐛 Résolution des Problèmes

### Erreur: "No module named 'ctransformers'"

```powershell
pip install ctransformers
```

### Erreur: "Cannot load model"

Vérifiez le chemin du modèle dans `main_ctransformers.py` ligne 25:
```python
MODEL_PATH = r"C:\Users\karim\OneDrive\Desktop\dev_mobile_flutter\projet\models\abdullah\AceGPT-7B-chat-GGUF\ggml-model-q5_k_m.gguf"
```

### Le Serveur est Lent

1. Augmentez `threads` (ligne 48)
2. Réduisez `max_new_tokens` à 256
3. Fermez les autres applications

### Erreur: "Port 8000 already in use"

```powershell
# Trouver le processus
netstat -ano | findstr :8000

# Tuer le processus
taskkill /PID <PID> /F
```

---

## 📋 Commandes Résumées

### Installation Complète

```powershell
# Aller dans le dossier
cd C:\Users\karim\OneDrive\Desktop\dev_mobile_flutter\projet\fastapi_server

# Installer toutes les dépendances
pip install fastapi uvicorn[standard] python-multipart pydantic pillow ctransformers

# Démarrer le serveur
python main_ctransformers.py
```

### Démarrage Rapide (Après installation)

```powershell
cd C:\Users\karim\OneDrive\Desktop\dev_mobile_flutter\projet\fastapi_server
python main_ctransformers.py
```

---

## ✅ Avantages de ctransformers

✅ **Installation rapide** - Pas de compilation
✅ **Connexion directe** - Pas besoin de LM Studio
✅ **Léger** - Moins de dépendances
✅ **Compatible GGUF** - Fonctionne avec votre modèle
✅ **Facile à configurer** - Code simple
✅ **Bon support** - Documentation claire

---

## 🎯 Fichiers Créés

- **`main_ctransformers.py`** - Serveur avec connexion directe au modèle
- **`requirements_simple.txt`** - Dépendances simplifiées

---

## 🚀 Prochaines Étapes

1. ✅ Installer ctransformers
2. ✅ Démarrer le serveur avec `python main_ctransformers.py`
3. ✅ Vérifier sur http://localhost:8000/
4. ✅ Lancer l'application Flutter
5. ✅ Tester le chat IA

---

## 💡 Astuce

Pour un démarrage encore plus rapide, créez un script batch:

**`DEMARRER_SERVEUR_DIRECT.bat`**:
```batch
@echo off
cd C:\Users\karim\OneDrive\Desktop\dev_mobile_flutter\projet\fastapi_server
python main_ctransformers.py
pause
```

Double-cliquez dessus pour démarrer le serveur!

---

**C'est la solution la plus simple pour une connexion directe au modèle!** 🎉
