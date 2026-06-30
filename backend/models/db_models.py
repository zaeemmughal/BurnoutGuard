# =============================================================================
# models/db_models.py — SQLAlchemy ORM table definitions
# =============================================================================

from datetime import datetime

from sqlalchemy import (
    Boolean,
    Column,
    DateTime,
    Float,
    ForeignKey,
    Index,
    Integer,
    String,
)
from sqlalchemy.orm import relationship

from database import Base


class Student(Base):
    """
    Represents a registered student.

    Columns
    -------
    id               : auto-incremented primary key
    name             : full display name
    email            : unique login identifier (indexed for fast lookup)
    password_hash    : bcrypt hash — never store plain text
    university       : optional institution name
    semester         : optional current semester number
    major            : optional field of study
    created_at       : UTC timestamp when the account was created
    is_active        : soft-delete / account suspension flag
    checkins         : back-populated list of CheckIn records
    """

    __tablename__ = "students"

    id            = Column(Integer, primary_key=True, autoincrement=True)
    name          = Column(String(255), nullable=False)
    email         = Column(String(255), unique=True, nullable=False, index=True)
    password_hash = Column(String(255), nullable=False)
    university    = Column(String(255), nullable=True)
    semester      = Column(Integer, nullable=True)
    major         = Column(String(255), nullable=True)
    created_at    = Column(DateTime, default=datetime.utcnow, nullable=False)
    is_active     = Column(Boolean, default=True, nullable=False)

    # One-to-many: a student can have many check-ins
    checkins = relationship(
        "CheckIn",
        back_populates="student",
        cascade="all, delete-orphan",
        lazy="select",
    )

    def __repr__(self) -> str:
        return f"<Student id={self.id} email={self.email!r}>"


class CheckIn(Base):
    """
    Represents a single daily check-in submission and its ML prediction.

    The 20 feature columns mirror the dataset used to train the model.
    Prediction results are stored alongside so history is queryable without
    re-running the model.

    Columns
    -------
    (feature columns)         : the 20 integer inputs from the Flutter app
    predicted_stress_level    : "Low" | "Moderate" | "High"
    stress_score              : 0.0–100.0 composite score
    low/moderate/high_prob    : raw model probabilities
    risk_message              : human-readable risk summary
    checked_in_at             : UTC timestamp of the check-in
    student                   : back-reference to the owning Student
    """

    __tablename__ = "checkins"

    # ── Primary key & foreign key ─────────────────────────────────────────
    id         = Column(Integer, primary_key=True, autoincrement=True)
    student_id = Column(
        Integer, ForeignKey("students.id", ondelete="CASCADE"), nullable=False, index=True
    )

    # ── The 20 model input features ───────────────────────────────────────
    anxiety_level                = Column(Integer, nullable=False)
    self_esteem                  = Column(Integer, nullable=False)
    mental_health_history        = Column(Integer, nullable=False)
    depression                   = Column(Integer, nullable=False)
    headache                     = Column(Integer, nullable=False)
    blood_pressure               = Column(Integer, nullable=False)
    sleep_quality                = Column(Integer, nullable=False)
    breathing_problem            = Column(Integer, nullable=False)
    noise_level                  = Column(Integer, nullable=False)
    living_conditions            = Column(Integer, nullable=False)
    safety                       = Column(Integer, nullable=False)
    basic_needs                  = Column(Integer, nullable=False)
    academic_performance         = Column(Integer, nullable=False)
    study_load                   = Column(Integer, nullable=False)
    teacher_student_relationship = Column(Integer, nullable=False)
    future_career_concerns       = Column(Integer, nullable=False)
    social_support               = Column(Integer, nullable=False)
    peer_pressure                = Column(Integer, nullable=False)
    extracurricular_activities   = Column(Integer, nullable=False)
    bullying                     = Column(Integer, nullable=False)

    # ── Prediction results ────────────────────────────────────────────────
    predicted_stress_level = Column(String(20), nullable=False)
    stress_score           = Column(Float,      nullable=False)
    low_probability        = Column(Float,      nullable=False)
    moderate_probability   = Column(Float,      nullable=False)
    high_probability       = Column(Float,      nullable=False)
    risk_message           = Column(String(512), nullable=False)

    # ── Metadata ──────────────────────────────────────────────────────────
    checked_in_at = Column(DateTime, default=datetime.utcnow, nullable=False)

    # Many-to-one: each check-in belongs to one student
    student = relationship("Student", back_populates="checkins")

    # Index to speed up "latest check-ins for a student" queries
    __table_args__ = (
        Index("ix_checkins_student_id_checked_in_at", "student_id", "checked_in_at"),
    )

    def __repr__(self) -> str:
        return (
            f"<CheckIn id={self.id} student_id={self.student_id} "
            f"level={self.predicted_stress_level!r}>"
        )
