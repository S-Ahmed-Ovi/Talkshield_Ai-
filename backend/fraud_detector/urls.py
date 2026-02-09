from django.urls import path
from .views import FraudPredictAPIView

urlpatterns = [
    path('', FraudPredictAPIView.as_view(), name='fraud-predict'),  # '' means /api/fraud/ will point here
]
