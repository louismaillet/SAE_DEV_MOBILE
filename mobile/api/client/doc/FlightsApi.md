# my_api_client.api.FlightsApi

## Load the API package
```dart
import 'package:my_api_client/api.dart';
```

All URIs are relative to *http://localhost*

Method | HTTP request | Description
------------- | ------------- | -------------
[**deleteFlightResource**](FlightsApi.md#deleteflightresource) | **DELETE** /flights/{airline_id}/{number}/{departure_at} | 
[**getFlightListResource**](FlightsApi.md#getflightlistresource) | **GET** /flights/ | 
[**getFlightResource**](FlightsApi.md#getflightresource) | **GET** /flights/{airline_id}/{number}/{departure_at} | 
[**getFlightSearchResource**](FlightsApi.md#getflightsearchresource) | **GET** /flights/search | 
[**postFlightListResource**](FlightsApi.md#postflightlistresource) | **POST** /flights/ | 
[**putFlightResource**](FlightsApi.md#putflightresource) | **PUT** /flights/{airline_id}/{number}/{departure_at} | 


# **deleteFlightResource**
> deleteFlightResource(departureAt, number, airlineId)



### Example
```dart
import 'package:my_api_client/api.dart';

final api = MyApiClient().getFlightsApi();
final String departureAt = departureAt_example; // String | Departure datetime in ISO format
final String number = number_example; // String | Flight number
final int airlineId = 56; // int | Airline identifier

try {
    api.deleteFlightResource(departureAt, number, airlineId);
} on DioException catch (e) {
    print('Exception when calling FlightsApi->deleteFlightResource: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **departureAt** | **String**| Departure datetime in ISO format | 
 **number** | **String**| Flight number | 
 **airlineId** | **int**| Airline identifier | 

### Return type

void (empty response body)

### Authorization

No authorization required

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: Not defined

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **getFlightListResource**
> PaginatedFlight getFlightListResource(page, perPage, xFields)



### Example
```dart
import 'package:my_api_client/api.dart';

final api = MyApiClient().getFlightsApi();
final int page = 56; // int | Page number (optional)
final int perPage = 56; // int | Items per page (optional, default: 20 when pagination is enabled)
final String xFields = xFields_example; // String | An optional fields mask

try {
    final response = api.getFlightListResource(page, perPage, xFields);
    print(response);
} on DioException catch (e) {
    print('Exception when calling FlightsApi->getFlightListResource: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **page** | **int**| Page number (optional) | [optional] 
 **perPage** | **int**| Items per page (optional, default: 20 when pagination is enabled) | [optional] 
 **xFields** | **String**| An optional fields mask | [optional] 

### Return type

[**PaginatedFlight**](PaginatedFlight.md)

### Authorization

No authorization required

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **getFlightResource**
> Flight getFlightResource(departureAt, number, airlineId, xFields)



### Example
```dart
import 'package:my_api_client/api.dart';

final api = MyApiClient().getFlightsApi();
final String departureAt = departureAt_example; // String | Departure datetime in ISO format
final String number = number_example; // String | Flight number
final int airlineId = 56; // int | Airline identifier
final String xFields = xFields_example; // String | An optional fields mask

try {
    final response = api.getFlightResource(departureAt, number, airlineId, xFields);
    print(response);
} on DioException catch (e) {
    print('Exception when calling FlightsApi->getFlightResource: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **departureAt** | **String**| Departure datetime in ISO format | 
 **number** | **String**| Flight number | 
 **airlineId** | **int**| Airline identifier | 
 **xFields** | **String**| An optional fields mask | [optional] 

### Return type

[**Flight**](Flight.md)

### Authorization

No authorization required

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **getFlightSearchResource**
> PaginatedItinerarySearch getFlightSearchResource(page, perPage, departureAirportId, arrivalAirportId, maxStops, departureDate, airlineId, xFields)



### Example
```dart
import 'package:my_api_client/api.dart';

final api = MyApiClient().getFlightsApi();
final int page = 56; // int | Page number (optional)
final int perPage = 56; // int | Items per page (optional, default: 20 when pagination is enabled)
final String departureAirportId = departureAirportId_example; // String | Departure airport ID (required)
final String arrivalAirportId = arrivalAirportId_example; // String | Arrival airport ID (required)
final String maxStops = maxStops_example; // String | Maximum number of stops (default: 3)
final String departureDate = departureDate_example; // String | Departure date for the first flight (ISO 8601, required)
final String airlineId = airlineId_example; // String | Restrict results to a specific airline ID (optional)
final String xFields = xFields_example; // String | An optional fields mask

try {
    final response = api.getFlightSearchResource(page, perPage, departureAirportId, arrivalAirportId, maxStops, departureDate, airlineId, xFields);
    print(response);
} on DioException catch (e) {
    print('Exception when calling FlightsApi->getFlightSearchResource: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **page** | **int**| Page number (optional) | [optional] 
 **perPage** | **int**| Items per page (optional, default: 20 when pagination is enabled) | [optional] 
 **departureAirportId** | **String**| Departure airport ID (required) | [optional] 
 **arrivalAirportId** | **String**| Arrival airport ID (required) | [optional] 
 **maxStops** | **String**| Maximum number of stops (default: 3) | [optional] 
 **departureDate** | **String**| Departure date for the first flight (ISO 8601, required) | [optional] 
 **airlineId** | **String**| Restrict results to a specific airline ID (optional) | [optional] 
 **xFields** | **String**| An optional fields mask | [optional] 

### Return type

[**PaginatedItinerarySearch**](PaginatedItinerarySearch.md)

### Authorization

No authorization required

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **postFlightListResource**
> Flight postFlightListResource(payload, xFields)



### Example
```dart
import 'package:my_api_client/api.dart';

final api = MyApiClient().getFlightsApi();
final Flight payload = ; // Flight | 
final String xFields = xFields_example; // String | An optional fields mask

try {
    final response = api.postFlightListResource(payload, xFields);
    print(response);
} on DioException catch (e) {
    print('Exception when calling FlightsApi->postFlightListResource: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **payload** | [**Flight**](Flight.md)|  | 
 **xFields** | **String**| An optional fields mask | [optional] 

### Return type

[**Flight**](Flight.md)

### Authorization

No authorization required

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **putFlightResource**
> Flight putFlightResource(departureAt, number, airlineId, payload, xFields)



### Example
```dart
import 'package:my_api_client/api.dart';

final api = MyApiClient().getFlightsApi();
final String departureAt = departureAt_example; // String | Departure datetime in ISO format
final String number = number_example; // String | Flight number
final int airlineId = 56; // int | Airline identifier
final Flight payload = ; // Flight | 
final String xFields = xFields_example; // String | An optional fields mask

try {
    final response = api.putFlightResource(departureAt, number, airlineId, payload, xFields);
    print(response);
} on DioException catch (e) {
    print('Exception when calling FlightsApi->putFlightResource: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **departureAt** | **String**| Departure datetime in ISO format | 
 **number** | **String**| Flight number | 
 **airlineId** | **int**| Airline identifier | 
 **payload** | [**Flight**](Flight.md)|  | 
 **xFields** | **String**| An optional fields mask | [optional] 

### Return type

[**Flight**](Flight.md)

### Authorization

No authorization required

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

