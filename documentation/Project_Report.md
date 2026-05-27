# Swasthya Mitra - Project Engineering Report
**System Title:** Swasthya Mitra (AI-Driven Multilingual Public Health Chatbot & Triage Cockpit)  
**Engineering Domain:** Digital Health / Medical Informatics / AI-Assisted Clinical Triaging  
**Standards Compliance:** World Health Organization (WHO), Ministry of Health and Family Welfare (MoHFW) India, WASH Sanitary Hygiene Frameworks.

---

## 1. Executive Summary

**Swasthya Mitra** is a robust, lightweight, resource-efficient digital public health assistant designed to democratize access to verified medical guidelines across diverse linguistic populations in India. The system comprises a high-performance **FastAPI Python backend** featuring a custom, hallucination-free **Retrieval-Augmented Generation (RAG)** engine and clinical triage systems, paired with a highly responsive, premium **multi-platform Flutter frontend** optimized for iOS, Android, and Web.

By indexing validated medical articles locally and evaluating symptoms through standard, weighted clinical rules, Swasthya Mitra provides multilingual (English, Hindi, Gujarati) health consultations and childhood vaccination schedules. Crucially, the platform operates with an intelligent **hybrid offline service model**, seamlessly activating local client-side calculators and advisors if the cloud server is unreachable, ensuring continuous uptime in low-connectivity rural environments.

---

## 2. Problem Definition & Socio-Clinical Context

### 2.1 The Public Health Information Gap
Despite India's rapid digitization, rural populations continue to suffer from poor health outcomes due to:
*   **Widespread Health Misinformation:** During seasonal epidemic outbreaks (such as Dengue, Malaria, or Chikungunya), citizens rely on unverified social channels, resulting in high rates of self-medication with dangerous drugs.
*   **Linguistic Barriers:** Verified clinical bulletins and vaccine guidelines are primarily written in English, excluding over 85% of India's non-English speaking population.
*   **Infrastructure Overload:** Congestion at Primary Health Centers (PHCs) is exacerbated by patients with mild, self-limiting viral conditions who lack access to preliminary clinical risk assessments.
*   **Immunization Gaps:** Infant vaccination schedules (under the National Immunization Schedule of India) are complex, leading to missed or delayed critical immunization doses.

### 2.2 Clinical Safety Directives
To address these issues safely:
1.  **Hallucination Prevention:** Generative chatbots often fabricate medical advice. Swasthya Mitra restricts LLM queries using a local RAG vector engine that retrieves details exclusively from verified documents.
2.  **Explicit Clinical Disclaimers:** To prevent legal and medical liabilities, every consultation, symptom analysis, and vaccine schedule displays a prominent disclaimer emphasizing that the AI is an educational tool and *not* a clinical diagnostic device.
3.  **Strict Contraindication Alerts:** For critical conditions, the system warns against high-risk actions (e.g., explicitly advising against NSAIDs like Ibuprofen or Aspirin under suspected Dengue, which could worsen internal bleeding).

---

## 3. System Requirements & Specifications

### 3.1 Backend Specifications (FastAPI)
*   **REST API Gateway:** Fast JSON exchange with global CORS configurations.
*   **Pure-Python RAG Engine:** A dependency-free search indexer utilizing TF-IDF Vectorization and Cosine Similarity equations to index verified markdown articles, extracting logical section headings and paragraphs separately.
*   **Deterministic Rule Engines:** 
    *   **Triage Checker:** Computes risk categories (Low, Medium, High Risk) using clinical weights, durations, and dangerous symptoms.
    *   **Immunization Scheduler:** Generates full child vaccine calendars based on DOB relative offsets.
*   **Localization Layer:** Dynamic response generation and translation mapping for `en`, `hi`, and `gu`.

### 3.2 Frontend Specifications (Flutter)
*   **Premium Presentation Layer:** Material 3 UI design, glassmorphic container elements, custom timeline nodes, and premium Outfit typography.
*   **State-driven Localization:** Floating chip selector triggering instant redrawing of all layout text, input forms, and navigation buttons.
*   **Offline Checkbox Caching:** Toggling completed vaccines saves state to `SharedPreferences`, maintaining user progress across reboots.
*   **Resiliency Layer:** Dual-mode API integration with automatic client-side fallback simulators during connection losses.

---

## 4. Technical Architecture & Engineering Design

```
+--------------------------------------------------------------+
|                     FLUTTER MOBILE & WEB                     |
|  +--------------------------------------------------------+  |
|  |             Language Selector (EN/HI/GU)               |  |
|  +--------------------------------------------------------+  |
|  | AI Chat Screen  |  Symptom Triage  | Vaccine Scheduler  |  |
|  +-----------------+------------------+-------------------+  |
|  |           Local Offline Fallback Simulator             |  |
|  +--------------------------------------------------------+  |
|  |                  SharedPreferences Cache               |  |
|  +--------------------------------------------------------+  |
+------------------------------+-------------------------------+
                               | HTTP JSON REST
                               v
+--------------------------------------------------------------+
|                       FASTAPI SERVER                         |
|  +--------------------------------------------------------+  |
|  |                   REST API Endpoints                   |  |
|  +--------------------------------------------------------+  |
|  |      RAG Engine        |     Symptom Triage Engine     |  |
|  |   (TF-IDF + Cosine)    |      (Weighted Rules)         |  |
|  +------------------------+-------------------------------+  |
|  |   Outbreak Tracker     |    Vaccination Calculator     |  |
|  |    (Threat Feeds)      |      (India Offsets)          |  |
|  +------------------------+-------------------------------+  |
|  |               Hybrid Response Generator                |  |
|  |       (Local Templates / Cloud Gemini or OpenAI)       |  |
|  +--------------------------------------------------------+  |
|  |               Verified Knowledge Base                  |  |
|  |             (Dengue, Malaria, WASH, COVID)             |  |
|  +--------------------------------------------------------+  |
+--------------------------------------------------------------+
```

