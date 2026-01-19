"""
Flight Tracking System - Configuration Management

Production Standards:
- Environment-based configuration
- Secure credential handling
- Validation of settings
- Sensible defaults
- Type-safe configuration
"""

import os
from typing import List
from functools import lru_cache
from pydantic_settings import BaseSettings
from pydantic import Field, validator


class Settings(BaseSettings):
    """
    Application configuration settings.
    
    Loads from .env file or environment variables.
    All sensitive data uses environment variables (never in code).
    """
    
    # ========================================================================
    # APPLICATION SETTINGS
    # ========================================================================
    
    APP_NAME: str = "Flight Tracker"
    APP_ENV: str = Field(default="development", description="Environment: development, staging, production")
    DEBUG: bool = Field(default=False, description="Debug mode")
    LOG_LEVEL: str = Field(default="INFO", description="Logging level")
    
    # API Settings
    API_HOST: str = Field(default="0.0.0.0", description="API host to bind to")
    API_PORT: int = Field(default=8000, description="API port")
    WORKERS: int = Field(default=4, description="Number of Uvicorn workers")
    RELOAD: bool = Field(default=False, description="Reload on code changes")
    
    # ========================================================================
    # DATABASE SETTINGS
    # ========================================================================
    
    DATABASE_URL: str = Field(
        default="postgresql+asyncpg://user:password@localhost:5432/flights_db",
        description="PostgreSQL connection URL"
    )
    
    DATABASE_ECHO: bool = Field(default=False, description="Echo SQL statements")
    DATABASE_POOL_SIZE: int = Field(default=20, description="Database connection pool size")
    DATABASE_MAX_OVERFLOW: int = Field(default=10, description="Max overflow connections")
    DATABASE_POOL_RECYCLE: int = Field(default=3600, description="Recycle connections after N seconds")
    DATABASE_POOL_PRE_PING: bool = Field(default=True, description="Verify connections before use")
    DATABASE_TIMEOUT: int = Field(default=30, description="Query timeout in seconds")
    
    # ========================================================================
    # REDIS SETTINGS
    # ========================================================================
    
    REDIS_URL: str = Field(
        default="redis://localhost:6379/0",
        description="Redis connection URL"
    )
    REDIS_SOCKET_CONNECT_TIMEOUT: int = Field(default=5, description="Redis connection timeout")
    REDIS_SOCKET_KEEPALIVE: bool = Field(default=True, description="Keep-alive for Redis connections")
    REDIS_POOL_SIZE: int = Field(default=10, description="Redis connection pool size")
    
    # ========================================================================
    # OPENSKY API SETTINGS
    # ========================================================================
    
    OPENSKY_USERNAME: str = Field(default="", description="OpenSky Network username")
    OPENSKY_PASSWORD: str = Field(default="", description="OpenSky Network password")
    OPENSKY_CLIENT_ID: str = Field(default="", description="OpenSky OAuth client id")
    OPENSKY_CLIENT_SECRET: str = Field(default="", description="OpenSky OAuth client secret")
    OPENSKY_API_URL: str = Field(default="https://opensky-network.org", description="OpenSky API base URL")
    OPENSKY_OAUTH_TOKEN_URL: str = Field(
        default="https://opensky-network.org/api/oauth/token",
        description="OpenSky OAuth token URL"
    )
    OPENSKY_API_TIMEOUT: int = Field(default=30, description="OpenSky API request timeout")
    OPENSKY_POLL_INTERVAL: int = Field(default=30, description="Polling interval in seconds")
    OPENSKY_MAX_RETRIES: int = Field(default=3, description="Max retries on API failure")
    OPENSKY_BACKOFF_MULTIPLIER: float = Field(default=2.0, description="Exponential backoff multiplier")
    OPENSKY_MAX_BACKOFF: int = Field(default=300, description="Max backoff in seconds")
    OPENSKY_CREDENTIALS_PATH: str = Field(
        default="../credentials.json",
        description="Path to OpenSky credentials.json"
    )
    OPENSKY_BASELINE_COUNT: int = Field(
        default=5000,
        description="Baseline flight count for congestion trend"
    )
    
    # ========================================================================
    # CORS SETTINGS
    # ========================================================================
    
    CORS_ORIGINS: List[str] = Field(
        default=[
            "http://localhost:3000",
            "http://localhost:5173",
            "http://localhost:8000",
            "http://127.0.0.1:3000",
            "http://127.0.0.1:5173",
            "http://127.0.0.1:8000",
        ],
        description="CORS allowed origins"
    )
    
    CORS_CREDENTIALS: bool = Field(default=True, description="Allow credentials in CORS")
    CORS_METHODS: List[str] = Field(default=["*"], description="CORS allowed methods")
    CORS_HEADERS: List[str] = Field(default=["*"], description="CORS allowed headers")
    
    # ========================================================================
    # SECURITY SETTINGS
    # ========================================================================
    
    API_KEY: str = Field(default="", description="API key for authentication (optional)")
    JWT_SECRET_KEY: str = Field(default="", description="JWT secret key")
    JWT_ALGORITHM: str = Field(default="HS256", description="JWT algorithm")
    JWT_EXPIRATION_HOURS: int = Field(default=24, description="JWT token expiration in hours")
    
    # Rate Limiting
    RATE_LIMIT_ENABLED: bool = Field(default=True, description="Enable rate limiting")
    RATE_LIMIT_REQUESTS: int = Field(default=100, description="Requests per minute per IP")
    RATE_LIMIT_WINDOW: int = Field(default=60, description="Rate limit window in seconds")
    
    # ========================================================================
    # DATA RETENTION SETTINGS
    # ========================================================================
    
    FLIGHT_RETENTION_DAYS: int = Field(default=90, description="Flight data retention in days")
    EVENT_RETENTION_DAYS: int = Field(default=180, description="Event data retention in days")
    CLEANUP_SCHEDULE_HOUR: int = Field(default=2, description="Hour of day to run cleanup (UTC)")
    
    # ========================================================================
    # INGEST SERVICE SETTINGS
    # ========================================================================
    
    INGEST_BATCH_SIZE: int = Field(default=500, description="Batch size for database inserts")
    INGEST_BATCH_TIMEOUT: float = Field(default=5.0, description="Timeout for batch processing")
    INGEST_MAX_CACHE_SIZE: int = Field(default=5000, description="Max flights to keep in memory")
    
    # ========================================================================
    # WEBSOCKET SETTINGS
    # ========================================================================
    
    WEBSOCKET_HEARTBEAT_INTERVAL: int = Field(default=30, description="WebSocket heartbeat interval")
    WEBSOCKET_BROADCAST_INTERVAL: float = Field(default=0.1, description="Broadcast interval in seconds")
    WEBSOCKET_BROADCAST_BATCH_SIZE: int = Field(default=100, description="Flights per broadcast")
    WEBSOCKET_MAX_CONNECTIONS: int = Field(default=1000, description="Max concurrent WebSocket connections")
    
    # ========================================================================
    # MONITORING & LOGGING SETTINGS
    # ========================================================================
    
    LOG_FORMAT: str = Field(default="json", description="Log format: json or text")
    LOG_FILE: str = Field(default="logs/flight-tracker.log", description="Log file path")
    ENABLE_PROMETHEUS: bool = Field(default=True, description="Enable Prometheus metrics")
    METRICS_PORT: int = Field(default=9090, description="Prometheus metrics port")
    
    # Sentry (error tracking - optional)
    SENTRY_DSN: str = Field(default="", description="Sentry DSN for error tracking")
    SENTRY_ENVIRONMENT: str = Field(default="development", description="Sentry environment")
    
    # ========================================================================
    # PERFORMANCE SETTINGS
    # ========================================================================
    
    ENABLE_QUERY_CACHING: bool = Field(default=True, description="Enable query caching")
    CACHE_TTL_SECONDS: int = Field(default=300, description="Cache time-to-live in seconds")
    ENABLE_COMPRESSION: bool = Field(default=True, description="Enable gzip compression")
    MIN_COMPRESSION_SIZE: int = Field(default=1024, description="Min size for compression")
    
    class Config:
        env_file = ".env"
        case_sensitive = True
        extra = "allow"  # Allow extra fields for extensibility
    
    @validator('LOG_LEVEL')
    def validate_log_level(cls, v):
        """Validate log level is one of valid options."""
        valid_levels = ['DEBUG', 'INFO', 'WARNING', 'ERROR', 'CRITICAL']
        if v.upper() not in valid_levels:
            raise ValueError(f"Log level must be one of {valid_levels}")
        return v.upper()
    
    @validator('APP_ENV')
    def validate_app_env(cls, v):
        """Validate app environment."""
        valid_envs = ['development', 'staging', 'production']
        if v.lower() not in valid_envs:
            raise ValueError(f"APP_ENV must be one of {valid_envs}")
        return v.lower()
    
    @validator('DATABASE_URL')
    def validate_database_url(cls, v):
        """Validate database URL format."""
        if not v or not v.startswith('postgresql+asyncpg://'):
            raise ValueError("DATABASE_URL must be valid PostgreSQL asyncpg connection string")
        return v
    
    @validator('REDIS_URL')
    def validate_redis_url(cls, v):
        """Validate Redis URL format."""
        if not v or not v.startswith('redis://'):
            raise ValueError("REDIS_URL must be valid Redis connection string")
        return v
    
    @property
    def is_production(self) -> bool:
        """Check if running in production."""
        return self.APP_ENV == 'production'
    
    @property
    def is_development(self) -> bool:
        """Check if running in development."""
        return self.APP_ENV == 'development'


