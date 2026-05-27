import os
import urllib.request
import json
from dotenv import load_dotenv

load_dotenv(os.path.abspath(os.path.join(os.path.dirname(__file__), "..", "..", ".env")))
gemini_key = os.getenv("GEMINI_API_KEY")

def test_model(model_name, use_search=False):
    print(f"\n--- Testing {model_name} (Search: {use_search}) ---")
    url = f"https://generativelanguage.googleapis.com/v1beta/models/{model_name}:generateContent?key={gemini_key}"
    payload = {
        "contents": [
            {
                "parts": [
                    {"text": "What are the common symptoms of diabetes?"}
                ]
            }
        ],
        "generationConfig": {
            "temperature": 0.2,
            "maxOutputTokens": 100
        }
    }
    if use_search:
        payload["tools"] = [{"google_search": {}}]
        
    try:
        req = urllib.request.Request(
            url,
            data=json.dumps(payload).encode('utf-8'),
            headers={'Content-Type': 'application/json'},
            method='POST'
        )
        with urllib.request.urlopen(req) as response:
            res = json.loads(response.read().decode('utf-8'))
            print("Success!")
            print(res['candidates'][0]['content']['parts'][0]['text'][:200] + "...")
            return True
    except Exception as e:
        print("Failed:", e)
        if hasattr(e, 'read'):
            try:
                print("Details:", e.read().decode('utf-8'))
            except:
                pass
        return False

# Test combinations
test_model("gemini-2.5-flash", use_search=True)
test_model("gemini-2.5-flash", use_search=False)
test_model("gemini-2.0-flash", use_search=True)
test_model("gemini-2.0-flash", use_search=False)
test_model("gemini-3.5-flash", use_search=False)
