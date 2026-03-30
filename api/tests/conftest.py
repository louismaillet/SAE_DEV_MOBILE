import sys
from pathlib import Path
from datetime import datetime, timedelta, timezone

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))

from app import create_app
from app.seed import seed_database
from app.extensions import db
from app.models import AirlineModel, AirportModel

import pytest

app = create_app()


@pytest.fixture(scope="session")
def flask_app():
    return app


@pytest.fixture
def client():
    return app.test_client()


@pytest.fixture
def setup_db():
    with app.app_context():
        seed_database(flights_per_route=0, seed=42)
        airline = db.session.query(AirlineModel).first()
        airports = db.session.query(AirportModel).limit(2).all()
    return airline, airports


@pytest.fixture
def setup_vol(client, setup_db):
    airline, airports = setup_db
    departure_dt = (datetime.now(timezone.utc) + timedelta(days=1)).replace(
        microsecond=0
    )
    payload = {
        "airline_id": airline.id,
        "number": "TST100",
        "departure_at": departure_dt.isoformat(),
        "departure_airport_id": airports[0].id,
        "departure_terminal": "A1",
        "arrival_airport_id": airports[1].id,
        "arrival_terminal": "B2",
        "scheduled_arrival_at": (departure_dt + timedelta(hours=2)).isoformat(),
    }
    client.post("/flights/", json=payload)
    return payload


@pytest.fixture
def setup_compagnie(client):
    with app.app_context():
        seed_database(flights_per_route=0, seed=20)
    resp = client.post("/airlines/", json={"name": "MyAir", "icao": "MYA"})
    return resp.get_json()


@pytest.fixture
def setup_aeroport(client):
    with app.app_context():
        seed_database(flights_per_route=0, seed=21)
    payload = {
        "name": "Test Airport",
        "city": "TestCity",
        "country": "TestLand",
        "longitude": 1.23,
        "latitude": 4.56,
        "iata": "TST",
    }
    resp = client.post("/airports/", json=payload)
    return resp.get_json()
