import os
import urllib.request
import json
from dotenv import load_dotenv

load_dotenv(os.path.abspath(os.path.join(os.path.dirname(__file__), "..", "..", ".env")))
gemini_key = os.getenv("GEMINI_API_KEY")

print("--- Testing gemini-embedding-2 ---")
emb_url = f"https://generativelanguage.googleapis.com/v1beta/models/gemini-embedding-2:embedContent?key={gemini_key}"
emb_payload = {
    "model": "models/gemini-embedding-2",
    "content": {
        "parts": [
            {"text": "Hello, world!"}
        ]
    },
    "task_type": "RETRIEVAL_QUERY"
}

try:
    req = urllib.request.Request(
        emb_url,
        data=json.dumps(emb_payload).encode('utf-8'),
        headers={'Content-Type': 'application/json'},
        method='POST'
    )
    with urllib.request.urlopen(req) as response:
        res = json.loads(response.read().decode('utf-8'))
        vector = res['embedding']['values']
        print(f"Success! Vector dimension: {len(vector)}")
except Exception as e:
    print("Embedding failed:", e)
    if hasattr(e, 'read'):
        print("Details:", e.read().decode('utf-8'))

print("\n--- Testing gemini-3.5-flash with Google Search ---")
gen_url = f"https://generativelanguage.googleapis.com/v1beta/models/gemini-3.5-flash:generateContent?key={gemini_key}"
gen_payload = {
    "contents": [
        {
            "parts": [
                {"text": "What are the latest treatments for type 2 diabetes?"}
            ]
        }
    ],
    "tools": [
        {
            "google_search": {}
        }
    ],
    "generationConfig": {
        "temperature": 0.2,
        "maxOutputTokens": 400
    }
}

try:
    req = urllib.request.Request(
        gen_url,
        data=json.dumps(gen_payload).encode('utf-8'),
        headers={'Content-Type': 'application/json'},
        method='POST'
    )
    with urllib.request.urlopen(req) as response:
        res = json.loads(response.read().decode('utf-8'))
        print("Success! Generated content summary:")
        print(res['candidates'][0]['content']['parts'][0]['text'][:300] + "...")
        metadata = res.get('candidates', [{}])[0].get('groundingMetadata', {})
        if metadata:
            print("Grounding metadata queries:", metadata.get('webSearchQueries'))
except Exception as e:
    print("Generation failed:", e)
    if hasattr(e, 'read'):
        print("Details:", e.read().decode('utf-8'))
