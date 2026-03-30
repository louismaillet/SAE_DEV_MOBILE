//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

import 'dart:async';

import 'package:built_value/json_object.dart';
import 'package:built_value/serializer.dart';
import 'package:dio/dio.dart';

import 'package:my_api_client/src/api_util.dart';
import 'package:my_api_client/src/model/flight.dart';
import 'package:my_api_client/src/model/paginated_flight.dart';
import 'package:my_api_client/src/model/paginated_itinerary_search.dart';

class FlightsApi {

  final Dio _dio;

  final Serializers _serializers;

  const FlightsApi(this._dio, this._serializers);

  /// deleteFlightResource
  /// 
  ///
  /// Parameters:
  /// * [departureAt] - Departure datetime in ISO format
  /// * [number] - Flight number
  /// * [airlineId] - Airline identifier
  /// * [cancelToken] - A [CancelToken] that can be used to cancel the operation
  /// * [headers] - Can be used to add additional headers to the request
  /// * [extras] - Can be used to add flags to the request
  /// * [validateStatus] - A [ValidateStatus] callback that can be used to determine request success based on the HTTP status of the response
  /// * [onSendProgress] - A [ProgressCallback] that can be used to get the send progress
  /// * [onReceiveProgress] - A [ProgressCallback] that can be used to get the receive progress
  ///
  /// Returns a [Future]
  /// Throws [DioException] if API call or serialization fails
  Future<Response<void>> deleteFlightResource({ 
    required String departureAt,
    required String number,
    required int airlineId,
    CancelToken? cancelToken,
    Map<String, dynamic>? headers,
    Map<String, dynamic>? extra,
    ValidateStatus? validateStatus,
    ProgressCallback? onSendProgress,
    ProgressCallback? onReceiveProgress,
  }) async {
    final _path = r'/flights/{airline_id}/{number}/{departure_at}'.replaceAll('{' r'departure_at' '}', encodeQueryParameter(_serializers, departureAt, const FullType(String)).toString()).replaceAll('{' r'number' '}', encodeQueryParameter(_serializers, number, const FullType(String)).toString()).replaceAll('{' r'airline_id' '}', encodeQueryParameter(_serializers, airlineId, const FullType(int)).toString());
    final _options = Options(
      method: r'DELETE',
      headers: <String, dynamic>{
        ...?headers,
      },
      extra: <String, dynamic>{
        'secure': <Map<String, String>>[],
        ...?extra,
      },
      validateStatus: validateStatus,
    );

    final _response = await _dio.request<Object>(
      _path,
      options: _options,
      cancelToken: cancelToken,
      onSendProgress: onSendProgress,
      onReceiveProgress: onReceiveProgress,
    );

    return _response;
  }

  /// getFlightListResource
  /// 
  ///
  /// Parameters:
  /// * [page] - Page number (optional)
  /// * [perPage] - Items per page (optional, default: 20 when pagination is enabled)
  /// * [xFields] - An optional fields mask
  /// * [cancelToken] - A [CancelToken] that can be used to cancel the operation
  /// * [headers] - Can be used to add additional headers to the request
  /// * [extras] - Can be used to add flags to the request
  /// * [validateStatus] - A [ValidateStatus] callback that can be used to determine request success based on the HTTP status of the response
  /// * [onSendProgress] - A [ProgressCallback] that can be used to get the send progress
  /// * [onReceiveProgress] - A [ProgressCallback] that can be used to get the receive progress
  ///
  /// Returns a [Future] containing a [Response] with a [PaginatedFlight] as data
  /// Throws [DioException] if API call or serialization fails
  Future<Response<PaginatedFlight>> getFlightListResource({ 
    int? page,
    int? perPage,
    String? xFields,
    CancelToken? cancelToken,
    Map<String, dynamic>? headers,
    Map<String, dynamic>? extra,
    ValidateStatus? validateStatus,
    ProgressCallback? onSendProgress,
    ProgressCallback? onReceiveProgress,
  }) async {
    final _path = r'/flights/';
    final _options = Options(
      method: r'GET',
      headers: <String, dynamic>{
        if (xFields != null) r'X-Fields': xFields,
        ...?headers,
      },
      extra: <String, dynamic>{
        'secure': <Map<String, String>>[],
        ...?extra,
      },
      validateStatus: validateStatus,
    );

    final _queryParameters = <String, dynamic>{
      if (page != null) r'page': encodeQueryParameter(_serializers, page, const FullType(int)),
      if (perPage != null) r'per_page': encodeQueryParameter(_serializers, perPage, const FullType(int)),
    };

    final _response = await _dio.request<Object>(
      _path,
      options: _options,
      queryParameters: _queryParameters,
      cancelToken: cancelToken,
      onSendProgress: onSendProgress,
      onReceiveProgress: onReceiveProgress,
    );

    PaginatedFlight? _responseData;

    try {
      final rawResponse = _response.data;
      _responseData = rawResponse == null ? null : _serializers.deserialize(
        rawResponse,
        specifiedType: const FullType(PaginatedFlight),
      ) as PaginatedFlight;

    } catch (error, stackTrace) {
      throw DioException(
        requestOptions: _response.requestOptions,
        response: _response,
        type: DioExceptionType.unknown,
        error: error,
        stackTrace: stackTrace,
      );
    }

    return Response<PaginatedFlight>(
      data: _responseData,
      headers: _response.headers,
      isRedirect: _response.isRedirect,
      requestOptions: _response.requestOptions,
      redirects: _response.redirects,
      statusCode: _response.statusCode,
      statusMessage: _response.statusMessage,
      extra: _response.extra,
    );
  }

