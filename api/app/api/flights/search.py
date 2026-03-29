from __future__ import annotations

from datetime import date

from flask import request
from flask_restx import Resource
from sqlalchemy import literal_column, select, text
from sqlalchemy.orm import joinedload
from werkzeug.exceptions import BadRequest

from app.api.flights import itinerary_model, ns
from app.api.pagination import (
    get_pagination_params,
    paginate,
    paginated_model,
    pagination_params,
)
from app.extensions import db
from app.models import AirlineModel, AirportModel, FlightModel


paginated_itinerary_model = paginated_model(ns, "ItinerarySearch", itinerary_model)


@ns.route("/search")
class FlightSearchResource(Resource):
    @ns.doc(
        params={
            **pagination_params,
            "departure_airport_id": "Departure airport ID (required)",
            "arrival_airport_id": "Arrival airport ID (required)",
            "max_stops": "Maximum number of stops (default: 3)",
            "departure_date": "Departure date for the first flight (ISO 8601, required)",
            "airline_id": "Restrict results to a specific airline ID (optional)",
        },
    )
    @ns.marshal_with(paginated_itinerary_model)
    def get(self):
        page, per_page = get_pagination_params()
        departure_airport_id = request.args.get("departure_airport_id", type=int)
        arrival_airport_id = request.args.get("arrival_airport_id", type=int)
        max_stops = request.args.get("max_stops", default=3, type=int)
        departure_date_raw = request.args.get("departure_date")
        airline_id = request.args.get("airline_id", type=int)

        if departure_airport_id is None:
            raise BadRequest("'departure_airport_id' query parameter is required")
        if arrival_airport_id is None:
            raise BadRequest("'arrival_airport_id' query parameter is required")
        if departure_date_raw is None:
            raise BadRequest("'departure_date' query parameter is required")
        if departure_airport_id == arrival_airport_id:
            raise BadRequest(
                "'departure_airport_id' and 'arrival_airport_id' must be different"
            )
        if max_stops is None or max_stops < 0:
            raise BadRequest("'max_stops' must be a non-negative integer")

        if db.session.get(AirportModel, departure_airport_id) is None:
            raise BadRequest("Unknown 'departure_airport_id'")
        if db.session.get(AirportModel, arrival_airport_id) is None:
            raise BadRequest("Unknown 'arrival_airport_id'")
        if airline_id is not None and db.session.get(AirlineModel, airline_id) is None:
            raise BadRequest("Unknown 'airline_id'")

        departure_date = _parse_date(departure_date_raw, "departure_date")

        return _find_itineraries_page(
            departure_airport_id,
            arrival_airport_id,
            max_stops,
            departure_date,
            page,
            per_page,
            airline_id=airline_id,
        )


def _parse_date(value: object, field_name: str) -> date:
    if not isinstance(value, str) or not value.strip():
        raise BadRequest(f"'{field_name}' must be a non-empty ISO 8601 date string")

    try:
        return date.fromisoformat(value.strip())
    except ValueError as exc:
        raise BadRequest(f"'{field_name}' must be a valid ISO 8601 date") from exc


