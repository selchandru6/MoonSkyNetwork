"""Prometheus metrics and monitoring."""

from app.utils.logger import get_logger


def setup_prometheus(app=None):
    """Setup Prometheus metrics."""
    try:
        from prometheus_client import make_asgi_app
        from fastapi.middleware.wsgi import WSGIMiddleware

        if app is not None:
            metrics_app = make_asgi_app()
            app.mount("/metrics", metrics_app)
    except ImportError:
        get_logger(__name__).warning(
            "Prometheus client not installed, metrics endpoint unavailable"
        )


class MetricsCollector:
    """Collect and track application metrics."""

    def __init__(self):
        try:
            from prometheus_client import Counter, Histogram, Gauge

            self.http_request_duration_seconds = Histogram(
                "http_request_duration_seconds",
                "HTTP request duration",
                ["method", "endpoint", "status"],
                buckets=(0.01, 0.05, 0.1, 0.5, 1.0, 2.0, 5.0, 10.0),
            )

            self.http_requests_total = Counter(
                "http_requests_total",
                "Total HTTP requests",
                ["method", "endpoint", "status"],
            )

            self.flight_states_ingested_total = Counter(
                "flight_states_ingested_total",
                "Total flight states ingested",
                ["status"],
            )

            self.flight_states_batch_size = Histogram(
                "flight_states_batch_size",
                "Flight states per batch",
                buckets=(10, 50, 100, 500, 1000, 5000),
            )

            self.active_flights_count = Gauge(
                "active_flights_count",
                "Number of currently tracked flights",
            )

        except ImportError:
            logger = get_logger(__name__)
            logger.warning("Prometheus client not installed, metrics disabled")
            self._create_dummy_metrics()

    def _create_dummy_metrics(self):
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


metrics = MetricsCollector()
