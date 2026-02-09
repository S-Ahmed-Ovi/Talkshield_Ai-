from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware
from pydantic import BaseModel

from spam_detector.predict import predict_spam
from fraud_detector.predict import predict_fraud

# STEP 1: Create FastAPI app FIRST
app = FastAPI(title="TalkShield Backend")


origins = [
    "http://localhost:5173",  # Flutter web default
    "http://127.0.0.1:5173",
    "http://localhost:57064", # your Chrome debug port
    "*",  # ⚠️ For development only
]

app.add_middleware(
    CORSMiddleware,
    allow_origins=origins,
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

# STEP 2: Request schema
class Message(BaseModel):
    message: str

#  STEP 3: API route
@app.post("/api/check")
def check_message(data: Message):
    spam_result = predict_spam(data.message)
    fraud_result = predict_fraud(data.message)

    # Final verdict logic
    if spam_result["label"] == "spam" or fraud_result["label"] == "fraud":
        verdict = "dangerous"
    elif spam_result["label"] == "unknown" or fraud_result["label"] == "unknown":
        verdict = "safe"
    else:
        verdict = "safe"

    return {
        "spam": spam_result,
        "fraud": fraud_result,
        "final_verdict": verdict
    }

# STEP 4: Health check (optional but recommended)
@app.get("/")
def root():
    return {"status": "TalkShield backend running"}
