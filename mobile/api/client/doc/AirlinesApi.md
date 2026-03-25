# my_api_client.api.AirlinesApi

## Load the API package
```dart
import 'package:my_api_client/api.dart';
```

All URIs are relative to *http://localhost*

Method | HTTP request | Description
------------- | ------------- | -------------
[**deleteAirlineResource**](AirlinesApi.md#deleteairlineresource) | **DELETE** /airlines/{airline_id} | 
[**getAirlineListResource**](AirlinesApi.md#getairlinelistresource) | **GET** /airlines/ | 
[**getAirlineResource**](AirlinesApi.md#getairlineresource) | **GET** /airlines/{airline_id} | 
[**postAirlineListResource**](AirlinesApi.md#postairlinelistresource) | **POST** /airlines/ | 
[**putAirlineResource**](AirlinesApi.md#putairlineresource) | **PUT** /airlines/{airline_id} | 


# **deleteAirlineResource**
> deleteAirlineResource(airlineId)



### Example
```dart
import 'package:my_api_client/api.dart';

final api = MyApiClient().getAirlinesApi();
final int airlineId = 56; // int | The airline identifier

try {
    api.deleteAirlineResource(airlineId);
} on DioException catch (e) {
    print('Exception when calling AirlinesApi->deleteAirlineResource: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **airlineId** | **int**| The airline identifier | 

### Return type

void (empty response body)

### Authorization

No authorization required

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: Not defined

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **getAirlineListResource**
> PaginatedAirline getAirlineListResource(page, perPage, search, xFields)



### Example
```dart
import 'package:my_api_client/api.dart';

final api = MyApiClient().getAirlinesApi();
final int page = 56; // int | Page number (optional)
final int perPage = 56; // int | Items per page (optional, default: 20 when pagination is enabled)
final String search = search_example; // String | Search by airline name
final String xFields = xFields_example; // String | An optional fields mask

try {
    final response = api.getAirlineListResource(page, perPage, search, xFields);
    print(response);
} on DioException catch (e) {
    print('Exception when calling AirlinesApi->getAirlineListResource: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **page** | **int**| Page number (optional) | [optional] 
 **perPage** | **int**| Items per page (optional, default: 20 when pagination is enabled) | [optional] 
 **search** | **String**| Search by airline name | [optional] 
 **xFields** | **String**| An optional fields mask | [optional] 

### Return type

[**PaginatedAirline**](PaginatedAirline.md)

### Authorization

No authorization required

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **getAirlineResource**
> Airline getAirlineResource(airlineId, xFields)



### Example
```dart
import 'package:my_api_client/api.dart';

final api = MyApiClient().getAirlinesApi();
final int airlineId = 56; // int | The airline identifier
final String xFields = xFields_example; // String | An optional fields mask

try {
    final response = api.getAirlineResource(airlineId, xFields);
    print(response);
} on DioException catch (e) {
    print('Exception when calling AirlinesApi->getAirlineResource: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **airlineId** | **int**| The airline identifier | 
 **xFields** | **String**| An optional fields mask | [optional] 

### Return type

[**Airline**](Airline.md)

### Authorization

No authorization required

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **postAirlineListResource**
> Airline postAirlineListResource(payload, xFields)



### Example
```dart
import 'package:my_api_client/api.dart';

final api = MyApiClient().getAirlinesApi();
final Airline payload = ; // Airline | 
final String xFields = xFields_example; // String | An optional fields mask

try {
    final response = api.postAirlineListResource(payload, xFields);
    print(response);
} on DioException catch (e) {
    print('Exception when calling AirlinesApi->postAirlineListResource: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **payload** | [**Airline**](Airline.md)|  | 
 **xFields** | **String**| An optional fields mask | [optional] 

### Return type

[**Airline**](Airline.md)

### Authorization

No authorization required

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **putAirlineResource**
> Airline putAirlineResource(airlineId, payload, xFields)



### Example
```dart
import 'package:my_api_client/api.dart';

final api = MyApiClient().getAirlinesApi();
final int airlineId = 56; // int | The airline identifier
final Airline payload = ; // Airline | 
final String xFields = xFields_example; // String | An optional fields mask

try {
    final response = api.putAirlineResource(airlineId, payload, xFields);
    print(response);
} on DioException catch (e) {
    print('Exception when calling AirlinesApi->putAirlineResource: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **airlineId** | **int**| The airline identifier | 
 **payload** | [**Airline**](Airline.md)|  | 
 **xFields** | **String**| An optional fields mask | [optional] 

### Return type

[**Airline**](Airline.md)

### Authorization

No authorization required

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

