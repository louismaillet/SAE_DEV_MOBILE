import pytest
from app.seed import seed_database
from .factories import create_airline_payload
from .assertions import (
    assert_created_response,
    assert_paginated_response,
    assert_not_found,
    assert_bad_request,
    assert_conflict,
    assert_no_content,
)


def test_compagnie_creation(client, flask_app):
    with flask_app.app_context():
        seed_database(flights_per_route=0)
    
    payload = create_airline_payload(name="NewAir", icao="NAI")
    resp = client.post("/airlines/", json=payload)
    
    data = assert_created_response(resp)
    assert data["name"] == "NewAir"
    assert data["icao"] == "NAI"


def test_compagnie_liste(client, setup_compagnie):
    resp = client.get("/airlines/")
    data = assert_paginated_response(resp)
    assert any(item.get("name") == "MyAir" for item in data["items"])


def test_compagnie_detail(client, setup_compagnie):
    aid = setup_compagnie["id"]
    resp = client.get(f"/airlines/{aid}")
    
    data = resp.get_json()
    assert resp.status_code == 200
    assert data["id"] == aid


def test_compagnie_mise_a_jour(client, setup_compagnie):
    aid = setup_compagnie["id"]
    payload = create_airline_payload(name="MyAir_Updated", icao="MUA")
    
    resp = client.put(f"/airlines/{aid}", json=payload)
    data = resp.get_json()
    
    assert resp.status_code == 200
    assert data["name"] == "MyAir_Updated"


def test_compagnie_suppression(client, setup_compagnie):
    aid = setup_compagnie["id"]
    
    resp_del = client.delete(f"/airlines/{aid}")
    assert_no_content(resp_del)
    
    resp_get = client.get(f"/airlines/{aid}")
    assert_not_found(resp_get)


def test_compagnie_validation_manquante(client):
    resp = client.post("/airlines/", json={})
    assert_bad_request(resp)


def test_compagnie_detail_inexistant(client):
    resp = client.get("/airlines/99999")
    assert_not_found(resp)


def test_compagnie_update_icao_unique(client, setup_compagnie):
    aid = setup_compagnie["id"]
    
    resp2 = client.post("/airlines/", json=create_airline_payload("Another", "AAA"))
    aid2 = resp2.get_json()["id"]
    
    resp = client.put(f"/airlines/{aid2}", json={
        "name": "Another",
        "icao": setup_compagnie["icao"]
    })
    assert resp.status_code in [400, 409]


def test_recherche_compagnie_par_nom(client, setup_compagnie):
    resp = client.get(f"/airlines/?search={setup_compagnie['name'][:2]}")
    data = assert_paginated_response(resp)
    assert any(item["name"] == setup_compagnie["name"] for item in data["items"])


def test_recherche_compagnie_par_icao(client, setup_compagnie):
    resp = client.get(f"/airlines/?search={setup_compagnie['icao']}")
    data = assert_paginated_response(resp)
    assert any(item["icao"] == setup_compagnie["icao"] for item in data["items"])


def test_compagnie_sort_name(client, flask_app):
    with flask_app.app_context():
        seed_database(flights_per_route=0, seed=50)

    payloads = [
        create_airline_payload(name="Zulu Sort Airline", icao="Z01"),
        create_airline_payload(name="Alpha Sort Airline", icao="A02"),
        create_airline_payload(name="Mike Sort Airline", icao="M03"),
    ]
    for payload in payloads:
        assert_created_response(client.post("/airlines/", json=payload))

    asc = assert_paginated_response(client.get("/airlines/?sort=name"))
    asc_names = [item["name"] for item in asc["items"]]
    assert asc_names.index("Alpha Sort Airline") < asc_names.index("Mike Sort Airline") < asc_names.index("Zulu Sort Airline")

    desc = assert_paginated_response(client.get("/airlines/?sort=-name"))
    desc_names = [item["name"] for item in desc["items"]]
    assert desc_names.index("Zulu Sort Airline") < desc_names.index("Mike Sort Airline") < desc_names.index("Alpha Sort Airline")


def test_compagnie_sort_invalide(client):
    resp = client.get("/airlines/?sort=bad-field")
    assert_bad_request(resp)
