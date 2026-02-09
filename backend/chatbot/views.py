# backend/chatbot/views.py
from rest_framework.views import APIView
from rest_framework.response import Response

# Simple rule-based chatbot
responses = {
    "hello": "Hi there! How can I help you?",
    "hi": "Hello! Do you want to check spam or fraud?",
    "spam": "Sure! Type a message and I can check if it's spam.",
    "fraud": "Sure! Enter transaction details to check for fraud.",
    "bye": "Goodbye! Stay safe."
}

# Store conversation history
conversation_history = []

class ChatbotAPIView(APIView):
    def post(self, request):
        try:
            user_message = request.data.get("message", "").lower()
            # Store user message
            conversation_history.append({"role": "user", "message": user_message})

            # Simple rule-based response
            response = responses.get(user_message, "I didn't understand that. Try typing 'spam' or 'fraud'.")

            # Store bot response
            conversation_history.append({"role": "bot", "message": response})

            return Response({
                "response": response,
                "history": conversation_history  # send entire conversation
            })

        except Exception as e:
            return Response({"error": str(e)}, status=400)
