from __future__ import annotations

from flask import request
from flask_restx import Namespace, fields

DEFAULT_PAGE = 1
DEFAULT_PER_PAGE = 20

pagination_params = {
    "page": {
        "description": "Page number (optional)",
        "type": "integer",
    },
    "per_page": {
        "description": f"Items per page (optional, default: {DEFAULT_PER_PAGE} when pagination is enabled)",
        "type": "integer",
    },
}


def get_pagination_params() -> tuple[int | None, int | None]:
    """Extract and validate pagination parameters from the query string."""
    has_page = "page" in request.args
    has_per_page = "per_page" in request.args

    if not has_page and not has_per_page:
        return None, None

    try:
        page = int(request.args.get("page", DEFAULT_PAGE))
    except (TypeError, ValueError):
        page = DEFAULT_PAGE

    try:
        per_page = int(request.args.get("per_page", DEFAULT_PER_PAGE))
    except (TypeError, ValueError):
        per_page = DEFAULT_PER_PAGE

    page = max(1, page)
    per_page = max(1, per_page)

    return page, per_page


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