def _find_itineraries_page(
    departure_airport_id: int,
    arrival_airport_id: int,
    max_stops: int,
    departure_date: date,
    page: int | None,
    per_page: int | None,
    *,
    airline_id: int | None,
) -> dict:
    query = text(
        """
        WITH RECURSIVE itinerary_paths AS (
            SELECT
                CAST(f.rowid AS TEXT) AS rowids_path,
                ',' || CAST(f.departure_airport_id AS TEXT) || ',' || CAST(f.arrival_airport_id AS TEXT) || ',' AS visited_airports,
                0 AS stops,
                f.departure_at AS first_departure_at,
                f.scheduled_arrival_at AS last_arrival_at,
                f.arrival_airport_id AS current_airport_id
            FROM flight AS f
            WHERE f.departure_airport_id = :departure_airport_id
              AND f.arrival_airport_id != :departure_airport_id
              AND date(f.departure_at) = :departure_date
              AND (:airline_id IS NULL OR f.airline_id = :airline_id)

            UNION ALL

            SELECT
                itinerary_paths.rowids_path || ',' || CAST(next_flight.rowid AS TEXT),
                itinerary_paths.visited_airports || CAST(next_flight.arrival_airport_id AS TEXT) || ',',
                itinerary_paths.stops + 1,
                itinerary_paths.first_departure_at,
                next_flight.scheduled_arrival_at,
                next_flight.arrival_airport_id
            FROM itinerary_paths
            JOIN flight AS next_flight
              ON next_flight.departure_airport_id = itinerary_paths.current_airport_id
             AND next_flight.departure_at >= itinerary_paths.last_arrival_at
             AND (:airline_id IS NULL OR next_flight.airline_id = :airline_id)
            WHERE itinerary_paths.stops < :max_stops
              AND itinerary_paths.current_airport_id != :arrival_airport_id
              AND next_flight.arrival_airport_id != :departure_airport_id
              AND instr(
                    itinerary_paths.visited_airports,
                    ',' || CAST(next_flight.arrival_airport_id AS TEXT) || ','
                  ) = 0
        )
        SELECT rowids_path
        FROM itinerary_paths
        WHERE current_airport_id = :arrival_airport_id
        ORDER BY stops, first_departure_at, last_arrival_at, rowids_path
        """
    )

    params = {
        "departure_airport_id": departure_airport_id,
        "arrival_airport_id": arrival_airport_id,
        "max_stops": max_stops,
        "departure_date": departure_date.isoformat(),
        "airline_id": airline_id,
    }

    base_query = _ItineraryQuery(query, params)
    paginated = paginate(base_query, page, per_page)
    paginated["items"] = _load_itineraries_from_rowid_paths(
        [row["rowids_path"] for row in paginated["items"]]
    )
    return paginated


class _ItineraryQuery:
    def __init__(self, statement: object, params: dict[str, object]) -> None:
        self._statement = statement
        self._params = params
        self._offset: int | None = None
        self._limit: int | None = None

    def count(self) -> int:
        count_query = text(
            f"SELECT COUNT(*) AS total FROM ({self._statement.text}) AS itinerary_results"
        )
        return db.session.execute(count_query, self._params).scalar_one()

    def offset(self, offset: int) -> "_ItineraryQuery":
        clone = _ItineraryQuery(self._statement, self._params)
        clone._offset = offset
        clone._limit = self._limit
        return clone

    def limit(self, limit: int) -> "_ItineraryQuery":
        clone = _ItineraryQuery(self._statement, self._params)
        clone._offset = self._offset
        clone._limit = limit
        return clone

    def all(self) -> list[dict[str, str]]:
        statement = self._statement.text
        params = dict(self._params)

        if self._limit is not None:
            statement += "\nLIMIT :limit"
            params["limit"] = self._limit
        if self._offset is not None:
            statement += "\nOFFSET :offset"
            params["offset"] = self._offset

        return db.session.execute(text(statement), params).mappings().all()


def _load_itineraries_from_rowid_paths(rowid_paths: list[str]) -> list[dict]:
    if not rowid_paths:
        return []

    ordered_rowids: list[int] = []
    seen_rowids: set[int] = set()
    for rowid_path in rowid_paths:
        for raw_rowid in rowid_path.split(","):
            rowid = int(raw_rowid)
            if rowid not in seen_rowids:
                seen_rowids.add(rowid)
                ordered_rowids.append(rowid)

    flight_rows = db.session.execute(
        select(FlightModel, literal_column("flight.rowid").label("rowid"))
        .options(
            joinedload(FlightModel.departure_airport),
            joinedload(FlightModel.arrival_airport),
        )
        .where(literal_column("flight.rowid").in_(ordered_rowids))
    ).all()

    flights_by_rowid = {rowid: flight for flight, rowid in flight_rows}

    return [
        {
            "flights": [
                flights_by_rowid[int(raw_rowid)] for raw_rowid in rowid_path.split(",")
            ],
        }
        for rowid_path in rowid_paths
    ]
