from __future__ import annotations

from datetime import datetime, timezone
from typing import Any, TypedDict

from flask import request
from flask_restx import Namespace, Resource, fields
from sqlalchemy.orm import joinedload
from werkzeug.exceptions import BadRequest

from app.api.airports import airport_model
from app.api.custom_fields import NonEmptyString
from app.api.pagination import (
    extract_pagination,
    paginate,
    paginated_model,
    pagination_parser,
)
from app.extensions import db
from app.models import AirlineModel, AirportModel, FlightModel

ns = Namespace("flights", description="Flight CRUD operations")


class FlightPayload(TypedDict):
    airline_id: int
    number: str
    departure_at: datetime
    departure_airport_id: int
    departure_terminal: str
    arrival_airport_id: int
    arrival_terminal: str
    scheduled_arrival_at: datetime


flight_model = ns.model(
    "Flight",
    {
        "airline_id": fields.Integer(required=True, description="Airline identifier"),
        "number": NonEmptyString(required=True, description="Flight number"),
        "departure_at": fields.DateTime(
            required=True,
            dt_format="iso8601",
            description="Departure datetime (ISO 8601)",
        ),
        "departure_airport_id": fields.Integer(required=True),
        "departure_terminal": NonEmptyString(required=True),
        "arrival_airport_id": fields.Integer(required=True),
        "arrival_terminal": NonEmptyString(required=True),
        "scheduled_arrival_at": fields.DateTime(
            required=True,
            dt_format="iso8601",
            description="Scheduled arrival datetime (ISO 8601)",
        ),
        "departure_airport": fields.Nested(airport_model, readonly=True),
        "arrival_airport": fields.Nested(airport_model, readonly=True),
    },
)

itinerary_model = ns.model(
    "Itinerary",
    {
        "flights": fields.List(fields.Nested(flight_model)),
    },
)


paginated_flight_model = paginated_model(ns, "Flight", flight_model)


def _parse_datetime(value: object, field_name: str) -> datetime:
    if not isinstance(value, str) or not value.strip():
        raise BadRequest(f"'{field_name}' must be a non-empty ISO 8601 datetime string")

    cleaned = value.strip().replace("Z", "+00:00")
    try:
        parsed = datetime.fromisoformat(cleaned)
    except ValueError as exc:
        raise BadRequest(f"'{field_name}' must be a valid ISO 8601 datetime") from exc

    if parsed.tzinfo is not None:
        return parsed.astimezone(timezone.utc).replace(tzinfo=None)

    return parsed


def _validate_related_entities(payload: FlightPayload) -> None:
    if db.session.get(AirlineModel, payload["airline_id"]) is None:
        raise BadRequest("Unknown 'airline_id'")

    if db.session.get(AirportModel, payload["departure_airport_id"]) is None:
        raise BadRequest("Unknown 'departure_airport_id'")

    if db.session.get(AirportModel, payload["arrival_airport_id"]) is None:
        raise BadRequest("Unknown 'arrival_airport_id'")


def _normalize_flight_payload(payload: dict[str, Any]) -> FlightPayload:
    number = payload["number"].strip()
    departure_terminal = payload["departure_terminal"].strip()
    arrival_terminal = payload["arrival_terminal"].strip()

    if not number:
        raise BadRequest("'number' must be a non-empty string")
    if not departure_terminal:
        raise BadRequest("'departure_terminal' must be a non-empty string")
    if not arrival_terminal:
        raise BadRequest("'arrival_terminal' must be a non-empty string")

    departure_at = _parse_datetime(payload["departure_at"], "departure_at")
    scheduled_arrival_at = _parse_datetime(
        payload["scheduled_arrival_at"],
        "scheduled_arrival_at",
    )

    if scheduled_arrival_at <= departure_at:
        raise BadRequest("'scheduled_arrival_at' must be after 'departure_at'")

    return {
        "airline_id": payload["airline_id"],
        "number": number,
        "departure_at": departure_at,
        "departure_airport_id": payload["departure_airport_id"],
        "departure_terminal": departure_terminal,
        "arrival_airport_id": payload["arrival_airport_id"],
        "arrival_terminal": arrival_terminal,
        "scheduled_arrival_at": scheduled_arrival_at,
    }


def _get_flight_or_abort(
    airline_id: int, number: str, departure_at: str
) -> FlightModel:
    departure_at_dt = _parse_datetime(departure_at, "departure_at")
    return db.get_or_abort(FlightModel, (airline_id, number, departure_at_dt))


@ns.route("/")
class FlightListResource(Resource):
    @ns.expect(pagination_parser)
    @ns.marshal_with(paginated_flight_model)
    def get(self):
        args = pagination_parser.parse_args()
        page, per_page = extract_pagination(args)
        query = (
            db.session.query(FlightModel)
            .options(
                joinedload(FlightModel.departure_airport),
                joinedload(FlightModel.arrival_airport),
            )
            .order_by(FlightModel.departure_at)
        )
        return paginate(query, page, per_page)

    @ns.expect(flight_model, validate=True)
    @ns.response(201, "Flight created")
    @ns.marshal_with(flight_model)
    def post(self):
        payload = _normalize_flight_payload(request.json)
        _validate_related_entities(payload)
        flight = FlightModel(**payload)
        db.session.add(flight)
        db.session.commit()
        db.session.refresh(flight)
        return flight, 201


@ns.route("/<int:airline_id>/<string:number>/<string:departure_at>")
@ns.param("airline_id", "Airline identifier")
@ns.param("number", "Flight number")
@ns.param("departure_at", "Departure datetime in ISO format")
class FlightResource(Resource):
    @ns.marshal_with(flight_model)
    def get(self, airline_id: int, number: str, departure_at: str):
        return _get_flight_or_abort(airline_id, number, departure_at)

    @ns.expect(flight_model, validate=True)
    @ns.marshal_with(flight_model)
    def put(self, airline_id: int, number: str, departure_at: str):
        parsed_departure_at = _parse_datetime(departure_at, "departure_at")
        flight = db.get_or_abort(FlightModel, (airline_id, number, parsed_departure_at))
        payload = _normalize_flight_payload(request.json)
        _validate_related_entities(payload)

        if payload["airline_id"] != airline_id:
            raise BadRequest("'airline_id' in body must match URL")
        if payload["number"] != number:
            raise BadRequest("'number' in body must match URL")
        if payload["departure_at"] != parsed_departure_at:
            raise BadRequest("'departure_at' in body must match URL")

        for field in [
            "airline_id",
            "number",
            "departure_at",
            "departure_airport_id",
            "departure_terminal",
            "arrival_airport_id",
            "arrival_terminal",
            "scheduled_arrival_at",
        ]:
            setattr(flight, field, payload[field])
        db.session.commit()
        db.session.refresh(flight)
        return flight

    @ns.response(204, "Flight deleted")
    def delete(self, airline_id: int, number: str, departure_at: str):
        flight = _get_flight_or_abort(airline_id, number, departure_at)
        db.session.delete(flight)
        db.session.commit()
        return "", 204


from . import search  # noqa: F401