---

## 5. Detailed Component Implementation

### 5.1 Custom Pure-Python RAG Engine
To ensure high performance and lower deployment costs, we bypassed database dependencies (like ChromaDB or Pinecone) and built a mathematical RAG engine in pure Python.
1.  **Text Normalization:** Cleans text, removes punctuation, and tokenizes strings.
2.  **TF-IDF Indexing:** Calculates Term Frequency (TF) and Inverse Document Frequency (IDF) weights across all markdown paragraph chunks.
3.  **Semantic Matcher:** Converts user queries into TF-IDF vectors, calculates the Cosine Similarity angle against all indexed vectors:
    $$\text{Similarity} = \frac{A \cdot B}{\|A\| \|B\|}$$
4.  **Citations Tracker:** Packs matching source filenames (`dengue.md`, `malaria.md`) into response payloads, allowing the client to render verified source badges.

### 5.2 Weighted Symptom Triage Engine
Symptoms are classified into standard categories with clinical severity weights (1 to 5):
*   **High-Risk Red Flags (Weight 5):** `shortness_of_breath`, `chest_pain`, `bleeding`, `extreme_lethargy`.
*   **Medium-Risk Indicators (Weight 3):** `fever` (duration $\ge 3$ days), `joint_pain`, `rash`, `chills`.
*   **Low-Risk Symptoms (Weight 1):** `cough`, `runny_nose`, `sore_throat` (duration $< 3$ days).

*Triage Rules:*
*   **High Risk:** Triggered if any red-flag symptom is active, if cumulative severity exceeds 8, or if symptom duration $\ge 7$ days. Outputs emergency instructions: *"Seek immediate clinical evaluation at the nearest emergency department."*
*   **Medium Risk:** Triggered if fever is combined with joint pain, chills, or rash, or if duration $\ge 3$ days. Outputs clinical check guidelines: *"Consult a general physician within 24 hours for diagnostic testing."*
*   **Low Risk:** Common viral symptoms. Outputs home-care instructions: *"Rest, stay hydrated, and monitor symptoms."*

### 5.3 Indian National Immunization Schedule Calculator
Childhood vaccine due-dates are calculated based on birth date (DOB) using the following standard relative offsets:
1.  **BCG (Tuberculosis):** At Birth ($0$ days offset).
2.  **Hepatitis B Birth Dose:** At Birth ($0$ days offset).
3.  **OPV 0 (Polio):** At Birth ($0$ days offset).
4.  **Pentavalent 1 (DPT+HepB+Hib):** 6 Weeks ($42$ days offset).
5.  **OPV 1:** 6 Weeks ($42$ days offset).
6.  **Pentavalent 2:** 10 Weeks ($70$ days offset).
7.  **OPV 2:** 10 Weeks ($70$ days offset).
8.  **Pentavalent 3:** 14 Weeks ($98$ days offset).
9.  **OPV 3:** 14 Weeks ($98$ days offset).
10. **MR 1 (Measles-Rubella):** 9 Months ($270$ days offset).
11. **DPT Booster 1:** 16-24 Months ($480$ days offset).

---

## 6. Verification & Validation Metrics

The Swasthya Mitra platform was subjected to rigorous automated verification via `test_backend.py`. The suite verified all five backend business layers:

1.  **Test 1: RAG Engine & Cosine Similarity Match**
    *   *Result:* Successfully loaded and indexed 27 document sections from verified articles. A search query for "Dengue prevention" successfully matched `dengue.md` in the "Prevention and Control" section with a confidence score of 0.241.
2.  **Test 2: Response Generator Translation Pipeline**
    *   *Result:* Confirmed correct compilation of English templates, Hindi translations containing standard disclaimers ("अस्वीकरण"), and Gujarati equivalents ("અસ્વીકરણ").
3.  **Test 3: Triage Risk Level Matrix**
    *   *Result:* Shortness of breath was successfully appraised as **High Risk**. Fever with joint pain was evaluated as **Medium Risk**, and a mild cough was tagged as **Low Risk**.
4.  **Test 4: Vaccine Calendar Dates**
    *   *Result:* Input DOB of `2026-01-01` yielded BCG on `01 Jan 2026` (At Birth) and OPV 1 on `12 Feb 2026` (6 Weeks), matching standard calendar intervals.
5.  **Test 5: Regional Alerts Tracker Feed**
    *   *Result:* Successfully fetched local warnings and sorted epidemics by risk levels.

---

## 7. Deployment & Scalability Plan

To support nationwide scalability:
*   **Docker Containerization:** Separate production images for the FastAPI backend (`Dockerfile.backend`) and static Nginx serving compiled Flutter Web outputs, managed via `docker-compose.yml`.
*   **Reverse Proxy & SSL:** Nginx handles SSL termination and reverse-proxies API requests to the FastAPI backend.
*   **Ayushman Bharat Integration (ABDM):** Future roadmaps include integrating the vaccine planner with the Ayushman Bharat Digital Mission via secure health locker APIs to digitize immunization records.
*   **SMS Fallback Integration:** A planned Twilio/Govt SMS gateway will allow users in network-deprived areas to submit queries and receive RAG responses via SMS.