@lru_cache()
def get_settings() -> Settings:
    """
    Get application settings (cached).
    
    Uses LRU cache to ensure settings are loaded only once per process.
    
    Returns:
        Settings: Application configuration
    """
    return Settings()


# Load settings immediately on module import
settings = get_settings()


# ============================================================================
# SETTINGS VALIDATION ON STARTUP
# ============================================================================

def validate_settings():
    """
    Validate critical settings on application startup.
    
    Raises:
        ValueError: If critical settings are missing or invalid
    """
    import sys
    from app.utils.logger import get_logger
    
    logger = get_logger(__name__)
    
    errors = []
    warnings = []
    
    # Critical settings (must be present)
    if not settings.DATABASE_URL:
        errors.append("DATABASE_URL is not set")
    
    if not settings.REDIS_URL:
        errors.append("REDIS_URL is not set")
    
    if not settings.OPENSKY_USERNAME or not settings.OPENSKY_PASSWORD:
        warnings.append("OpenSky credentials not configured (anonymous mode)")
    
    # Production-specific checks
    if settings.is_production:
        if settings.DEBUG:
            errors.append("DEBUG must be False in production")
        
        if not settings.JWT_SECRET_KEY:
            errors.append("JWT_SECRET_KEY is required in production")
        
        if settings.LOG_LEVEL == 'DEBUG':
            warnings.append("LOG_LEVEL is DEBUG in production (consider INFO)")
    
    # Log validation results
    if errors:
        for error in errors:
            logger.error(f"Configuration error: {error}")
        raise ValueError(f"Configuration validation failed: {errors}")
    
    if warnings:
        for warning in warnings:
            logger.warning(f"Configuration warning: {warning}")
    
    logger.info("Configuration validation passed", extra={
        'environment': settings.APP_ENV,
        'debug': settings.DEBUG,
        'database_url_valid': bool(settings.DATABASE_URL),
        'redis_url_valid': bool(settings.REDIS_URL)
    })


if __name__ == "__main__":
    # Print all settings
    print(settings.model_dump(exclude={'OPENSKY_PASSWORD', 'JWT_SECRET_KEY', 'API_KEY'}))
