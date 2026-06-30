# =============================================================================
# schemas/schemas.py — Pydantic v2 request/response schemas
# =============================================================================

from datetime import datetime
from typing import Dict, List, Optional

from pydantic import BaseModel, EmailStr, Field


# =============================================================================
# Auth Schemas
# =============================================================================

class StudentRegister(BaseModel):
    """Payload for POST /auth/register."""

    name:       str      = Field(..., min_length=1, max_length=255)
    email:      EmailStr
    password:   str      = Field(..., min_length=6, description="Minimum 6 characters")
    university: Optional[str] = Field(None, max_length=255)
    semester:   Optional[int] = Field(None, ge=1, le=20)
    major:      Optional[str] = Field(None, max_length=255)


class StudentLogin(BaseModel):
    """Payload for POST /auth/login."""

    email:    EmailStr
    password: str


class TokenResponse(BaseModel):
    """Returned after successful register or login."""

    access_token: str
    token_type:   str = "bearer"
    student_id:   int
    name:         str
    email:        str


# =============================================================================
# Check-In / Prediction Schemas
# =============================================================================

class CheckInRequest(BaseModel):
    """
    The 20 feature inputs collected from the Flutter daily check-in form.
    Field constraints match the dataset column ranges exactly.
    """

    anxiety_level:                int = Field(..., ge=0,  le=21)
    self_esteem:                  int = Field(..., ge=0,  le=30)
    mental_health_history:        int = Field(..., ge=0,  le=1)
    depression:                   int = Field(..., ge=0,  le=27)
    headache:                     int = Field(..., ge=0,  le=5)
    blood_pressure:               int = Field(..., ge=1,  le=3)
    sleep_quality:                int = Field(..., ge=0,  le=5)
    breathing_problem:            int = Field(..., ge=0,  le=5)
    noise_level:                  int = Field(..., ge=0,  le=5)
    living_conditions:            int = Field(..., ge=0,  le=5)
    safety:                       int = Field(..., ge=0,  le=5)
    basic_needs:                  int = Field(..., ge=0,  le=5)
    academic_performance:         int = Field(..., ge=0,  le=5)
    study_load:                   int = Field(..., ge=0,  le=5)
    teacher_student_relationship: int = Field(..., ge=0,  le=5)
    future_career_concerns:       int = Field(..., ge=0,  le=5)
    social_support:               int = Field(..., ge=0,  le=5)
    peer_pressure:                int = Field(..., ge=0,  le=5)
    extracurricular_activities:   int = Field(..., ge=0,  le=5)
    bullying:                     int = Field(..., ge=0,  le=5)

    model_config = {"json_schema_extra": {
        "example": {
            "anxiety_level": 14, "self_esteem": 12, "mental_health_history": 1,
            "depression": 18, "headache": 3, "blood_pressure": 2,
            "sleep_quality": 2, "breathing_problem": 2, "noise_level": 3,
            "living_conditions": 2, "safety": 3, "basic_needs": 2,
            "academic_performance": 2, "study_load": 4,
            "teacher_student_relationship": 2, "future_career_concerns": 4,
            "social_support": 2, "peer_pressure": 4,
            "extracurricular_activities": 2, "bullying": 2,
        }
    }}


class PredictionResponse(BaseModel):
    """Full ML prediction result returned after a successful check-in."""

    checkin_id:             int
    predicted_stress_level: str
    stress_score:           float
    low_probability:        float
    moderate_probability:   float
    high_probability:       float
    risk_message:           str
    recommendations:        List[str]
    checked_in_at:          datetime


class CheckInHistoryItem(BaseModel):
    """Lightweight summary used in the check-in history list."""

    id:                     int
    predicted_stress_level: str
    stress_score:           float
    checked_in_at:          datetime

    model_config = {"from_attributes": True}


class CheckInDetailResponse(BaseModel):
    """Complete check-in record including all feature values and prediction."""

    id:                          int
    student_id:                  int

    # Feature inputs
    anxiety_level:                int
    self_esteem:                  int
    mental_health_history:        int
    depression:                   int
    headache:                     int
    blood_pressure:               int
    sleep_quality:                int
    breathing_problem:            int
    noise_level:                  int
    living_conditions:            int
    safety:                       int
    basic_needs:                  int
    academic_performance:         int
    study_load:                   int
    teacher_student_relationship: int
    future_career_concerns:       int
    social_support:               int
    peer_pressure:                int
    extracurricular_activities:   int
    bullying:                     int

    # Prediction outputs
    predicted_stress_level: str
    stress_score:           float
    low_probability:        float
    moderate_probability:   float
    high_probability:       float
    risk_message:           str
    checked_in_at:          datetime

    model_config = {"from_attributes": True}


# =============================================================================
# Student Schemas
# =============================================================================

class StudentProfileResponse(BaseModel):
    """Student profile with aggregate check-in stats."""

    id:                  int
    name:                str
    email:               str
    university:          Optional[str]
    semester:            Optional[int]
    major:               Optional[str]
    created_at:          datetime
    total_checkins:      int
    latest_stress_level: Optional[str]

    model_config = {"from_attributes": True}


class StudentProfileUpdate(BaseModel):
    """Payload for PUT /students/profile — all fields optional."""

    name:       Optional[str] = Field(None, min_length=1, max_length=255)
    university: Optional[str] = Field(None, max_length=255)
    semester:   Optional[int] = Field(None, ge=1, le=20)
    major:      Optional[str] = Field(None, max_length=255)


# =============================================================================
# Stats Schema
# =============================================================================

class StatsResponse(BaseModel):
    """Aggregated stress statistics for the current student."""

    total_checkins:       int
    average_stress_score: float
    stress_distribution:  Dict[str, int]          # {"Low": n, "Moderate": n, "High": n}
    trend:                List[Dict[str, object]]  # [{"date": "YYYY-MM-DD", "stress_score": f}]
    most_common_level:    str


# =============================================================================
# Generic response helpers
# =============================================================================

class MessageResponse(BaseModel):
    """Simple success/info message wrapper."""

    message: str
