import os
import uvicorn
from fastapi import FastAPI, Query, HTTPException, Form, Response
from fastapi.middleware.cors import CORSMiddleware
from dotenv import load_dotenv
from app.core.nlp_parser import NLPParser
from app.core.health_data import HealthData

# Load environmental configs
load_dotenv()

# Import core business engines
from app.models import (
    ChatRequest, ChatResponse,
    SymptomCheckRequest, SymptomCheckResponse,
    VaccinationScheduleRequest, VaccinationScheduleResponse,
    OutbreaksResponse
)
from app.core.rag_engine import RAGEngine
from app.core.response_generator import ResponseGenerator
from app.core.symptom_checker import SymptomChecker
from app.core.vaccination_scheduler import VaccinationScheduler
from app.core.outbreak_alerts import OutbreakAlerts

# Instantiate FastAPI application with smart metadata
app = FastAPI(
    title="Nirogi Bharat Public Health Backend",
    description="AI-driven public health chatbot, disease awareness, symptom triager, and national vaccination scheduler.",
    version="1.0.0"
)

# Enable CORS for all origins, methods, and headers to facilitate Flutter Multi-platform networking (Android, iOS, Web)
app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

# Global variables for singletons
rag_engine = None
response_generator = None

@app.on_event("startup")
def startup_event():
    global rag_engine, response_generator
    # Resolve folders dynamically relative to this file
    current_dir = os.path.dirname(os.path.abspath(__file__))
    kb_dir = os.path.abspath(os.path.join(current_dir, "..", "knowledge_base"))
    
    # Initialize engines on startup
    print(f"Initializing RAG Database from: {kb_dir}")
    rag_engine = RAGEngine(kb_directory=kb_dir)
    response_generator = ResponseGenerator(rag_engine=rag_engine)
    print("Nirogi Bharat Business Engines ready.")

@app.get("/")
def health_check():
    """Service health-check query."""
    return {
        "status": "online",
        "service": "Nirogi Bharat Backend",
        "supported_languages": ["en", "hi", "gu"],
        "rag_loaded_documents": len(rag_engine.documents) if rag_engine else 0
    }

@app.post("/api/chat", response_model=ChatResponse)
def handle_chat_query(req: ChatRequest):
    """
    RAG-driven chatbot endpoint. Searches local health articles,
    performs semantic analysis, and responds in the selected language.
    """
    if not response_generator:
        raise HTTPException(status_code=500, detail="Service engines not initialized.")
    
    try:
        # Perform Rasa/Dialogflow-style NLP analysis
        nlp_analysis = NLPParser.parse(req.message)
        detected_lang = nlp_analysis["language"]
        
        # Determine language choice prioritizing automatic detection
        target_lang = detected_lang if detected_lang in ["hi", "gu"] else req.language

        result = response_generator.generate_response(
            query=req.message,
            language=target_lang,
            persona=req.persona
        )
        
        # Synced Patient profile integration
        abdm_card = HealthData.get_profile()

        return ChatResponse(
            response=result["response"],
            language=result["language"],
            sources=result["sources"],
            nlp=nlp_analysis,
            abdm=abdm_card
        )
    except Exception as e:
        raise HTTPException(status_code=500, detail=f"Response generation error: {str(e)}")

@app.post("/api/symptoms/check", response_model=SymptomCheckResponse)
def handle_symptom_check(req: SymptomCheckRequest):
    """
    Symptom-checking and clinical risk triaging endpoint.
    Computes risk score and details warnings, guidelines, and safety disclaimers.
    """
    try:
        triage_report = SymptomChecker.assess_symptoms(
            symptoms=req.symptoms,
            severity=req.severity,
            duration_days=req.duration_days,
            language=req.language
        )
        return SymptomCheckResponse(
            risk_level=triage_report["risk_level"],
            assessment=triage_report["assessment"],
            advice=triage_report["advice"],
            disclaimer=triage_report["disclaimer"]
        )
    except Exception as e:
        raise HTTPException(status_code=500, detail=f"Symptom appraisal error: {str(e)}")

