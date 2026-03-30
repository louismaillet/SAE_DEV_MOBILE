from __future__ import annotations

from datetime import date, datetime

from flask_restx import Resource, reqparse
from sqlalchemy.orm import joinedload
from werkzeug.exceptions import BadRequest

from app.extensions import db
from app.models import AirlineModel, AirportModel, FlightModel
from app.api.flights import itinerary_model, ns


def _iso_date(value: str) -> date:
    """reqparse type: parse an ISO 8601 date string."""
    value = value.strip()
    if not value:
        raise ValueError("Must be a non-empty ISO 8601 date string")
    try:
        return date.fromisoformat(value)
    except ValueError:
        raise ValueError("Must be a valid ISO 8601 date (YYYY-MM-DD)")


search_parser = reqparse.RequestParser()
search_parser.add_argument(
    "departure_airport_id",
    type=int,
    required=True,
    location="args",
    help="Departure airport ID (required)",
)
search_parser.add_argument(
    "arrival_airport_id",
    type=int,
    required=True,
    location="args",
    help="Arrival airport ID (required)",
)
search_parser.add_argument(
    "departure_date",
    type=_iso_date,
    required=True,
    location="args",
    help="Departure date for the first flight (ISO 8601, required)",
)
search_parser.add_argument(
    "max_stops",
    type=int,
    default=3,
    location="args",
    help="Maximum number of stops (default: 3)",
)
search_parser.add_argument(
    "airline_id",
    type=int,
    location="args",
    help="Restrict results to a specific airline ID (optional)",
)


def _find_itineraries(
    departure_airport_id: int,
    arrival_airport_id: int,
    max_stops: int,
    departure_date: date | None = None,
    airline_id: int | None = None,
) -> list[list[FlightModel]]:
    query = db.session.query(FlightModel).options(
        joinedload(FlightModel.departure_airport),
        joinedload(FlightModel.arrival_airport),
    )

    if airline_id is not None:
        query = query.filter(FlightModel.airline_id == airline_id)

    all_flights = query.order_by(FlightModel.departure_at).all()

    flights_by_departure: dict[int, list[FlightModel]] = {}
    for flight in all_flights:
        flights_by_departure.setdefault(flight.departure_airport_id, []).append(flight)

    results: list[list[FlightModel]] = []

    def _search(
        current_airport_id: int,
        visited: set[int],
        path: list[FlightModel],
        last_arrival_at: datetime | None,
    ) -> None:
        if len(path) > max_stops + 1:
            return

        for flight in flights_by_departure.get(current_airport_id, []):
            if flight.arrival_airport_id in visited:
                continue
            if (
                not path
                and departure_date is not None
                and flight.departure_at.date() != departure_date
            ):
                continue
            if last_arrival_at is not None and flight.departure_at < last_arrival_at:
                continue

            new_path = path + [flight]

            if flight.arrival_airport_id == arrival_airport_id:
                results.append(new_path)
            else:
                _search(
                    flight.arrival_airport_id,
                    visited | {flight.arrival_airport_id},
                    new_path,
                    flight.scheduled_arrival_at,
                )

    _search(departure_airport_id, {departure_airport_id}, [], None)
    return results


@ns.route("/search")
class FlightSearchResource(Resource):
    @ns.expect(search_parser)
    @ns.marshal_list_with(itinerary_model)
    def get(self):
        args = search_parser.parse_args()

        departure_airport_id = args["departure_airport_id"]
        arrival_airport_id = args["arrival_airport_id"]
        departure_date = args["departure_date"]
        max_stops = args["max_stops"]
        airline_id = args.get("airline_id")

        if departure_airport_id == arrival_airport_id:
            raise BadRequest(
                "'departure_airport_id' and 'arrival_airport_id' must be different"
            )

        if db.session.get(AirportModel, departure_airport_id) is None:
            raise BadRequest("Unknown 'departure_airport_id'")
        if db.session.get(AirportModel, arrival_airport_id) is None:
            raise BadRequest("Unknown 'arrival_airport_id'")
        if airline_id is not None and db.session.get(AirlineModel, airline_id) is None:
            raise BadRequest("Unknown 'airline_id'")

        itineraries = _find_itineraries(
            departure_airport_id,
            arrival_airport_id,
            max_stops,
            departure_date=departure_date,
            airline_id=airline_id,
        )

        return [{"flights": itinerary} for itinerary in itineraries]
