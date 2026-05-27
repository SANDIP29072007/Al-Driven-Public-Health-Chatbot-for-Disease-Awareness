import os
import json
import urllib.request
import urllib.parse
import urllib.error
from fastapi import FastAPI, Request, Response, HTTPException
from fastapi.middleware.cors import CORSMiddleware
from dotenv import load_dotenv

# Try to load environment variables from the root folder or local folder
load_dotenv(dotenv_path=os.path.join(os.path.dirname(__file__), "..", ".env"))
load_dotenv()

app = FastAPI(
    title="Gemini API Proxy Gateway",
    description="Microservice proxying all Google Gemini LLM and Embedding requests.",
    version="1.0.0"
)

# Enable CORS for cross-origin frontend testing
app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

GEMINI_API_KEY = os.getenv("GEMINI_API_KEY")

@app.get("/")
def index():
    """Simple status check endpoint."""
    return {
        "status": "online",
        "service": "Gemini API Proxy Gateway",
        "configured_api_key": f"{GEMINI_API_KEY[:6]}...{GEMINI_API_KEY[-4:]}" if GEMINI_API_KEY else "Missing"
    }

@app.api_route("/v1beta/{path:path}", methods=["GET", "POST", "PUT", "DELETE"])
async def catch_all_gemini_proxy(path: str, request: Request):
    """
    Catch-all proxy router. Intercepts any call matching `/v1beta/*`,
    injects or overrides the Gemini API Key, forwards the call to Google,
    and proxies back the response.
    """
    # 1. Parse and resolve the API key
    query_params = dict(request.query_params)
    client_key = query_params.get("key")
    resolved_key = client_key or GEMINI_API_KEY
    
    if not resolved_key:
        raise HTTPException(
            status_code=400,
            detail="Gemini API Key is missing. Set GEMINI_API_KEY in the environment or provide it in the query string."
        )
        
    # Inject/Overwrite the API key in query params
    query_params["key"] = resolved_key
    query_string = urllib.parse.urlencode(query_params)
    
    # 2. Build target URL
    target_url = f"https://generativelanguage.googleapis.com/v1beta/{path}?{query_string}"
    print(f"\n[PROXY] Incoming Request: {request.method} /v1beta/{path}")
    print(f"[PROXY] Forwarding to: https://generativelanguage.googleapis.com/v1beta/{path}")
    
    # 3. Read body if request carries payload
    body = None
    if request.method in ["POST", "PUT", "PATCH"]:
        body = await request.body()
        
    # Set headers
    headers = {
        "Content-Type": "application/json"
    }
    
    # 4. Perform the HTTP request to official Gemini API
    try:
        req = urllib.request.Request(
            target_url,
            data=body,
            headers=headers,
            method=request.method
        )
        with urllib.request.urlopen(req, timeout=15) as response:
            res_body = response.read()
            status_code = response.status
            print(f"[PROXY] Success: {status_code} OK")
            return Response(
                content=res_body,
                status_code=status_code,
                media_type="application/json"
            )
            
    except urllib.error.HTTPError as e:
        error_body = e.read().decode('utf-8')
        print(f"[PROXY] Error returned from Google Gemini API (HTTP {e.code}): {error_body}")
        try:
            error_json = json.loads(error_body)
            detail = error_json
        except Exception:
            detail = error_body
            
        raise HTTPException(status_code=e.code, detail=detail)
        
    except Exception as e:
        print(f"[PROXY] Unexpected error forwarding request: {str(e)}")
        raise HTTPException(status_code=500, detail=f"Proxy forwarding error: {str(e)}")
