from rest_framework.views import APIView
from rest_framework.response import Response
from rest_framework import status
import os
import joblib

# ======================
# Load model & vectorizer at module level
# ======================
BASE_DIR = os.path.dirname(os.path.abspath(__file__))

model_path = os.path.join(BASE_DIR, "ml_models", "spam_model.pkl")
vectorizer_path = os.path.join(BASE_DIR, "ml_models", "vectorizer.pkl")

try:
    with open(model_path, 'rb') as f:
        model = joblib.load(f)
    with open(vectorizer_path, 'rb') as f:
        vectorizer = joblib.load(f)
    print("✅ Spam model and vectorizer loaded successfully")
except Exception as e:
    print(f"❌ Error loading model/vectorizer: {e}")

# ======================
# Spam Prediction API
# ======================
class SpamPredictAPIView(APIView):
    """
    POST API for Spam Detection
    Expects JSON: { "message": "your text here" }
    Returns JSON: { "prediction": true/false }
    """
    def post(self, request):
        try:
            message = request.data.get('message')
            if not message:
                return Response(
                    {"error": "No message provided"},
                    status=status.HTTP_400_BAD_REQUEST
                )

            # Transform message using TF-IDF vectorizer
            transformed = vectorizer.transform([message])

            # Predict spam (1) or ham (0)
            prediction = model.predict(transformed)[0]

            # Return consistent JSON key for frontend
            return Response({"prediction": True if prediction == 1 else False})

        except Exception as e:
            return Response(
                {"error": str(e)},
                status=status.HTTP_500_INTERNAL_SERVER_ERROR
            )
