import pytest
from datetime import datetime, timedelta, timezone


def test_vol_creation(client, setup_db):
    airline, airports = setup_db
    departure_dt = (datetime.now(timezone.utc) + timedelta(days=1)).replace(microsecond=0)
    
    payload = {
        "airline_id": airline.id,
        "number": "NEW100",
        "departure_at": departure_dt.isoformat(),
        "departure_airport_id": airports[0].id,
        "departure_terminal": "A1",
        "arrival_airport_id": airports[1].id,
        "arrival_terminal": "B2",
        "scheduled_arrival_at": (departure_dt + timedelta(hours=2)).isoformat(),
    }

    resp = client.post("/flights/", json=payload)
    assert resp.status_code == 201
    created = resp.get_json()
    assert created["airline_id"] == airline.id
    assert created["number"] == "NEW100"


def test_vol_lecture_detail(client, setup_vol):
    f = setup_vol
    detail_url = f"/flights/{f['airline_id']}/{f['number']}/{f['departure_at']}"
    
    resp = client.get(detail_url)
    assert resp.status_code == 200
    data = resp.get_json()
    assert data["airline_id"] == f["airline_id"]
    assert data["number"] == f["number"]


def test_vol_mise_a_jour(client, setup_vol):
    f = setup_vol
    detail_url = f"/flights/{f['airline_id']}/{f['number']}/{f['departure_at']}"
    
    updated_payload = f.copy()
    updated_payload["departure_terminal"] = "A9"
    
    resp = client.put(detail_url, json=updated_payload)
    assert resp.status_code == 200
    updated = resp.get_json()
    assert updated["departure_terminal"] == "A9"


def test_vol_suppression(client, setup_vol):
    f = setup_vol
    detail_url = f"/flights/{f['airline_id']}/{f['number']}/{f['departure_at']}"
    
    resp_del = client.delete(detail_url)
    assert resp_del.status_code == 204
    
    resp_not = client.get(detail_url)
    assert resp_not.status_code == 404


def test_vol_creation_dates_invalide(client, setup_db):
    airline, airports = setup_db
    dep = datetime.now(timezone.utc).replace(microsecond=0)
    
    payload = {
        "airline_id": airline.id,
        "number": "BAD1",
        "departure_at": dep.isoformat(),
        "departure_airport_id": airports[0].id,
        "departure_terminal": "X",
        "arrival_airport_id": airports[1].id,
        "arrival_terminal": "Y",
        "scheduled_arrival_at": dep.isoformat(), # Arrivée en même temps que le départ
    }

    resp = client.post("/flights/", json=payload)
    assert resp.status_code == 400
    assert "after" in resp.get_json().get("message", "")


def test_vol_champ_requis_manquant(client, setup_db):
    airline, airports = setup_db
    payload = {
        "airline_id": airline.id,
        # Numéro de vol manquant pour tester l'erreur 
        "departure_at": (datetime.now(timezone.utc) + timedelta(days=1)).isoformat(),
        "departure_airport_id": airports[0].id,
        "arrival_airport_id": airports[1].id,
        "scheduled_arrival_at": (datetime.now(timezone.utc) + timedelta(days=1, hours=2)).isoformat(),
    }

    resp = client.post("/flights/", json=payload)
    assert resp.status_code == 400


def test_vol_format_datetime_malforme(client, setup_db):
    airline, airports = setup_db
    payload = {
        "airline_id": airline.id,
        "number": "BADFMT",
        "departure_at": "noDate",
        "departure_airport_id": airports[0].id,
        "departure_terminal": "A1", 
        "arrival_airport_id": airports[1].id,
        "arrival_terminal": "B2", 
        "scheduled_arrival_at": "alsoNoDate",
    }

    resp = client.post("/flights/", json=payload)
    assert resp.status_code == 400
    assert "ISO" in str(resp.get_json())


def test_vol_conflit_duplicate(client, setup_vol):
    resp = client.post("/flights/", json=setup_vol)
    assert resp.status_code == 409
    message = resp.get_json().get("message", "").lower()
    assert "integrity" in message
