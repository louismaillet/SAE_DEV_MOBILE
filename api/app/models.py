from __future__ import annotations

from datetime import datetime

from sqlalchemy import DateTime, Float, ForeignKey, Integer, String, null
from sqlalchemy.orm import DeclarativeBase, Mapped, mapped_column, relationship


class Base(DeclarativeBase):
    pass


class AirlineModel(Base):
    __tablename__ = "airline"

    id: Mapped[int] = mapped_column(Integer, primary_key=True)
    name: Mapped[str] = mapped_column(String(120), nullable=False, unique=True)
    icao: Mapped[str] = mapped_column(String(3), nullable=False, unique=True)

    flights: Mapped[list[FlightModel]] = relationship(
        back_populates="airline",
        cascade="all, delete-orphan",
    )


class AirportModel(Base):
    __tablename__ = "airport"

    id: Mapped[int] = mapped_column(Integer, primary_key=True)
    name: Mapped[str] = mapped_column(String(180), nullable=False, unique=True)
    city: Mapped[str] = mapped_column(String(120), nullable=False)
    country: Mapped[str] = mapped_column(String(120), nullable=False)
    longitude: Mapped[float | None]
    latitude: Mapped[float | None]
    iata: Mapped[str] = mapped_column(String(3), nullable=False)

    departing_flights: Mapped[list[FlightModel]] = relationship(
        foreign_keys="FlightModel.departure_airport_id",
        back_populates="departure_airport",
    )
    arriving_flights: Mapped[list[FlightModel]] = relationship(
        foreign_keys="FlightModel.arrival_airport_id",
        back_populates="arrival_airport",
    )


class FlightModel(Base):
    __tablename__ = "flight"

    airline_id: Mapped[int] = mapped_column(
        ForeignKey("airline.id", ondelete="CASCADE"),
        primary_key=True,
    )
    number: Mapped[str] = mapped_column(String(20), primary_key=True)
    departure_at: Mapped[datetime] = mapped_column(DateTime, primary_key=True)

    departure_airport_id: Mapped[int] = mapped_column(
        ForeignKey("airport.id"),
        nullable=False,
    )
    departure_terminal: Mapped[str] = mapped_column(String(20), nullable=False)

    arrival_airport_id: Mapped[int] = mapped_column(
        ForeignKey("airport.id"),
        nullable=False,
    )
    arrival_terminal: Mapped[str] = mapped_column(String(20), nullable=False)
    scheduled_arrival_at: Mapped[datetime] = mapped_column(DateTime, nullable=False)

    airline: Mapped[AirlineModel] = relationship(back_populates="flights")
    departure_airport: Mapped[AirportModel] = relationship(
        foreign_keys=[departure_airport_id],
        back_populates="departing_flights",
    )
    arrival_airport: Mapped[AirportModel] = relationship(
        foreign_keys=[arrival_airport_id],
        back_populates="arriving_flights",
    )
