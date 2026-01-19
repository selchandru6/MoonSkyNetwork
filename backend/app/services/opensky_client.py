"""OpenSky API client."""

from typing import Dict, Optional
from pathlib import Path
import json
import time

import httpx

from app.config import settings
from app.utils.logger import get_logger

logger = get_logger(__name__)


class OpenSkyClient:
    """OpenSky API client."""

    def __init__(self) -> None:
        self._client = httpx.AsyncClient(
            base_url=settings.OPENSKY_API_URL,
            timeout=settings.OPENSKY_API_TIMEOUT,
        )
        self._auth: Optional[httpx.BasicAuth] = None
        self._client_id: Optional[str] = None
        self._client_secret: Optional[str] = None
        self._access_token: Optional[str] = None
        self._token_expires_at: float = 0.0
        self._load_credentials()

    def _load_credentials(self) -> None:
        candidates = [
            settings.OPENSKY_CREDENTIALS_PATH,
            "../credentials.json",
            "../@credentials.json",
            "credentials.json",
            "@credentials.json",
        ]
        for path in candidates:
            if not path:
                continue
            try:
                file_path = Path(path).expanduser().resolve()
                if not file_path.exists():
                    continue
                with file_path.open("r", encoding="utf-8") as handle:
                    payload = json.load(handle)
                self._client_id = payload.get("clientId") or payload.get("client_id")
                self._client_secret = payload.get("clientSecret") or payload.get("client_secret")
                username = payload.get("username")
                password = payload.get("password")
                if self._client_id and self._client_secret:
                    logger.info("Loaded OpenSky OAuth credentials file", extra={"path": str(file_path)})
                    return
                if username and password:
                    self._auth = httpx.BasicAuth(username, password)
                    logger.info("Loaded OpenSky basic credentials file", extra={"path": str(file_path)})
                    return
            except Exception as exc:
                logger.warning(
                    "Failed to load OpenSky credentials file",
                    extra={"path": path, "error": str(exc)},
                )
        if settings.OPENSKY_CLIENT_ID and settings.OPENSKY_CLIENT_SECRET:
            self._client_id = settings.OPENSKY_CLIENT_ID
            self._client_secret = settings.OPENSKY_CLIENT_SECRET
        if settings.OPENSKY_USERNAME and settings.OPENSKY_PASSWORD:
            self._auth = httpx.BasicAuth(settings.OPENSKY_USERNAME, settings.OPENSKY_PASSWORD)

    async def _get_bearer_token(self) -> Optional[str]:
        if self._client_id and self._client_secret:
            now = time.time()
            if self._access_token and now < self._token_expires_at - 30:
                return self._access_token
            try:
                response = await self._client.post(
                    settings.OPENSKY_OAUTH_TOKEN_URL,
                    data={"grant_type": "client_credentials"},
                    auth=httpx.BasicAuth(self._client_id, self._client_secret),
                    headers={"Content-Type": "application/x-www-form-urlencoded"},
                )
                response.raise_for_status()
                payload = response.json()
                token = payload.get("access_token")
                expires_in = int(payload.get("expires_in", 900))
                if token:
                    self._access_token = token
                    self._token_expires_at = time.time() + expires_in
                    return token
            except Exception as exc:
                logger.warning("OpenSky OAuth token fetch failed", extra={"error": str(exc)})
        return None

    async def _get_headers(self) -> Dict[str, str]:
        token = await self._get_bearer_token()
        if token:
            return {"Authorization": f"Bearer {token}"}
        return {}

    async def get_states(self) -> Dict:
        """Fetch current flight states from OpenSky."""
        headers = await self._get_headers()
        response = await self._client.get("/api/states/all", headers=headers, auth=self._auth)
        response.raise_for_status()
        data = response.json()
        if not isinstance(data, dict):
            logger.warning("Unexpected OpenSky response type", extra={"type": type(data)})
            return {}
        return data

    async def get_track(self, icao24: str, time: Optional[int] = None) -> Dict:
        """Fetch a track for a specific aircraft."""
        headers = await self._get_headers()

        params = {"icao24": icao24}
        if time is not None:
            params["time"] = time

        try:
            response = await self._client.get("/api/tracks/all", params=params, headers=headers, auth=self._auth)
            response.raise_for_status()
            data = response.json()
        except httpx.HTTPStatusError as exc:
            logger.warning(
                "OpenSky track lookup failed",
                extra={"icao24": icao24, "status": exc.response.status_code},
            )
            return {}
        if not isinstance(data, dict):
            logger.warning("Unexpected OpenSky response type", extra={"type": type(data)})
            return {}
        return data

    async def get_arrivals(self, airport: str, begin: int, end: int) -> list:
        headers = await self._get_headers()
        response = await self._client.get(
            "/api/flights/arrival",
            params={"airport": airport, "begin": begin, "end": end},
            headers=headers,
            auth=self._auth,
        )
        response.raise_for_status()
        return response.json()

    async def get_departures(self, airport: str, begin: int, end: int) -> list:
        headers = await self._get_headers()
        response = await self._client.get(
            "/api/flights/departure",
            params={"airport": airport, "begin": begin, "end": end},
            headers=headers,
            auth=self._auth,
        )
        response.raise_for_status()
        return response.json()

    async def get_flights_all(self, begin: int, end: int) -> list:
        headers = await self._get_headers()
        response = await self._client.get(
            "/api/flights/all",
            params={"begin": begin, "end": end},
            headers=headers,
            auth=self._auth,
        )
        response.raise_for_status()
        return response.json()

    async def get_states_own(self, serials: Optional[list[int]] = None) -> Dict:
        headers = await self._get_headers()
        params = {}
        if serials:
            params["serials"] = serials
        response = await self._client.get(
            "/api/states/own",
            params=params,
            headers=headers,
            auth=self._auth,
        )
        response.raise_for_status()
        data = response.json()
        if not isinstance(data, dict):
            logger.warning("Unexpected OpenSky response type", extra={"type": type(data)})
            return {}
        return data

    async def get_aircraft_flights(self, icao24: str, begin: int, end: int) -> list:
        headers = await self._get_headers()
        response = await self._client.get(
            "/api/flights/aircraft",
            params={"icao24": icao24, "begin": begin, "end": end},
            headers=headers,
            auth=self._auth,
        )
        response.raise_for_status()
        return response.json()

    async def close(self) -> None:
        """Close underlying HTTP client."""
        await self._client.aclose()
