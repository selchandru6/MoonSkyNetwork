"""
Flight Tracking System - Logging and Utilities

Production Standards:
- Structured JSON logging
- Correlation ID tracking
- Log levels and filters
- Performance monitoring
"""

import logging
import json
import sys
from datetime import datetime
from typing import Any, Dict, Optional
from pathlib import Path

from app.config import settings


class JSONFormatter(logging.Formatter):
    """
    JSON formatter for structured logging.
    
    Converts log records to JSON format for easy parsing and indexing.
    """
    
    def format(self, record: logging.LogRecord) -> str:
        """
        Format log record as JSON.
        
        Args:
            record: Log record
            
        Returns:
            str: JSON formatted log entry
        """
        log_data = {
            'timestamp': datetime.utcnow().isoformat(),
            'level': record.levelname,
            'logger': record.name,
            'message': record.getMessage(),
            'module': record.module,
            'function': record.funcName,
            'line': record.lineno,
        }
        
        # Add extra fields if present
        if hasattr(record, '__dict__'):
            for key, value in record.__dict__.items():
                if key not in ['name', 'msg', 'args', 'created', 'filename', 
                              'funcName', 'levelname', 'levelno', 'lineno', 
                              'module', 'msecs', 'message', 'pathname', 'process',
                              'processName', 'relativeCreated', 'thread', 'threadName',
                              'exc_info', 'exc_text', 'stack_info']:
                    try:
                        # Ensure value is JSON serializable
                        json.dumps(value)
                        log_data[key] = value
                    except (TypeError, ValueError):
                        log_data[key] = str(value)
        
        # Add exception info if present
        if record.exc_info:
            log_data['exception'] = self.formatException(record.exc_info)
        
        return json.dumps(log_data)


class TextFormatter(logging.Formatter):
    """
    Text formatter for human-readable logging.
    """
    
    COLORS = {
        'DEBUG': '\033[36m',      # Cyan
        'INFO': '\033[32m',       # Green
        'WARNING': '\033[33m',    # Yellow
        'ERROR': '\033[31m',      # Red
        'CRITICAL': '\033[35m',   # Magenta
        'RESET': '\033[0m'        # Reset
    }
    
    def format(self, record: logging.LogRecord) -> str:
        """Format log record as readable text."""
        
        timestamp = datetime.fromtimestamp(record.created).isoformat()
        color = self.COLORS.get(record.levelname, '')
        reset = self.COLORS['RESET']
        
        # Build log message
        log_message = (
            f"{timestamp} | "
            f"{color}{record.levelname:8}{reset} | "
            f"{record.name:30} | "
            f"{record.getMessage()}"
        )
        
        # Add exception info if present
        if record.exc_info:
            log_message += f"\n{self.formatException(record.exc_info)}"
        
        return log_message


def setup_logging():
    """
    Configure application logging.
    
    Sets up:
    - File logging (JSON format)
    - Console logging (text or JSON format)
    - Log levels
    - Filtering
    """
    
    # Create logs directory if needed
    log_dir = Path(settings.LOG_FILE).parent
    log_dir.mkdir(parents=True, exist_ok=True)
    
    # Remove existing handlers
    root_logger = logging.getLogger()
    for handler in root_logger.handlers[:]:
        root_logger.removeHandler(handler)
    
    # Set root logger level
    root_logger.setLevel(logging.DEBUG)
    
    # ========================================================================
    # FILE HANDLER - Always JSON format for parsing
    # ========================================================================
    
    file_handler = logging.FileHandler(
        settings.LOG_FILE,
        mode='a',
        encoding='utf-8'
    )
    file_handler.setLevel(logging.DEBUG)
    file_handler.setFormatter(JSONFormatter())
    root_logger.addHandler(file_handler)
    
    # ========================================================================
    # CONSOLE HANDLER - Format based on environment
    # ========================================================================
    
    console_handler = logging.StreamHandler(sys.stdout)
    
    # Set console log level
    console_level = getattr(logging, settings.LOG_LEVEL, logging.INFO)
    console_handler.setLevel(console_level)
    
    # Use JSON or text formatter based on settings
    if settings.LOG_FORMAT == 'json':
        console_handler.setFormatter(JSONFormatter())
    else:
        console_handler.setFormatter(TextFormatter())
    
    root_logger.addHandler(console_handler)
    
    # ========================================================================
    # SILENCE NOISY LOGGERS
    # ========================================================================
    
    # Reduce verbosity of external libraries
    logging.getLogger('sqlalchemy.engine').setLevel(logging.WARNING)
    logging.getLogger('sqlalchemy.pool').setLevel(logging.WARNING)
    logging.getLogger('asyncio').setLevel(logging.WARNING)
    logging.getLogger('urllib3').setLevel(logging.WARNING)
    
    root_logger.info(
        "Logging initialized",
        extra={
            'log_level': settings.LOG_LEVEL,
            'log_file': settings.LOG_FILE,
            'log_format': settings.LOG_FORMAT,
            'event': 'logging_initialized'
        }
    )


def get_logger(name: str) -> logging.Logger:
    """
    Get a logger instance.
    
    Args:
        name: Logger name (typically __name__)
        
    Returns:
        logging.Logger: Logger instance
    """
    return logging.getLogger(name)


