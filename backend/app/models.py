from pydantic import BaseModel, Field
from typing import List, Dict, Optional

class ChatRequest(BaseModel):
    message: str = Field(..., description="User query or message to the chatbot")
    language: str = Field("en", description="Language of communication ('en', 'hi', 'gu')")
    persona: Optional[str] = Field(None, description="Assistant persona to customize system guidelines ('doctor', 'nurse', 'uncle')")

class ChatResponse(BaseModel):
    response: str = Field(..., description="AI generated public health response")
    language: str = Field("en", description="Language of response")
    sources: List[str] = Field(default=[], description="Source articles from knowledge base used to answer")
    nlp: Optional[Dict[str, Any]] = Field(default=None, description="NLP intent and entity analysis payload")
    abdm: Optional[Dict[str, Any]] = Field(default=None, description="ABDM patient locker sync status")

class SymptomCheckRequest(BaseModel):
    symptoms: Dict[str, bool] = Field(..., description="Key-value pairs of symptoms, e.g. {'fever': true, 'cough': false}")
    severity: Dict[str, int] = Field(default={}, description="Severity level for symptoms, scale 1-5")
    duration_days: int = Field(1, description="Number of days symptoms have been present")
    language: str = Field("en", description="Language of response")

class SymptomCheckResponse(BaseModel):
    risk_level: str = Field(..., description="Triage category: 'Low Risk', 'Medium Risk', or 'High Risk'")
    assessment: str = Field(..., description="Detailed clinical analysis of the symptoms")
    advice: List[str] = Field(..., description="Actionable public health steps")
    disclaimer: str = Field(..., description="Mandatory clinical disclaimer")

class VaccinationScheduleRequest(BaseModel):
    birth_date: str = Field(..., description="Child's birthdate in YYYY-MM-DD format")
    language: str = Field("en", description="Language of response")

class VaccineDetail(BaseModel):
    name: str = Field(..., description="Name of the vaccine")
    full_name: str = Field(..., description="Full clinical/preventive name")
    due_age: str = Field(..., description="Recommended age range")
    due_date: str = Field(..., description="Calculated recommendation date based on birthdate")
    prevents: str = Field(..., description="Diseases prevented by this vaccine")
    dosage_route: str = Field(..., description="Recommended dose and injection route")

class VaccinationScheduleResponse(BaseModel):
    birth_date: str = Field(...)
    schedule: List[VaccineDetail] = Field(..., description="Chronological immunization list")

class OutbreakAlert(BaseModel):
    id: str = Field(...)
    state: str = Field(..., description="State or territory affected")
    disease: str = Field(..., description="Disease associated with the outbreak")
    risk_level: str = Field(..., description="Threat warning level: 'High', 'Moderate', 'Low'")
    headline: str = Field(..., description="Short news alert header")
    description: str = Field(..., description="Detailed briefing and geographic zones")
    precautions: List[str] = Field(..., description="Mandatory preventative actions for citizens")

class OutbreaksResponse(BaseModel):
    alerts: List[OutbreakAlert] = Field(...)
