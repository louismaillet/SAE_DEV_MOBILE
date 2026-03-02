## Flights CRUD API

This API replaces the old todo example with a flight scheduling domain built with
Flask-RESTX and SQLAlchemy.

### Domain

- An airline has many flights.
- A flight is uniquely identified by `(airline_id, number, departure_at)`.
- Airport names are unique.
- Each flight stores departure/arrival airports, terminals, and scheduled arrival.

### Run

```bash
python app/main.py
```

Swagger UI is available at `/` when the app is running.

### Endpoints

- `GET/POST /airlines/`
- `GET/PUT/DELETE /airlines/<airline_id>`
- `GET/POST /airports/`
- `GET/PUT/DELETE /airports/<airport_id>`
- `GET/POST /flights/`
- `GET/PUT/DELETE /flights/<airline_id>/<number>/<departure_at>`

`departure_at` and `scheduled_arrival_at` must be ISO 8601 datetime strings.
