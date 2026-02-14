import requests
import json
import time

url = "http://192.168.1.17:8000/chat"
data = {
    "prompt": "Dis moi bonjour en une phrase",
    "stream": True
}

print("🧪 Test du streaming avec debug...")
print("=" * 60)
print(f"URL: {url}")
print(f"Data: {data}")
print("=" * 60)

try:
    response = requests.post(url, json=data, stream=True, timeout=30)
    
    print(f"Status Code: {response.status_code}")
    print(f"Headers: {dict(response.headers)}")
    print("=" * 60)
    
    if response.status_code == 200:
        print("✅ Connexion établie\n")
        print("Réception des données brutes:")
        print("-" * 60)
        
        accumulated = ""
        token_count = 0
        
        for line in response.iter_lines(decode_unicode=True):
            if line:
                print(f"RAW LINE: {repr(line)}")
                
                if line.startswith('data: '):
                    data_str = line[6:]
                    print(f"  -> DATA: {repr(data_str)}")
                    
                    try:
                        parsed = json.loads(data_str)
                        print(f"  -> PARSED: {parsed}")
                        
                        if 'token' in parsed:
                            token = parsed['token']
                            accumulated += token
                            token_count += 1
                            print(f"  -> TOKEN #{token_count}: {repr(token)}")
                        elif parsed.get('done'):
                            print("  -> DONE signal reçu")
                            break
                        elif 'error' in parsed:
                            print(f"  -> ERROR: {parsed['error']}")
                            break
                    except json.JSONDecodeError as e:
                        print(f"  -> JSON ERROR: {e}")
        
        print("-" * 60)
        print(f"\n✅ Streaming terminé!")
        print(f"📊 Tokens reçus: {token_count}")
        print(f"📝 Texte complet:\n{accumulated}")
    else:
        print(f"❌ Erreur HTTP: {response.status_code}")
        print(f"Response: {response.text}")
        
except Exception as e:
    print(f"❌ Exception: {type(e).__name__}: {e}")
    import traceback
    traceback.print_exc()
