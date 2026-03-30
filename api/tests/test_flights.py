import pytest
from datetime import datetime, timedelta, timezone
from .factories import create_flight_payload
from .assertions import (
    assert_created_response,
    assert_paginated_response,
    assert_not_found,
    assert_bad_request,
    assert_conflict,
    assert_no_content,
)


def test_vol_creation(client, setup_db):
    airline, airports = setup_db
    payload = create_flight_payload(airline.id, airports, number="NEW100")

    resp = client.post("/flights/", json=payload)
    data = assert_created_response(resp)

    assert data["airline_id"] == airline.id
    assert data["number"] == "NEW100"


def test_vol_lecture_detail(client, setup_vol):
    f = setup_vol
    detail_url = f"/flights/{f['airline_id']}/{f['number']}/{f['departure_at']}"

    resp = client.get(detail_url)
    data = resp.get_json()

    assert resp.status_code == 200
    assert data["airline_id"] == f["airline_id"]
    assert data["number"] == f["number"]


def test_vol_mise_a_jour(client, setup_vol):
    f = setup_vol
    detail_url = f"/flights/{f['airline_id']}/{f['number']}/{f['departure_at']}"

    updated_payload = f.copy()
    updated_payload["departure_terminal"] = "A9"

    resp = client.put(detail_url, json=updated_payload)
    data = resp.get_json()

    assert resp.status_code == 200
    assert data["departure_terminal"] == "A9"


def test_vol_suppression(client, setup_vol):
    f = setup_vol
    detail_url = f"/flights/{f['airline_id']}/{f['number']}/{f['departure_at']}"

    resp_del = client.delete(detail_url)
    assert_no_content(resp_del)

    resp_get = client.get(detail_url)
    assert_not_found(resp_get)


def test_vol_creation_dates_invalide(client, setup_db):
    airline, airports = setup_db
    dep = datetime.now(timezone.utc).replace(microsecond=0)

    payload = create_flight_payload(airline.id, airports, number="BAD1")
    payload["scheduled_arrival_at"] = dep.isoformat()

    resp = client.post("/flights/", json=payload)
    assert_bad_request(resp)
    assert "after" in resp.get_json().get("message", "")


def test_vol_champ_requis_manquant(client, setup_db):
    airline, airports = setup_db
    payload = create_flight_payload(airline.id, airports)
    del payload["number"]

    resp = client.post("/flights/", json=payload)
    assert_bad_request(resp)


def test_vol_format_datetime_malforme(client, setup_db):
    airline, airports = setup_db
    payload = create_flight_payload(airline.id, airports, number="BADFMT")
    payload["departure_at"] = "noDate"

    resp = client.post("/flights/", json=payload)
    assert_bad_request(resp)
    assert "ISO" in str(resp.get_json())


def test_vol_conflit_duplicate(client, setup_vol):
    resp = client.post("/flights/", json=setup_vol)
    assert resp.status_code == 409
    message = resp.get_json().get("message", "").lower()
    assert "integrity" in message


def test_vol_detail_inexistant(client, setup_db):
    airline, airports = setup_db
    resp = client.get(f"/flights/{airline.id}/NONEXISTENT/2026-01-01T00:00:00+00:00")
    assert_not_found(resp)


def test_vol_update_aeroport_invalide(client, setup_vol):
    f = setup_vol
    detail_url = f"/flights/{f['airline_id']}/{f['number']}/{f['departure_at']}"

    payload = f.copy()
    payload["departure_airport_id"] = 99999

    resp = client.put(detail_url, json=payload)
    assert_bad_request(resp)


def test_vol_update_aeroport_arrivee_invalide(client, setup_vol):
    f = setup_vol
    detail_url = f"/flights/{f['airline_id']}/{f['number']}/{f['departure_at']}"

    payload = f.copy()
    payload["arrival_airport_id"] = 99999

    resp = client.put(detail_url, json=payload)
    assert_bad_request(resp)


