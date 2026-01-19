"""Database connection and initialization."""

from sqlalchemy import text
from sqlalchemy.ext.asyncio import AsyncEngine, create_async_engine

from app.config import settings
from app.utils.logger import get_logger

logger = get_logger(__name__)

engine: AsyncEngine | None = None


async def init_db():
    """Initialize database connection."""
    global engine
    if engine is not None:
        return

    engine = create_async_engine(
        settings.DATABASE_URL,
        echo=settings.DATABASE_ECHO,
        pool_size=settings.DATABASE_POOL_SIZE,
        max_overflow=settings.DATABASE_MAX_OVERFLOW,
        pool_recycle=settings.DATABASE_POOL_RECYCLE,
        pool_pre_ping=settings.DATABASE_POOL_PRE_PING,
    )

    try:
        async with engine.begin() as conn:
            await conn.execute(text("SELECT 1"))
        logger.info("Database connection established")
    except Exception as exc:
        logger.error("Database connection failed", exc_info=True, extra={"error": str(exc)})
        raise


async def close_db():
    """Close database connection."""
    global engine
    if engine is None:
        return
    await engine.dispose()
    engine = None
    logger.info("Database connection closed")
