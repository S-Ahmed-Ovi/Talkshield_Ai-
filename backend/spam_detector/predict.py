import joblib
import os
import numpy as np

BASE_DIR = os.path.dirname(__file__)

model = joblib.load(
    os.path.join(BASE_DIR, "ml_models", "spam_model.pkl")
)

vectorizer = joblib.load(
    os.path.join(BASE_DIR, "ml_models", "vectorizer.pkl")
)

def predict_spam(text: str):
    try:
        # Convert text → vector
        X = vectorizer.transform([text]) 

        prediction = model.predict(X)[0]
        confidence = max(model.predict_proba(X)[0])

        return {
            "label": "spam" if prediction == 1 else "safe",
            "confidence": round(float(confidence), 2)
        }

    except Exception as e:
        return {
            "label": "unknown",
            "confidence": 0.0,
            "error": str(e)
        }
