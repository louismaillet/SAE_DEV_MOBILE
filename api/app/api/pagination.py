from __future__ import annotations

from flask import request
from flask_restx import Namespace, fields

DEFAULT_PAGE = 1
DEFAULT_PER_PAGE = 20
MAX_PER_PAGE = 100

pagination_params = {
    "page": {
        "description": "Page number (default: 1)",
        "type": "integer",
        "default": DEFAULT_PAGE,
    },
    "per_page": {
        "description": f"Items per page (default: {DEFAULT_PER_PAGE}, max: {MAX_PER_PAGE})",
        "type": "integer",
        "default": DEFAULT_PER_PAGE,
    },
}


def get_pagination_params() -> tuple[int, int]:
    """Extract and validate pagination parameters from the query string."""
    try:
        page = int(request.args.get("page", DEFAULT_PAGE))
    except (TypeError, ValueError):
        page = DEFAULT_PAGE

    try:
        per_page = int(request.args.get("per_page", DEFAULT_PER_PAGE))
    except (TypeError, ValueError):
        per_page = DEFAULT_PER_PAGE

    page = max(1, page)
    per_page = max(1, min(per_page, MAX_PER_PAGE))

    return page, per_page


def paginated_model(ns: Namespace, name: str, item_model: object) -> object:
    """Create a paginated envelope model for Swagger documentation."""
    return ns.model(
        f"Paginated{name}",
        {
            "page": fields.Integer(description="Current page number"),
            "per_page": fields.Integer(description="Items per page"),
            "total": fields.Integer(description="Total number of items"),
            "pages": fields.Integer(description="Total number of pages"),
            "items": fields.List(
                fields.Nested(item_model), description="List of items"
            ),
        },
    )


def paginate(query: object, page: int, per_page: int) -> dict:
    """Apply pagination to a SQLAlchemy query and return a paginated dict."""
    total = query.count()
    pages = (total + per_page - 1) // per_page if total > 0 else 0
    items = query.offset((page - 1) * per_page).limit(per_page).all()

    return {
        "page": page,
        "per_page": per_page,
        "total": total,
        "pages": pages,
        "items": items,
    }
