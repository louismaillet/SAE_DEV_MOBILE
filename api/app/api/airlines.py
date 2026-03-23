from flask import request
from flask_restx import Namespace, Resource, fields

from app.api.custom_fields import NonEmptyString
from app.extensions import db
from app.models import AirlineModel

ns = Namespace("airlines", description="Airline CRUD operations")

airline_model = ns.model(
    "Airline",
    {
        "id": fields.Integer(readonly=True, description="Airline identifier"),
        "name": NonEmptyString(required=True, description="Airline name"),
    },
)


@ns.route("/")
class AirlineListResource(Resource):
    @ns.marshal_list_with(airline_model)
    def get(self):
        return db.session.query(AirlineModel).order_by(AirlineModel.id).all()

    @ns.expect(airline_model, validate=True)
    @ns.response(201, "Airline created")
    @ns.marshal_with(airline_model)
    def post(self):
        payload = request.json or {}
        airline = AirlineModel(name=payload.get("name"))
        db.session.add(airline)
        db.session.commit()
        return airline, 201


@ns.route("/<int:airline_id>")
@ns.param("airline_id", "The airline identifier")
class AirlineResource(Resource):
    @ns.marshal_with(airline_model)
    def get(self, airline_id: int):
        return db.get_or_abort(AirlineModel, airline_id)

    @ns.expect(airline_model, validate=True)
    @ns.marshal_with(airline_model)
    def put(self, airline_id: int):
        airline = db.get_or_abort(AirlineModel, airline_id)
        payload = request.json or {}
        airline.name = payload.get("name")
        db.session.commit()
        return airline

    @ns.response(204, "Airline deleted")
    def delete(self, airline_id: int):
        airline = db.get_or_abort(AirlineModel, airline_id)
        db.session.delete(airline)
        db.session.commit()
        return "", 204