  /// getFlightResource
  /// 
  ///
  /// Parameters:
  /// * [departureAt] - Departure datetime in ISO format
  /// * [number] - Flight number
  /// * [airlineId] - Airline identifier
  /// * [xFields] - An optional fields mask
  /// * [cancelToken] - A [CancelToken] that can be used to cancel the operation
  /// * [headers] - Can be used to add additional headers to the request
  /// * [extras] - Can be used to add flags to the request
  /// * [validateStatus] - A [ValidateStatus] callback that can be used to determine request success based on the HTTP status of the response
  /// * [onSendProgress] - A [ProgressCallback] that can be used to get the send progress
  /// * [onReceiveProgress] - A [ProgressCallback] that can be used to get the receive progress
  ///
  /// Returns a [Future] containing a [Response] with a [Flight] as data
  /// Throws [DioException] if API call or serialization fails
  Future<Response<Flight>> getFlightResource({ 
    required String departureAt,
    required String number,
    required int airlineId,
    String? xFields,
    CancelToken? cancelToken,
    Map<String, dynamic>? headers,
    Map<String, dynamic>? extra,
    ValidateStatus? validateStatus,
    ProgressCallback? onSendProgress,
    ProgressCallback? onReceiveProgress,
  }) async {
    final _path = r'/flights/{airline_id}/{number}/{departure_at}'.replaceAll('{' r'departure_at' '}', encodeQueryParameter(_serializers, departureAt, const FullType(String)).toString()).replaceAll('{' r'number' '}', encodeQueryParameter(_serializers, number, const FullType(String)).toString()).replaceAll('{' r'airline_id' '}', encodeQueryParameter(_serializers, airlineId, const FullType(int)).toString());
    final _options = Options(
      method: r'GET',
      headers: <String, dynamic>{
        if (xFields != null) r'X-Fields': xFields,
        ...?headers,
      },
      extra: <String, dynamic>{
        'secure': <Map<String, String>>[],
        ...?extra,
      },
      validateStatus: validateStatus,
    );

    final _response = await _dio.request<Object>(
      _path,
      options: _options,
      cancelToken: cancelToken,
      onSendProgress: onSendProgress,
      onReceiveProgress: onReceiveProgress,
    );

    Flight? _responseData;

    try {
      final rawResponse = _response.data;
      _responseData = rawResponse == null ? null : _serializers.deserialize(
        rawResponse,
        specifiedType: const FullType(Flight),
      ) as Flight;

    } catch (error, stackTrace) {
      throw DioException(
        requestOptions: _response.requestOptions,
        response: _response,
        type: DioExceptionType.unknown,
        error: error,
        stackTrace: stackTrace,
      );
    }

    return Response<Flight>(
      data: _responseData,
      headers: _response.headers,
      isRedirect: _response.isRedirect,
      requestOptions: _response.requestOptions,
      redirects: _response.redirects,
      statusCode: _response.statusCode,
      statusMessage: _response.statusMessage,
      extra: _response.extra,
    );
  }

