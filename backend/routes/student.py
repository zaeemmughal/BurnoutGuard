# =============================================================================
# routes/student.py — Student profile and statistics endpoints
# =============================================================================

from collections import Counter
from datetime import datetime, timedelta
from typing import List

from fastapi import APIRouter, Depends
from sqlalchemy.orm import Session

from database import get_db
from models.db_models import CheckIn, Student
from schemas.schemas import (
    MessageResponse,
    StatsResponse,
    StudentProfileResponse,
    StudentProfileUpdate,
)
from services.auth_service import get_current_student
from services.ml_service import ml_service

router = APIRouter(prefix="/students", tags=["Students"])


# ---------------------------------------------------------------------------
# GET /students/profile
# ---------------------------------------------------------------------------
@router.get(
    "/profile",
    response_model=StudentProfileResponse,
    summary="Get the current student's profile with check-in stats",
)
def get_profile(
    db:              Session = Depends(get_db),
    current_student: Student = Depends(get_current_student),
) -> StudentProfileResponse:
    """
    Return profile information plus two aggregated stats:
    - total_checkins : how many check-ins the student has submitted
    - latest_stress_level : the stress prediction from their most recent check-in

    Protected — requires a valid JWT.
    """
    total = (
        db.query(CheckIn)
        .filter(CheckIn.student_id == current_student.id)
        .count()
    )

    latest = (
        db.query(CheckIn)
        .filter(CheckIn.student_id == current_student.id)
        .order_by(CheckIn.checked_in_at.desc())
        .first()
    )

    return StudentProfileResponse(
        id                  = current_student.id,
        name                = current_student.name,
        email               = current_student.email,
        university          = current_student.university,
        semester            = current_student.semester,
        major               = current_student.major,
        created_at          = current_student.created_at,
        total_checkins      = total,
        latest_stress_level = latest.predicted_stress_level if latest else None,
    )


# ---------------------------------------------------------------------------
# PUT /students/profile
# ---------------------------------------------------------------------------
@router.put(
    "/profile",
    response_model=StudentProfileResponse,
    summary="Update the current student's profile",
)
def update_profile(
    payload:         StudentProfileUpdate,
    db:              Session = Depends(get_db),
    current_student: Student = Depends(get_current_student),
) -> StudentProfileResponse:
    """
    Update allowed profile fields (name, university, semester, major).
    Only fields included in the request body are changed; omitted fields
    are left unchanged (partial update).

    Protected — requires a valid JWT.
    """
    update_data = payload.model_dump(exclude_none=True)
    for field, value in update_data.items():
        setattr(current_student, field, value)

    db.commit()
    db.refresh(current_student)

    # Re-fetch counts for the response
    total = (
        db.query(CheckIn)
        .filter(CheckIn.student_id == current_student.id)
        .count()
    )
    latest = (
        db.query(CheckIn)
        .filter(CheckIn.student_id == current_student.id)
        .order_by(CheckIn.checked_in_at.desc())
        .first()
    )

    return StudentProfileResponse(
        id                  = current_student.id,
        name                = current_student.name,
        email               = current_student.email,
        university          = current_student.university,
        semester            = current_student.semester,
        major               = current_student.major,
        created_at          = current_student.created_at,
        total_checkins      = total,
        latest_stress_level = latest.predicted_stress_level if latest else None,
    )


# ---------------------------------------------------------------------------
# GET /students/stats
# ---------------------------------------------------------------------------
@router.get(
    "/stats",
    response_model=StatsResponse,
    summary="Get aggregated stress statistics for the current student",
)
def get_stats(
    db:              Session = Depends(get_db),
    current_student: Student = Depends(get_current_student),
) -> StatsResponse:
    """
    Return:
    - total_checkins          : count of all check-ins
    - average_stress_score    : mean stress score across all check-ins
    - stress_distribution     : {"Low": n, "Moderate": n, "High": n}
    - trend                   : last 7 days, one entry per day with date + mean score
    - most_common_level       : whichever level appears most often

    Protected — requires a valid JWT.
    """
    all_checkins: List[CheckIn] = (
        db.query(CheckIn)
        .filter(CheckIn.student_id == current_student.id)
        .order_by(CheckIn.checked_in_at.asc())
        .all()
    )

    total = len(all_checkins)

    if total == 0:
        return StatsResponse(
            total_checkins       = 0,
            average_stress_score = 0.0,
            stress_distribution  = {"Low": 0, "Moderate": 0, "High": 0},
            trend                = [],
            most_common_level    = "N/A",
        )

    # Average stress score
    avg_score = sum(c.stress_score for c in all_checkins) / total

    # Level distribution
    level_counts = Counter(c.predicted_stress_level for c in all_checkins)
    distribution = {
        "Low":      level_counts.get("Low",      0),
        "Moderate": level_counts.get("Moderate", 0),
        "High":     level_counts.get("High",     0),
    }

    # Most common level
    most_common = level_counts.most_common(1)[0][0]

    # Last 7 days trend — group by date, compute daily mean stress score
    seven_days_ago = datetime.utcnow() - timedelta(days=7)
    recent = [c for c in all_checkins if c.checked_in_at >= seven_days_ago]

    # Build a dict keyed by date string
    daily: dict = {}
    for c in recent:
        date_key = c.checked_in_at.strftime("%Y-%m-%d")
        if date_key not in daily:
            daily[date_key] = []
        daily[date_key].append(c.stress_score)

    trend = [
        {"date": date, "stress_score": round(sum(scores) / len(scores), 2)}
        for date, scores in sorted(daily.items())
    ]

    return StatsResponse(
        total_checkins       = total,
        average_stress_score = round(avg_score, 2),
        stress_distribution  = distribution,
        trend                = trend,
        most_common_level    = most_common,
    )


# ---------------------------------------------------------------------------
# GET /model/info  (public, no auth required)
# ---------------------------------------------------------------------------
# Registered on the main app (not under /students prefix) — included here
# for proximity to the student-facing routes.
model_router = APIRouter(prefix="/model", tags=["Model Info"])


@model_router.get(
    "/info",
    summary="Get ML model metadata (public)",
)
def model_info() -> dict:
    """
    Return metadata about the currently loaded ML model
    (name, accuracy, f1_score, feature list, training date, etc.).

    Public endpoint — no authentication required.
    """
    return ml_service.get_model_info()
