"""Database session management."""

from contextlib import asynccontextmanager
from typing import AsyncIterator

from sqlalchemy.ext.asyncio import AsyncSession, async_sessionmaker

from app.database import database

_sessionmaker: async_sessionmaker[AsyncSession] | None = None


def _get_sessionmaker() -> async_sessionmaker[AsyncSession]:
    global _sessionmaker
    if _sessionmaker is None:
        if database.engine is None:
            raise RuntimeError("Database engine not initialized. Call init_db() first.")
        _sessionmaker = async_sessionmaker(database.engine, expire_on_commit=False)
    return _sessionmaker


@asynccontextmanager
async def get_session() -> AsyncIterator[AsyncSession]:
    """Get database session."""
    if database.engine is None:
        await database.init_db()
    sessionmaker = _get_sessionmaker()
    async with sessionmaker() as session:
        yield session
