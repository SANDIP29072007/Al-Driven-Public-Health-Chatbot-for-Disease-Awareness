import os
import urllib.request
import json
from dotenv import load_dotenv

load_dotenv(os.path.abspath(os.path.join(os.path.dirname(__file__), "..", "..", ".env")))
gemini_key = os.getenv("GEMINI_API_KEY")

print("Key length:", len(gemini_key) if gemini_key else 0)
url = f"https://generativelanguage.googleapis.com/v1beta/models?key={gemini_key}"

try:
    req = urllib.request.Request(url, method='GET')
    with urllib.request.urlopen(req) as response:
        res = json.loads(response.read().decode('utf-8'))
        print("Success! Available models:")
        for model in res.get('models', []):
            print(f"- {model['name']}")
except Exception as e:
    print("Failed to list models:", e)
    if hasattr(e, 'read'):
        try:
            print("Error details:", e.read().decode('utf-8'))
        except:
            pass
