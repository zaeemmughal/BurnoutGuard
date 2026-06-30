# =============================================================================
# database.py — SQLAlchemy engine, session factory, and base model
# =============================================================================

from sqlalchemy import create_engine
from sqlalchemy.orm import sessionmaker, declarative_base
from sqlalchemy.pool import StaticPool

from config import settings

# ---------------------------------------------------------------------------
# Engine
# ---------------------------------------------------------------------------
# StaticPool + check_same_thread=False are SQLite-specific settings required
# when the same in-memory / file DB is accessed from multiple threads (FastAPI
# runs handlers concurrently).  Safe to remove both for PostgreSQL.
engine = create_engine(
    settings.DATABASE_URL,
    connect_args={"check_same_thread": False},   # SQLite only
    poolclass=StaticPool,                         # SQLite only
    echo=settings.DEBUG,                          # log SQL in debug mode
)

# ---------------------------------------------------------------------------
# Session factory
# ---------------------------------------------------------------------------
SessionLocal = sessionmaker(autocommit=False, autoflush=False, bind=engine)

# ---------------------------------------------------------------------------
# Declarative base — all ORM models inherit from this
# ---------------------------------------------------------------------------
Base = declarative_base()


# ---------------------------------------------------------------------------
# FastAPI dependency — yields a DB session and closes it after the request
# ---------------------------------------------------------------------------
def get_db():
    """
    Yield a SQLAlchemy session for use inside a request, then close it.

    Usage (in a route):
        db: Session = Depends(get_db)
    """
    db = SessionLocal()
    try:
        yield db
    finally:
        db.close()


# ---------------------------------------------------------------------------
# Table initialisation — called once on application startup
# ---------------------------------------------------------------------------
def init_db() -> None:
    """
    Create all tables defined via SQLAlchemy ORM models.
    Safe to call on every startup — existing tables are left untouched.
    """
    # Import models here so that Base.metadata is populated before create_all
    from models import db_models  # noqa: F401

    Base.metadata.create_all(bind=engine)
    print("✅  Database tables initialised.")
