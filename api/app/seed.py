import csv
import os
from datetime import datetime, timedelta
from random import Random

import click

from app.extensions import db
from app.models import AirlineModel, AirportModel, FlightModel

DATA_DIR = os.path.join(os.path.dirname(__file__), "..", "data")


def _load_airlines():
    """Load airlines from CSV, filtering out entries without ICAO codes."""
    airlines = []
    with open(
        os.path.join(DATA_DIR, "airlines.csv"), newline="", encoding="utf-8"
    ) as f:
        for row in csv.DictReader(f):
            if row["icao"].strip():
                airlines.append(
                    {"name": row["name"].strip(), "icao": row["icao"].strip()}
                )
    return airlines


def _load_airports():
    """Load airports from CSV."""
    airports = []
    with open(
        os.path.join(DATA_DIR, "airports.csv"), newline="", encoding="utf-8"
    ) as f:
        for row in csv.DictReader(f):
            airports.append(
                {
                    "name": row["name"].strip(),
                    "city": row["municipality"].strip(),
                    "country": row["country"].strip(),
                    "latitude": float(row["latitude_deg"]),
                    "longitude": float(row["longitude_deg"]),
                    "iata": row["iata_code"].strip(),
                }
            )
    return airports


def _generate_terminals(iata, rng):
    """Generate 2-4 terminal names for an airport based on its IATA code."""
    count = rng.randint(2, 4)
    return [f"{iata}{i}" for i in range(1, count + 1)]


def seed_database(*, flights_count=30, seed=None):
    rng = Random(seed)
    session = db.session

    try:
        session.query(FlightModel).delete()
        session.query(AirlineModel).delete()
        session.query(AirportModel).delete()

        all_airlines = _load_airlines()
        all_airports = _load_airports()

        # Création des compagnies
        airline_objs = {}
        for a in all_airlines:
            airline = AirlineModel(name=a["name"], icao=a["icao"])
            session.add(airline)
            session.flush()
            airline_objs[a["name"]] = airline

        # Création des aéroports
        airport_objs = {}
        terminals_by_airport = {}
        for p in all_airports:
            airport = AirportModel(
                name=p["name"],
                city=p["city"],
                country=p["country"],
                latitude=p["latitude"],
                longitude=p["longitude"],
                iata=p["iata"],
            )
            session.add(airport)
            session.flush()
            airport_objs[p["name"]] = airport
            terminals_by_airport[p["name"]] = _generate_terminals(p["iata"], rng)

        # Création des vols
        airport_names = list(airport_objs.keys())
        airline_names = list(airline_objs.keys())
        base_time = datetime.now().replace(
            minute=0, second=0, microsecond=0
        ) + timedelta(days=1)

        for i in range(flights_count):
            airline_name = rng.choice(airline_names)
            dep_name, arr_name = rng.sample(airport_names, k=2)

            dep_time = base_time + timedelta(
                hours=rng.randint(0, 72), minutes=rng.choice([0, 15, 30, 45])
            )

            airline = airline_objs[airline_name]
            flight = FlightModel(
                airline_id=airline.id,
                number=f"{airline.icao}{rng.randint(100, 9999)}",
                departure_at=dep_time,
                departure_airport_id=airport_objs[dep_name].id,
                departure_terminal=rng.choice(terminals_by_airport[dep_name]),
                arrival_airport_id=airport_objs[arr_name].id,
                arrival_terminal=rng.choice(terminals_by_airport[arr_name]),
                scheduled_arrival_at=dep_time + timedelta(minutes=rng.randint(60, 240)),
            )
            session.add(flight)

        session.commit()
    except Exception:
        session.rollback()
        raise


def register_seed_command(app):
    @app.cli.command("seed")
    @click.option("--flights", default=200, type=int)
    def seed_command(flights):
        seed_database(flights_count=flights)
        click.echo("Database seeded.")