class ContextualLogger:
    """
    Logger with automatic context injection.
    
    Injects correlation IDs and other context into log messages.
    """
    
    def __init__(self, name: str):
        self.logger = get_logger(name)
        self._context: Dict[str, Any] = {}
    
    def set_context(self, **kwargs):
        """Set context variables."""
        self._context.update(kwargs)
    
    def clear_context(self):
        """Clear context variables."""
        self._context.clear()
    
    def _log(self, level: int, msg: str, extra: Optional[Dict] = None, **kwargs):
        """Internal logging method with context injection."""
        log_extra = dict(self._context)
        if extra:
            log_extra.update(extra)
        
        self.logger.log(level, msg, extra=log_extra, **kwargs)
    
    def debug(self, msg: str, extra: Optional[Dict] = None, **kwargs):
        """Log debug message."""
        self._log(logging.DEBUG, msg, extra, **kwargs)
    
    def info(self, msg: str, extra: Optional[Dict] = None, **kwargs):
        """Log info message."""
        self._log(logging.INFO, msg, extra, **kwargs)
    
    def warning(self, msg: str, extra: Optional[Dict] = None, **kwargs):
        """Log warning message."""
        self._log(logging.WARNING, msg, extra, **kwargs)
    
    def error(self, msg: str, extra: Optional[Dict] = None, **kwargs):
        """Log error message."""
        self._log(logging.ERROR, msg, extra, **kwargs)
    
    def critical(self, msg: str, extra: Optional[Dict] = None, **kwargs):
        """Log critical message."""
        self._log(logging.CRITICAL, msg, extra, **kwargs)


def add_correlation_id(correlation_id: str):
    """
    Add correlation ID to logger context.
    
    Args:
        correlation_id: Correlation ID string
    """
    # Implementation: Add to context-local storage
    pass


# ============================================================================
# METRICS COLLECTOR
# ============================================================================

class MetricsCollector:
    """
    Collect and track application metrics.
    
    Production standards:
    - Thread-safe counters
    - Histogram for latencies
    - Gauges for current state
    """
    
    def __init__(self):
        """Initialize metrics collector."""
        try:
            from prometheus_client import Counter, Histogram, Gauge
            
            # Request metrics
            self.http_request_duration_seconds = Histogram(
                'http_request_duration_seconds',
                'HTTP request duration',
                ['method', 'endpoint', 'status'],
                buckets=(0.01, 0.05, 0.1, 0.5, 1.0, 2.0, 5.0, 10.0)
            )
            
            self.http_requests_total = Counter(
                'http_requests_total',
                'Total HTTP requests',
                ['method', 'endpoint', 'status']
            )
            
            # Flight ingest metrics
            self.flight_states_ingested_total = Counter(
                'flight_states_ingested_total',
                'Total flight states ingested',
                ['status']
            )
            
            self.flight_states_batch_size = Histogram(
                'flight_states_batch_size',
                'Flight states per batch',
                buckets=(10, 50, 100, 500, 1000, 5000)
            )
            
            self.active_flights_count = Gauge(
                'active_flights_count',
                'Number of currently tracked flights'
            )
            
            # Database metrics
            self.database_query_duration_seconds = Histogram(
                'database_query_duration_seconds',
                'Database query duration',
                ['query_type'],
                buckets=(0.01, 0.05, 0.1, 0.5, 1.0, 2.0, 5.0)
            )
            
            self.database_connection_pool_size = Gauge(
                'database_connection_pool_size',
                'Database connection pool size',
                ['status']
            )
            
            # Redis metrics
            self.redis_operations_total = Counter(
                'redis_operations_total',
                'Total Redis operations',
                ['operation', 'status']
            )
            
            self.redis_operation_duration_seconds = Histogram(
                'redis_operation_duration_seconds',
                'Redis operation duration',
                ['operation'],
                buckets=(0.001, 0.005, 0.01, 0.05, 0.1)
            )
            
            # WebSocket metrics
            self.websocket_connections = Gauge(
                'websocket_connections',
                'Active WebSocket connections'
            )
            
            self.websocket_messages_sent_total = Counter(
                'websocket_messages_sent_total',
                'Total WebSocket messages sent'
            )
            
        except ImportError:
            # Prometheus client not installed, create dummy metrics
            logger = get_logger(__name__)
            logger.warning("Prometheus client not installed, metrics disabled")
            self._create_dummy_metrics()
    
    def _create_dummy_metrics(self):
        """Create dummy metrics when Prometheus is not available."""
        class DummyMetric:
            def labels(self, **kwargs):
                return self
            
            def inc(self, amount=1):
                pass
            
            def observe(self, value):
                pass
            
            def set(self, value):
                pass
        
        self.http_request_duration_seconds = DummyMetric()
        self.http_requests_total = DummyMetric()
        self.flight_states_ingested_total = DummyMetric()
        self.flight_states_batch_size = DummyMetric()
        self.active_flights_count = DummyMetric()
        self.database_query_duration_seconds = DummyMetric()
        self.database_connection_pool_size = DummyMetric()
        self.redis_operations_total = DummyMetric()
        self.redis_operation_duration_seconds = DummyMetric()
        self.websocket_connections = DummyMetric()
        self.websocket_messages_sent_total = DummyMetric()


def setup_prometheus(app):
    """
    Setup Prometheus metrics for FastAPI.
    
    Args:
        app: FastAPI application instance
    """
    try:
        from prometheus_client import make_asgi_app
        from fastapi.middleware.wsgi import WSGIMiddleware
        
        # Mount metrics at /metrics
        metrics_app = make_asgi_app()
        app.mount("/metrics", metrics_app)
        
    except ImportError:
        get_logger(__name__).warning(
            "Prometheus client not installed, metrics endpoint unavailable"
        )
