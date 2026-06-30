# BurnoutGuard 🎓

An AI-powered mobile app that helps students assess and track burnout risk in real time, based on academic, psychological, and lifestyle factors.

## Overview

BurnoutGuard combines a trained machine learning model, a secure REST API, and a cross-platform mobile app to give students a fast, private way to check in on their stress levels and get personalized, actionable recommendations.

## Tech Stack

| Layer | Tech |
|---|---|
| **ML Model** | Python, scikit-learn (Random Forest), pandas, NumPy, joblib |
| **Backend** | FastAPI, SQLAlchemy, SQLite, Pydantic v2, JWT auth, bcrypt |
| **Frontend** | Flutter, Dart, Provider, fl_chart, Dio |

## Model Performance

- **Algorithm:** Random Forest Classifier
- **Accuracy:** 88.64%
- **F1-score:** 0.886
- **Classes:** Low / Moderate / High stress
- **Features:** 20 inputs covering anxiety, sleep quality, academic performance, study load, social support, bullying exposure, and more

## Project Structure

```
BurnoutGuard/
├── backend/          # FastAPI REST API + ML inference
│   ├── routes/        # auth, predict, checkins, students
│   ├── services/       # ML inference + auth logic
│   ├── models/         # SQLAlchemy ORM models
│   ├── schemas/         # Pydantic request/response schemas
│   └── model_artifacts/  # Trained model, scaler, feature columns
│
└── burnoutguard/     # Flutter mobile app
    └── lib/
        ├── screens/       # UI screens (auth, check-in, history, stats)
        ├── providers/      # State management
        ├── services/        # API client, secure storage
        └── widgets/           # Reusable UI components
```

## Getting Started

### Backend

```bash
cd backend
python -m venv venv
source venv/bin/activate      # Windows: venv\Scripts\activate
pip install -r requirements.txt
cp .env.example .env          # then edit SECRET_KEY
uvicorn main:app --reload
```

API docs available at `http://localhost:8000/docs`.

### Frontend

```bash
cd burnoutguard
flutter pub get
flutter run
```

Update the backend URL in `lib/config/app_config.dart` to match your machine's local IP if testing on a physical device.

## Features

- 20-question stress check-in with sliders and toggles
- Real-time ML-powered stress prediction with confidence breakdown
- Personalized recommendations based on risk level
- Historical check-in tracking with trend charts
- Secure JWT-based authentication

## Disclaimer

This is a personal/educational project and is not a substitute for professional mental health support.

## License

MIT
