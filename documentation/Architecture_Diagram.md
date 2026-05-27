# Swasthya Mitra - Technical System Architecture

This document describes the high-level system architecture and data flows of the **Swasthya Mitra** AI-driven public health chatbot.

## Architectural Overview

Swasthya Mitra is organized as a decoupled, multi-platform client-server application:
1. **Frontend (Flutter UI Client)**: Compiles into Android, iOS, and Web. It handles localized UI views, local checklist persistence via `SharedPreferences`, date calculations, and interactive triage sliders.
2. **Backend (FastAPI REST Server)**: Built in Python. It encapsulates the pure-Python TF-IDF & Cosine Similarity search matching (RAG), the medical rule engines, regional threat databases, and response generators.

---

## Architecture Flowchart

```mermaid
graph TD
    %% Frontend Client
    subgraph Frontend [Flutter Client App]
        UI[Home Dashboard] -->|Consult| Chat[AI Chatbot Screen]
        UI -->|Assess| Checker[Symptom Triage Wizard]
        UI -->|Track| Scheduler[Vaccination Calendar]
        UI -->|Monitor| Outbreaks[Alert Center]
        
        Lang[Language Switcher] -.->|Global State: EN / HI / GU| UI
        Cache[(SharedPreferences)] <-->|Save Tracker State| Scheduler
    end

    %% Network Gateway
    Chat -->|HTTP POST /api/chat| Gateway[FastAPI REST API Gateway]
    Checker -->|HTTP POST /api/symptoms/check| Gateway
    Scheduler -->|HTTP POST /api/vaccinations/schedule| Gateway
    Outbreaks -->|HTTP GET /api/outbreaks| Gateway

    %% Backend Server
    subgraph Backend [FastAPI Application Server]
        Gateway --> RAG[RAG Retrieval Engine]
        Gateway --> SymptomEng[Clinical Triage Rules Engine]
        Gateway --> AlertEng[Regional Threats Engine]
        Gateway --> VaccineEng[Immunization Schedule Calculator]

        %% RAG Indexing
        RAG -->|Read & Tokenize| KB[(Validated Knowledge Base: Dengue, Malaria, WASH, COVID)]
        
        %% Response Synthesis
        RAG -->|Pass Top Chunks| Gen[Hybrid Response Generator]
        Gen -->|Local synthesis / Fallback| Templator[Rule-Based Response Templates]
        Gen -->|Active API Keys| LLM[Google Gemini / OpenAI GPT API]
    end

    %% Styles
    classDef client fill:#0D9488,stroke:#0F766E,color:#fff;
    classDef server fill:#1E293B,stroke:#0F172A,color:#fff;
    classDef db fill:#F59E0B,stroke:#D97706,color:#fff;
    
    class UI,Chat,Checker,Scheduler,Outbreaks,Lang,Cache client;
    class Gateway,RAG,SymptomEng,AlertEng,VaccineEng,Gen,Templator,LLM server;
    class KB db;
```

---

## Data Propagation Protocols

1. **RAG AI Chat Query Flow**:
   - The user inputs a health query (e.g. *"Dengue safety precautions"*).
   - The Flutter client determines the active locale and issues a `POST /api/chat` payload.
   - The FastAPI backend tokenizes the text, performs TF-IDF indexing, calculates Cosine Similarity scores against the verified knowledge base articles, and retrieves the top-matched paragraph chunks.
   - The `ResponseGenerator` either compiles a structured, clinical template containing explicit health disclaimers or completes a localized generation using cloud LLMs, citing the source files in the `'sources'` parameter.
   - The client parses the response and prints source badges (e.g. `dengue.md`) dynamically.

2. **Symptom Checker Triage Flow**:
   - The user inputs symptoms (checklists), severity weights (1-5), and duration.
   - The request compiles into a JSON payload and hits `POST /api/symptoms/check`.
   - The clinical checker computes a cumulative triage score. If dangerous symptoms (like *shortness of breath* or *active bleeding*) are flagged, or if the duration exceeds 7 days, it immediately tags the patient as **High Risk**, outputting red-coded emergency clinical guidelines.

3. **Vaccine Planner Flow**:
   - The child's date of birth (DOB) is parsed and sent via `POST /api/vaccinations/schedule`.
   - The backend runs date calculations following the standard National Immunization Schedule of India, adjusting vaccine due dates relative to the DOB.
   - The localized vaccination calendar is returned and displayed as an interactive vertical timeline where users check items off and store their state in offline storage.
