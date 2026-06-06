import 'dart:async';
import 'package:dio/dio.dart';

import '../../../core/config/app_config.dart';
import '../../../core/errors/app_exception.dart';
import '../../models/destination_model.dart';
import '../../models/place_suggestion_model.dart';
import '../../../domain/entities/destination.dart';
import '../../../domain/entities/place_suggestion.dart';

/// Thin Google Places / Geocoding REST client built on dio.
class PlacesDataSource {
  final Dio _dio;
  // A session token improves Autocomplete billing + result quality; rotated
  // after each resolved details() call.
  String _sessionToken = _newToken();

  PlacesDataSource(Dio? dio)
      : _dio = dio ??
            Dio(BaseOptions(
              connectTimeout: AppConfig.connectTimeout,
              receiveTimeout: AppConfig.receiveTimeout,
            ));

  static String _newToken() =>
      DateTime.now().microsecondsSinceEpoch.toRadixString(36);

  Future<List<PlaceSuggestion>> autocomplete(String query,
      {double? lat, double? lon}) async {
    if (!AppConfig.hasValidApiKey) {
      throw const ApiException('Google API key not configured.');
    }
    try {
      final res = await _dio.get(AppConfig.placesAutocompleteUrl, queryParameters: {
        'input': query,
        'key': AppConfig.googleApiKey,
        'sessiontoken': _sessionToken,
        if (lat != null && lon != null) ...{
          'location': '$lat,$lon',
          'radius': 50000,
        },
      });
      final data = res.data as Map<String, dynamic>;
      _checkStatus(data);
      final preds = (data['predictions'] as List<dynamic>? ?? []);
      return preds
          .map((e) =>
              PlaceSuggestionModel.fromAutocompleteJson(e as Map<String, dynamic>))
          .where((s) => s.placeId.isNotEmpty)
          .toList();
    } on DioException catch (e) {
      throw _mapDio(e);
    }
  }

  Future<Destination> details(PlaceSuggestion suggestion) async {
    if (!AppConfig.hasValidApiKey) {
      throw const ApiException('Google API key not configured.');
    }
    try {
      final res = await _dio.get(AppConfig.placeDetailsUrl, queryParameters: {
        'place_id': suggestion.placeId,
        'fields': 'place_id,name,formatted_address,geometry',
        'key': AppConfig.googleApiKey,
        'sessiontoken': _sessionToken,
      });
      final data = res.data as Map<String, dynamic>;
      _checkStatus(data);
      _sessionToken = _newToken(); // rotate after a successful resolve
      return DestinationModel.fromPlaceDetailsJson(
          data['result'] as Map<String, dynamic>);
    } on DioException catch (e) {
      throw _mapDio(e);
    }
  }

  Future<Destination> geocode(String query) async {
    if (!AppConfig.hasValidApiKey) {
      throw const ApiException('Google API key not configured.');
    }
    try {
      final res = await _dio.get(AppConfig.geocodeUrl, queryParameters: {
        'address': query,
        'key': AppConfig.googleApiKey,
      });
      final data = res.data as Map<String, dynamic>;
      _checkStatus(data);
      final results = data['results'] as List<dynamic>? ?? [];
      if (results.isEmpty) throw const InvalidSearchException();
      return DestinationModel.fromGeocodeJson(
          results.first as Map<String, dynamic>);
    } on DioException catch (e) {
      throw _mapDio(e);
    }
  }

  void _checkStatus(Map<String, dynamic> data) {
    final status = data['status'] as String? ?? 'UNKNOWN_ERROR';
    switch (status) {
      case 'OK':
      case 'ZERO_RESULTS':
        return;
      case 'REQUEST_DENIED':
      case 'INVALID_REQUEST':
        throw ApiException(
            data['error_message'] as String? ?? 'Request denied ($status).');
      case 'OVER_QUERY_LIMIT':
        throw const ApiException('Google API quota exceeded.');
      default:
        throw ApiException('Places error: $status');
    }
  }

  AppException _mapDio(DioException e) {
    if (e.type == DioExceptionType.connectionError ||
        e.error is TimeoutException ||
        e.type == DioExceptionType.connectionTimeout ||
        e.type == DioExceptionType.receiveTimeout) {
      return const NetworkException();
    }
    return ApiException(
      e.message ?? 'Network request failed.',
      statusCode: e.response?.statusCode,
    );
  }
}
