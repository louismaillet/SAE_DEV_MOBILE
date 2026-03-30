from __future__ import annotations

from typing import Any

from flask_restx import Namespace, fields, reqparse
from werkzeug.exceptions import BadRequest

DEFAULT_PAGE = 1
DEFAULT_PER_PAGE = 20

pagination_parser = reqparse.RequestParser()
pagination_parser.add_argument(
    "page",
    type=int,
    location="args",
    help="Page number",
)
pagination_parser.add_argument(
    "per_page",
    type=int,
    location="args",
    help=f"Items per page (default: {DEFAULT_PER_PAGE} when pagination is enabled)",
)


def extract_pagination(args: dict) -> tuple[int | None, int | None]:
    """Return *(page, per_page)* from already-parsed *args*.

    When neither ``page`` nor ``per_page`` was supplied the caller gets back
    ``(None, None)`` which signals "return every row without pagination".
    """
    page = args.get("page")
    per_page = args.get("per_page")

    if page is None and per_page is None:
        return None, None

    page = max(1, page if page is not None else DEFAULT_PAGE)
    per_page = max(1, per_page if per_page is not None else DEFAULT_PER_PAGE)

    return page, per_page


def parse_sort(sort: str | None, allowed_fields: dict[str, Any], default_field: str):
    """Return an order_by clause for a validated sort query parameter."""
    if sort is None:
        field_name = default_field
        descending = False
    else:
        value = sort.strip()
        if not value:
            raise BadRequest("'sort' must not be empty")

        descending = value.startswith("-")
        field_name = value[1:] if descending else value

    if field_name not in allowed_fields:
        allowed = ", ".join(sorted(allowed_fields))
        raise BadRequest(
            f"'sort' must be one of: {allowed} (prefix with '-' for descending)"
        )

    column = allowed_fields[field_name]
    return column.desc() if descending else column.asc()


def paginated_model(ns: Namespace, name: str, item_model: object) -> object:
    """Create a paginated envelope model for Swagger documentation."""
    pagination_model = ns.model(
        f"{name}Pagination",
        {
            "page": fields.Integer(description="Current page number"),
            "per_page": fields.Integer(description="Items per page"),
            "total": fields.Integer(description="Total number of items"),
            "pages": fields.Integer(description="Total number of pages"),
        },
    )

    return ns.model(
        f"Paginated{name}",
        {
            "items": fields.List(
                fields.Nested(item_model), description="List of items"
            ),
            "pagination": fields.Nested(
                pagination_model,
                description="Pagination details when pagination is enabled",
                allow_null=True,
            ),
        },
    )


def paginate(query: object, page: int | None, per_page: int | None) -> dict:
    """Apply pagination to a SQLAlchemy query and return a paginated dict."""
    if page is None or per_page is None:
        return {"items": query.all(), "pagination": None}

    total = query.count()
    pages = (total + per_page - 1) // per_page if total > 0 else 0
    items = query.offset((page - 1) * per_page).limit(per_page).all()

    return {
        "items": items,
        "pagination": {
            "page": page,
            "per_page": per_page,
            "total": total,
            "pages": pages,
        },
    }
