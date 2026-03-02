from flask_restx import Api
from flask_sqlalchemy_lite import SQLAlchemy

db = SQLAlchemy()
api = Api(
    version="1.0",
    title="Flights API",
    description="CRUD API for airlines, airports and flights",
)
