import joblib

# Load spam model
spam_model = joblib.load("spam_detector/ml_models/spam_model.pkl")
spam_vectorizer = joblib.load("spam_detector/ml_models/vectorizer.pkl")
print("✅ Spam model & vectorizer loaded successfully")

# Load fraud model
fraud_model = joblib.load("fraud_detector/ml_models/fraud_model.pkl")
fraud_scaler = joblib.load("fraud_detector/ml_models/scaler.pkl")
print("✅ Fraud model & scaler loaded successfully")
