import requests
import json

url = "http://192.168.1.17:8000/chat"
data = {
    "prompt": "Bonjour, comment vas-tu?",
    "stream": True
}

print("🧪 Test du streaming...")
print("=" * 60)

response = requests.post(url, json=data, stream=True)

if response.status_code == 200:
    print("✅ Connexion établie, réception des tokens:\n")
    accumulated = ""
    for line in response.iter_lines():
        if line:
            line_str = line.decode('utf-8')
            if line_str.startswith('data: '):
                data_str = line_str[6:]
                try:
                    parsed = json.loads(data_str)
                    if 'token' in parsed:
                        token = parsed['token']
                        accumulated += token
                        print(token, end='', flush=True)
                    elif parsed.get('done'):
                        print("\n\n✅ Streaming terminé!")
                        break
                except json.JSONDecodeError:
                    pass
    
    print(f"\n\n📝 Texte complet reçu:\n{accumulated}")
else:
    print(f"❌ Erreur: {response.status_code}")
    print(response.text)