@app.post("/api/vaccinations/schedule", response_model=VaccinationScheduleResponse)
def handle_vaccination_schedule(req: VaccinationScheduleRequest):
    """
    National Immunization Schedule date calculator.
    Produces dates for recommended childhood shots relative to the date of birth.
    """
    try:
        immunization_list = VaccinationScheduler.calculate_schedule(
            birth_date_str=req.birth_date,
            language=req.language
        )
        return VaccinationScheduleResponse(
            birth_date=req.birth_date,
            schedule=immunization_list
        )
    except Exception as e:
        raise HTTPException(status_code=500, detail=f"Vaccination scheduler error: {str(e)}")

@app.get("/api/outbreaks", response_model=OutbreaksResponse)
def handle_outbreaks_feed(language: str = Query("en", description="Language of outbreaks summary ('en', 'hi', 'gu')")):
    """
    Active regional public health threats and epidemics feed.
    """
    try:
        active_threats = OutbreakAlerts.get_alerts(language=language)
        return OutbreaksResponse(alerts=active_threats)
    except Exception as e:
        raise HTTPException(status_code=500, detail=f"Outbreak tracker feed error: {str(e)}")

# ==========================================
# WHATSAPP & SMS TWILIO WEBHOOK ENDPOINT
# ==========================================

@app.post("/api/twilio/webhook")
def handle_twilio_webhook(
    Body: str = Form(..., description="Message text payload from Twilio"),
    From: str = Form(..., description="Sender cell number (prefixed with whatsapp: if WhatsApp channel)"),
    To: str = Form(..., description="Twilio receiver number")
):
    """
    Core Twilio Webhook processor for SMS and WhatsApp.
    Parses intent & entities, generates localized RAG answers, 
    and packages replies inside standard XML TwiML wrappers.
    """
    if not response_generator:
        return Response(
            content="<?xml version='1.0' encoding='UTF-8'?><Response><Message>Nirogi Bharat: Public health services are temporarily offline. Please try again soon.</Message></Response>",
            media_type="application/xml"
        )
    
    try:
        # 1. Rasa/Dialogflow-style NLP analysis
        nlp_analysis = NLPParser.parse(Body)
        lang = nlp_analysis["language"]

        # 2. Run the response engine
        result = response_generator.generate_response(query=Body, language=lang)
        reply_text = result["response"]

        # Ensure citations/sources are printed at the end of the text
        if result["sources"]:
            citations_str = "\n\nSources: " + ", ".join(result["sources"])
            reply_text += citations_str

        # 3. Format as TwiML
        from xml.sax.saxutils import escape
        escaped_reply = escape(reply_text)
        twiml_xml = f"""<?xml version="1.0" encoding="UTF-8"?>
<Response>
    <Message>{escaped_reply}</Message>
</Response>"""
        return Response(content=twiml_xml, media_type="application/xml")
    except Exception as e:
        from xml.sax.saxutils import escape
        error_msg = escape(f"Nirogi Bharat encountered a processing error: {str(e)}")
        twiml_error = f"""<?xml version="1.0" encoding="UTF-8"?>
<Response>
    <Message>{error_msg}</Message>
</Response>"""
        return Response(content=twiml_error, media_type="application/xml")

# ==========================================
# PATIENT PROFILE & HEALTH DATA RECORD LOCKER
# ==========================================

@app.get("/api/health/profile")
def get_patient_profile():
    """Fetches ABDM-compliant health record locker details."""
    return HealthData.get_profile()

@app.post("/api/health/profile/update")
def update_patient_profile(data: dict):
    """Updates personal patient card metrics."""
    return HealthData.update_profile(data)

@app.get("/api/health/records")
def get_patient_health_records():
    """Retrieves patient historical clinical triage logs."""
    return HealthData.get_triage_records()

if __name__ == "__main__":
    # Launch uvicorn developer environment
    uvicorn.run("app.main:app", host="0.0.0.0", port=8089, reload=True)
