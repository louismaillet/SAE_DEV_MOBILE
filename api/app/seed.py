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


def _load_routes():
    """Load routes from CSV."""
    routes = []
    with open(os.path.join(DATA_DIR, "routes.csv"), newline="", encoding="utf-8") as f:
        for row in csv.DictReader(f):
            routes.append(
                {
                    "airline_icao": row["airline_icao"].strip(),
                    "src_iata": row["src_airport_iata"].strip(),
                    "dst_iata": row["dst_airport_iata"].strip(),
                }
            )
    return routes


def _generate_terminals(iata, rng):
    """Generate 2-4 terminal names for an airport based on its IATA code."""
    count = rng.randint(2, 4)
    return [f"{iata}{i}" for i in range(1, count + 1)]


def seed_database(*, flights_per_route=3, days=3, seed=None):
    rng = Random(42 if seed is None else seed)
    session = db.session

    try:
        session.query(FlightModel).delete()
        session.query(AirlineModel).delete()
        session.query(AirportModel).delete()

        all_airlines = _load_airlines()
        all_airports = _load_airports()
        all_routes = _load_routes()

        # Création des compagnies
        airline_objs_by_icao = {}
        for a in all_airlines:
            airline = AirlineModel(name=a["name"], icao=a["icao"])
            session.add(airline)
            session.flush()
            airline_objs_by_icao[a["icao"]] = airline

        # Création des aéroports
        airport_objs_by_iata = {}
        terminals_by_iata = {}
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
            airport_objs_by_iata[p["iata"]] = airport
            terminals_by_iata[p["iata"]] = _generate_terminals(p["iata"], rng)

        # Filter routes to those whose airline and airports exist in DB
        valid_routes = [
            r
            for r in all_routes
            if r["airline_icao"] in airline_objs_by_icao
            and r["src_iata"] in airport_objs_by_iata
            and r["dst_iata"] in airport_objs_by_iata
        ]

        if not valid_routes:
            session.commit()
            return

        # Création des vols: N flights per route, spread over the given number of days
        airline_flight_counters = {}
        base_time = datetime.now().replace(
            minute=0, second=0, microsecond=0
        ) + timedelta(days=1)
        total_hours = days * 24

        for route in valid_routes:
            airline = airline_objs_by_icao[route["airline_icao"]]
            src_iata = route["src_iata"]
            dst_iata = route["dst_iata"]

            for _ in range(flights_per_route):
                dep_time = base_time + timedelta(
                    hours=rng.randint(0, total_hours),
                    minutes=rng.choice([0, 15, 30, 45]),
                )

                counter = airline_flight_counters.get(airline.icao, 0) + 1
                airline_flight_counters[airline.icao] = counter
                number = f"{airline.icao}{counter:07d}"

                flight = FlightModel(
                    airline_id=airline.id,
                    number=number,
                    departure_at=dep_time,
                    departure_airport_id=airport_objs_by_iata[src_iata].id,
                    departure_terminal=rng.choice(terminals_by_iata[src_iata]),
                    arrival_airport_id=airport_objs_by_iata[dst_iata].id,
                    arrival_terminal=rng.choice(terminals_by_iata[dst_iata]),
                    scheduled_arrival_at=dep_time
                    + timedelta(minutes=rng.randint(60, 240)),
                )
                session.add(flight)

        session.commit()
    except Exception:
        session.rollback()
        raise


def register_seed_command(app):
    @app.cli.command("seed")
    @click.option(
        "--flights-per-route",
        default=3,
        type=int,
        help="Number of flights to generate per route.",
    )
    @click.option(
        "--days", default=3, type=int, help="Number of days to spread flights over."
    )
    def seed_command(flights_per_route, days):
        seed_database(flights_per_route=flights_per_route, days=days)
        click.echo("Database seeded.")
