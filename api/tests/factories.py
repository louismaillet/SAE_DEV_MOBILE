from datetime import datetime, timedelta, timezone


def create_airline_payload(name="TestAir", icao="TAI"):
    return {"name": name, "icao": icao}


def create_airport_payload(
    name="Test Airport",
    city="TestCity",
    country="TestLand",
    longitude=1.23,
    latitude=4.56,
    iata="TST",
):
    return {
        "name": name,
        "city": city,
        "country": country,
        "longitude": longitude,
        "latitude": latitude,
        "iata": iata,
    }


def create_flight_payload(
    airline_id,
    airports,
    number="TST100",
    days_offset=1,
    hours_offset=0,
    departure_terminal="A1",
    arrival_terminal="B2",
    flight_duration_hours=2,
):
    departure_dt = (
        datetime.now(timezone.utc) + timedelta(days=days_offset, hours=hours_offset)
    ).replace(microsecond=0)

    return {
        "airline_id": airline_id,
        "number": number,
        "departure_at": departure_dt.isoformat(),
        "departure_airport_id": airports[0].id,
        "departure_terminal": departure_terminal,
        "arrival_airport_id": airports[1].id,
        "arrival_terminal": arrival_terminal,
        "scheduled_arrival_at": (
            departure_dt + timedelta(hours=flight_duration_hours)
        ).isoformat(),
    }
