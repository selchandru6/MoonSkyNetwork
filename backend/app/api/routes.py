"""API routes."""
from datetime import datetime
from typing import List

from fastapi import APIRouter, Query
from sqlalchemy import text

from app.database.session import get_session
from app.services.opensky_client import OpenSkyClient
from app.services.data_analyzer import DataAnalyzer

router = APIRouter()
opensky_client = OpenSkyClient()
analyzer = DataAnalyzer(opensky_client)
_has_squawk_column: bool | None = None


async def _supports_squawk_column() -> bool:
    global _has_squawk_column
    if _has_squawk_column is not None:
        return _has_squawk_column
    query = text(
        """
        SELECT 1
        FROM information_schema.columns
        WHERE table_name = 'flight_states'
          AND column_name = 'squawk'
        """
    )
    async with get_session() as session:
        result = await session.execute(query)
        _has_squawk_column = result.first() is not None
    return _has_squawk_column


@router.get("/health")
async def health_check():
    """Health check endpoint."""
    return {"status": "ok"}


@router.get("/flights")
async def get_active_flights(limit: int = Query(200, ge=1, le=2000)) -> List[dict]:
    """Return latest flight state per aircraft."""
    has_squawk = await _supports_squawk_column()
    select_squawk = "squawk" if has_squawk else "NULL as squawk"
    query = text(
        f"""
        SELECT DISTINCT ON (icao24)
            icao24,
            callsign,
            origin_country,
            time_position,
            last_contact,
            longitude,
            latitude,
            baro_altitude,
            velocity,
            true_track,
            vertical_rate,
            on_ground,
            {select_squawk}
        FROM flight_states
        WHERE time_position IS NOT NULL
        ORDER BY icao24, time_position DESC
        LIMIT :limit
        """
    )
    async with get_session() as session:
        result = await session.execute(query, {"limit": limit})
        rows = result.mappings().all()
    flights = []
    for row in rows:
        flight = dict(row)
        if flight.get("time_position"):
            flight["time_position"] = flight["time_position"].isoformat()
        if flight.get("last_contact"):
            flight["last_contact"] = flight["last_contact"].isoformat()
        flights.append(flight)
    return flights


@router.get("/stats")
async def get_flight_stats() -> dict:
    """Return basic flight statistics for dashboard."""
    query = text(
        """
        WITH latest AS (
            SELECT DISTINCT ON (icao24)
                icao24,
                on_ground
            FROM flight_states
            WHERE time_position >= (NOW() - INTERVAL '5 minutes')
            ORDER BY icao24, time_position DESC
        )
        SELECT
            COUNT(*) AS total_flights,
            COALESCE(SUM(CASE WHEN on_ground THEN 1 ELSE 0 END), 0) AS on_ground,
            COALESCE(SUM(CASE WHEN on_ground = false THEN 1 ELSE 0 END), 0) AS in_air
        FROM latest
        """
    )
    async with get_session() as session:
        result = await session.execute(query)
        row = result.mappings().one()
    return {
        "totalFlights": int(row["total_flights"] or 0),
        "onGround": int(row["on_ground"] or 0),
        "inAir": int(row["in_air"] or 0),
        "timestamp": datetime.utcnow().isoformat(),
    }


@router.get("/tracks/{icao24}")
async def get_flight_track(
    icao24: str,
    time: int | None = Query(None, description="Epoch seconds for track lookup"),
) -> dict:
    """Return track points for a specific aircraft."""
    data = await opensky_client.get_track(icao24, time)
    return data or {}


@router.get("/analysis/arrival-waves")
async def get_arrival_waves(airport: str) -> dict:
    return await analyzer.get_arrival_waves(airport)


@router.get("/analysis/congestion-trend")
async def get_congestion_trend(current: int = Query(..., ge=0)) -> dict:
    return analyzer.get_congestion_trend(current)


@router.get("/analysis/holding-pattern/{icao24}")
async def get_holding_pattern(icao24: str) -> dict:
    track = await opensky_client.get_track(icao24, None)
    return {"holding": analyzer.detect_holding_pattern(track)}


@router.get("/analysis/workhorse/{icao24}")
async def get_workhorse_rating(icao24: str) -> dict:
    return await analyzer.get_workhorse_rating(icao24)


@router.get("/opensky/states/own")
async def get_states_own(serials: List[int] | None = Query(None)) -> dict:
    return await opensky_client.get_states_own(serials)


@router.get("/opensky/flights/all")
async def get_flights_all(begin: int = Query(...), end: int = Query(...)) -> list:
    return await opensky_client.get_flights_all(begin, end)


@router.get("/opensky/flights/arrival")
async def get_flights_arrival(airport: str, begin: int = Query(...), end: int = Query(...)) -> list:
    return await opensky_client.get_arrivals(airport, begin, end)


@router.get("/opensky/flights/departure")
async def get_flights_departure(airport: str, begin: int = Query(...), end: int = Query(...)) -> list:
    return await opensky_client.get_departures(airport, begin, end)


@router.get("/opensky/flights/aircraft")
async def get_flights_aircraft(icao24: str, begin: int = Query(...), end: int = Query(...)) -> list:
    return await opensky_client.get_aircraft_flights(icao24, begin, end)


@router.get("/system/status")
async def get_system_status() -> dict:
    """Return ingest status for UI health badge."""
    try:
        from app.main import ingest_service
    except Exception:
        ingest_service = None
    if ingest_service:
        return ingest_service.get_status()
    return {"last_success_at": None, "last_error_at": None, "rate_limited_until": None}
