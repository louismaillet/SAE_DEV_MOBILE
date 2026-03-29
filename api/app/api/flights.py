from __future__ import annotations

from datetime import datetime, timezone

from flask import request
from flask_restx import Namespace, Resource, fields
from sqlalchemy.orm import joinedload
from werkzeug.exceptions import BadRequest
from app.extensions import db
from app.models import FlightModel

ns = Namespace("flights", description="Flight CRUD operations")


airport_embedded_model = ns.model(
    "AirportEmbedded",
    {
        "id": fields.Integer,
        "name": fields.String,
        "city": fields.String,
        "country": fields.String,
        "coordinate_x": fields.Float,
        "coordinate_y": fields.Float,
    },
)

flight_model = ns.model(
    "Flight",
    {
        "airline_id": fields.Integer(required=True, description="Airline identifier"),
        "number": fields.String(required=True, description="Flight number"),
        "departure_at": fields.DateTime(
            required=True,
            dt_format="iso8601",
            description="Departure datetime (ISO 8601)",
        ),
        "departure_airport_id": fields.Integer(required=True),
        "departure_terminal": fields.String(required=True),
        "arrival_airport_id": fields.Integer(required=True),
        "arrival_terminal": fields.String(required=True),
        "scheduled_arrival_at": fields.DateTime(
            required=True,
            dt_format="iso8601",
            description="Scheduled arrival datetime (ISO 8601)",
        ),
        "departure_airport": fields.Nested(airport_embedded_model, readonly=True),
        "arrival_airport": fields.Nested(airport_embedded_model, readonly=True),
    },
)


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

@ns.route("/")
class FlightListResource(Resource):
    @ns.marshal_list_with(flight_model)
    def get(self):
        return (
            db.session.query(FlightModel)
            .options(
                joinedload(FlightModel.departure_airport),
                joinedload(FlightModel.arrival_airport),
            )
            .order_by(FlightModel.departure_at)
            .all()
        )

    @ns.expect(flight_model, validate=True)
    @ns.response(201, "Flight created")
    @ns.marshal_with(flight_model)
    def post(self):
        payload = request.json
        payload["departure_at"] = _parse_datetime(payload["departure_at"], "departure_at")
        payload["scheduled_arrival_at"] = _parse_datetime(
            payload["scheduled_arrival_at"], "scheduled_arrival_at"
        )

        if payload["scheduled_arrival_at"] <= payload["departure_at"]:
            raise BadRequest("'scheduled_arrival_at' must be after 'departure_at'")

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
        parsed_departure_at = _parse_datetime(departure_at, "departure_at")
        return db.get_or_abort(FlightModel, (airline_id, number, parsed_departure_at))

    @ns.expect(flight_model, validate=True)
    @ns.marshal_with(flight_model)
    def put(self, airline_id: int, number: str, departure_at: str):
        parsed_departure_at = _parse_datetime(departure_at, "departure_at")
        flight = db.get_or_abort(FlightModel, (airline_id, number, parsed_departure_at))
        
        payload = request.json
        payload_departure_at = _parse_datetime(payload["departure_at"], "departure_at")
        payload_scheduled_arrival_at = _parse_datetime(
            payload["scheduled_arrival_at"], "scheduled_arrival_at"
        )

        if payload_scheduled_arrival_at <= payload_departure_at:
            raise BadRequest("'scheduled_arrival_at' must be after 'departure_at'")
        if payload["airline_id"] != airline_id:
            raise BadRequest("'airline_id' in body must match URL")
        if payload["number"] != number:
            raise BadRequest("'number' in body must match URL")
        if payload_departure_at != parsed_departure_at:
            raise BadRequest("'departure_at' in body must match URL")

        flight.airline_id = payload["airline_id"]
        flight.number = payload["number"]
        flight.departure_at = payload_departure_at
        flight.departure_airport_id = payload["departure_airport_id"]
        flight.departure_terminal = payload["departure_terminal"]
        flight.arrival_airport_id = payload["arrival_airport_id"]
        flight.arrival_terminal = payload["arrival_terminal"]
        flight.scheduled_arrival_at = payload_scheduled_arrival_at

        db.session.commit()
        db.session.refresh(flight)
        return flight

    @ns.response(204, "Flight deleted")
    def delete(self, airline_id: int, number: str, departure_at: str):
        parsed_departure_at = _parse_datetime(departure_at, "departure_at")
        flight = db.get_or_abort(FlightModel, (airline_id, number, parsed_departure_at))
        db.session.delete(flight)
        db.session.commit()
        return "", 204
