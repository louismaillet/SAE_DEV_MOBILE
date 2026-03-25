import 'package:test/test.dart';
import 'package:my_api_client/my_api_client.dart';


/// tests for FlightsApi
void main() {
  final instance = MyApiClient().getFlightsApi();

  group(FlightsApi, () {
    //Future deleteFlightResource(String departureAt, String number, int airlineId) async
    test('test deleteFlightResource', () async {
      // TODO
    });

    //Future<PaginatedFlight> getFlightListResource({ int page, int perPage, String xFields }) async
    test('test getFlightListResource', () async {
      // TODO
    });

    //Future<Flight> getFlightResource(String departureAt, String number, int airlineId, { String xFields }) async
    test('test getFlightResource', () async {
      // TODO
    });

    //Future<BuiltList<Itinerary>> getFlightSearchResource({ String departureAirportId, String arrivalAirportId, String maxStops, String departureDate, String airlineId, String xFields }) async
    test('test getFlightSearchResource', () async {
      // TODO
    });

    //Future<Flight> postFlightListResource(Flight payload, { String xFields }) async
    test('test postFlightListResource', () async {
      // TODO
    });

    //Future<Flight> putFlightResource(String departureAt, String number, int airlineId, Flight payload, { String xFields }) async
    test('test putFlightResource', () async {
      // TODO
    });

  });
}
