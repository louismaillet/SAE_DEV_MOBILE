import pytest

def assert_paginated_response(response):
    assert response.status_code == 200
    data = response.get_json()
    assert "items" in data
    assert isinstance(data["items"], list)
    return data


def assert_created_response(response, status_code=201):
    assert response.status_code == status_code
    return response.get_json()


def assert_not_found(response):
    assert response.status_code == 404


def assert_bad_request(response):
    assert response.status_code == 400


def assert_conflict(response):
    assert response.status_code == 409


def assert_no_content(response):
    assert response.status_code == 204
