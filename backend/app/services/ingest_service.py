"""
Flight Tracking System - Production Ingest Service

Production Standards:
- Async processing
- Error recovery with exponential backoff
- Health monitoring
- Comprehensive logging
- Rate limiting compliance
"""

import asyncio
import json
import logging
from datetime import datetime, timedelta
from typing import Dict, Set, List, Optional, Tuple
from dataclasses import dataclass, asdict

from sqlalchemy import text

from app.config import settings
from app.services.opensky_client import OpenSkyClient
import httpx
from app.cache.redis_client import redis_client
from app.database.session import get_session
from app.utils.logger import get_logger
from app.utils.metrics import metrics

logger = get_logger(__name__)


@dataclass
class FlightState:
    """Represents a single aircraft's state vector."""
    icao24: str
    call_sign: Optional[str]
    latitude: Optional[float]
    longitude: Optional[float]
    baro_altitude: Optional[float]
    geometric_altitude: Optional[float]
    ground_speed: Optional[float]
    true_track: Optional[float]
    vertical_rate: Optional[float]
    on_ground: Optional[bool]
    time_position: datetime
    last_contact: Optional[datetime]
    origin_country: Optional[str]
    squawk: Optional[str]
    position_source: int
    category: int
    
    def to_dict(self) -> dict:
        """Convert to dictionary for JSON serialization."""
        data = asdict(self)
        # Convert datetime to ISO string
        data['time_position'] = (
            self.time_position.isoformat() if self.time_position else None
        )
        data['last_contact'] = (
            self.last_contact.isoformat() if self.last_contact else None
        )
        if self.squawk is None:
            data['squawk'] = None
        # Normalize field names for API consumers
        data['callsign'] = data.pop('call_sign')
        data['velocity'] = data.pop('ground_speed')
        return data


class AdaptiveRateLimiter:
    """
    Implements exponential backoff for rate limiting.
    
    OpenSky API limits:
    - 10 requests/minute per IP
    - 4000 requests/day per IP
    """
    
    def __init__(self):
        self.request_count = 0
        self.reset_time = datetime.utcnow()
        self.base_interval = settings.OPENSKY_POLL_INTERVAL
        self.current_backoff = self.base_interval
        self.failure_count = 0
    
    async def wait_before_request(self):
        """Wait before making next request."""
        current_time = datetime.utcnow()
        
        # Reset counter every minute
        if (current_time - self.reset_time).total_seconds() >= 60:
            self.request_count = 0
            self.reset_time = current_time
        
        # Check if we're at limit
        if self.request_count >= 10:
            remaining = 60 - (current_time - self.reset_time).total_seconds()
            logger.warning(
                f"Rate limit approaching: {self.request_count}/10 requests used",
                extra={'remaining_seconds': remaining}
            )
            await asyncio.sleep(remaining + 1)
            return
        
        self.request_count += 1
        await asyncio.sleep(self.current_backoff)
    
    def on_success(self):
        """Reset backoff on successful request."""
        self.failure_count = 0
        self.current_backoff = self.base_interval
    
    def on_failure(self):
        """Apply exponential backoff on failure."""
        self.failure_count += 1
        self.current_backoff = min(
            self.base_interval * (settings.OPENSKY_BACKOFF_MULTIPLIER ** self.failure_count),
            settings.OPENSKY_MAX_BACKOFF
        )
        logger.warning(
            f"Rate limiter backoff applied: {self.current_backoff:.1f}s",
            extra={'failure_count': self.failure_count}
        )


