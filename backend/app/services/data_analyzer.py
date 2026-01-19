from __future__ import annotations

from collections import defaultdict
from datetime import datetime, timedelta
from typing import Dict, List

from app.config import settings
from app.services.opensky_client import OpenSkyClient


class DataAnalyzer:
    def __init__(self, client: OpenSkyClient):
        self.client = client

    async def get_arrival_waves(self, airport_code: str) -> Dict:
        now = datetime.utcnow()
        begin = int(now.timestamp())
        end = int((now + timedelta(hours=2)).timestamp())
        arrivals = await self.client.get_arrivals(airport_code, begin, end)

        buckets = defaultdict(int)
        for flight in arrivals or []:
            last_seen = flight.get("lastSeen")
            if not last_seen:
                continue
            bucket_start = last_seen - (last_seen % (15 * 60))
            buckets[bucket_start] += 1

        if not buckets:
            return {"peak": None, "count": 0}

        peak_time, count = max(buckets.items(), key=lambda x: x[1])
        return {
            "peak": datetime.utcfromtimestamp(peak_time).isoformat(),
            "count": count,
        }

    def get_congestion_trend(self, current_count: int) -> Dict:
        baseline = settings.OPENSKY_BASELINE_COUNT
        if baseline <= 0:
            return {"percent": 0, "direction": "flat"}
        delta = ((current_count - baseline) / baseline) * 100
        direction = "up" if delta > 0 else "down" if delta < 0 else "flat"
        return {"percent": round(delta, 1), "direction": direction}

    def detect_holding_pattern(self, flight_track: Dict) -> bool:
        path = flight_track.get("path") or []
        if len(path) < 6:
            return False

        altitudes = [p[3] for p in path if len(p) > 3 and p[3] is not None]
        headings = [p[4] for p in path if len(p) > 4 and p[4] is not None]
        if len(altitudes) < 4 or len(headings) < 4:
            return False

        altitude_range = max(altitudes) - min(altitudes)
        total_rotation = 0
        for prev, cur in zip(headings, headings[1:]):
            delta = (cur - prev + 540) % 360 - 180
            total_rotation += abs(delta)
        return altitude_range < 120 and total_rotation >= 320

    async def get_workhorse_rating(self, icao24: str) -> Dict:
        now = datetime.utcnow()
        begin = int((now - timedelta(days=7)).timestamp())
        end = int(now.timestamp())
        flights = await self.client.get_aircraft_flights(icao24, begin, end)
        return {"segments": len(flights or [])}
