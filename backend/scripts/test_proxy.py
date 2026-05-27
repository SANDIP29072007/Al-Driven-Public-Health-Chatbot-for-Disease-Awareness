import os
import json
import urllib.request
from dotenv import load_dotenv

# Load environmental configs from workspace root
load_dotenv(dotenv_path=os.path.join(os.path.dirname(__file__), "..", "..", ".env"))

def run_tests():
    proxy_url = os.getenv("GEMINI_BASE_URL", "http://localhost:8086")
    api_key = os.getenv("GEMINI_API_KEY")
    
    print("=" * 60)
    print("       NIROGI BHARAT - GEMINI API PROXY TEST SUITE       ")
    print("=" * 60)
    print(f"Proxy Target URL : {proxy_url}")
    print(f"Gemini API Key   : {api_key[:6]}...{api_key[-4:]}" if api_key else "Missing!")
    print("-" * 60)
    
    # Test 1: Check proxy health
    print("[TEST 1/3] Verifying Proxy Health Status...")
    try:
        with urllib.request.urlopen(proxy_url, timeout=3) as res:
            data = json.loads(res.read().decode('utf-8'))
            print(f"-> Response: {data}")
            print("-> [SUCCESS] Proxy is alive and healthy!\n")
    except Exception as e:
        print(f"-> [FAILURE] Proxy not reachable: {e}")
        print("   Make sure the proxy is running on port 8086!")
        return

    # Test 2: Test single embedding generation via proxy
    print("[TEST 2/3] Generating Semantic Embedding via Proxy...")
    emb_url = f"{proxy_url}/v1beta/models/gemini-embedding-2:embedContent?key={api_key}"
    payload = {
        "model": "models/gemini-embedding-2",
        "content": {
            "parts": [{"text": "Hello, World! Nirogi Bharat testing proxy."}]
        },
        "task_type": "RETRIEVAL_QUERY"
    }
    try:
        req = urllib.request.Request(
            emb_url,
            data=json.dumps(payload).encode('utf-8'),
            headers={'Content-Type': 'application/json'},
            method='POST'
        )
        with urllib.request.urlopen(req, timeout=10) as res:
            data = json.loads(res.read().decode('utf-8'))
            emb_values = data.get('embedding', {}).get('values', [])
            print(f"-> Embedding values generated: {len(emb_values)} dimensions")
            print(f"-> Preview: {emb_values[:5]}...")
            print("-> [SUCCESS] Embedding successfully generated via Proxy!\n")
    except Exception as e:
        print(f"-> [FAILURE] Embedding call failed: {e}")
        
    # Test 3: Test text content generation via proxy
    print("[TEST 3/3] Generating Text Completion via Proxy...")
    gen_url = f"{proxy_url}/v1beta/models/gemini-3.5-flash:generateContent?key={api_key}"
    payload = {
        "contents": [
            {
                "parts": [{"text": "Write a 1-sentence friendly greeting to a patient who has a mild fever."}]
            }
        ],
        "generationConfig": {
            "temperature": 0.2,
            "maxOutputTokens": 100
        }
    }
    try:
        req = urllib.request.Request(
            gen_url,
            data=json.dumps(payload).encode('utf-8'),
            headers={'Content-Type': 'application/json'},
            method='POST'
        )
        with urllib.request.urlopen(req, timeout=10) as res:
            data = json.loads(res.read().decode('utf-8'))
            text = data.get('candidates', [{}])[0].get('content', {}).get('parts', [{}])[0].get('text', '')
            print(f"-> Model Response:\n{text.strip()}")
            print("-> [SUCCESS] Content generation successfully completed via Proxy!\n")
    except Exception as e:
        print(f"-> [FAILURE] Content generation call failed: {e}")
        
    print("=" * 60)
    print("                    TEST SUITE COMPLETE                    ")
    print("=" * 60)

if __name__ == "__main__":
    run_tests()
