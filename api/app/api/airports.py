from app.api.custom_fields import NonEmptyString
from flask import request
from flask_restx import Namespace, Resource, fields
from sqlalchemy import or_

from app.api.pagination import (
    extract_pagination,
    paginate,
    paginated_model,
    pagination_parser,
)
from app.extensions import db
from app.models import AirportModel

ns = Namespace("airports", description="Airport CRUD operations")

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


paginated_airport_model = paginated_model(ns, "Airport", airport_model)

airport_list_parser = pagination_parser.copy()
airport_list_parser.add_argument(
    "search",
    type=str,
    location="args",
    help="Search by airport name, city, or country",
)


@ns.route("/")
class AirportListResource(Resource):
    @ns.expect(airport_list_parser)
    @ns.marshal_with(paginated_airport_model)
    def get(self):
        args = airport_list_parser.parse_args()
        page, per_page = extract_pagination(args)
        query = db.session.query(AirportModel)

        search = args.get("search")
        if search:
            search = search.strip()
        if search:
            search_term = f"%{search}%"
            query = query.filter(
                or_(
                    AirportModel.name.ilike(search_term),
                    AirportModel.city.ilike(search_term),
                    AirportModel.country.ilike(search_term),
                )
            )

        query = query.order_by(AirportModel.id)
        return paginate(query, page, per_page)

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
        airport = db.get_or_abort(AirportModel, airport_id)
        for field in [
            "name",
            "city",
            "country",
            "longitude",
            "latitude",
            "iata",
        ]:  # https://www.programiz.com/python-programming/methods/built-in/setattr
            setattr(airport, field, request.json[field])
        db.session.commit()
        return airport

    @ns.response(204, "Airport deleted")
    def delete(self, airport_id: int):
        airport = db.get_or_abort(AirportModel, airport_id)
        db.session.delete(airport)
        db.session.commit()
        return "", 204
