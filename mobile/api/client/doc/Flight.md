# my_api_client.model.Flight

## Load the model package
```dart
import 'package:my_api_client/api.dart';
```

## Properties
Name | Type | Description | Notes
------------ | ------------- | ------------- | -------------
**airlineId** | **int** | Airline identifier | 
**number** | **String** | Flight number | 
**departureAt** | [**DateTime**](DateTime.md) | Departure datetime (ISO 8601) | 
**departureAirportId** | **int** |  | 
**departureTerminal** | **String** |  | 
**arrivalAirportId** | **int** |  | 
**arrivalTerminal** | **String** |  | 
**scheduledArrivalAt** | [**DateTime**](DateTime.md) | Scheduled arrival datetime (ISO 8601) | 
**departureAirport** | [**AirportEmbedded**](AirportEmbedded.md) |  | [optional] 
**arrivalAirport** | [**AirportEmbedded**](AirportEmbedded.md) |  | [optional] 

[[Back to Model list]](../README.md#documentation-for-models) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to README]](../README.md)


