import pytest
from app.seed import seed_database


def test_compagnie_creation(client, flask_app):
    with flask_app.app_context():
        seed_database(reset=True, flights_count=0)
    resp = client.post("/airlines/", json={"name": "NewAir"})
    assert resp.status_code == 201
    assert resp.get_json()["name"] == "NewAir"


def test_compagnie_liste(client, setup_compagnie):
    resp = client.get("/airlines/")
    assert resp.status_code == 200
    assert any(item.get("name") == "MyAir" for item in resp.get_json()["items"])


def test_compagnie_detail(client, setup_compagnie):
    aid = setup_compagnie["id"]
    resp = client.get(f"/airlines/{aid}")
    assert resp.status_code == 200


def test_compagnie_mise_a_jour(client, setup_compagnie):
    aid = setup_compagnie["id"]
    resp = client.put(f"/airlines/{aid}", json={"name": "MyAir_Updated"})
    assert resp.status_code == 200
    assert resp.get_json()["name"] == "MyAir_Updated"


def test_compagnie_suppression(client, setup_compagnie):
    aid = setup_compagnie["id"]
    assert client.delete(f"/airlines/{aid}").status_code == 204
    assert client.get(f"/airlines/{aid}").status_code == 404


def test_compagnie_validation_manquante(client):
    resp = client.post("/airlines/", json={})
    assert resp.status_code == 400

def test_compagnie_recherche(client, setup_compagnie):
    # Search for the specific airline
    resp = client.get("/airlines/?search=MyAir")
    assert resp.status_code == 200
    items = resp.get_json()["items"]
    assert len(items) >= 1
    assert any(item["name"] == "MyAir" for item in items)

    # Search for something that doesn't exist
    resp_no_result = client.get("/airlines/?search=NoExisto")
    assert resp_no_result.status_code == 200
    assert len(resp_no_result.get_json()["items"]) == 0
