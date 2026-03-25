import 'package:test/test.dart';
import 'package:my_api_client/my_api_client.dart';


/// tests for AirportsApi
void main() {
  final instance = MyApiClient().getAirportsApi();

  group(AirportsApi, () {
    //Future deleteAirportResource(int airportId) async
    test('test deleteAirportResource', () async {
      // TODO
    });

    //Future<PaginatedAirport> getAirportListResource({ int page, int perPage, String search, String xFields }) async
    test('test getAirportListResource', () async {
      // TODO
    });

    //Future<Airport> getAirportResource(int airportId, { String xFields }) async
    test('test getAirportResource', () async {
      // TODO
    });

    //Future<Airport> postAirportListResource(Airport payload, { String xFields }) async
    test('test postAirportListResource', () async {
      // TODO
    });

    //Future<Airport> putAirportResource(int airportId, Airport payload, { String xFields }) async
    test('test putAirportResource', () async {
      // TODO
    });

  });
}
