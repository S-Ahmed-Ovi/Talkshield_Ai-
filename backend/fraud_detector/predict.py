import joblib
import os

BASE_DIR = os.path.dirname(__file__)

model = joblib.load(
    os.path.join(BASE_DIR, "ml_models", "fraud_model.pkl")
)

vectorizer = joblib.load(
    os.path.join(BASE_DIR, "ml_models", "scaler.pkl")
)

def predict_fraud(text: str):
    try:
        X = vectorizer.transform([text])

        prediction = model.predict(X)[0]
        confidence = max(model.predict_proba(X)[0])

        return {
            "label": "fraud" if prediction == 1 else "safe",
            "confidence": round(float(confidence), 2)
        }

    except Exception as e:
        return {
            "label": "unknown",
            "confidence": 0.0,
            "error": str(e)
        }
