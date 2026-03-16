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
> BuiltList<Flight> getFlightListResource(xFields)



### Example
```dart
import 'package:my_api_client/api.dart';

final api = MyApiClient().getFlightsApi();
final String xFields = xFields_example; // String | An optional fields mask

try {
    final response = api.getFlightListResource(xFields);
    print(response);
} on DioException catch (e) {
    print('Exception when calling FlightsApi->getFlightListResource: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **xFields** | **String**| An optional fields mask | [optional] 

### Return type

[**BuiltList&lt;Flight&gt;**](Flight.md)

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
> BuiltList<Itinerary> getFlightSearchResource(departureAirportId, arrivalAirportId, maxStops, xFields)



### Example
```dart
import 'package:my_api_client/api.dart';

final api = MyApiClient().getFlightsApi();
final String departureAirportId = departureAirportId_example; // String | Departure airport ID (required)
final String arrivalAirportId = arrivalAirportId_example; // String | Arrival airport ID (required)
final String maxStops = maxStops_example; // String | Maximum number of stops (default: 3)
final String xFields = xFields_example; // String | An optional fields mask

try {
    final response = api.getFlightSearchResource(departureAirportId, arrivalAirportId, maxStops, xFields);
    print(response);
} on DioException catch (e) {
    print('Exception when calling FlightsApi->getFlightSearchResource: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **departureAirportId** | **String**| Departure airport ID (required) | [optional] 
 **arrivalAirportId** | **String**| Arrival airport ID (required) | [optional] 
 **maxStops** | **String**| Maximum number of stops (default: 3) | [optional] 
 **xFields** | **String**| An optional fields mask | [optional] 

### Return type

[**BuiltList&lt;Itinerary&gt;**](Itinerary.md)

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

