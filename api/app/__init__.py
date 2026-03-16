from typing import Any

from sqlalchemy import event
from flask import Flask
from sqlalchemy.exc import IntegrityError
from werkzeug.exceptions import BadRequest
from werkzeug.middleware.proxy_fix import ProxyFix

from app.api import register_namespaces
from app.extensions import api, cors, db
from app.models import Base
from app.seed import register_seed_command, seed_database


def _enable_sqlite_foreign_keys(dbapi_connection: Any, _connection_record: Any) -> None:
    cursor = dbapi_connection.cursor()
    cursor.execute("PRAGMA foreign_keys=ON")
    cursor.close()


def create_app() -> Flask:
    app = Flask(__name__)
    app.wsgi_app = ProxyFix(app.wsgi_app)
    app.config["SQLALCHEMY_ENGINES"] = {"default": "sqlite:///flights.sqlite"}

    db.init_app(app)
    cors.init_app(app)
    register_seed_command(app)
    register_namespaces()
    api.init_app(app)

    @api.errorhandler(BadRequest)
    def handle_bad_request(error: BadRequest):
        return {"message": str(error.description)}, 400

    @api.errorhandler(IntegrityError)
    def handle_integrity_error(error: IntegrityError):
        db.session.rollback()
        return {"message": "Database integrity error", "details": str(error.orig)}, 409

    with app.app_context():
        event.listen(db.engine, "connect", _enable_sqlite_foreign_keys)
        with db.engine.connect() as connection:
            connection.exec_driver_sql("PRAGMA foreign_keys=ON")
        Base.metadata.create_all(db.engine)
        seed_database(reset=True, flights_count=30, seed=None)

    return app
