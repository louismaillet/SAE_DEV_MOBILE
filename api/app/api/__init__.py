from app.api.airlines import ns as airlines_ns
from app.api.airports import ns as airports_ns
from app.api.flights import ns as flights_ns
from app.extensions import api


def register_namespaces() -> None:
    api.add_namespace(airlines_ns)
    api.add_namespace(airports_ns)
    api.add_namespace(flights_ns)
