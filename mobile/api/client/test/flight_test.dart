import 'package:test/test.dart';
import 'package:my_api_client/my_api_client.dart';

// tests for Flight
void main() {
  final instance = FlightBuilder();
  // TODO add properties to the builder and call build()

  group(Flight, () {
    // Airline identifier
    // int airlineId
    test('to test the property `airlineId`', () async {
      // TODO
    });

    // Flight number
    // String number
    test('to test the property `number`', () async {
      // TODO
    });

    // Departure datetime (ISO 8601)
    // DateTime departureAt
    test('to test the property `departureAt`', () async {
      // TODO
    });

    // int departureAirportId
    test('to test the property `departureAirportId`', () async {
      // TODO
    });

    // String departureTerminal
    test('to test the property `departureTerminal`', () async {
      // TODO
    });

    // int arrivalAirportId
    test('to test the property `arrivalAirportId`', () async {
      // TODO
    });

    // String arrivalTerminal
    test('to test the property `arrivalTerminal`', () async {
      // TODO
    });

    // Scheduled arrival datetime (ISO 8601)
    // DateTime scheduledArrivalAt
    test('to test the property `scheduledArrivalAt`', () async {
      // TODO
    });

    // AirportEmbedded departureAirport
    test('to test the property `departureAirport`', () async {
      // TODO
    });

    // AirportEmbedded arrivalAirport
    test('to test the property `arrivalAirport`', () async {
      // TODO
    });

  });
}
