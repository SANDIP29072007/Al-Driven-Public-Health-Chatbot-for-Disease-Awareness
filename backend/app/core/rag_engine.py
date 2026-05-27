import os
import re
import math
import urllib.request
import json
from typing import List, Dict, Tuple, Any

class RAGEngine:
    def __init__(self, kb_directory: str = None):
        if not kb_directory:
            # Resolve default directory relative to this file
            current_dir = os.path.dirname(os.path.abspath(__file__))
            self.kb_directory = os.path.join(current_dir, "..", "..", "knowledge_base")
        else:
            self.kb_directory = kb_directory
            
        self.documents: List[Dict[str, Any]] = []
        self.vocabulary: Dict[str, int] = {}
        self.idf: Dict[str, float] = {}
        self.document_vectors: List[Dict[int, float]] = []
        
        # Load API keys and state for Online Embedding Model
        self.gemini_key = os.getenv("GEMINI_API_KEY")
        self.gemini_base_url = os.getenv("GEMINI_BASE_URL", "https://generativelanguage.googleapis.com").rstrip("/")
        self.is_online = False
        self.document_embeddings: List[List[float]] = []
        
        # Stopwords to filter out for cleaner matching
        self.stopwords = {
            "a", "about", "above", "after", "again", "against", "all", "am", "an", "and", "any", "are", "arent", "as", 
            "at", "be", "because", "been", "before", "being", "below", "between", "both", "but", "by", "cant", "cannot", 
            "could", "couldnt", "did", "didnt", "do", "does", "doesnt", "doing", "dont", "down", "during", "each", "few", 
            "for", "from", "further", "had", "hadnt", "has", "hasnt", "have", "havent", "having", "he", "hed", "hell", 
            "hes", "her", "here", "heres", "hers", "herself", "him", "himself", "his", "how", "hows", "i", "id", "ill", 
            "im", "ive", "if", "in", "into", "is", "isnt", "it", "its", "itself", "lets", "me", "more", "most", "mustnt", 
            "my", "myself", "no", "nor", "not", "of", "off", "on", "once", "only", "or", "other", "ought", "our", "ours", 
            "ourselves", "out", "over", "own", "same", "shant", "she", "shed", "shell", "shes", "should", "shouldnt", "so", 
            "some", "such", "than", "that", "thats", "the", "their", "theirs", "them", "themselves", "then", "there", 
            "theres", "these", "they", "theyd", "theyll", "theyre", "theyve", "this", "those", "through", "to", "too", 
            "under", "until", "up", "very", "was", "wasnt", "we", "wed", "well", "were", "weve", "werent", "what", "whats", 
            "when", "whens", "where", "wheres", "which", "while", "who", "whos", "whom", "why", "whys", "with", "wont", 
            "would", "wouldnt", "you", "youd", "youll", "youre", "youve", "your", "yours", "yourself", "yourselves"
        }
        
        self.load_and_index()

    def tokenize(self, text: str) -> List[str]:
        # Convert to lowercase and match alphabetic words
        text = text.lower()
        words = re.findall(r'[a-z0-9]+', text)
        return [w for w in words if w not in self.stopwords and len(w) > 1]

    def load_and_index(self):
        """Loads markdown files, splits them into logical paragraph chunks, and builds the TF-IDF index."""
        if not os.path.exists(self.kb_directory):
            print(f"Knowledge base directory '{self.kb_directory}' not found. Initializing empty index.")
            return

        chunks = []
        # Walk through markdown files in knowledge base
        for filename in os.listdir(self.kb_directory):
            if filename.endswith(".md"):
                file_path = os.path.join(self.kb_directory, filename)
                with open(file_path, "r", encoding="utf-8") as f:
                    content = f.read()
                    
                # Normalize line endings
                content = content.replace("\r\n", "\n")
                
                # Split content into logical sections (paragraphs)
                raw_paragraphs = content.split("\n\n")
                current_section_title = "Overview"
                
                for paragraph in raw_paragraphs:
                    paragraph = paragraph.strip()
                    if not paragraph:
                        continue
                    
                    # Case 1: Heading line (e.g. # Header or ## Subheader) without body in same block
                    if paragraph.startswith("#") and "\n" not in paragraph:
                        current_section_title = paragraph.replace("#", "").strip()
                        continue
                    
                    # Case 2: Heading line combined with body text in the same double-newline block
                    if paragraph.startswith("#") and "\n" in paragraph:
                        lines = paragraph.split("\n")
                        header_line = lines[0]
                        current_section_title = header_line.replace("#", "").strip()
                        body_content = "\n".join(lines[1:]).strip()
                        if body_content:
                            chunks.append({
                                "source": filename,
                                "section": current_section_title,
                                "content": body_content
                            })
                        continue
                    
                    # Case 3: Standard text block/paragraph
                    chunks.append({
                        "source": filename,
                        "section": current_section_title,
                        "content": paragraph
                    })

        self.documents = chunks
        num_docs = len(self.documents)
        if num_docs == 0:
            return

        # 1. Build Vocabulary
        doc_tokens = []
        word_doc_counts = {}  # Tracks how many documents contain each word
        
        for doc in self.documents:
            tokens = self.tokenize(doc["content"] + " " + doc["section"])
            doc_tokens.append(tokens)
            
            # Count unique words in this document for IDF
            unique_tokens = set(tokens)
            for token in unique_tokens:
                word_doc_counts[token] = word_doc_counts.get(token, 0) + 1
                
        # Assign indices to words
        for token in word_doc_counts:
            self.vocabulary[token] = len(self.vocabulary)
            
        # 2. Calculate IDF for each vocabulary word
        for token, count in word_doc_counts.items():
            # Standard smooth IDF formula
            self.idf[token] = math.log((num_docs + 1) / (count + 0.5)) + 1.0

        # 3. Calculate TF-IDF vectors for documents
        self.document_vectors = []
        for i, tokens in enumerate(doc_tokens):
            vector = {}
            if not tokens:
                self.document_vectors.append(vector)
                continue
                
            # Token counts
            tf = {}
            for token in tokens:
                tf[token] = tf.get(token, 0) + 1
                
            # Compute TF-IDF
            total_tokens = len(tokens)
            for token, count in tf.items():
                vocab_id = self.vocabulary[token]
                # Normalized Term Frequency * Inverse Document Frequency
                tf_norm = count / total_tokens
                vector[vocab_id] = tf_norm * self.idf[token]
                
            self.document_vectors.append(vector)
            
        # Attempt to build online neural embeddings for semantic retrieval
        self._build_online_embeddings()

    def retrieve(self, query: str, top_k: int = 3) -> List[Tuple[Dict[str, Any], float]]:
        """Retrieves top_k document chunks relevant to the query. Uses online embeddings if available, with offline TF-IDF fallback."""
        if self.is_online:
            query_emb = self._get_query_embedding(query)
            if query_emb:
                scores = []
                q_mag = math.sqrt(sum(q**2 for q in query_emb))
                if q_mag > 0:
                    for i, doc_emb in enumerate(self.document_embeddings):
                        dot_prod = sum(q * d for q, d in zip(query_emb, doc_emb))
                        doc_mag = math.sqrt(sum(d**2 for d in doc_emb))
                        similarity = dot_prod / (q_mag * doc_mag) if doc_mag > 0 else 0.0
                        scores.append((self.documents[i], similarity))
                    
                    scores.sort(key=lambda x: x[1], reverse=True)
                    # Filter scores above a minimal neural similarity threshold (e.g. 0.3)
                    filtered_scores = [s for s in scores[:top_k] if s[1] > 0.3]
                    if filtered_scores:
                        return filtered_scores

        # Graceful Fallback: Local offline TF-IDF Cosine Similarity Matching
        query_tokens = self.tokenize(query)
        if not query_tokens or not self.vocabulary or not self.documents:
            return []

        # Create TF-IDF vector for the query
        query_tf = {}
        for token in query_tokens:
            query_tf[token] = query_tf.get(token, 0) + 1
            
        query_vector = {}
        total_q_tokens = len(query_tokens)
        for token, count in query_tf.items():
            if token in self.vocabulary:
                vocab_id = self.vocabulary[token]
                tf_norm = count / total_q_tokens
                query_vector[vocab_id] = tf_norm * self.idf[token]

        if not query_vector:
            return []

        # Compute query vector magnitude
        q_magnitude = math.sqrt(sum(val ** 2 for val in query_vector.values()))
        if q_magnitude == 0:
            return []

        scores = []
        for doc_id, doc_vector in enumerate(self.document_vectors):
            if not doc_vector:
                continue
                
            # Calculate dot product
            dot_product = 0.0
            for vocab_id, q_val in query_vector.items():
                if vocab_id in doc_vector:
                    dot_product += q_val * doc_vector[vocab_id]
            
            # Calculate document vector magnitude
            doc_magnitude = math.sqrt(sum(val ** 2 for val in doc_vector.values()))
            
            if doc_magnitude == 0:
                similarity = 0.0
            else:
                similarity = dot_product / (q_magnitude * doc_magnitude)
                
            # Boost score if query words match the document section header
            header_match = 0
            section_lower = self.documents[doc_id]["section"].lower()
            for token in query_tokens:
                if token in section_lower:
                    header_match += 1
            
            if header_match > 0:
                similarity += 0.2 * (header_match / len(query_tokens))

            scores.append((self.documents[doc_id], similarity))

        # Sort documents by similarity score in descending order
        scores.sort(key=lambda x: x[1], reverse=True)
        
        # Filter scores above a minimal match threshold (e.g. 0.05) to avoid unrelated chunks
        filtered_scores = [s for s in scores[:top_k] if s[1] > 0.02]
        return filtered_scores

    def _build_online_embeddings(self):
        """Compiles real online embeddings for all document chunks in a single batch REST call, with local file caching."""
        if not self.gemini_key or not self.documents:
            return
            
        # 1. Compute unique content hash of all documents to track changes
        doc_hash_content = ""
        for doc in self.documents:
            doc_hash_content += f"{doc['source']}|{doc['section']}|{doc['content']}\n"
        
        import hashlib
        current_hash = hashlib.md5(doc_hash_content.encode('utf-8')).hexdigest()
        
        # 2. Check if cache exists and matches
        current_dir = os.path.dirname(os.path.abspath(__file__))
        cache_path = os.path.join(current_dir, "embeddings_cache.json")
        
        if os.path.exists(cache_path):
            try:
                with open(cache_path, "r", encoding="utf-8") as f:
                    cache_data = json.load(f)
                if cache_data.get("hash") == current_hash and len(cache_data.get("embeddings", [])) == len(self.documents):
                    self.document_embeddings = cache_data["embeddings"]
                    self.is_online = True
                    print(f"RAGEngine: Loaded {len(self.documents)} semantic embeddings from local cache in 1ms!")
                    return
            except Exception as cache_err:
                print(f"RAGEngine: Loading cache failed ({cache_err}). Re-indexing online...")

        # 3. Not cached or changed -> Compile online using gemini-embedding-2
        url = f"{self.gemini_base_url}/v1beta/models/gemini-embedding-2:batchEmbedContents?key={self.gemini_key}"
        requests = []
        for doc in self.documents:
            text_to_embed = f"Section: {doc['section']}\nContent: {doc['content']}"
            requests.append({
                "model": "models/gemini-embedding-2",
                "content": {
                    "parts": [
                        {"text": text_to_embed}
                    ]
                },
                "task_type": "RETRIEVAL_DOCUMENT"
            })
            
        payload = {"requests": requests}
        
        try:
            req = urllib.request.Request(
                url,
                data=json.dumps(payload).encode('utf-8'),
                headers={'Content-Type': 'application/json'},
                method='POST'
            )
            # Add a moderate timeout for startup network call
            with urllib.request.urlopen(req, timeout=18) as response:
                res_data = json.loads(response.read().decode('utf-8'))
                embeddings = []
                for emb_res in res_data.get('embeddings', []):
                    embeddings.append(emb_res['values'])
                
                if len(embeddings) == len(self.documents):
                    self.document_embeddings = embeddings
                    self.is_online = True
                    
                    # Save to local cache
                    try:
                        with open(cache_path, "w", encoding="utf-8") as f:
                            json.dump({
                                "hash": current_hash,
                                "embeddings": embeddings
                            }, f)
                        print("RAGEngine: Saved newly compiled semantic embeddings to cache file.")
                    except Exception as save_err:
                        print(f"RAGEngine: Saving cache failed ({save_err})")
                        
                    print(f"RAGEngine: Successfully built online semantic embeddings for {len(self.documents)} documents!")
                else:
                    print("RAGEngine: Embedding count mismatch. Falling back to local offline TF-IDF.")
        except Exception as e:
            print(f"RAGEngine: Online embedding compilation failed ({e}). Operating in offline TF-IDF mode.")

    def _get_query_embedding(self, query: str) -> List[float]:
        """Generates online query vector embedding for semantic search comparisons."""
        url = f"{self.gemini_base_url}/v1beta/models/gemini-embedding-2:embedContent?key={self.gemini_key}"
        payload = {
            "model": "models/gemini-embedding-2",
            "content": {
                "parts": [
                    {"text": query}
                ]
            },
            "task_type": "RETRIEVAL_QUERY"
        }
        try:
            req = urllib.request.Request(
                url,
                data=json.dumps(payload).encode('utf-8'),
                headers={'Content-Type': 'application/json'},
                method='POST'
            )
            with urllib.request.urlopen(req, timeout=18) as response:
                res_data = json.loads(response.read().decode('utf-8'))
                return res_data['embedding']['values']
        except Exception as e:
            # Silent fallback to allow local matching to execute immediately
            return []
