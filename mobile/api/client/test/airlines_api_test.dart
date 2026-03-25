import 'package:test/test.dart';
import 'package:my_api_client/my_api_client.dart';


/// tests for AirlinesApi
void main() {
  final instance = MyApiClient().getAirlinesApi();

  group(AirlinesApi, () {
    //Future deleteAirlineResource(int airlineId) async
    test('test deleteAirlineResource', () async {
      // TODO
    });

    //Future<PaginatedAirline> getAirlineListResource({ int page, int perPage, String search, String xFields }) async
    test('test getAirlineListResource', () async {
      // TODO
    });

    //Future<Airline> getAirlineResource(int airlineId, { String xFields }) async
    test('test getAirlineResource', () async {
      // TODO
    });

    //Future<Airline> postAirlineListResource(Airline payload, { String xFields }) async
    test('test postAirlineListResource', () async {
      // TODO
    });

    //Future<Airline> putAirlineResource(int airlineId, Airline payload, { String xFields }) async
    test('test putAirlineResource', () async {
      // TODO
    });

  });
}