  /// getFlightSearchResource
  /// 
  ///
  /// Parameters:
  /// * [page] - Page number (optional)
  /// * [perPage] - Items per page (optional, default: 20 when pagination is enabled)
  /// * [departureAirportId] - Departure airport ID (required)
  /// * [arrivalAirportId] - Arrival airport ID (required)
  /// * [maxStops] - Maximum number of stops (default: 3)
  /// * [departureDate] - Departure date for the first flight (ISO 8601, required)
  /// * [airlineId] - Restrict results to a specific airline ID (optional)
  /// * [xFields] - An optional fields mask
  /// * [cancelToken] - A [CancelToken] that can be used to cancel the operation
  /// * [headers] - Can be used to add additional headers to the request
  /// * [extras] - Can be used to add flags to the request
  /// * [validateStatus] - A [ValidateStatus] callback that can be used to determine request success based on the HTTP status of the response
  /// * [onSendProgress] - A [ProgressCallback] that can be used to get the send progress
  /// * [onReceiveProgress] - A [ProgressCallback] that can be used to get the receive progress
  ///
  /// Returns a [Future] containing a [Response] with a [PaginatedItinerarySearch] as data
  /// Throws [DioException] if API call or serialization fails
  Future<Response<PaginatedItinerarySearch>> getFlightSearchResource({ 
    int? page,
    int? perPage,
    String? departureAirportId,
    String? arrivalAirportId,
    String? maxStops,
    String? departureDate,
    String? airlineId,
    String? xFields,
    CancelToken? cancelToken,
    Map<String, dynamic>? headers,
    Map<String, dynamic>? extra,
    ValidateStatus? validateStatus,
    ProgressCallback? onSendProgress,
    ProgressCallback? onReceiveProgress,
  }) async {
    final _path = r'/flights/search';
    final _options = Options(
      method: r'GET',
      headers: <String, dynamic>{
        if (xFields != null) r'X-Fields': xFields,
        ...?headers,
      },
      extra: <String, dynamic>{
        'secure': <Map<String, String>>[],
        ...?extra,
      },
      validateStatus: validateStatus,
    );

    final _queryParameters = <String, dynamic>{
      if (page != null) r'page': encodeQueryParameter(_serializers, page, const FullType(int)),
      if (perPage != null) r'per_page': encodeQueryParameter(_serializers, perPage, const FullType(int)),
      if (departureAirportId != null) r'departure_airport_id': encodeQueryParameter(_serializers, departureAirportId, const FullType(String)),
      if (arrivalAirportId != null) r'arrival_airport_id': encodeQueryParameter(_serializers, arrivalAirportId, const FullType(String)),
      if (maxStops != null) r'max_stops': encodeQueryParameter(_serializers, maxStops, const FullType(String)),
      if (departureDate != null) r'departure_date': encodeQueryParameter(_serializers, departureDate, const FullType(String)),
      if (airlineId != null) r'airline_id': encodeQueryParameter(_serializers, airlineId, const FullType(String)),
    };

    final _response = await _dio.request<Object>(
      _path,
      options: _options,
      queryParameters: _queryParameters,
      cancelToken: cancelToken,
      onSendProgress: onSendProgress,
      onReceiveProgress: onReceiveProgress,
    );

    PaginatedItinerarySearch? _responseData;

    try {
      final rawResponse = _response.data;
      _responseData = rawResponse == null ? null : _serializers.deserialize(
        rawResponse,
        specifiedType: const FullType(PaginatedItinerarySearch),
      ) as PaginatedItinerarySearch;

    } catch (error, stackTrace) {
      throw DioException(
        requestOptions: _response.requestOptions,
        response: _response,
        type: DioExceptionType.unknown,
        error: error,
        stackTrace: stackTrace,
      );
    }

    return Response<PaginatedItinerarySearch>(
      data: _responseData,
      headers: _response.headers,
      isRedirect: _response.isRedirect,
      requestOptions: _response.requestOptions,
      redirects: _response.redirects,
      statusCode: _response.statusCode,
      statusMessage: _response.statusMessage,
      extra: _response.extra,
    );
  }

  /// postFlightListResource
  /// 
  ///
  /// Parameters:
  /// * [payload] 
  /// * [xFields] - An optional fields mask
  /// * [cancelToken] - A [CancelToken] that can be used to cancel the operation
  /// * [headers] - Can be used to add additional headers to the request
  /// * [extras] - Can be used to add flags to the request
  /// * [validateStatus] - A [ValidateStatus] callback that can be used to determine request success based on the HTTP status of the response
  /// * [onSendProgress] - A [ProgressCallback] that can be used to get the send progress
  /// * [onReceiveProgress] - A [ProgressCallback] that can be used to get the receive progress
  ///
  /// Returns a [Future] containing a [Response] with a [Flight] as data
  /// Throws [DioException] if API call or serialization fails
  Future<Response<Flight>> postFlightListResource({ 
    required Flight payload,
    String? xFields,
    CancelToken? cancelToken,
    Map<String, dynamic>? headers,
    Map<String, dynamic>? extra,
    ValidateStatus? validateStatus,
    ProgressCallback? onSendProgress,
    ProgressCallback? onReceiveProgress,
  }) async {
    final _path = r'/flights/';
    final _options = Options(
      method: r'POST',
      headers: <String, dynamic>{
        if (xFields != null) r'X-Fields': xFields,
        ...?headers,
      },
      extra: <String, dynamic>{
        'secure': <Map<String, String>>[],
        ...?extra,
      },
      contentType: 'application/json',
      validateStatus: validateStatus,
    );

    dynamic _bodyData;

    try {
      const _type = FullType(Flight);
      _bodyData = _serializers.serialize(payload, specifiedType: _type);

    } catch(error, stackTrace) {
      throw DioException(
         requestOptions: _options.compose(
          _dio.options,
          _path,
        ),
        type: DioExceptionType.unknown,
        error: error,
        stackTrace: stackTrace,
      );
    }

    final _response = await _dio.request<Object>(
      _path,
      data: _bodyData,
      options: _options,
      cancelToken: cancelToken,
      onSendProgress: onSendProgress,
      onReceiveProgress: onReceiveProgress,
    );

    Flight? _responseData;

    try {
      final rawResponse = _response.data;
      _responseData = rawResponse == null ? null : _serializers.deserialize(
        rawResponse,
        specifiedType: const FullType(Flight),
      ) as Flight;

    } catch (error, stackTrace) {
      throw DioException(
        requestOptions: _response.requestOptions,
        response: _response,
        type: DioExceptionType.unknown,
        error: error,
        stackTrace: stackTrace,
      );
    }

    return Response<Flight>(
      data: _responseData,
      headers: _response.headers,
      isRedirect: _response.isRedirect,
      requestOptions: _response.requestOptions,
      redirects: _response.redirects,
      statusCode: _response.statusCode,
      statusMessage: _response.statusMessage,
      extra: _response.extra,
    );
  }

