from flask import request
from flask_restx import Namespace, Resource
from sqlalchemy import or_
from sqlalchemy.orm import joinedload
from werkzeug.exceptions import BadRequest

from app.api.pagination import (
    extract_pagination,
    paginate,
    pagination_parser,
    parse_sort,
)
from app.api.restx_models import create_airport_model, create_flight_model
from app.extensions import db
from app.models import AirportModel, FlightModel

ns = Namespace("airports", description="Airport CRUD operations")

airport_model, paginated_airport_model = create_airport_model(ns)
airport_flight_model, paginated_airport_flight_model = create_flight_model(
    ns,
    airport_model,
    name="AirportFlight",
)

airport_list_parser = pagination_parser.copy()
airport_list_parser.add_argument(
    "sort",
    type=str,
    location="args",
    help="Sort by id, name, iata, city, country, latitude, or longitude; prefix with - for descending",
)
airport_list_parser.add_argument(
    "search",
    type=str,
    location="args",
    help="Search by airport name, city, or country",
)

airport_flights_parser = pagination_parser.copy()
airport_flights_parser.add_argument(
    "sort",
    type=str,
    location="args",
    help="Sort by number, departure_at, scheduled_arrival_at, departure_airport_id, or arrival_airport_id; prefix with - for descending",
)
airport_flights_parser.add_argument(
    "direction",
    type=str,
    location="args",
    choices=("all", "departures", "arrivals"),
    default="all",
    help="Filter airport flights by direction",
)


@ns.route("/")
class AirportListResource(Resource):
    @ns.expect(airport_list_parser)
    @ns.marshal_with(paginated_airport_model)
    def get(self):
        args = airport_list_parser.parse_args()
        page, per_page = extract_pagination(args)
        sort = parse_sort(
            args.get("sort"),
            {
                "id": AirportModel.id,
                "name": AirportModel.name,
                "iata": AirportModel.iata,
                "city": AirportModel.city,
                "country": AirportModel.country,
                "latitude": AirportModel.latitude,
                "longitude": AirportModel.longitude,
            },
            "id",
        )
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

        return paginate(query.order_by(sort), page, per_page)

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


@ns.route("/<int:airport_id>/flights")
@ns.param("airport_id", "The airport identifier")
class AirportFlightsResource(Resource):
    @ns.expect(airport_flights_parser)
    @ns.marshal_with(paginated_airport_flight_model)
    def get(self, airport_id: int):
        db.get_or_abort(AirportModel, airport_id)

        args = airport_flights_parser.parse_args()
        page, per_page = extract_pagination(args)
        direction = args.get("direction") or "all"
        sort = parse_sort(
            args.get("sort"),
            {
                "number": FlightModel.number,
                "departure_at": FlightModel.departure_at,
                "scheduled_arrival_at": FlightModel.scheduled_arrival_at,
                "departure_airport_id": FlightModel.departure_airport_id,
                "arrival_airport_id": FlightModel.arrival_airport_id,
            },
            "departure_at",
        )

        query = db.session.query(FlightModel).options(
            joinedload(FlightModel.departure_airport),
            joinedload(FlightModel.arrival_airport),
        )

        if direction == "departures":
            query = query.filter(FlightModel.departure_airport_id == airport_id)
        elif direction == "arrivals":
            query = query.filter(FlightModel.arrival_airport_id == airport_id)
        elif direction == "all":
            query = query.filter(
                or_(
                    FlightModel.departure_airport_id == airport_id,
                    FlightModel.arrival_airport_id == airport_id,
                )
            )
        else:
            raise BadRequest("'direction' must be one of: all, departures, arrivals")

        return paginate(query.order_by(sort), page, per_page)
