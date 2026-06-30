# =============================================================================
# main.py — FastAPI application entry point
# =============================================================================

import logging

from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware

from config import settings
from database import init_db
from middleware.error_handler import register_error_handlers
from routes.auth import router as auth_router
from routes.checkin import router as checkin_router
from routes.predict import router as predict_router
from routes.student import model_router, router as student_router

# ---------------------------------------------------------------------------
# Logging setup — surfaces server-side errors in uvicorn output
# ---------------------------------------------------------------------------
logging.basicConfig(
    level=logging.DEBUG if settings.DEBUG else logging.INFO,
    format="%(asctime)s  %(levelname)-8s  %(name)s — %(message)s",
)
logger = logging.getLogger(__name__)


# ---------------------------------------------------------------------------
# Application factory
# ---------------------------------------------------------------------------
def create_app() -> FastAPI:
    """
    Build and configure the FastAPI application.

    Returns
    -------
    FastAPI — fully configured app instance ready for uvicorn.
    """
    app = FastAPI(
        title       = settings.APP_NAME,
        version     = settings.VERSION,
        description = (
            "REST API for the Student Stress & Burnout Predictor Flutter app.\n\n"
            "Authenticate with **POST /auth/register** or **POST /auth/login** "
            "to receive a Bearer token, then click **Authorize** above."
        ),
        docs_url    = "/docs",
        redoc_url   = "/redoc",
    )

    # ── CORS (allow all origins for Flutter development) ──────────────────
    app.add_middleware(
        CORSMiddleware,
        allow_origins     = ["*"],   # tighten to your domain in production
        allow_credentials = True,
        allow_methods     = ["*"],
        allow_headers     = ["*"],
    )

    # ── Global error handlers ─────────────────────────────────────────────
    register_error_handlers(app)

    # ── Routers ───────────────────────────────────────────────────────────
    app.include_router(auth_router)       # /auth/*
    app.include_router(predict_router)    # /predict
    app.include_router(checkin_router)    # /checkins/*
    app.include_router(student_router)    # /students/*
    app.include_router(model_router)      # /model/info

    # ── Root health-check ─────────────────────────────────────────────────
    @app.get("/", tags=["Health"], summary="API health check")
    def root() -> dict:
        """Public endpoint confirming the API is running."""
        return {
            "message": settings.APP_NAME,
            "version": settings.VERSION,
            "status":  "running",
            "docs":    "/docs",
        }

    # ── Startup event ─────────────────────────────────────────────────────
    @app.on_event("startup")
    def on_startup() -> None:
        """
        Runs once when the server boots:
        1. Create all DB tables (safe no-op if they already exist).
        2. Print a route map for quick visual confirmation.
        """
        init_db()

        logger.info("=" * 60)
        logger.info("🚀  %s v%s started", settings.APP_NAME, settings.VERSION)
        logger.info("    Visit http://localhost:8000/docs")
        logger.info("-" * 60)

        # Print registered routes for quick visibility
        routes = [
            (r.methods, r.path)
            for r in app.routes
            if hasattr(r, "methods") and r.path != "/"
        ]
        for methods, path in sorted(routes, key=lambda x: x[1]):
            logger.info("    %-8s %s", ",".join(sorted(methods)), path)

        logger.info("=" * 60)

    return app


# ---------------------------------------------------------------------------
# Application instance
# ---------------------------------------------------------------------------
app = create_app()


# ---------------------------------------------------------------------------
# Dev runner — python main.py
# ---------------------------------------------------------------------------
if __name__ == "__main__":
    import uvicorn

    uvicorn.run(
        "main:app",
        host     = "0.0.0.0",
        port     = 8000,
        reload   = settings.DEBUG,
        log_level = "debug" if settings.DEBUG else "info",
    )
