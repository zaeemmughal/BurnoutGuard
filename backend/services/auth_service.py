# =============================================================================
# services/auth_service.py — Password hashing, JWT logic, auth dependency
# =============================================================================

from datetime import datetime, timedelta
from typing import Optional

import bcrypt
from fastapi import Depends, HTTPException, status
from fastapi.security import HTTPAuthorizationCredentials, HTTPBearer
from jose import JWTError, jwt
from sqlalchemy.orm import Session

from config import settings
from database import get_db
from models.db_models import Student

# ---------------------------------------------------------------------------
# Bearer token extractor used as a FastAPI dependency
# ---------------------------------------------------------------------------
_bearer_scheme = HTTPBearer()


# ---------------------------------------------------------------------------
# Password utilities (direct bcrypt — passlib's CryptContext is incompatible
# with bcrypt>=4.1 because it relies on a removed __about__.__version__ attr)
# ---------------------------------------------------------------------------

def hash_password(password: str) -> str:
    """
    Hash a plain-text password using bcrypt.

    Parameters
    ----------
    password : str — plain-text password from registration form

    Returns
    -------
    str — bcrypt hash safe to store in the database
    """
    pwd_bytes = password.encode("utf-8")[:72]  # bcrypt's 72-byte limit
    return bcrypt.hashpw(pwd_bytes, bcrypt.gensalt()).decode("utf-8")


def verify_password(plain: str, hashed: str) -> bool:
    """
    Verify a plain-text password against a stored bcrypt hash.

    Parameters
    ----------
    plain  : str — password supplied at login
    hashed : str — hash stored in the database

    Returns
    -------
    bool — True if the password matches
    """
    plain_bytes = plain.encode("utf-8")[:72]
    return bcrypt.checkpw(plain_bytes, hashed.encode("utf-8"))


# ---------------------------------------------------------------------------
# JWT utilities
# ---------------------------------------------------------------------------

def create_access_token(data: dict, expires_delta: Optional[timedelta] = None) -> str:
    """
    Create a signed JWT access token.

    Parameters
    ----------
    data          : dict — payload to encode (must include a "sub" key)
    expires_delta : timedelta | None — override default expiry

    Returns
    -------
    str — encoded JWT string
    """
    payload = data.copy()
    expire = datetime.utcnow() + (
        expires_delta
        if expires_delta
        else timedelta(minutes=settings.ACCESS_TOKEN_EXPIRE_MINUTES)
    )
    payload["exp"] = expire
    return jwt.encode(payload, settings.SECRET_KEY, algorithm=settings.ALGORITHM)


def decode_access_token(token: str) -> dict:
    """
    Decode and verify a JWT access token.

    Parameters
    ----------
    token : str — raw JWT string (without "Bearer " prefix)

    Returns
    -------
    dict — decoded payload

    Raises
    ------
    HTTPException 401 — if the token is invalid or expired
    """
    try:
        payload = jwt.decode(
            token, settings.SECRET_KEY, algorithms=[settings.ALGORITHM]
        )
        return payload
    except JWTError:
        raise HTTPException(
            status_code=status.HTTP_401_UNAUTHORIZED,
            detail="Invalid or expired token.",
            headers={"WWW-Authenticate": "Bearer"},
        )


# ---------------------------------------------------------------------------
# FastAPI auth dependency
# ---------------------------------------------------------------------------

def get_current_student(
    credentials: HTTPAuthorizationCredentials = Depends(_bearer_scheme),
    db: Session = Depends(get_db),
) -> Student:
    """
    FastAPI dependency that extracts and validates the Bearer token,
    then returns the authenticated Student ORM object.

    Usage in a route:
        current_student: Student = Depends(get_current_student)

    Raises
    ------
    HTTPException 401 — if the token is missing, invalid, or the student
                        no longer exists / is inactive
    """
    payload = decode_access_token(credentials.credentials)

    # "sub" holds the student's email (set at token creation time)
    email: Optional[str] = payload.get("sub")
    if email is None:
        raise HTTPException(
            status_code=status.HTTP_401_UNAUTHORIZED,
            detail="Token payload is missing subject claim.",
        )

    student = db.query(Student).filter(Student.email == email).first()
    if student is None or not student.is_active:
        raise HTTPException(
            status_code=status.HTTP_401_UNAUTHORIZED,
            detail="Student account not found or inactive.",
        )

    return student