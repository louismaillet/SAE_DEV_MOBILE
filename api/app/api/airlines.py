from flask import request
from flask_restx import Namespace, Resource, fields
from werkzeug.exceptions import BadRequest

from app.extensions import db
from app.models import AirlineModel

ns = Namespace("airlines", description="Airline CRUD operations")

airline_model = ns.model(
    "Airline",
    {
        "id": fields.Integer(readonly=True, description="Airline identifier"),
        "name": fields.String(required=True, description="Airline name"),
    },
)


def _extract_name_or_abort(payload: object) -> str:
    if not isinstance(payload, dict):
        raise BadRequest("Invalid payload")

    name = payload.get("name")
    if not isinstance(name, str) or not name.strip():
        raise BadRequest("A non-empty 'name' field is required")

    return name.strip()


@ns.route("/")
class AirlineListResource(Resource):
    @ns.marshal_list_with(airline_model)
    def get(self):
        return db.session.query(AirlineModel).order_by(AirlineModel.id).all()

    @ns.expect(airline_model)
    @ns.response(201, "Airline created")
    @ns.marshal_with(airline_model)
    def post(self):
        airline = AirlineModel(name=_extract_name_or_abort(request.get_json(silent=True)))
        db.session.add(airline)
        db.session.commit()
        return airline, 201


@ns.route("/<int:airline_id>")
@ns.param("airline_id", "The airline identifier")
class AirlineResource(Resource):
    @ns.marshal_with(airline_model)
    def get(self, airline_id: int):
        return db.get_or_abort(AirlineModel, airline_id)

    @ns.expect(airline_model)
    @ns.marshal_with(airline_model)
    def put(self, airline_id: int):
        airline = db.get_or_abort(AirlineModel, airline_id)
        airline.name = _extract_name_or_abort(request.get_json(silent=True))
        db.session.commit()
        return airline

    @ns.response(204, "Airline deleted")
    def delete(self, airline_id: int):
        airline = db.get_or_abort(AirlineModel, airline_id)
        db.session.delete(airline)
        db.session.commit()
        return "", 204
