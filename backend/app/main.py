"""
Flight Tracking System - Production Backend Application
Main entry point and FastAPI initialization

Production Standards:
- Structured logging with correlation IDs
- Comprehensive error handling
- Health checks and readiness probes
- Metrics and monitoring
- Request/response validation
- Security headers
- Rate limiting
"""

import logging
import sys
from contextlib import asynccontextmanager
from typing import Optional
from datetime import datetime

from fastapi import FastAPI, Request, status
from fastapi.middleware.cors import CORSMiddleware
from starlette.middleware.gzip import GZipMiddleware
from fastapi.responses import JSONResponse
from fastapi.exceptions import RequestValidationError

from app.config import settings
from app.database.database import init_db, close_db
from app.cache.redis_client import redis_client
from app.services.ingest_service import FlightIngestService
from app.api import routes, websocket_routes
from app.utils.logger import setup_logging, get_logger, add_correlation_id
from app.utils.metrics import setup_prometheus, metrics

# Initialize logger
logger = get_logger(__name__)

# Global service instances
ingest_service: Optional[FlightIngestService] = None
polling_task = None


@asynccontextmanager
async def lifespan(app: FastAPI):
    """
    Application lifecycle management.
    
    Handles:
    - Startup: Database, Redis, background services
    - Shutdown: Graceful cleanup and resource release
    """
    logger.info("Starting Flight Tracker application", extra={
        'event': 'app_startup',
        'timestamp': datetime.utcnow().isoformat()
    })
    
    # ============================================================================
    # STARTUP PHASE
    # ============================================================================
    try:
        # Initialize database
        logger.info("Initializing database connection")
        await init_db()
        logger.info("Database initialized successfully")
        
        # Connect to Redis
        logger.info("Connecting to Redis")
        await redis_client.connect()
        logger.info("Redis connection established")
        
        # Verify Redis connectivity
        try:
            pong = await redis_client.ping()
            logger.info("Redis ping successful", extra={'pong': pong})
        except Exception as e:
            logger.warning(f"Redis ping failed (non-critical): {e}")
        
        # Initialize flight ingest service
        logger.info("Initializing flight ingest service")
        global ingest_service
        ingest_service = FlightIngestService()
        
        # Start background polling task
        import asyncio
        global polling_task
        polling_task = asyncio.create_task(
            ingest_service.poll_flights(),
            name="flight_polling_service"
        )
        logger.info("Flight polling service started")
        
        logger.info("Application startup completed successfully", extra={
            'event': 'app_startup_complete',
            'timestamp': datetime.utcnow().isoformat()
        })
        
    except Exception as e:
        logger.error(f"Fatal error during startup: {e}", exc_info=True)
        raise
    
    yield
    
    # ============================================================================
    # SHUTDOWN PHASE
    # ============================================================================
    logger.info("Initiating application shutdown", extra={
        'event': 'app_shutdown',
        'timestamp': datetime.utcnow().isoformat()
    })
    
    try:
        # Cancel polling task
        if polling_task and not polling_task.done():
            logger.info("Cancelling flight polling task")
            polling_task.cancel()
            try:
                await polling_task
            except Exception as e:
                logger.warning(f"Error during polling task shutdown: {e}")
        
        # Disconnect Redis
        logger.info("Disconnecting Redis")
        await redis_client.disconnect()
        
        # Close database connections
        logger.info("Closing database connections")
        await close_db()
        
        logger.info("Application shutdown completed", extra={
            'event': 'app_shutdown_complete',
            'timestamp': datetime.utcnow().isoformat()
        })
        
    except Exception as e:
        logger.error(f"Error during shutdown: {e}", exc_info=True)