def test_recherche_vols_pagination(client, setup_db):
    airline, airports = setup_db
    base_departure = (datetime.now(timezone.utc) + timedelta(days=2)).replace(
        microsecond=0,
        minute=0,
        second=0,
    )

    for index in range(3):
        payload = create_flight_payload(
            airline.id,
            airports,
            number=f"PAGE{index + 1}",
            days_offset=2,
            hours_offset=index,
        )
        departure_at = base_departure + timedelta(hours=index)
        payload["departure_at"] = departure_at.isoformat()
        payload["scheduled_arrival_at"] = (
            departure_at + timedelta(hours=2)
        ).isoformat()
        client.post("/flights/", json=payload)

    departure_date = base_departure.date().isoformat()
    query = (
        f"/flights/search?departure_airport_id={airports[0].id}"
        f"&arrival_airport_id={airports[1].id}"
        f"&departure_date={departure_date}&page=2&per_page=1"
    )

    resp = client.get(query)
    data = resp.get_json()

    assert resp.status_code == 200
    assert len(data["items"]) == 1
    assert data["items"][0]["flights"][0]["number"] == "PAGE2"
    assert data["pagination"] == {
        "page": 2,
        "per_page": 1,
        "total": 3,
        "pages": 3,
    }


def test_recherche_vols_derniere_page_indique_absence_suivant(client, setup_db):
    airline, airports = setup_db
    base_departure = (datetime.now(timezone.utc) + timedelta(days=4)).replace(
        microsecond=0,
        minute=0,
        second=0,
    )

    for index in range(2):
        payload = create_flight_payload(
            airline.id,
            airports,
            number=f"LAST{index + 1}",
            days_offset=4,
            hours_offset=index,
        )
        departure_at = base_departure + timedelta(hours=index)
        payload["departure_at"] = departure_at.isoformat()
        payload["scheduled_arrival_at"] = (
            departure_at + timedelta(hours=2)
        ).isoformat()
        client.post("/flights/", json=payload)

    departure_date = base_departure.date().isoformat()
    query = (
        f"/flights/search?departure_airport_id={airports[0].id}"
        f"&arrival_airport_id={airports[1].id}"
        f"&departure_date={departure_date}&page=2&per_page=1"
    )

    resp = client.get(query)
    data = resp.get_json()

    assert resp.status_code == 200
    assert len(data["items"]) == 1
    assert data["items"][0]["flights"][0]["number"] == "LAST2"
    assert data["pagination"] == {
        "page": 2,
        "per_page": 1,
        "total": 2,
        "pages": 2,
    }


def test_recherche_vols_sans_pagination_retourne_enveloppe(client, setup_db):
    airline, airports = setup_db
    payload = create_flight_payload(
        airline.id, airports, number="SEARCH1", days_offset=3
    )
    client.post("/flights/", json=payload)

    departure_date = datetime.fromisoformat(payload["departure_at"]).date().isoformat()
    query = (
        f"/flights/search?departure_airport_id={airports[0].id}"
        f"&arrival_airport_id={airports[1].id}"
        f"&departure_date={departure_date}"
    )

    resp = client.get(query)
    data = resp.get_json()

    assert resp.status_code == 200
    assert len(data["items"]) == 1
    assert data["items"][0]["flights"][0]["number"] == "SEARCH1"
    assert data["pagination"] is None


def test_vol_sort(client, setup_db):
    airline, airports = setup_db

    base_departure = (datetime.now(timezone.utc) + timedelta(days=6)).replace(
        microsecond=0,
        minute=0,
        second=0,
    )

    payloads = []
    for number, offset in [("Z200", 1), ("A100", 0)]:
        payload = create_flight_payload(airline.id, airports, number=number, days_offset=6)
        departure_at = base_departure + timedelta(hours=offset)
        payload["departure_at"] = departure_at.isoformat()
        payload["scheduled_arrival_at"] = (departure_at + timedelta(hours=2)).isoformat()
        payloads.append(payload)

    for payload in payloads:
        client.post("/flights/", json=payload)

    asc = assert_paginated_response(client.get("/flights/?sort=number"))
    asc_numbers = [item["number"] for item in asc["items"]]
    assert asc_numbers.index("A100") < asc_numbers.index("Z200")

    desc = assert_paginated_response(client.get("/flights/?sort=-departure_at"))
    desc_numbers = [item["number"] for item in desc["items"]]
    assert desc_numbers.index("Z200") < desc_numbers.index("A100")


def test_vol_sort_invalide(client):
    resp = client.get("/flights/?sort=bad-field")
    assert_bad_request(resp)
