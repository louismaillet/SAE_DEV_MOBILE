import pytest
from app.seed import seed_database
from .factories import create_airport_payload, create_flight_payload
from .assertions import (
    assert_created_response,
    assert_paginated_response,
    assert_not_found,
    assert_bad_request,
    assert_conflict,
    assert_no_content,
)


def test_aeroport_creation(client, flask_app):
    with flask_app.app_context():
        seed_database(flights_per_route=0)
    
    payload = create_airport_payload(
        name="Fresh Airport",
        city="FreshCity",
        country="FreshLand",
        longitude=0.0,
        latitude=0.0,
        iata="FRA",
    )
    resp = client.post("/airports/", json=payload)
    
    data = assert_created_response(resp)
    assert data["name"] == "Fresh Airport"


def test_aeroport_liste(client, setup_aeroport):
    aid = setup_aeroport["id"]
    resp = client.get("/airports/")
    
    data = assert_paginated_response(resp)
    assert any(item.get("id") == aid for item in data["items"])


def test_aeroport_detail(client, setup_aeroport):
    aid = setup_aeroport["id"]
    resp = client.get(f"/airports/{aid}")
    
    assert resp.status_code == 200
    assert resp.get_json()["id"] == aid


def test_aeroport_mise_a_jour(client, setup_aeroport):
    aid = setup_aeroport["id"]
    payload = create_airport_payload(
        name=setup_aeroport["name"],
        city=setup_aeroport["city"],
        country=setup_aeroport["country"],
        longitude=setup_aeroport["longitude"],
        latitude=setup_aeroport["latitude"],
        iata=setup_aeroport["iata"]
    )
    payload["city"] = "UpdatedCity"
    
    resp = client.put(f"/airports/{aid}", json=payload)
    data = resp.get_json()
    
    assert resp.status_code == 200
    assert data["city"] == "UpdatedCity"


def test_aeroport_suppression(client, setup_aeroport):
    aid = setup_aeroport["id"]
    
    resp_del = client.delete(f"/airports/{aid}")
    assert_no_content(resp_del)
    
    resp_get = client.get(f"/airports/{aid}")
    assert_not_found(resp_get)


def test_aeroport_validation_manquante(client):
    resp = client.post("/airports/", json={"name": "Incomplete Airport"})
    assert_bad_request(resp)


def test_aeroport_detail_inexistant(client):
    resp = client.get("/airports/99999")
    assert_not_found(resp)


def test_aeroport_update_nom_unique(client, setup_aeroport):
    aid = setup_aeroport["id"]
    
    payload2 = create_airport_payload(
        name="Another",
        city="City2",
        country="Country2",
        iata="ANA",
    )
    resp = client.post("/airports/", json=payload2)
    aid2 = resp.get_json()["id"]
    
    payload_update = create_airport_payload(
        name=setup_aeroport["name"],
        city=setup_aeroport["city"],
        country=setup_aeroport["country"],
        longitude=setup_aeroport["longitude"],
        latitude=setup_aeroport["latitude"],
        iata="ANA"
    )
    
    resp = client.put(f"/airports/{aid2}", json=payload_update)
    assert resp.status_code in [400, 409]


def test_recherche_aeroport_par_nom(client, setup_aeroport):
    resp = client.get(f"/airports/?search={setup_aeroport['name'][:3]}")
    data = assert_paginated_response(resp)
    assert any(item["name"] == setup_aeroport["name"] for item in data["items"])


def test_recherche_aeroport_vide(client):
    resp = client.get("/airports/?search=")
    assert_paginated_response(resp)


def test_aeroport_sort_name(client, flask_app):
    with flask_app.app_context():
        seed_database(flights_per_route=0, seed=51)

    payloads = [
        create_airport_payload(name="Zulu Sort Airport", city="Zurich", country="Switzerland", iata="Z01"),
        create_airport_payload(name="Alpha Sort Airport", city="Amsterdam", country="Netherlands", iata="A02"),
        create_airport_payload(name="Mike Sort Airport", city="Madrid", country="Spain", iata="M03"),
    ]
    for payload in payloads:
        assert_created_response(client.post("/airports/", json=payload))

    asc = assert_paginated_response(client.get("/airports/?sort=name"))
    asc_names = [item["name"] for item in asc["items"]]
    assert asc_names.index("Alpha Sort Airport") < asc_names.index("Mike Sort Airport") < asc_names.index("Zulu Sort Airport")

    desc = assert_paginated_response(client.get("/airports/?sort=-name"))
    desc_names = [item["name"] for item in desc["items"]]
    assert desc_names.index("Zulu Sort Airport") < desc_names.index("Mike Sort Airport") < desc_names.index("Alpha Sort Airport")


def test_aeroport_sort_invalide(client):
    resp = client.get("/airports/?sort=unknown")
    assert_bad_request(resp)


