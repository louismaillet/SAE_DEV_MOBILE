from app.api.custom_fields import NonEmptyString
from flask import request
from flask_restx import Namespace, Resource, fields

from app.api.pagination import (
    extract_pagination,
    paginate,
    paginated_model,
    pagination_parser,
    parse_sort,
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

airline_list_parser = pagination_parser.copy()
airline_list_parser.add_argument(
    "sort",
    type=str,
    location="args",
    help="Sort by id, name, or icao; prefix with - for descending",
)
airline_list_parser.add_argument(
    "search",
    type=str,
    location="args",
    help="Search by airline name",
)


@ns.route("/")
class AirlineListResource(Resource):
    @ns.expect(airline_list_parser)
    @ns.marshal_with(paginated_airline_model)
    def get(self):
        args = airline_list_parser.parse_args()
        page, per_page = extract_pagination(args)
        sort = parse_sort(
            args.get("sort"),
            {
                "id": AirlineModel.id,
                "name": AirlineModel.name,
                "icao": AirlineModel.icao,
            },
            "id",
        )
        query = db.session.query(AirlineModel)

        search = args.get("search")
        if search:
            search = search.strip()
        if search:
            query = query.filter(AirlineModel.name.ilike(f"%{search}%"))

        return paginate(query.order_by(sort), page, per_page)

    @ns.expect(airline_model, validate=True)
    @ns.response(201, "Airline created")
    @ns.marshal_with(airline_model)
    def post(self):
        airline = AirlineModel(name=request.json["name"], icao=request.json["icao"])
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
        for field in ["name", "icao"]:
            setattr(airline, field, request.json[field])
        db.session.commit()
        return airline

    @ns.response(204, "Airline deleted")
    def delete(self, airline_id: int):
        db.session.delete(db.get_or_abort(AirlineModel, airline_id))
        db.session.commit()
        return "", 204
