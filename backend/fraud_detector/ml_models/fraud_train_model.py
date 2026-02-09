import os
import pandas as pd
import numpy as np
from sklearn.model_selection import train_test_split
from sklearn.preprocessing import StandardScaler
from sklearn.ensemble import RandomForestClassifier
from sklearn.metrics import accuracy_score, classification_report, confusion_matrix
import joblib
import warnings

warnings.filterwarnings("ignore")

 
# 1. Load Dataset
 
BASE_DIR = os.path.dirname(os.path.abspath(__file__))
csv_path = os.path.join(BASE_DIR, "transactions.csv")  # Your fraud dataset CSV

try:
    df = pd.read_csv(csv_path)
    print(f"✅ Dataset loaded successfully! Columns: {list(df.columns)}")
except FileNotFoundError:
    print(f"❌ File not found: {csv_path}")
    exit()

 
# 2. Prepare Features and Target
 
target_col = 'Class'  # Correct column name
feature_cols = [col for col in df.columns if col != target_col]

X = df[feature_cols]
y = df[target_col]  # <- correct reference

 
# 3. Preprocessing
 
scaler = StandardScaler()
X_scaled = scaler.fit_transform(X)

 
# 4. Train/Test Split
 
X_train, X_test, y_train, y_test = train_test_split(
    X_scaled, y, test_size=0.2, random_state=42
)

 
# 5. Train Model
 
model = RandomForestClassifier(n_estimators=100, random_state=42)
model.fit(X_train, y_train)
print("✅ Model training complete")

 
# 6. Evaluate Model
 
y_pred = model.predict(X_test)
print("\n🎯 Accuracy:", accuracy_score(y_test, y_pred))
print("\n📊 Classification Report:\n", classification_report(y_test, y_pred))
print("\n🧩 Confusion Matrix:\n", confusion_matrix(y_test, y_pred))

 
# 7. Save Model & Scaler
 
joblib.dump(model, os.path.join(BASE_DIR, "fraud_model.pkl"))
joblib.dump(scaler, os.path.join(BASE_DIR, "scaler.pkl"))
print("\n✅ Model and scaler saved successfully!")
