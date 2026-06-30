# =============================================================================
# routes/auth.py — Authentication endpoints (register / login / me)
# =============================================================================

from fastapi import APIRouter, Depends, HTTPException, status
from sqlalchemy.orm import Session

from database import get_db
from models.db_models import Student
from schemas.schemas import StudentLogin, StudentRegister, TokenResponse
from services.auth_service import (
    create_access_token,
    get_current_student,
    hash_password,
    verify_password,
)

router = APIRouter(prefix="/auth", tags=["Authentication"])


# ---------------------------------------------------------------------------
# POST /auth/register
# ---------------------------------------------------------------------------
@router.post(
    "/register",
    response_model=TokenResponse,
    status_code=status.HTTP_201_CREATED,
    summary="Register a new student account",
)
def register(payload: StudentRegister, db: Session = Depends(get_db)) -> TokenResponse:
    """
    Create a new student account and return a JWT access token.

    - Validates that the email address is not already in use.
    - Stores a bcrypt hash of the password (never the plain text).
    - Issues a JWT token immediately so the user is logged in upon registration.
    """
    # Check email uniqueness
    existing = db.query(Student).filter(Student.email == payload.email).first()
    if existing:
        raise HTTPException(
            status_code=status.HTTP_409_CONFLICT,
            detail="An account with this email already exists.",
        )

    student = Student(
        name          = payload.name,
        email         = payload.email,
        password_hash = hash_password(payload.password),
        university    = payload.university,
        semester      = payload.semester,
        major         = payload.major,
    )
    db.add(student)
    db.commit()
    db.refresh(student)

    token = create_access_token({"sub": student.email})

    return TokenResponse(
        access_token = token,
        student_id   = student.id,
        name         = student.name,
        email        = student.email,
    )


# ---------------------------------------------------------------------------
# POST /auth/login
# ---------------------------------------------------------------------------
@router.post(
    "/login",
    response_model=TokenResponse,
    summary="Login and receive a JWT token",
)
def login(payload: StudentLogin, db: Session = Depends(get_db)) -> TokenResponse:
    """
    Authenticate a student with email and password.

    Returns a JWT access token on success.
    Returns HTTP 401 for both "email not found" and "wrong password"
    (same error prevents user enumeration attacks).
    """
    student = db.query(Student).filter(Student.email == payload.email).first()

    # Use a generic error for both missing account and wrong password
    auth_error = HTTPException(
        status_code=status.HTTP_401_UNAUTHORIZED,
        detail="Invalid email or password.",
    )

    if not student or not student.is_active:
        raise auth_error

    if not verify_password(payload.password, student.password_hash):
        raise auth_error

    token = create_access_token({"sub": student.email})

    return TokenResponse(
        access_token = token,
        student_id   = student.id,
        name         = student.name,
        email        = student.email,
    )


# ---------------------------------------------------------------------------
# GET /auth/me
# ---------------------------------------------------------------------------
@router.get(
    "/me",
    summary="Get the currently authenticated student",
)
def me(current_student: Student = Depends(get_current_student)) -> dict:
    """
    Return basic profile information for the bearer-token holder.
    Protected — requires a valid JWT in the Authorization header.
    """
    return {
        "id":         current_student.id,
        "name":       current_student.name,
        "email":      current_student.email,
        "university": current_student.university,
        "semester":   current_student.semester,
        "major":      current_student.major,
        "created_at": current_student.created_at,
        "is_active":  current_student.is_active,
    }
