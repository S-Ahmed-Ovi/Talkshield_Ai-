# chatbot/consumers.py
import json
from channels.generic.websocket import AsyncWebsocketConsumer

class ChatConsumer(AsyncWebsocketConsumer):
    async def connect(self):
        await self.accept()
        await self.send(text_data=json.dumps({
            "message": "Connected to server!"
        }))

    async def disconnect(self, close_code):
        pass

    async def receive(self, text_data):
        data = json.loads(text_data)
        message = data.get("message", "")
        
        # Echo message back with label (spam/fraud/legit simulation)
        await self.send(text_data=json.dumps({
            "message": message,
            "label": "spam" if "buy" in message.lower() else "ham"
        }))
