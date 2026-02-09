import React, { useState, useEffect } from "react";
import "./styles.css"; // optional, create this file for styling

function App() {
  // -------------------------------
  // STATES
  // -------------------------------
  const [text, setText] = useState(""); // For spam input
  const [spamResult, setSpamResult] = useState(""); // Spam output
  const [fraudData, setFraudData] = useState({
    Time: 0, V1: 0, V2: 0, V3: 0, V4: 0, V5: 0, V6: 0, V7: 0,
    V8: 0, V9: 0, V10: 0, V11: 0, V12: 0, V13: 0, V14: 0, V15: 0,
    V16: 0, V17: 0, V18: 0, V19: 0, V20: 0, V21: 0, V22: 0, V23: 0,
    V24: 0, V25: 0, V26: 0, V27: 0, V28: 0, Amount: 0
  }); // For fraud features
  const [fraudResult, setFraudResult] = useState(""); // Fraud output

  const [messages, setMessages] = useState([]); // Chat-style messages

  // -------------------------------
  // WEBSOCKET CONNECTION
  // -------------------------------
  useEffect(() => {
    const ws = new WebSocket("ws://127.0.0.1:8000/ws/notifications/");

    ws.onopen = () => console.log("WebSocket connected");
    ws.onmessage = (event) => {
      const data = JSON.parse(event.data);
      // Add new message to the messages list
      setMessages(prev => [...prev, { text: data.message, label: "notification" }]);
    };
    ws.onclose = () => console.log("WebSocket disconnected");

    return () => ws.close();
  }, []);

  // -------------------------------
  // SPAM CHECK
  // -------------------------------
  const handleSpamCheck = async () => {
    try {
      const response = await fetch("http://127.0.0.1:8000/api/spam/", {
        method: "POST",
        headers: { "Content-Type": "application/json" },
        body: JSON.stringify({ message: text }),
      });

      const data = await response.json();
      const result = data.prediction ? "Spam" : "Legit";
      setSpamResult(result);
      // Add to messages panel
      setMessages(prev => [...prev, { text, label: result }]);
      setText(""); // clear input
    } catch (err) {
      setSpamResult("Error connecting to backend");
      console.error(err);
    }
  };

  // -------------------------------
  // FRAUD CHECK
  // -------------------------------
  const handleFraudCheck = async () => {
    try {
      const response = await fetch("http://127.0.0.1:8000/api/fraud/", {
        method: "POST",
        headers: { "Content-Type": "application/json" },
        body: JSON.stringify(fraudData),
      });

      const data = await response.json();
      const result = data.prediction === 1 ? "Fraud" : "Legit";
      setFraudResult(result);
      // Add a summary message
      setMessages(prev => [...prev, { text: "Transaction checked", label: result }]);
    } catch (err) {
      setFraudResult("Error connecting to backend");
      console.error(err);
    }
  };

  // -------------------------------
  // RENDER
  // -------------------------------
  return (
    <div className="app-container">
      <h1>Spam & Fraud Detection</h1>

      {/* --- Messages Panel --- */}
      <div className="messages-panel">
        <h2>Messages</h2>
        {messages.length === 0 ? (
          <p>No messages yet</p>
        ) : (
          messages.map((msg, idx) => (
            <div key={idx} className={`message ${msg.label.toLowerCase()}`}>
              <span>{msg.text}</span>
              <span className="label">{msg.label}</span>
            </div>
          ))
        )}
      </div>

      <hr />

      {/* --- Spam Section --- */}
      <h2>Spam Detection</h2>
      <textarea
        rows="3"
        cols="50"
        placeholder="Type message here..."
        value={text}
        onChange={(e) => setText(e.target.value)}
      />
      <br />
      <button onClick={handleSpamCheck}>Check Spam</button>
      <h3>Spam Result: {spamResult}</h3>

      <hr />

      {/* --- Fraud Section --- */}
      <h2>Fraud Detection</h2>
      {Object.keys(fraudData).map((key) => (
        <div key={key}>
          <label>{key}: </label>
          <input
            type="number"
            value={fraudData[key]}
            onChange={(e) => setFraudData({ ...fraudData, [key]: parseFloat(e.target.value) })}
          />
        </div>
      ))}
      <button onClick={handleFraudCheck}>Check Fraud</button>
      <h3>Fraud Result: {fraudResult}</h3>
    </div>
  );
}

export default App;
