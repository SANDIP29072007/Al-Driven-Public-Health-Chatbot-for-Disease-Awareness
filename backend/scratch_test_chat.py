import urllib.request
import json

url = "http://localhost:8089/api/chat"
payload = {
    "message": "i am feeling like hardatteck",
    "language": "en"
}

print("Querying chatbot API at http://localhost:8085/api/chat...")
try:
    req = urllib.request.Request(
        url,
        data=json.dumps(payload).encode('utf-8'),
        headers={'Content-Type': 'application/json'},
        method='POST'
    )
    with urllib.request.urlopen(req, timeout=15) as res:
        response_body = res.read().decode('utf-8')
        print("Success! Chatbot response:")
        print(json.dumps(json.loads(response_body), indent=2))
except urllib.error.HTTPError as e:
    print(f"HTTP Error {e.code}:")
    print(e.read().decode('utf-8'))
except Exception as e:
    print(f"Error querying backend: {e}")
