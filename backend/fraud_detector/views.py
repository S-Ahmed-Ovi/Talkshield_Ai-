from rest_framework.views import APIView
from rest_framework.response import Response
import joblib
import os
import numpy as np

BASE_DIR = os.path.dirname(os.path.abspath(__file__))

# Load model and scaler
model = joblib.load(os.path.join(BASE_DIR, "ml_models", "fraud_model.pkl"))
scaler = joblib.load(os.path.join(BASE_DIR, "ml_models", "scaler.pkl"))

class FraudPredictAPIView(APIView):
    def post(self, request):
        try:
            data = request.data
            features = [
                data['Time'], data['V1'], data['V2'], data['V3'], data['V4'], data['V5'], data['V6'], data['V7'],
                data['V8'], data['V9'], data['V10'], data['V11'], data['V12'], data['V13'], data['V14'], data['V15'],
                data['V16'], data['V17'], data['V18'], data['V19'], data['V20'], data['V21'], data['V22'], data['V23'],
                data['V24'], data['V25'], data['V26'], data['V27'], data['V28'], data['Amount']
            ]
            features = np.array(features).reshape(1, -1)
            features_scaled = scaler.transform(features)
            prediction = model.predict(features_scaled)[0]
            return Response({"prediction": int(prediction)})
        except Exception as e:
            return Response({"error": str(e)}, status=400)
