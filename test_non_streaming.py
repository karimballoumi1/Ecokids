import requests
import json

url = "http://localhost:8000/chat"
data = {
    "prompt": "Bonjour",
    "stream": False
}

print("🧪 Test sans streaming...")
print("=" * 60)

response = requests.post(url, json=data)

if response.status_code == 200:
    result = response.json()
    print("✅ Réponse reçue:")
    print(result.get('response', 'Pas de réponse'))
else:
    print(f"❌ Erreur: {response.status_code}")
    print(response.text)
