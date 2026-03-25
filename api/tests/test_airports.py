import pytest
from app.seed import seed_database


def test_aeroport_creation(client, flask_app):
    with flask_app.app_context():
        seed_database(reset=True, flights_count=0)
    payload = {
        "name": "Fresh Airport",
        "city": "FreshCity",
        "country": "FreshLand",
        "coordinate_x": 0.0,
        "coordinate_y": 0.0,
    }
    resp = client.post("/airports/", json=payload)
    assert resp.status_code == 201
    assert resp.get_json()["name"] == "Fresh Airport"


def test_aeroport_liste(client, setup_aeroport):
    aid = setup_aeroport["id"]
    resp = client.get("/airports/")
    assert resp.status_code == 200
    assert any(item.get("id") == aid for item in resp.get_json()["items"])


def test_aeroport_detail(client, setup_aeroport):
    aid = setup_aeroport["id"]
    resp = client.get(f"/airports/{aid}")
    assert resp.status_code == 200


def test_aeroport_mise_a_jour(client, setup_aeroport):
    aid = setup_aeroport["id"]
    payload = setup_aeroport.copy()
    payload["city"] = "UpdatedCity"
    
    resp = client.put(f"/airports/{aid}", json=payload)
    assert resp.status_code == 200
    assert resp.get_json()["city"] == "UpdatedCity"


def test_aeroport_suppression(client, setup_aeroport):
    aid = setup_aeroport["id"]
    assert client.delete(f"/airports/{aid}").status_code == 204
    assert client.get(f"/airports/{aid}").status_code == 404


def test_aeroport_validation_manquante(client):
    resp = client.post("/airports/", json={"name": "Incomplete Airport"})
    assert resp.status_code == 400
