import os
import pandas as pd
import numpy as np
import re
import string
import nltk
from nltk.corpus import stopwords
from nltk.stem import WordNetLemmatizer
import joblib
from sklearn.feature_extraction.text import TfidfVectorizer
from sklearn.model_selection import train_test_split
from sklearn.naive_bayes import MultinomialNB
from sklearn.metrics import accuracy_score, classification_report, confusion_matrix
import warnings
import contractions

warnings.filterwarnings("ignore")

  
# 0. Download NLTK data (run once)
  
nltk.download('stopwords')
nltk.download('wordnet')

  
# 1. Load Dataset
  
BASE_DIR = os.path.dirname(os.path.abspath(__file__))
csv_path = os.path.join(BASE_DIR, "spam.csv")  # Place your spam.csv here

try:
    df = pd.read_csv(csv_path, encoding='latin-1')
    print(f"✅ Dataset loaded successfully!\n📋 Columns found in CSV: {df.columns.tolist()}")

    # Detect columns for label & message
    if 'v1' in df.columns and 'v2' in df.columns:
        df = df[['v1', 'v2']]
        df.columns = ['label', 'message']
    elif 'target' in df.columns and 'text' in df.columns:
        df = df[['target', 'text']]
        df.columns = ['label', 'message']
    else:
        print("❌ Could not find appropriate label or message columns in CSV!")
        exit()

    df.drop_duplicates(inplace=True)
    print(f"✅ Dataset ready: {df.shape[0]} rows")
    print(df.head())

except FileNotFoundError:
    print(f"❌ File not found: {csv_path}")
    exit()

  
# 2. Text Preprocessing
  
lemmatizer = WordNetLemmatizer()
stop_words = set(stopwords.words('english'))

def clean_text(text):
    # Expand contractions
    text = contractions.fix(str(text))

    # Lowercase
    text = text.lower()

    # Remove URLs and emails
    text = re.sub(r"http\S+|www\S+|@\S+", "", text)

    # Remove punctuation
    text = text.translate(str.maketrans("", "", string.punctuation))

    # Remove words containing digits
    text = re.sub(r'\w*\d\w*', "", text)

    # Split into words
    words = text.split()

    # Remove stopwords & lemmatize
    words = [lemmatizer.lemmatize(w) for w in words if w not in stop_words]

    # Join back to string
    return " ".join(words)

print("⏳ Cleaning text...")
df['clean_message'] = df['message'].apply(clean_text)
print("✅ Cleaning complete")
print(df[['label', 'clean_message']].head())

  
# 3. Encode Labels
  
df['label_num'] = df['label'].map({'ham': 0, 'spam': 1})

  
# 4. Feature Extraction
  
vectorizer = TfidfVectorizer(max_features=3000)
X = vectorizer.fit_transform(df['clean_message'])
y = df['label_num']

  
# 5. Train/Test Split
  
X_train, X_test, y_train, y_test = train_test_split(X, y, test_size=0.2, random_state=42)

  
# 6. Train Model
  
model = MultinomialNB()
model.fit(X_train, y_train)
print("✅ Model training complete")

  
# 7. Evaluate Model
  
y_pred = model.predict(X_test)
print("\n🎯 Accuracy:", accuracy_score(y_test, y_pred))
print("\n📊 Classification Report:\n", classification_report(y_test, y_pred))
print("\n🧩 Confusion Matrix:\n", confusion_matrix(y_test, y_pred))

  
# 8. Save Model & Vectorizer
  
joblib.dump(model, os.path.join(BASE_DIR, "spam_model.pkl"))
joblib.dump(vectorizer, os.path.join(BASE_DIR, "vectorizer.pkl"))
print("\n✅ Model and vectorizer saved successfully!")
