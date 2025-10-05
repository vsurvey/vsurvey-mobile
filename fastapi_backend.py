from fastapi import FastAPI, HTTPException
from pydantic import BaseModel
from typing import List, Dict, Any
import json
from datetime import datetime

app = FastAPI(title="Survey API", version="1.0.0")

# Data models
class SurveyResponse(BaseModel):
    user_id: str
    survey_id: str
    responses: Dict[str, Any]
    timestamp: str = None

class Survey(BaseModel):
    id: str
    title: str
    description: str
    questions: List[Dict[str, Any]]

# In-memory storage (use database in production)
survey_responses = []
surveys = [
    {
        "id": "1",
        "title": "Medical Camp Details Survey",
        "description": "Collect information about medical camp facilities and services",
        "questions": [
            {"id": "q1", "text": "Camp Location", "type": "text"},
            {"id": "q2", "text": "Number of Doctors", "type": "number"},
            {"id": "q3", "text": "Services Available", "type": "multiple_choice", "options": ["General", "Pediatric", "Dental"]}
        ]
    },
    {
        "id": "2",
        "title": "Community Health Survey",
        "description": "Assessment of community health needs and resources",
        "questions": [
            {"id": "q1", "text": "Community Name", "type": "text"},
            {"id": "q2", "text": "Population Size", "type": "number"},
            {"id": "q3", "text": "Health Issues", "type": "text"}
        ]
    }
]

@app.get("/")
async def root():
    return {"message": "Survey API is running"}

@app.get("/surveys")
async def get_surveys():
    return {"surveys": surveys}

@app.get("/surveys/{survey_id}")
async def get_survey(survey_id: str):
    survey = next((s for s in surveys if s["id"] == survey_id), None)
    if not survey:
        raise HTTPException(status_code=404, detail="Survey not found")
    return survey

@app.post("/surveys/submit")
async def submit_survey(response: SurveyResponse):
    response.timestamp = datetime.now().isoformat()
    survey_responses.append(response.dict())
    return {"message": "Survey response submitted successfully", "id": len(survey_responses)}

@app.get("/responses")
async def get_responses():
    return {"responses": survey_responses}

@app.get("/responses/{user_id}")
async def get_user_responses(user_id: str):
    user_responses = [r for r in survey_responses if r["user_id"] == user_id]
    return {"responses": user_responses}

if __name__ == "__main__":
    import uvicorn
    uvicorn.run(app, host="0.0.0.0", port=8000)
