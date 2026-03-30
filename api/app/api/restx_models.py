from flask_restx import Namespace, fields

from app.api.custom_fields import NonEmptyString
from app.api.pagination import paginated_model


def create_airport_model(ns: Namespace):
    airport_model = ns.model(
        "Airport",
        {
            "id": fields.Integer(readonly=True, description="Airport identifier"),
            "name": NonEmptyString(required=True, description="Unique airport name"),
            "city": NonEmptyString(required=True, description="Airport city"),
            "country": NonEmptyString(required=True, description="Airport country"),
            "longitude": fields.Float(required=True, description="Airport longitude"),
            "latitude": fields.Float(required=True, description="Airport latitude"),
            "iata": NonEmptyString(required=True, description="Airport iata code"),
        },
    )
    return airport_model, paginated_model(ns, "Airport", airport_model)


def create_flight_model(ns: Namespace, airport_model: object, *, name: str = "Flight"):
    flight_model = ns.model(
        name,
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
    return flight_model, paginated_model(ns, name, flight_model)


def create_itinerary_model(ns: Namespace, flight_model: object):
    return ns.model(
        "Itinerary",
        {
            "flights": fields.List(fields.Nested(flight_model)),
        },
    )
