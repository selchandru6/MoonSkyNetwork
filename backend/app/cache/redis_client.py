"""Redis cache client."""

from typing import Optional

import redis.asyncio as redis

from app.config import settings
from app.utils.logger import get_logger

logger = get_logger(__name__)


class RedisClient:
    """Redis client wrapper."""

    def __init__(self) -> None:
        self._client: Optional[redis.Redis] = None

    async def connect(self) -> None:
        """Create Redis connection."""
        if self._client is not None:
            return
        self._client = redis.from_url(
            settings.REDIS_URL,
            socket_connect_timeout=settings.REDIS_SOCKET_CONNECT_TIMEOUT,
            socket_keepalive=settings.REDIS_SOCKET_KEEPALIVE,
            max_connections=settings.REDIS_POOL_SIZE,
            decode_responses=True,
        )
        await self._client.ping()
        logger.info("Redis connection established")

    async def disconnect(self) -> None:
        """Close Redis connection."""
        if self._client is None:
            return
        await self._client.close()
        self._client = None
        logger.info("Redis connection closed")

    async def ping(self) -> bool:
        """Ping Redis server."""
        if self._client is None:
            return False
        return bool(await self._client.ping())

    async def publish(self, channel: str, message: str) -> None:
        """Publish a message to a channel."""
        if self._client is None:
            raise RuntimeError("Redis client not connected.")
        await self._client.publish(channel, message)


redis_client = RedisClient()
