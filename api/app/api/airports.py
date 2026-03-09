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
        "coordinate_x": fields.Float(description="Airport coordinate X"),
        "coordinate_y": fields.Float(description="Airport coordinate Y"),
    },
)


@ns.route("/")
class AirportListResource(Resource):
    @ns.marshal_list_with(airport_model)
    def get(self):
        return db.session.query(AirportModel).order_by(AirportModel.id).all()

    @ns.expect(airport_model, validate=True)
    @ns.response(201, "Airport created")
    @ns.marshal_with(airport_model)
    def post(self):
        airport = AirportModel(**request.json)
        db.session.add(airport)
        db.session.commit()
        return airport, 201


@ns.route("/<int:airport_id>")
@ns.param("airport_id", "The airport identifier")
class AirportResource(Resource):
    @ns.marshal_with(airport_model)
    def get(self, airport_id: int):
        return db.get_or_abort(AirportModel, airport_id)

    @ns.expect(airport_model, validate=True)
    @ns.marshal_with(airport_model)
    def put(self, airport_id: int):
        payload = request.json
        airport = db.get_or_abort(AirportModel, airport_id)
        airport.name = payload["name"].strip()
        airport.city = payload["city"].strip()
        airport.country = payload["country"].strip()
        airport.coordinate_x = payload.get("coordinate_x")
        airport.coordinate_y = payload.get("coordinate_y")

        db.session.commit()
        return airport

    @ns.response(204, "Airport deleted")
    def delete(self, airport_id: int):
        airport = db.get_or_abort(AirportModel, airport_id)
        db.session.delete(airport)
        db.session.commit()
        return "", 204
