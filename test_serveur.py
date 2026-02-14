import requests
import json

print("="*60)
print("TEST DU SERVEUR IA")
print("="*60)

# Test 1: Vérifier que le serveur répond
print("\n[1/3] Test de connexion au serveur...")
try:
    response = requests.get("http://localhost:8000/", timeout=5)
    print(f"✓ Statut: {response.status_code}")
    print(f"✓ Réponse: {response.json()}")
except Exception as e:
    print(f"✗ Erreur: {e}")
    exit(1)

# Test 2: Envoyer un message simple
print("\n[2/3] Test d'envoi de message...")
try:
    response = requests.post(
        "http://localhost:8000/chat",
        json={"prompt": "Bonjour, réponds juste 'Salut!'", "stream": False},
        timeout=30
    )
    print(f"✓ Statut: {response.status_code}")
    if response.status_code == 200:
        data = response.json()
        print(f"✓ Réponse du modèle: {data.get('response', 'Pas de réponse')}")
    else:
        print(f"✗ Erreur: {response.text}")
except Exception as e:
    print(f"✗ Erreur: {e}")
    exit(1)

# Test 3: Vérifier depuis l'IP réseau
print("\n[3/3] Test depuis l'IP réseau (192.168.1.20)...")
try:
    response = requests.get("http://192.168.1.20:8000/", timeout=5)
    print(f"✓ Statut: {response.status_code}")
    print(f"✓ Accessible depuis le réseau!")
except Exception as e:
    print(f"✗ Erreur: {e}")
    print("⚠ Le serveur n'est pas accessible depuis le réseau")
    print("→ Configurez le pare-feu!")

print("\n" + "="*60)
print("TESTS TERMINÉS")
print("="*60)
