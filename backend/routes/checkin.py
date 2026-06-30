# =============================================================================
# routes/checkin.py — Check-in history endpoints
# =============================================================================

from typing import List

from fastapi import APIRouter, Depends, HTTPException, Query, status
from sqlalchemy.orm import Session

from database import get_db
from models.db_models import CheckIn, Student
from schemas.schemas import CheckInDetailResponse, CheckInHistoryItem, MessageResponse
from services.auth_service import get_current_student

router = APIRouter(prefix="/checkins", tags=["Check-Ins"])


# ---------------------------------------------------------------------------
# GET /checkins
# ---------------------------------------------------------------------------
@router.get(
    "",
    response_model=List[CheckInHistoryItem],
    summary="Get paginated check-in history for the current student",
)
def list_checkins(
    limit:           int     = Query(10, ge=1,  le=100, description="Max records to return"),
    skip:            int     = Query(0,  ge=0,          description="Records to skip (offset)"),
    db:              Session = Depends(get_db),
    current_student: Student = Depends(get_current_student),
) -> List[CheckInHistoryItem]:
    """
    Return a paginated list of check-in summaries for the authenticated student,
    ordered newest-first.

    Protected — requires a valid JWT.
    """
    checkins = (
        db.query(CheckIn)
        .filter(CheckIn.student_id == current_student.id)
        .order_by(CheckIn.checked_in_at.desc())
        .offset(skip)
        .limit(limit)
        .all()
    )
    return checkins


# ---------------------------------------------------------------------------
# GET /checkins/{checkin_id}
# ---------------------------------------------------------------------------
@router.get(
    "/{checkin_id}",
    response_model=CheckInDetailResponse,
    summary="Get full details of a single check-in",
)
def get_checkin(
    checkin_id:      int,
    db:              Session = Depends(get_db),
    current_student: Student = Depends(get_current_student),
) -> CheckInDetailResponse:
    """
    Return the complete feature inputs and prediction results for one check-in.

    Returns 404 if the check-in does not exist or belongs to a different student
    (prevents IDOR — Insecure Direct Object Reference).

    Protected — requires a valid JWT.
    """
    checkin = (
        db.query(CheckIn)
        .filter(
            CheckIn.id         == checkin_id,
            CheckIn.student_id == current_student.id,   # ownership check
        )
        .first()
    )
    if not checkin:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail=f"Check-in {checkin_id} not found.",
        )
    return checkin


# ---------------------------------------------------------------------------
# DELETE /checkins/{checkin_id}
# ---------------------------------------------------------------------------
@router.delete(
    "/{checkin_id}",
    response_model=MessageResponse,
    summary="Delete a check-in record",
)
def delete_checkin(
    checkin_id:      int,
    db:              Session = Depends(get_db),
    current_student: Student = Depends(get_current_student),
) -> MessageResponse:
    """
    Permanently delete a check-in record.

    Only the owning student can delete their own records.
    Returns 404 if not found or not owned by the current student.

    Protected — requires a valid JWT.
    """
    checkin = (
        db.query(CheckIn)
        .filter(
            CheckIn.id         == checkin_id,
            CheckIn.student_id == current_student.id,
        )
        .first()
    )
    if not checkin:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail=f"Check-in {checkin_id} not found.",
        )

    db.delete(checkin)
    db.commit()
    return MessageResponse(message=f"Check-in {checkin_id} deleted successfully.")
