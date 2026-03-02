from flask import request
from flask_restx import Namespace, Resource, fields
from werkzeug.exceptions import BadRequest

from app.extensions import db
from app.models import AirportModel

ns = Namespace("airports", description="Airport CRUD operations")

airport_model = ns.model(
    "Airport",
    {
        "id": fields.Integer(readonly=True, description="Airport identifier"),
        "name": fields.String(required=True, description="Unique airport name"),
        "city": fields.String(required=True, description="Airport city"),
        "country": fields.String(required=True, description="Airport country"),
    },
)


def _extract_airport_or_abort(payload: object) -> dict[str, str]:
    if not isinstance(payload, dict):
        raise BadRequest("Invalid payload")

    values: dict[str, str] = {}
    for key in ("name", "city", "country"):
        value = payload.get(key)
        if not isinstance(value, str) or not value.strip():
            raise BadRequest(f"A non-empty '{key}' field is required")
        values[key] = value.strip()

    return values


@ns.route("/")
class AirportListResource(Resource):
    @ns.marshal_list_with(airport_model)
    def get(self):
        return db.session.query(AirportModel).order_by(AirportModel.id).all()

    @ns.expect(airport_model)
    @ns.response(201, "Airport created")
    @ns.marshal_with(airport_model)
    def post(self):
        payload = _extract_airport_or_abort(request.get_json(silent=True))
        airport = AirportModel(**payload)
        db.session.add(airport)
        db.session.commit()
        return airport, 201


@ns.route("/<int:airport_id>")
@ns.param("airport_id", "The airport identifier")
class AirportResource(Resource):
    @ns.marshal_with(airport_model)
    def get(self, airport_id: int):
        return db.get_or_abort(AirportModel, airport_id)

    @ns.expect(airport_model)
    @ns.marshal_with(airport_model)
    def put(self, airport_id: int):
        payload = _extract_airport_or_abort(request.get_json(silent=True))
        airport = db.get_or_abort(AirportModel, airport_id)
        airport.name = payload["name"]
        airport.city = payload["city"]
        airport.country = payload["country"]
        db.session.commit()
        return airport

    @ns.response(204, "Airport deleted")
    def delete(self, airport_id: int):
        airport = db.get_or_abort(AirportModel, airport_id)
        db.session.delete(airport)
        db.session.commit()
        return "", 204
