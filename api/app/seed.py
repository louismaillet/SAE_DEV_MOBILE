from datetime import datetime, timedelta
from random import Random
import click

from app.extensions import db
from app.models import AirlineModel, AirportModel, FlightModel

AIRLINE_CANDIDATES = [
    "Air France", "Lufthansa", "Ryanair", "EasyJet", 
    "KLM", "Iberia", "British Airways", "ITA Airways"
]
print("SEED START")
AIRPORT_CANDIDATES = [
    {"name": "Paris Charles de Gaulle", "city": "Paris", "country": "France", "coordinate_x": 49.0097, "coordinate_y": 2.5479},
    {"name": "Lyon Saint-Exupery", "city": "Lyon", "country": "France", "coordinate_x": 45.7256, "coordinate_y": 5.0811},
    {"name": "Frankfurt Airport", "city": "Frankfurt", "country": "Germany", "coordinate_x": 50.0379, "coordinate_y": 8.5622},
    {"name": "Barcelona El Prat", "city": "Barcelona", "country": "Spain", "coordinate_x": 41.2974, "coordinate_y": 2.0833},
    {"name": "Madrid Barajas", "city": "Madrid", "country": "Spain", "coordinate_x": 40.4983, "coordinate_y": -3.5676},
    {"name": "Amsterdam Schiphol", "city": "Amsterdam", "country": "Netherlands", "coordinate_x": 52.3105, "coordinate_y": 4.7683},
    {"name": "Rome Fiumicino", "city": "Rome", "country": "Italy", "coordinate_x": 41.7999, "coordinate_y": 12.2462},
    {"name": "London Heathrow", "city": "London", "country": "United Kingdom", "coordinate_x": 51.47, "coordinate_y": -0.4543},
    {"name": "Nice Cote d'Azur", "city": "Nice", "country": "France", "coordinate_x": 43.6653, "coordinate_y": 7.215},
    {"name": "Munich Airport", "city": "Munich", "country": "Germany", "coordinate_x": 48.3538, "coordinate_y": 11.7861},
]

TERMINALS_BY_AIRPORT = {
    "Paris Charles de Gaulle": ["CDG1", "CDG2", "CDG3"],
    "Lyon Saint-Exupery": ["LYO1", "LYO2"],
    "Frankfurt Airport": ["FKF1", "FKF2", "FKF3"],
    "Barcelona El Prat": ["BAR1", "BAR2"],
    "Madrid Barajas": ["MAD1", "MAD2", "MAD3", "MAD4"],
    "Amsterdam Schiphol": ["ASH1", "ASH2", "ASH3"],
    "Rome Fiumicino": ["ROM1", "ROM3"],
    "London Heathrow": ["LHR2", "LHR3", "LHR4", "LHR5"],
    "Nice Cote d'Azur": ["NCE1", "NCE2"],
    "Munich Airport": ["MUC1", "MUC2", "MUC3"],
}

AIRLINE_COUNT = 5
AIRPORT_COUNT = 7

def _airline_code(name):
    parts = name.split()
    if len(parts) == 1:
        return parts[0][:2].upper()
    return (parts[0][0] + parts[1][0]).upper()


def seed_database(*, reset=False, flights_count=30, seed=None):
    rng = Random(seed)
    session = db.session
    
    try:
        if reset:
            session.query(FlightModel).delete()
            session.query(AirlineModel).delete()
            session.query(AirportModel).delete()

        # prends aléatoirement des compagnies et aéroports parmi les candidats
        selected_airlines = rng.sample(AIRLINE_CANDIDATES, AIRLINE_COUNT)
        selected_airports = rng.sample(AIRPORT_CANDIDATES, AIRPORT_COUNT)

        # Création des compagnies
        airline_objs = {}
        for name in selected_airlines:
            existing = session.query(AirlineModel).filter_by(name=name).one_or_none()
            if existing is not None:
                airline = existing
            else:
                airline = AirlineModel(name=name)
                session.add(airline)
                session.flush()
            airline_objs[name] = airline

        # Création des aéroports
        airport_objs = {}
        for p in selected_airports:
            existing = session.query(AirportModel).filter_by(name=p["name"]).one_or_none()
            if existing is not None:
                airport = existing
            else:
                airport = AirportModel(
                    name=p["name"], city=p["city"], country=p["country"], coordinate_x=p["coordinate_x"], coordinate_y=p["coordinate_y"]
                )
                session.add(airport)
                session.flush()
            airport_objs[p["name"]] = airport

        # Création des vols
        airport_names = list(airport_objs.keys())
        base_time = datetime.now().replace(minute=0, second=0, microsecond=0) + timedelta(days=1)

        for i in range(flights_count):
            airline_name = rng.choice(selected_airlines)
            dep_name, arr_name = rng.sample(airport_names, k=2) # on recup les deux aéroports
            
            dep_time = base_time + timedelta(hours=rng.randint(0, 72), minutes=rng.choice([0, 15, 30, 45]))
            
            flight = FlightModel(
                airline_id=airline_objs[airline_name].id,
                number=f"{_airline_code(airline_name)}{rng.randint(100, 9999)}",
                departure_at=dep_time,
                departure_airport_id=airport_objs[dep_name].id,
                departure_terminal=rng.choice(TERMINALS_BY_AIRPORT[dep_name]),
                arrival_airport_id=airport_objs[arr_name].id,
                arrival_terminal=rng.choice(TERMINALS_BY_AIRPORT[arr_name]),
                scheduled_arrival_at=dep_time + timedelta(minutes=rng.randint(60, 240))
            )
            session.add(flight)

        session.commit()
    except Exception:
        session.rollback()
        raise

def register_seed_command(app):
    @app.cli.command("seed")
    @click.option("--reset", is_flag=True)
    @click.option("--flights", default=30, type=int)
    def seed_command(reset, flights):
        seed_database(reset=reset, flights_count=flights)
        click.echo("Database seeded.")