class AnomalyDetector:
    """
    Detects anomalies in flight data.
    
    Monitors:
    - Excessive speeds
    - Impossible altitude changes
    - Rapid climbs/descents
    - Position jumps
    """
    
    # Physical constraints
    MAX_SPEED_MS = 320  # m/s (~1150 km/h)
    MAX_CLIMB_RATE_MS = 15  # m/s (3000 ft/min)
    MAX_DESCENT_RATE_MS = -10  # m/s (-2000 ft/min)
    MAX_ALTITUDE_M = 13000  # 43000 ft
    MIN_ALTITUDE_M = -100  # Allow slight below sea level
    
    @staticmethod
    def detect(prev_state: Optional[FlightState], 
               curr_state: FlightState) -> List[Dict]:
        """
        Detect anomalies between consecutive states.
        
        Args:
            prev_state: Previous flight state (or None if first)
            curr_state: Current flight state
            
        Returns:
            List of detected anomalies
        """
        anomalies = []
        
        if not prev_state:
            return anomalies
        
        # 1. Speed anomaly
        if curr_state.ground_speed and curr_state.ground_speed > AnomalyDetector.MAX_SPEED_MS:
            anomalies.append({
                'type': 'excessive_speed',
                'severity': 5,
                'value': curr_state.ground_speed,
                'max': AnomalyDetector.MAX_SPEED_MS
            })
        
        # 2. Altitude anomaly
        if (curr_state.baro_altitude and 
            prev_state.baro_altitude and
            curr_state.time_position and prev_state.time_position):
            
            alt_delta = curr_state.baro_altitude - prev_state.baro_altitude
            time_delta = (curr_state.time_position - prev_state.time_position).total_seconds()
            
            if time_delta > 0:
                climb_rate = alt_delta / time_delta
                
                if climb_rate > AnomalyDetector.MAX_CLIMB_RATE_MS:
                    anomalies.append({
                        'type': 'excessive_climb',
                        'severity': 4,
                        'climb_rate': climb_rate,
                        'max': AnomalyDetector.MAX_CLIMB_RATE_MS
                    })
                
                if climb_rate < AnomalyDetector.MAX_DESCENT_RATE_MS:
                    anomalies.append({
                        'type': 'excessive_descent',
                        'severity': 3,
                        'descent_rate': climb_rate,
                        'min': AnomalyDetector.MAX_DESCENT_RATE_MS
                    })
        
        # 3. Altitude bounds check
        if curr_state.baro_altitude:
            if not (AnomalyDetector.MIN_ALTITUDE_M <= curr_state.baro_altitude <= AnomalyDetector.MAX_ALTITUDE_M):
                anomalies.append({
                    'type': 'altitude_out_of_bounds',
                    'severity': 2,
                    'value': curr_state.baro_altitude,
                    'min': AnomalyDetector.MIN_ALTITUDE_M,
                    'max': AnomalyDetector.MAX_ALTITUDE_M
                })
        
        return anomalies