def create_app() -> FastAPI:
    """
    Factory function to create and configure FastAPI application.
    
    Includes:
    - Middleware setup (CORS, compression, logging)
    - Exception handlers
    - Route registration
    - Health check endpoints
    - Prometheus metrics
    
    Returns:
        FastAPI: Configured application instance
    """
    
    # Create FastAPI app with metadata
    app = FastAPI(
        title="Flight Tracker API",
        description="Production-grade real-time flight tracking system using OpenSky Network",
        version="1.0.0",
        docs_url="/api/docs",
        redoc_url="/api/redoc",
        openapi_url="/api/openapi.json",
        lifespan=lifespan
    )
    
    # ============================================================================
    # MIDDLEWARE SETUP
    # ============================================================================
    
    # CORS Middleware - Allow frontend to connect
    app.add_middleware(
        CORSMiddleware,
        allow_origins=settings.CORS_ORIGINS,
        allow_credentials=True,
        allow_methods=["*"],
        allow_headers=["*"],
        expose_headers=["X-Correlation-ID"],
        max_age=3600,  # Cache preflight requests for 1 hour
    )
    
    # Gzip compression for responses > 1KB
    app.add_middleware(
        GZipMiddleware,
        minimum_size=1024,
    )
    
    # ============================================================================
    # REQUEST/RESPONSE LOGGING MIDDLEWARE
    # ============================================================================
    
    @app.middleware("http")
    async def log_requests_middleware(request: Request, call_next):
        """
        Log all HTTP requests and responses.
        
        Adds:
        - Correlation ID (or generates new one)
        - Request timing
        - Status code
        - Response size
        """
        import uuid
        from time import time
        
        # Add correlation ID
        correlation_id = request.headers.get(
            "X-Correlation-ID",
            str(uuid.uuid4())
        )
        
        start_time = time()
        
        logger.info(
            f"Request: {request.method} {request.url.path}",
            extra={
                'correlation_id': correlation_id,
                'method': request.method,
                'path': request.url.path,
                'query_params': dict(request.query_params),
                'client_ip': request.client.host if request.client else 'unknown',
                'event': 'http_request_received'
            }
        )
        
        try:
            response = await call_next(request)
            
            # Calculate request duration
            duration = time() - start_time
            
            # Log response
            logger.info(
                f"Response: {response.status_code}",
                extra={
                    'correlation_id': correlation_id,
                    'status_code': response.status_code,
                    'duration_seconds': duration,
                    'event': 'http_response_sent'
                }
            )
            
            # Add correlation ID to response headers
            response.headers["X-Correlation-ID"] = correlation_id
            
            # Record metrics
            metrics.http_request_duration_seconds.labels(
                method=request.method,
                endpoint=request.url.path,
                status=response.status_code
            ).observe(duration)
            
            return response
            
        except Exception as e:
            duration = time() - start_time
            logger.error(
                f"Request error: {e}",
                extra={
                    'correlation_id': correlation_id,
                    'duration_seconds': duration,
                    'event': 'http_request_error'
                },
                exc_info=True
            )
            raise
    
    # ============================================================================
    # EXCEPTION HANDLERS
    # ============================================================================
    
    @app.exception_handler(RequestValidationError)
    async def validation_exception_handler(request: Request, exc: RequestValidationError):
        """Handle request validation errors gracefully."""
        logger.warning(
            f"Validation error: {exc}",
            extra={
                'correlation_id': request.headers.get("X-Correlation-ID"),
                'event': 'validation_error',
                'errors': exc.errors()
            }
        )
        
        return JSONResponse(
            status_code=status.HTTP_422_UNPROCESSABLE_ENTITY,
            content={
                "error": "Validation Error",
                "message": "Request validation failed",
                "details": [
                    {
                        "field": ".".join(str(x) for x in err.get("loc", [])),
                        "message": err.get("msg")
                    }
                    for err in exc.errors()
                ],
                "correlation_id": request.headers.get("X-Correlation-ID")
            },
            headers={"X-Correlation-ID": request.headers.get("X-Correlation-ID", "unknown")}
        )
    
    @app.exception_handler(Exception)
    async def general_exception_handler(request: Request, exc: Exception):
        """Handle unexpected exceptions."""
        import traceback
        import uuid
        
        error_id = str(uuid.uuid4())
        correlation_id = request.headers.get("X-Correlation-ID", str(uuid.uuid4()))
        
        logger.error(
            f"Unhandled exception: {exc}",
            extra={
                'correlation_id': correlation_id,
                'error_id': error_id,
                'event': 'unhandled_exception',
                'exception_type': type(exc).__name__
            },
            exc_info=True
        )
        
        return JSONResponse(
            status_code=status.HTTP_500_INTERNAL_SERVER_ERROR,
            content={
                "error": "Internal Server Error",
                "message": "An unexpected error occurred",
                "error_id": error_id,
                "correlation_id": correlation_id,
                "timestamp": datetime.utcnow().isoformat()
            },
            headers={"X-Correlation-ID": correlation_id}
        )
    
    # ============================================================================
    # HEALTH CHECK ENDPOINTS
    # ============================================================================
    
    @app.get("/health", tags=["system"], name="Health Check")
    async def health_check():
        """
        Basic health check endpoint.
        
        Returns:
            dict: Service status (up/down)
        """
        return {
            "status": "healthy",
            "timestamp": datetime.utcnow().isoformat(),
            "service": "flight-tracker-api",
            "version": "1.0.0"
        }
    
    @app.get("/ready", tags=["system"], name="Readiness Probe")
    async def readiness_probe():
        """
        Kubernetes readiness probe.
        
        Checks:
        - Database connectivity
        - Redis connectivity
        - Flight ingest service status
        
        Returns:
            dict: Detailed readiness status (200 if ready, 503 if not)
        """
        checks = {}
        is_ready = True
        
        # Check database
        try:
            from app.database.session import get_session
            async with get_session() as session:
                await session.execute("SELECT 1")
            checks['database'] = 'healthy'
        except Exception as e:
            checks['database'] = f'unhealthy: {str(e)}'
            is_ready = False
        
        # Check Redis
        try:
            pong = await redis_client.ping()
            checks['redis'] = 'healthy' if pong else 'unhealthy'
        except Exception as e:
            checks['redis'] = f'unhealthy: {str(e)}'
            is_ready = False
        
        # Check flight ingest service
        if ingest_service:
            checks['ingest_service'] = 'running'
        else:
            checks['ingest_service'] = 'not_initialized'
            is_ready = False
        
        status_code = status.HTTP_200_OK if is_ready else status.HTTP_503_SERVICE_UNAVAILABLE
        
        return JSONResponse(
            status_code=status_code,
            content={
                "ready": is_ready,
                "checks": checks,
                "timestamp": datetime.utcnow().isoformat()
            }
        )
    
    @app.get("/metrics", tags=["system"], name="Metrics")
    async def get_metrics():
        """
        Prometheus metrics endpoint.
        
        Returns:
            str: Metrics in Prometheus format
        """
        from prometheus_client import generate_latest, CONTENT_TYPE_LATEST
        from fastapi.responses import Response
        
        return Response(
            content=generate_latest(),
            media_type=CONTENT_TYPE_LATEST
        )
    
    # ============================================================================
    # ROUTE REGISTRATION
    # ============================================================================
    
    # Flight API routes
    app.include_router(
        routes.router,
        prefix="/api/v1",
        tags=["flights"]
    )
    
    # WebSocket routes
    app.include_router(
        websocket_routes.router,
        prefix="/ws",
        tags=["websocket"]
    )
    
    # ============================================================================
    # PROMETHEUS METRICS
    # ============================================================================
    
    setup_prometheus(app)
    
    logger.info("FastAPI application created successfully")
    
    return app


# Create the FastAPI application instance
app = create_app()


def main():
    """Entry point for running the application."""
    import uvicorn
    
    logger.info("Starting Uvicorn server", extra={
        'host': '0.0.0.0',
        'port': settings.API_PORT,
        'workers': settings.WORKERS,
        'log_level': settings.LOG_LEVEL
    })
    
    uvicorn.run(
        "app.main:app",
        host="0.0.0.0",
        port=settings.API_PORT,
        workers=settings.WORKERS,
        reload=settings.DEBUG,
        log_level=settings.LOG_LEVEL.lower(),
        access_log=True,
        use_colors=not settings.DEBUG
    )


if __name__ == "__main__":
    main()
