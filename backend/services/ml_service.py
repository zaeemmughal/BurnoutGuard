# =============================================================================
# services/ml_service.py — ML model loader and prediction engine
# =============================================================================

import json
import os
from typing import Dict, List

import joblib
import numpy as np
import pandas as pd

from config import settings


class MLService:
    """
    Wraps the trained scikit-learn / XGBoost model and all supporting
    artifacts (scaler, feature column list, model info).

    All heavy I/O (loading .pkl files) happens once in __init__ at startup
    so that individual prediction calls stay fast.
    """

    # Human-readable label for each class index
    CLASS_LABELS: Dict[int, str] = {0: "Low", 1: "Moderate", 2: "High"}

    # Tailored recommendations per stress level
    RECOMMENDATIONS: Dict[str, List[str]] = {
        "Low": [
            "Maintain your sleep schedule",
            "Keep up physical activity",
            "Stay socially connected",
        ],
        "Moderate": [
            "Take 10-min breaks every hour",
            "Avoid skipping meals",
            "Try deep breathing exercises",
            "Limit late-night studying",
        ],
        "High": [
            "Speak to a counselor or trusted person",
            "Take at least one full rest day",
            "Reduce study load temporarily",
            "Practice mindfulness or meditation",
            "Contact your university wellness center",
        ],
    }

    def __init__(self) -> None:
        """
        Load all ML artifacts from the configured model_artifacts/ directory.
        Raises RuntimeError if any file is missing so the problem surfaces
        immediately at startup rather than on the first prediction request.
        """
        base = settings.MODEL_ARTIFACTS_PATH

        model_path   = os.path.join(base, settings.MODEL_FILE)
        scaler_path  = os.path.join(base, settings.SCALER_FILE)
        feat_path    = os.path.join(base, settings.FEATURE_COLUMNS_FILE)
        info_path    = os.path.join(base, settings.MODEL_INFO_FILE)

        for path in (model_path, scaler_path, feat_path, info_path):
            if not os.path.exists(path):
                raise RuntimeError(
                    f"❌  ML artifact not found: {path}\n"
                    "    Run the training notebook first to generate model_artifacts/."
                )

        self.model           = joblib.load(model_path)
        self.scaler          = joblib.load(scaler_path)
        self.feature_columns: List[str] = joblib.load(feat_path)

        with open(info_path, "r") as f:
            self.model_info: dict = json.load(f)

        print(
            f"✅  ML model loaded: {self.model_info.get('model_name', 'Unknown')} "
            f"(accuracy={self.model_info.get('accuracy', '?')}, "
            f"f1={self.model_info.get('f1_score', '?')})"
        )

    # -------------------------------------------------------------------------
    def predict(self, checkin_data: dict) -> dict:
        """
        Run the full prediction pipeline for one student check-in.

        Parameters
        ----------
        checkin_data : dict
            Keys are the 20 feature names; values are integers from the app.

        Returns
        -------
        dict with keys:
            predicted_stress_level, stress_score,
            low_probability, moderate_probability, high_probability,
            risk_message, recommendations
        """
        # 1. Build a single-row DataFrame with columns in the training order
        df = pd.DataFrame([checkin_data])[self.feature_columns]

        # 2. Apply the same scaling used during training
        scaled = self.scaler.transform(df)

        # 3. Predict class index (0 / 1 / 2) and probabilities
        class_idx: int         = int(self.model.predict(scaled)[0])
        probs: np.ndarray      = self.model.predict_proba(scaled)[0]  # shape (3,)

        low_p, mod_p, high_p = float(probs[0]), float(probs[1]), float(probs[2])

        # 4. Map class index to label
        label: str = self.CLASS_LABELS[class_idx]

        # 5. Calculate weighted stress score in [0, 100]
        #    Low → 0, Moderate → 50, High → 100
        stress_score: float = (low_p * 0.0) + (mod_p * 50.0) + (high_p * 100.0)

        # 6. Generate risk message based on score bucket
        risk_message = self._risk_message(stress_score)

        # 7. Pick level-appropriate recommendations
        recommendations = self.RECOMMENDATIONS[label]

        return {
            "predicted_stress_level": label,
            "stress_score":           round(stress_score, 2),
            "low_probability":        round(low_p,        4),
            "moderate_probability":   round(mod_p,        4),
            "high_probability":       round(high_p,       4),
            "risk_message":           risk_message,
            "recommendations":        recommendations,
        }

    # -------------------------------------------------------------------------
    def get_model_info(self) -> dict:
        """Return the model metadata loaded from model_info.json."""
        return self.model_info

    # -------------------------------------------------------------------------
    @staticmethod
    def _risk_message(stress_score: float) -> str:
        """
        Map a numeric stress score to a human-readable risk message.

        Parameters
        ----------
        stress_score : float — value between 0.0 and 100.0

        Returns
        -------
        str — risk message string
        """
        if stress_score <= 33:
            return "You are doing well. Keep maintaining healthy habits!"
        elif stress_score <= 66:
            return (
                "Moderate stress detected. Consider taking breaks and "
                "practicing self-care."
            )
        else:
            return (
                "High burnout risk detected! Please seek support and "
                "rest immediately."
            )


# ---------------------------------------------------------------------------
# Module-level singleton — imported by route handlers
# ---------------------------------------------------------------------------
ml_service = MLService()
