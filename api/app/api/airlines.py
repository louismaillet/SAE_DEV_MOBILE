from werkzeug.exceptions import BadRequest
from app.api.custom_fields import NonEmptyString
from flask import request
from flask_restx import Namespace, Resource, fields

from app.api.pagination import (
    get_pagination_params,
    paginate,
    paginated_model,
    pagination_params,
)
from app.extensions import db
from app.models import AirlineModel

ns = Namespace("airlines", description="Airline CRUD operations")

airline_model = ns.model(
    "Airline",
    {
        "id": fields.Integer(readonly=True, description="Airline identifier"),
        "name": NonEmptyString(required=True, description="Airline name"),
        "icao": NonEmptyString(required=True, description="Airline icao"),
    },
)


paginated_airline_model = paginated_model(ns, "Airline", airline_model)

airline_list_params = {
    **pagination_params,
    "search": {
        "description": "Search by airline name",
        "type": "string",
    },
}


def _extract_name_or_abort(payload: object) -> str:
    if not isinstance(payload, dict):
        raise BadRequest("Invalid payload")

    name = payload.get("name")
    if not isinstance(name, str) or not name.strip():
        raise BadRequest("A non-empty 'name' field is required")

    return name.strip()


@ns.route("/")
class AirlineListResource(Resource):
    @ns.doc(params=airline_list_params)
    @ns.marshal_with(paginated_airline_model)
    def get(self):
        page, per_page = get_pagination_params()
        query = db.session.query(AirlineModel)

        search = request.args.get("search", type=str)
        if search is not None:
            search = search.strip()
            if search:
                query = query.filter(AirlineModel.name.ilike(f"%{search}%"))

        query = query.order_by(AirlineModel.id)
        return paginate(query, page, per_page)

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
        airline.icao = payload.get("icao")
        db.session.commit()
        return airline

    @ns.response(204, "Airline deleted")
    def delete(self, airline_id: int):
        airline = db.get_or_abort(AirlineModel, airline_id)
        db.session.delete(airline)
        db.session.commit()
        return "", 204
