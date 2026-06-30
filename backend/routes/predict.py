# =============================================================================
# routes/predict.py — ML prediction endpoint
# =============================================================================

from fastapi import APIRouter, Depends, status
from sqlalchemy.orm import Session

from database import get_db
from models.db_models import CheckIn, Student
from schemas.schemas import CheckInRequest, PredictionResponse
from services.auth_service import get_current_student
from services.ml_service import ml_service

router = APIRouter(prefix="/predict", tags=["Prediction"])


# ---------------------------------------------------------------------------
# POST /predict
# ---------------------------------------------------------------------------
@router.post(
    "",
    response_model=PredictionResponse,
    status_code=status.HTTP_201_CREATED,
    summary="Submit a daily check-in and receive a stress prediction",
)
def predict(
    payload:         CheckInRequest,
    db:              Session = Depends(get_db),
    current_student: Student = Depends(get_current_student),
) -> PredictionResponse:
    """
    Accept the 20-feature check-in form, run the ML model, persist the
    result, and return the full prediction to the Flutter app.

    Protected — requires a valid JWT in the Authorization header.

    Steps
    -----
    1. Convert the validated request body to a plain dict.
    2. Call ml_service.predict() — all prediction logic lives in the service.
    3. Persist the check-in + prediction results to the CheckIn table.
    4. Return a PredictionResponse Pydantic model.
    """
    # 1. Run prediction
    result = ml_service.predict(payload.model_dump())

    # 2. Persist to database
    checkin = CheckIn(
        student_id = current_student.id,

        # Feature inputs (unpack from validated payload)
        **payload.model_dump(),

        # Prediction outputs (unpack from ml_service result)
        predicted_stress_level = result["predicted_stress_level"],
        stress_score           = result["stress_score"],
        low_probability        = result["low_probability"],
        moderate_probability   = result["moderate_probability"],
        high_probability       = result["high_probability"],
        risk_message           = result["risk_message"],
    )
    db.add(checkin)
    db.commit()
    db.refresh(checkin)

    # 3. Build and return response (recommendations come from the service,
    #    not stored in DB to keep the schema clean)
    return PredictionResponse(
        checkin_id             = checkin.id,
        predicted_stress_level = checkin.predicted_stress_level,
        stress_score           = checkin.stress_score,
        low_probability        = checkin.low_probability,
        moderate_probability   = checkin.moderate_probability,
        high_probability       = checkin.high_probability,
        risk_message           = checkin.risk_message,
        recommendations        = result["recommendations"],
        checked_in_at          = checkin.checked_in_at,
    )
