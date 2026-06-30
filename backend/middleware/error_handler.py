# =============================================================================
# middleware/error_handler.py — Global exception handlers
# =============================================================================

import logging

from fastapi import FastAPI, HTTPException, Request, status
from fastapi.exceptions import RequestValidationError
from fastapi.responses import JSONResponse
from sqlalchemy.exc import SQLAlchemyError

logger = logging.getLogger(__name__)


def register_error_handlers(app: FastAPI) -> None:
    """
    Attach global exception handlers to the FastAPI application instance.

    Handlers registered here:
    - RequestValidationError → 422 with structured field-level messages
    - SQLAlchemyError        → 500 with generic "Database error" message
    - HTTPException          → passed through unchanged
    - Exception              → 500 with "Internal server error" + server log

    Parameters
    ----------
    app : FastAPI — the application instance created in main.py
    """

    # ── 422 Validation errors (Pydantic / FastAPI input validation) ──────────
    @app.exception_handler(RequestValidationError)
    async def validation_error_handler(
        request: Request, exc: RequestValidationError
    ) -> JSONResponse:
        """
        Convert FastAPI's raw validation error into a readable list of
        field-level messages so the Flutter client can surface them easily.
        """
        errors = []
        for error in exc.errors():
            field = " → ".join(str(loc) for loc in error["loc"])
            errors.append({"field": field, "message": error["msg"]})

        return JSONResponse(
            status_code=status.HTTP_422_UNPROCESSABLE_ENTITY,
            content={
                "detail": "Validation failed. Please check your input.",
                "errors": errors,
            },
        )

    # ── 500 Database errors ──────────────────────────────────────────────────
    @app.exception_handler(SQLAlchemyError)
    async def database_error_handler(
        request: Request, exc: SQLAlchemyError
    ) -> JSONResponse:
        """
        Catch unhandled SQLAlchemy errors and return a safe 500 response.
        The raw DB error is logged server-side but never exposed to the client.
        """
        logger.error("Database error on %s %s: %s", request.method, request.url, exc)
        return JSONResponse(
            status_code=status.HTTP_500_INTERNAL_SERVER_ERROR,
            content={"detail": "A database error occurred. Please try again later."},
        )

    # ── Pass-through HTTP exceptions (4xx raised explicitly in routes) ───────
    @app.exception_handler(HTTPException)
    async def http_exception_handler(
        request: Request, exc: HTTPException
    ) -> JSONResponse:
        """
        Re-wrap HTTPExceptions into a consistent JSON envelope so every error
        response from the API has the same shape: {"detail": "..."}.
        """
        return JSONResponse(
            status_code=exc.status_code,
            content={"detail": exc.detail},
            headers=getattr(exc, "headers", None),
        )

    # ── 500 Catch-all for unexpected exceptions ──────────────────────────────
    @app.exception_handler(Exception)
    async def generic_error_handler(
        request: Request, exc: Exception
    ) -> JSONResponse:
        """
        Last-resort handler for any unhandled exception.
        Logs the full traceback on the server; returns a safe message to client.
        """
        logger.exception(
            "Unhandled exception on %s %s", request.method, request.url
        )
        return JSONResponse(
            status_code=status.HTTP_500_INTERNAL_SERVER_ERROR,
            content={"detail": "An internal server error occurred."},
        )
