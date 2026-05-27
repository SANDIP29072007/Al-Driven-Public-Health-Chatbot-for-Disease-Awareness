import sys
import os

# Add backend directory to sys.path
sys.path.append(os.path.abspath(os.path.join(os.path.dirname(__file__), "..")))

from dotenv import load_dotenv
load_dotenv(os.path.abspath(os.path.join(os.path.dirname(__file__), "..", "..", ".env")))

from app.core.rag_engine import RAGEngine
from app.core.response_generator import ResponseGenerator
import time

print("Environment API key:", os.getenv("GEMINI_API_KEY"))

t0 = time.time()
rag = RAGEngine()
print(f"RAGEngine initialized in {time.time() - t0:.3f}s")
print(f"RAG Is Online: {rag.is_online}")
print(f"Total documents chunks: {len(rag.documents)}")

generator = ResponseGenerator(rag_engine=rag)

# Let's test a medical query that is NOT in the RAG local files
query = "What are the common symptoms of diabetes?"
print(f"\n--- Testing Query: '{query}' ---")
t1 = time.time()
res = generator.generate_response(query, language="en")
print(f"Response compiled in {time.time() - t1:.3f}s")
print("Response text:\n")
print(res["response"])
print("\nSources used:", res["sources"])
