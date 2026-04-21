# 🧠 True MindSense

> A privacy-first mobile health (mHealth) application that uses deep learning (Small BERT) for active mental health tracking, journaling, and proactive safeguarding.

**True MindSense** was developed as a final-year undergraduate dissertation project (BSc Computing degree). It addresses the "Privacy Paradox" inherent in modern mental health apps by ensuring all sensitive journaling data is stored strictly on-device, while still providing state-of-the-art Natural Language Processing (NLP) insights.

---
## 📱 App Preview

<div style="display: flex; flex-wrap: wrap; gap: 15px; justify-content: flex-start;">
  <img src="true_mindsense/images/HomeScreen.png" width="220" alt="Home Screen - Journal Feed">
  <img src="true_mindsense/images/EntryScreen.png" width="220" alt="Entry Screen - AI Analysis">
  <img src="true_mindsense/images/TrendsScreen.png" width="220" alt="Trends Screen - Mood Chart">
  <img src="true_mindsense/images/SafetyService.png" width="220" alt="Proactive Safety Intervention">
  <img src="true_mindsense/images/SettingsScreen.png" width="220" alt="Settings & Local Data Management">
  <img src="true_mindsense/images/AboutScreen.png" width="220" alt="About & Privacy Policy">
</div>

---
## ✨ Key Features

* 🔒 **Privacy-First Architecture:** Utilizes a local NoSQL database (Hive) to ensure sensitive user journal entries never leave the device. No cloud storage, no third parties tracking.
* 🤖 **AI Sentiment Analysis:** Integrates a fine-tuned Small BERT Transformer model (`bert_en_uncased_L-4_H-512_A-8/2`) to passively classify journal entries into four emotional states: *Anxiety, Depression, Positive,* or *Negative*.
* 🛡️ **Proactive SafetyService:** A localized, rule-based algorithm that intercepts high-risk crisis language (e.g., suicidal thoughts) before AI inference, immediately offering grounding techniques and emergency routing (NHS 111, Samaritans).
* 📊 **Mood Trend Visualizations:** Transforms qualitative journal entries into quantitative, easily readable 7-day and 30-day continuous line charts to track emotional trajectories.
* 🔔 **Local Notifications:** Daily, offline push notifications to encourage routine Ecological Momentary Assessment (EMA).

---

## 🛠️ Technology Stack

**Frontend (Mobile App)**
* **Framework:** Flutter / Dart
* **Local Database:** Hive (pure Dart key-value store)
* **Charting:** `fl_chart`

**Machine Learning Engine**
* **Model:** Small BERT (Fine-tuned for clinical/mental health semantics)
* **Framework:** TensorFlow / Keras
* **Inference Server:** Python / FastAPI (Used as a secure local backend to bypass TFLite Android versioning conflicts).

---

## 🚀 Installation and Setup

### Prerequisites
* Flutter SDK (Version 3.16+)
* Python (Version 3.11+)
* Android Studio (with an active Android Emulator)

### 1. Start the Local AI Inference Server
Due to current TensorFlow Lite versioning conflicts on Android, the AI model is temporarily hosted via a local FastAPI server.
```bash
# Navigate to your Python backend directory
cd backend

# Install requirements (FastAPI, Uvicorn, TensorFlow, TensorFlow-Text)
pip install -r requirements.txt

# Run the server locally
uvicorn main:app --host 0.0.0.0 --port 8000
```
2. Run the Flutter App
```bash
# Navigate to the Flutter project root
cd true_mindsense

# Fetch Flutter dependencies
flutter pub get

# Run the app on the Android Emulator
# Note: The app defaults to [http://10.0.2.2:8000](http://10.0.2.2:8000) to reach your local machine from the emulator.
flutter run
```
## 📂 System Architecture Highlights
* The Agile Change: Initially designed for pure Edge AI (TFLite), the project successfully changed to a local client-server architecture during development. This was required to overcome the  Didn't find op for builtin opcode 'RANGE' version '2' error caused by severe versioning delays between the TensorFlow 2.20 training environment and the Android tflite_flutter deployment libraries.

* Two-Phase Transfer Learning: The Small BERT model was trained on Kaggle using a frozen-head feature extraction phase (Learning Rate: 5e-5), followed by a highly conservative fine-tuning phase (Learning Rate: 1e-5) to prevent Catastrophic Forgetting of foundational English grammar.

## ⚠️ Disclaimer
### True MindSense is an academic prototype. It is not a certified medical device and does not provide clinical diagnosis. If you are experiencing a mental health crisis, please contact emergency services or a licensed mental health professional immediately.

## 📄 License
This project was created for educational purposes( for better outcomes of this project further research is needed).

* App Icon Credits: Freepik via Flaticon

* Base Model: Google Research (BERT)