  /// putFlightResource
  /// 
  ///
  /// Parameters:
  /// * [departureAt] - Departure datetime in ISO format
  /// * [number] - Flight number
  /// * [airlineId] - Airline identifier
  /// * [payload] 
  /// * [xFields] - An optional fields mask
  /// * [cancelToken] - A [CancelToken] that can be used to cancel the operation
  /// * [headers] - Can be used to add additional headers to the request
  /// * [extras] - Can be used to add flags to the request
  /// * [validateStatus] - A [ValidateStatus] callback that can be used to determine request success based on the HTTP status of the response
  /// * [onSendProgress] - A [ProgressCallback] that can be used to get the send progress
  /// * [onReceiveProgress] - A [ProgressCallback] that can be used to get the receive progress
  ///
  /// Returns a [Future] containing a [Response] with a [Flight] as data
  /// Throws [DioException] if API call or serialization fails
  Future<Response<Flight>> putFlightResource({ 
    required String departureAt,
    required String number,
    required int airlineId,
    required Flight payload,
    String? xFields,
    CancelToken? cancelToken,
    Map<String, dynamic>? headers,
    Map<String, dynamic>? extra,
    ValidateStatus? validateStatus,
    ProgressCallback? onSendProgress,
    ProgressCallback? onReceiveProgress,
  }) async {
    final _path = r'/flights/{airline_id}/{number}/{departure_at}'.replaceAll('{' r'departure_at' '}', encodeQueryParameter(_serializers, departureAt, const FullType(String)).toString()).replaceAll('{' r'number' '}', encodeQueryParameter(_serializers, number, const FullType(String)).toString()).replaceAll('{' r'airline_id' '}', encodeQueryParameter(_serializers, airlineId, const FullType(int)).toString());
    final _options = Options(
      method: r'PUT',
      headers: <String, dynamic>{
        if (xFields != null) r'X-Fields': xFields,
        ...?headers,
      },
      extra: <String, dynamic>{
        'secure': <Map<String, String>>[],
        ...?extra,
      },
      contentType: 'application/json',
      validateStatus: validateStatus,
    );

    dynamic _bodyData;

    try {
      const _type = FullType(Flight);
      _bodyData = _serializers.serialize(payload, specifiedType: _type);

    } catch(error, stackTrace) {
      throw DioException(
         requestOptions: _options.compose(
          _dio.options,
          _path,
        ),
        type: DioExceptionType.unknown,
        error: error,
        stackTrace: stackTrace,
      );
    }

    final _response = await _dio.request<Object>(
      _path,
      data: _bodyData,
      options: _options,
      cancelToken: cancelToken,
      onSendProgress: onSendProgress,
      onReceiveProgress: onReceiveProgress,
    );

    Flight? _responseData;

    try {
      final rawResponse = _response.data;
      _responseData = rawResponse == null ? null : _serializers.deserialize(
        rawResponse,
        specifiedType: const FullType(Flight),
      ) as Flight;

    } catch (error, stackTrace) {
      throw DioException(
        requestOptions: _response.requestOptions,
        response: _response,
        type: DioExceptionType.unknown,
        error: error,
        stackTrace: stackTrace,
      );
    }

    return Response<Flight>(
      data: _responseData,
      headers: _response.headers,
      isRedirect: _response.isRedirect,
      requestOptions: _response.requestOptions,
      redirects: _response.redirects,
      statusCode: _response.statusCode,
      statusMessage: _response.statusMessage,
      extra: _response.extra,
    );
  }

}