class FlightIngestService:
    """
    Production-grade flight data ingestion service.
    
    Responsibilities:
    - Poll OpenSky API at regular intervals
    - Validate and enrich flight data
    - Detect state changes and anomalies
    - Persist to database
    - Broadcast to WebSocket clients
    """
    
    def __init__(self):
        self.flight_cache: Dict[str, FlightState] = {}
        self.rate_limiter = AdaptiveRateLimiter()
        self.opensky_client = OpenSkyClient()
        self.is_running = False
        self.last_poll_time: Optional[datetime] = None
        self.poll_count = 0
        self.error_count = 0
        self.last_success_at: Optional[datetime] = None
        self.last_error_at: Optional[datetime] = None
        self.last_error_message: Optional[str] = None
        self.rate_limited_until: Optional[datetime] = None
    
    async def poll_flights(self):
        """
        Main polling loop.
        
        Runs continuously, polling OpenSky API at configured intervals.
        Implements graceful error handling and recovery.
        """
        self.is_running = True
        logger.info("Flight ingest service started", extra={'event': 'ingest_service_started'})
        
        while self.is_running:
            try:
                if self.rate_limited_until:
                    remaining = (self.rate_limited_until - datetime.utcnow()).total_seconds()
                    if remaining > 0:
                        await asyncio.sleep(remaining)
                # Rate limiting
                await self.rate_limiter.wait_before_request()
                
                # Poll OpenSky API
                start_time = datetime.utcnow()
                states_response = await self.opensky_client.get_states()
                
                # Process states
                await self._process_states(states_response.get('states', []))
                
                # Record metrics
                duration = (datetime.utcnow() - start_time).total_seconds()
                metrics.flight_states_batch_size.observe(len(states_response.get('states', [])))
                
                self.poll_count += 1
                self.rate_limiter.on_success()
                
                if self.poll_count % 10 == 0:
                    logger.debug(
                        f"Ingest service status: {self.poll_count} polls, {len(self.flight_cache)} active flights",
                        extra={
                            'poll_count': self.poll_count,
                            'active_flights': len(self.flight_cache),
                            'last_duration': duration
                        }
                    )
                
                self.last_poll_time = datetime.utcnow()
                
            except asyncio.CancelledError:
                logger.info("Flight ingest service cancelled")
                break
                
            except Exception as e:
                self.error_count += 1
                self.rate_limiter.on_failure()
                self.last_error_at = datetime.utcnow()
                self.last_error_message = str(e)
                
                if isinstance(e, httpx.HTTPStatusError) and e.response.status_code == 429:
                    self.rate_limited_until = datetime.utcnow() + timedelta(
                        seconds=self.rate_limiter.current_backoff
                    )
                    await asyncio.sleep(self.rate_limiter.current_backoff)

                logger.error(
                    f"Polling error: {e}",
                    extra={
                        'error': str(e),
                        'error_count': self.error_count,
                        'next_backoff': self.rate_limiter.current_backoff
                    },
                    exc_info=True
                )
                
                # Wait before retry
                await asyncio.sleep(self.rate_limiter.current_backoff)
    
    async def _process_states(self, state_vectors: List[list]):
        """
        Process flight state vectors from API.
        
        Args:
            state_vectors: List of state vectors from OpenSky API
        """
        if not state_vectors:
            return
        
        current_icaos = set()
        new_states: Dict[str, FlightState] = {}
        events = []
        
        # Parse state vectors
        for state_vector in state_vectors:
            try:
                flight_state = self._parse_state_vector(state_vector)
                current_icaos.add(flight_state.icao24)
                new_states[flight_state.icao24] = flight_state
                
            except Exception as e:
                logger.warning(f"Error parsing state vector: {e}")
                continue
        
        # Detect state changes
        previous_icaos = set(self.flight_cache.keys())
        new_flights = current_icaos - previous_icaos
        disappeared = previous_icaos - current_icaos
        existing = current_icaos & previous_icaos
        
        # Generate events for new flights
        for icao in new_flights:
            events.append({
                'type': 'flight_appeared',
                'icao24': icao,
                'call_sign': new_states[icao].call_sign,
                'timestamp': datetime.utcnow().isoformat()
            })
            logger.debug(f"New flight: {icao} ({new_states[icao].call_sign})")
        
        # Generate events for disappeared flights
        for icao in disappeared:
            events.append({
                'type': 'flight_disappeared',
                'icao24': icao,
                'last_position': (
                    self.flight_cache[icao].latitude,
                    self.flight_cache[icao].longitude
                ),
                'timestamp': datetime.utcnow().isoformat()
            })
        
        # Detect anomalies in existing flights
        for icao in existing:
            prev = self.flight_cache[icao]
            curr = new_states[icao]
            anomalies = AnomalyDetector.detect(prev, curr)
            
            for anomaly in anomalies:
                event = {
                    'type': 'anomaly_detected',
                    'icao24': icao,
                    'anomaly': anomaly,
                    'timestamp': datetime.utcnow().isoformat()
                }
                events.append(event)
        
        # Update in-memory cache
        self.flight_cache = new_states
        self.last_success_at = datetime.utcnow()
        self.rate_limited_until = None
        metrics.active_flights_count.set(len(self.flight_cache))
        metrics.flight_states_ingested_total.labels(status='success').inc(len(state_vectors))
        
        # Publish events to Redis
        if events:
            try:
                await redis_client.publish(
                    'flight:events',
                    json.dumps(events)
                )
            except Exception as e:
                logger.error(f"Failed to publish events: {e}")
        
        # Publish flight updates
        try:
            flight_updates = {
                icao: state.to_dict() 
                for icao, state in new_states.items()
            }
            await redis_client.publish(
                'flight:updates',
                json.dumps(flight_updates)
            )
        except Exception as e:
            logger.error(f"Failed to publish updates: {e}")
        
        # Schedule persistence (non-blocking)
        asyncio.create_task(self._persist_flights(new_states))
    
    def _parse_state_vector(self, state: list) -> FlightState:
        """
        Parse raw state vector from OpenSky API.
        
        Format: [icao24, callsign, origin_country, time_position, last_contact,
                 longitude, latitude, baro_altitude, on_ground, velocity,
                 true_track, vertical_rate, sensors, geo_altitude, squawk, spi,
                 position_source, category]
        
        Args:
            state: Raw state vector list
            
        Returns:
            FlightState: Parsed flight state
        """
        def _get(idx: int, default=None):
            return state[idx] if len(state) > idx else default

        time_pos_raw = _get(3)
        last_contact_raw = _get(4)
        time_pos = datetime.utcfromtimestamp(time_pos_raw) if time_pos_raw else None
        last_contact = datetime.utcfromtimestamp(last_contact_raw) if last_contact_raw else None
        
        return FlightState(
            icao24=_get(0),
            call_sign=_get(1).strip() if _get(1) else None,
            origin_country=_get(2),
            time_position=time_pos,
            last_contact=last_contact,
            longitude=_get(5),
            latitude=_get(6),
            baro_altitude=_get(7),
            on_ground=_get(8),
            ground_speed=_get(9),
            true_track=_get(10),
            vertical_rate=_get(11),
            geometric_altitude=_get(13),
            squawk=_get(14),
            position_source=_get(16, 0),
            category=_get(17, 0)
        )
    
    async def _persist_flights(self, flights: Dict[str, FlightState]):
        """
        Persist flight states to database.
        
        Args:
            flights: Dictionary of flight states to persist
        """
        try:
            from sqlalchemy import text

            async with get_session() as session:
                try:
                    batch_size = settings.INGEST_BATCH_SIZE
                    flight_list = list(flights.values())

                    has_geo_point = await self._has_column(session, 'geo_point')
                    has_squawk = await self._has_column(session, 'squawk')

                    for i in range(0, len(flight_list), batch_size):
                        batch = flight_list[i:i + batch_size]

                        aircraft_rows = []
                        state_rows = []
                        for flight in batch:
                            time_position = flight.time_position or flight.last_contact
                            aircraft_rows.append(
                                {
                                    "icao24": flight.icao24,
                                    "callsign": flight.call_sign,
                                    "origin_country": flight.origin_country,
                                    "last_contact": flight.last_contact,
                                }
                            )
                            state_rows.append(
                                {
                                    "icao24": flight.icao24,
                                    "callsign": flight.call_sign,
                                    "origin_country": flight.origin_country,
                                    "time_position": time_position,
                                    "last_contact": flight.last_contact,
                                    "longitude": flight.longitude,
                                    "latitude": flight.latitude,
                                    "baro_altitude": flight.baro_altitude,
                                    "on_ground": flight.on_ground,
                                    "velocity": flight.ground_speed,
                                    "true_track": flight.true_track,
                                    "vertical_rate": flight.vertical_rate,
                                    "squawk": flight.squawk,
                                }
                            )

                        if aircraft_rows:
                            await session.execute(
                                text(
                                    """
                                    INSERT INTO aircraft (icao24, callsign, origin_country, last_contact)
                                    VALUES (:icao24, :callsign, :origin_country, :last_contact)
                                    ON CONFLICT (icao24) DO UPDATE SET
                                        callsign = EXCLUDED.callsign,
                                        origin_country = EXCLUDED.origin_country,
                                        last_contact = EXCLUDED.last_contact
                                    """
                                ),
                                aircraft_rows,
                            )

                        if state_rows:
                            if has_geo_point and has_squawk:
                                await session.execute(
                                    text(
                                        """
                                        INSERT INTO flight_states (
                                            icao24, callsign, origin_country, time_position, last_contact,
                                            longitude, latitude, baro_altitude, on_ground, velocity,
                                            true_track, vertical_rate, squawk, geo_point
                                        )
                                        VALUES (
                                            :icao24, :callsign, :origin_country, :time_position, :last_contact,
                                            :longitude, :latitude, :baro_altitude, :on_ground, :velocity,
                                            :true_track, :vertical_rate, :squawk,
                                            CASE
                                                WHEN :longitude IS NOT NULL AND :latitude IS NOT NULL
                                                THEN ST_SetSRID(ST_MakePoint(:longitude, :latitude), 4326)
                                                ELSE NULL
                                            END
                                        )
                                        """
                                    ),
                                    state_rows,
                                )
                            else:
                                if has_squawk:
                                    await session.execute(
                                        text(
                                            """
                                            INSERT INTO flight_states (
                                                icao24, callsign, origin_country, time_position, last_contact,
                                                longitude, latitude, baro_altitude, on_ground, velocity,
                                                true_track, vertical_rate, squawk
                                            )
                                            VALUES (
                                                :icao24, :callsign, :origin_country, :time_position, :last_contact,
                                                :longitude, :latitude, :baro_altitude, :on_ground, :velocity,
                                                :true_track, :vertical_rate, :squawk
                                            )
                                            """
                                        ),
                                        state_rows,
                                    )
                                else:
                                    await session.execute(
                                        text(
                                            """
                                            INSERT INTO flight_states (
                                                icao24, callsign, origin_country, time_position, last_contact,
                                                longitude, latitude, baro_altitude, on_ground, velocity,
                                                true_track, vertical_rate
                                            )
                                            VALUES (
                                                :icao24, :callsign, :origin_country, :time_position, :last_contact,
                                                :longitude, :latitude, :baro_altitude, :on_ground, :velocity,
                                                :true_track, :vertical_rate
                                            )
                                            """
                                        ),
                                        state_rows,
                                    )

                    await session.commit()
                    logger.debug(f"Persisted {len(flights)} flight states")

                except Exception as e:
                    await session.rollback()
                    logger.error(f"Database persist error: {e}", exc_info=True)
                    metrics.flight_states_ingested_total.labels(status='failed').inc()

        except Exception as e:
            logger.error(f"Session error: {e}", exc_info=True)

    async def _has_column(self, session, column: str) -> bool:
        """Check if column exists in flight_states table."""
        cache = getattr(self, "_column_cache", {})
        if column in cache:
            return cache[column]

        result = await session.execute(
            text(
                """
                SELECT 1
                FROM information_schema.columns
                WHERE table_name = 'flight_states'
                  AND column_name = :column
                """
            ),
            {"column": column},
        )
        has_column = result.first() is not None
        cache[column] = has_column
        self._column_cache = cache
        return has_column
    
    def stop(self):
        """Stop the ingest service."""
        self.is_running = False
        logger.info("Flight ingest service stopped")

    def get_status(self) -> dict:
        """Return ingest status summary."""
        return {
            "last_success_at": self.last_success_at.isoformat() if self.last_success_at else None,
            "last_error_at": self.last_error_at.isoformat() if self.last_error_at else None,
            "last_error_message": self.last_error_message,
            "rate_limited_until": self.rate_limited_until.isoformat() if self.rate_limited_until else None,
            "poll_count": self.poll_count,
            "error_count": self.error_count,
        }