def test_aeroport_vols_tous_les_sens(client, setup_db):
    airline, airports = setup_db

    departure_payload = create_flight_payload(
        airline.id,
        [airports[0], airports[1]],
        number="DEP100",
        days_offset=2,
    )
    arrival_payload = create_flight_payload(
        airline.id,
        [airports[1], airports[0]],
        number="ARR200",
        days_offset=2,
    )

    assert client.post("/flights/", json=departure_payload).status_code == 201
    assert client.post("/flights/", json=arrival_payload).status_code == 201

    resp = client.get(f"/airports/{airports[0].id}/flights?direction=all")
    data = assert_paginated_response(resp)

    numbers = {item["number"] for item in data["items"]}
    assert numbers == {"DEP100", "ARR200"}
    assert data["pagination"] is None


def test_aeroport_vols_sort(client, setup_db):
    airline, airports = setup_db

    payloads = [
        create_flight_payload(
            airline.id,
            [airports[0], airports[1]],
            number="ZFLIGHT",
            days_offset=6,
        ),
        create_flight_payload(
            airline.id,
            [airports[0], airports[1]],
            number="AFLIGHT",
            days_offset=6,
            hours_offset=1,
        ),
    ]

    for payload in payloads:
        client.post("/flights/", json=payload)

    asc = assert_paginated_response(
        client.get(f"/airports/{airports[0].id}/flights?direction=departures&sort=number")
    )
    asc_numbers = [item["number"] for item in asc["items"]]
    assert asc_numbers.index("AFLIGHT") < asc_numbers.index("ZFLIGHT")

    desc = assert_paginated_response(
        client.get(f"/airports/{airports[0].id}/flights?direction=departures&sort=-number")
    )
    desc_numbers = [item["number"] for item in desc["items"]]
    assert desc_numbers.index("ZFLIGHT") < desc_numbers.index("AFLIGHT")


def test_aeroport_vols_sort_invalide(client, setup_db):
    _, airports = setup_db
    resp = client.get(f"/airports/{airports[0].id}/flights?sort=bad-field")
    assert_bad_request(resp)


def test_aeroport_vols_filtre_departures(client, setup_db):
    airline, airports = setup_db

    departure_payload = create_flight_payload(
        airline.id,
        [airports[0], airports[1]],
        number="DEP300",
        days_offset=3,
    )
    arrival_payload = create_flight_payload(
        airline.id,
        [airports[1], airports[0]],
        number="ARR400",
        days_offset=3,
    )

    client.post("/flights/", json=departure_payload)
    client.post("/flights/", json=arrival_payload)

    resp = client.get(f"/airports/{airports[0].id}/flights?direction=departures")
    data = assert_paginated_response(resp)

    assert {item["number"] for item in data["items"]} == {"DEP300"}
    assert all(item["departure_airport_id"] == airports[0].id for item in data["items"])
    assert data["pagination"] is None


def test_aeroport_vols_filtre_arrivals(client, setup_db):
    airline, airports = setup_db

    departure_payload = create_flight_payload(
        airline.id,
        [airports[0], airports[1]],
        number="DEP500",
        days_offset=4,
    )
    arrival_payload = create_flight_payload(
        airline.id,
        [airports[1], airports[0]],
        number="ARR600",
        days_offset=4,
    )

    client.post("/flights/", json=departure_payload)
    client.post("/flights/", json=arrival_payload)

    resp = client.get(f"/airports/{airports[0].id}/flights?direction=arrivals")
    data = assert_paginated_response(resp)

    assert {item["number"] for item in data["items"]} == {"ARR600"}
    assert all(item["arrival_airport_id"] == airports[0].id for item in data["items"])
    assert data["pagination"] is None


def test_aeroport_vols_pagination_enveloppe(client, setup_db):
    airline, airports = setup_db

    created_numbers = {"DEP700", "DEP800", "ARR900"}
    payloads = [
        create_flight_payload(airline.id, [airports[0], airports[1]], number="DEP700", days_offset=5),
        create_flight_payload(airline.id, [airports[0], airports[1]], number="DEP800", days_offset=5, hours_offset=1),
        create_flight_payload(airline.id, [airports[1], airports[0]], number="ARR900", days_offset=5, hours_offset=2),
    ]

    for payload in payloads:
        client.post("/flights/", json=payload)

    resp = client.get(f"/airports/{airports[0].id}/flights?direction=all&page=2&per_page=1")
    data = assert_paginated_response(resp)

    assert len(data["items"]) == 1
    assert data["items"][0]["number"] in created_numbers
    assert data["pagination"] == {
        "page": 2,
        "per_page": 1,
        "total": 3,
        "pages": 3,
    }


def test_aeroport_vols_inexistant(client):
    resp = client.get("/airports/99999/flights")
    assert_not_found(resp)
