# my_api_client.api.AirportsApi

## Load the API package
```dart
import 'package:my_api_client/api.dart';
```

All URIs are relative to *http://localhost*

Method | HTTP request | Description
------------- | ------------- | -------------
[**deleteAirportResource**](AirportsApi.md#deleteairportresource) | **DELETE** /airports/{airport_id} | 
[**getAirportListResource**](AirportsApi.md#getairportlistresource) | **GET** /airports/ | 
[**getAirportResource**](AirportsApi.md#getairportresource) | **GET** /airports/{airport_id} | 
[**postAirportListResource**](AirportsApi.md#postairportlistresource) | **POST** /airports/ | 
[**putAirportResource**](AirportsApi.md#putairportresource) | **PUT** /airports/{airport_id} | 


# **deleteAirportResource**
> deleteAirportResource(airportId)



### Example
```dart
import 'package:my_api_client/api.dart';

final api = MyApiClient().getAirportsApi();
final int airportId = 56; // int | The airport identifier

try {
    api.deleteAirportResource(airportId);
} on DioException catch (e) {
    print('Exception when calling AirportsApi->deleteAirportResource: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **airportId** | **int**| The airport identifier | 

### Return type

void (empty response body)

### Authorization

No authorization required

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: Not defined

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **getAirportListResource**
> PaginatedAirport getAirportListResource(page, perPage, search, xFields)



### Example
```dart
import 'package:my_api_client/api.dart';

final api = MyApiClient().getAirportsApi();
final int page = 56; // int | Page number (optional)
final int perPage = 56; // int | Items per page (optional, default: 20 when pagination is enabled)
final String search = search_example; // String | Search by airport name, city, or country
final String xFields = xFields_example; // String | An optional fields mask

try {
    final response = api.getAirportListResource(page, perPage, search, xFields);
    print(response);
} on DioException catch (e) {
    print('Exception when calling AirportsApi->getAirportListResource: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **page** | **int**| Page number (optional) | [optional] 
 **perPage** | **int**| Items per page (optional, default: 20 when pagination is enabled) | [optional] 
 **search** | **String**| Search by airport name, city, or country | [optional] 
 **xFields** | **String**| An optional fields mask | [optional] 

### Return type

[**PaginatedAirport**](PaginatedAirport.md)

### Authorization

No authorization required

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **getAirportResource**
> Airport getAirportResource(airportId, xFields)



### Example
```dart
import 'package:my_api_client/api.dart';

final api = MyApiClient().getAirportsApi();
final int airportId = 56; // int | The airport identifier
final String xFields = xFields_example; // String | An optional fields mask

try {
    final response = api.getAirportResource(airportId, xFields);
    print(response);
} on DioException catch (e) {
    print('Exception when calling AirportsApi->getAirportResource: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **airportId** | **int**| The airport identifier | 
 **xFields** | **String**| An optional fields mask | [optional] 

### Return type

[**Airport**](Airport.md)

### Authorization

No authorization required

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **postAirportListResource**
> Airport postAirportListResource(payload, xFields)



### Example
```dart
import 'package:my_api_client/api.dart';

final api = MyApiClient().getAirportsApi();
final Airport payload = ; // Airport | 
final String xFields = xFields_example; // String | An optional fields mask

try {
    final response = api.postAirportListResource(payload, xFields);
    print(response);
} on DioException catch (e) {
    print('Exception when calling AirportsApi->postAirportListResource: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **payload** | [**Airport**](Airport.md)|  | 
 **xFields** | **String**| An optional fields mask | [optional] 

### Return type

[**Airport**](Airport.md)

### Authorization

No authorization required

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **putAirportResource**
> Airport putAirportResource(airportId, payload, xFields)



### Example
```dart
import 'package:my_api_client/api.dart';

final api = MyApiClient().getAirportsApi();
final int airportId = 56; // int | The airport identifier
final Airport payload = ; // Airport | 
final String xFields = xFields_example; // String | An optional fields mask

try {
    final response = api.putAirportResource(airportId, payload, xFields);
    print(response);
} on DioException catch (e) {
    print('Exception when calling AirportsApi->putAirportResource: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **airportId** | **int**| The airport identifier | 
 **payload** | [**Airport**](Airport.md)|  | 
 **xFields** | **String**| An optional fields mask | [optional] 

### Return type

[**Airport**](Airport.md)

### Authorization

No authorization required

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

