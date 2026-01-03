// lib/core/services/api_service_template.dart

/// Template for creating API services with logging
/// 
/// Copy this template when creating new API services
/// Replace the method names and endpoints as needed

import 'dart:convert';
import 'package:http/http.dart' as http;
import '../constants/api_constants.dart';
import '../utils/logger.dart';

class ApiServiceTemplate {
  // ============================================================================
  // EXAMPLE: GET REQUEST
  // ============================================================================
  
  static Future<dynamic> exampleGetRequest({
    required String id,
  }) async {
    final startTime = DateTime.now();
    final endpoint = '/api/example/$id';
    
    try {
      final url = Uri.parse('${ApiConstants.baseUrl}$endpoint');
      
      // Get auth token if needed
      // final token = CacheService.getAuthToken();
      
      // Log the request
      Logger.apiRequest(
        method: 'GET',
        endpoint: endpoint,
        url: url.toString(),
        headers: ApiConstants.defaultHeaders,
        // headers: ApiConstants.authHeaders(token!), // Use this if auth required
      );
      
      // Make API request
      final response = await http
          .get(
            url,
            headers: ApiConstants.defaultHeaders,
            // headers: ApiConstants.authHeaders(token!), // Use this if auth required
          )
          .timeout(ApiConstants.timeoutDuration);
      
      final duration = DateTime.now().difference(startTime);
      final responseData = json.decode(response.body);
      
      if (response.statusCode == 200) {
        // Success
        Logger.apiSuccess(
          method: 'GET',
          endpoint: endpoint,
          statusCode: response.statusCode,
          duration: duration,
          responseData: responseData,
        );
        
        return responseData;
      } else {
        // Error
        Logger.apiError(
          method: 'GET',
          endpoint: endpoint,
          statusCode: response.statusCode,
          duration: duration,
          errorMessage: responseData['message'] ?? responseData['error'],
          responseData: responseData,
        );
        
        throw Exception(responseData['message'] ?? 'Request failed');
      }
    } on http.ClientException catch (e) {
      Logger.networkError(
        method: 'GET',
        endpoint: endpoint,
        url: '${ApiConstants.baseUrl}$endpoint',
        exception: e,
      );
      
      throw Exception('Network error: Failed to connect to server');
    } catch (e) {
      Logger.error('GET request failed', e);
      rethrow;
    }
  }
  
  // ============================================================================
  // EXAMPLE: POST REQUEST
  // ============================================================================
  
  static Future<dynamic> examplePostRequest({
    required Map<String, dynamic> data,
  }) async {
    final startTime = DateTime.now();
    final endpoint = '/api/example';
    
    try {
      final url = Uri.parse('${ApiConstants.baseUrl}$endpoint');
      
      // Log the request
      Logger.apiRequest(
        method: 'POST',
        endpoint: endpoint,
        url: url.toString(),
        headers: ApiConstants.defaultHeaders,
        body: data,
      );
      
      // Make API request
      final response = await http
          .post(
            url,
            headers: ApiConstants.defaultHeaders,
            body: json.encode(data),
          )
          .timeout(ApiConstants.timeoutDuration);
      
      final duration = DateTime.now().difference(startTime);
      final responseData = json.decode(response.body);
      
      if (response.statusCode == 200 || response.statusCode == 201) {
        // Success
        Logger.apiSuccess(
          method: 'POST',
          endpoint: endpoint,
          statusCode: response.statusCode,
          duration: duration,
          responseData: responseData,
        );
        
        return responseData;
      } else {
        // Error
        Logger.apiError(
          method: 'POST',
          endpoint: endpoint,
          statusCode: response.statusCode,
          duration: duration,
          errorMessage: responseData['message'] ?? responseData['error'],
          responseData: responseData,
        );
        
        throw Exception(responseData['message'] ?? 'Request failed');
      }
    } on http.ClientException catch (e) {
      Logger.networkError(
        method: 'POST',
        endpoint: endpoint,
        url: '${ApiConstants.baseUrl}$endpoint',
        exception: e,
      );
      
      throw Exception('Network error: Failed to connect to server');
    } catch (e) {
      Logger.error('POST request failed', e);
      rethrow;
    }
  }
  
  // ============================================================================
  // EXAMPLE: PUT/PATCH REQUEST
  // ============================================================================
  
  static Future<dynamic> exampleUpdateRequest({
    required String id,
    required Map<String, dynamic> data,
  }) async {
    final startTime = DateTime.now();
    final endpoint = '/api/example/$id';
    
    try {
      final url = Uri.parse('${ApiConstants.baseUrl}$endpoint');
      
      // Log the request
      Logger.apiRequest(
        method: 'PUT',
        endpoint: endpoint,
        url: url.toString(),
        headers: ApiConstants.defaultHeaders,
        body: data,
      );
      
      // Make API request
      final response = await http
          .put(
            url,
            headers: ApiConstants.defaultHeaders,
            body: json.encode(data),
          )
          .timeout(ApiConstants.timeoutDuration);
      
      final duration = DateTime.now().difference(startTime);
      final responseData = json.decode(response.body);
      
      if (response.statusCode == 200) {
        // Success
        Logger.apiSuccess(
          method: 'PUT',
          endpoint: endpoint,
          statusCode: response.statusCode,
          duration: duration,
          responseData: responseData,
        );
        
        return responseData;
      } else {
        // Error
        Logger.apiError(
          method: 'PUT',
          endpoint: endpoint,
          statusCode: response.statusCode,
          duration: duration,
          errorMessage: responseData['message'] ?? responseData['error'],
          responseData: responseData,
        );
        
        throw Exception(responseData['message'] ?? 'Update failed');
      }
    } on http.ClientException catch (e) {
      Logger.networkError(
        method: 'PUT',
        endpoint: endpoint,
        url: '${ApiConstants.baseUrl}$endpoint',
        exception: e,
      );
      
      throw Exception('Network error: Failed to connect to server');
    } catch (e) {
      Logger.error('PUT request failed', e);
      rethrow;
    }
  }
  
  // ============================================================================
  // EXAMPLE: DELETE REQUEST
  // ============================================================================
  
  static Future<dynamic> exampleDeleteRequest({
    required String id,
  }) async {
    final startTime = DateTime.now();
    final endpoint = '/api/example/$id';
    
    try {
      final url = Uri.parse('${ApiConstants.baseUrl}$endpoint');
      
      // Log the request
      Logger.apiRequest(
        method: 'DELETE',
        endpoint: endpoint,
        url: url.toString(),
        headers: ApiConstants.defaultHeaders,
      );
      
      // Make API request
      final response = await http
          .delete(
            url,
            headers: ApiConstants.defaultHeaders,
          )
          .timeout(ApiConstants.timeoutDuration);
      
      final duration = DateTime.now().difference(startTime);
      final responseData = json.decode(response.body);
      
      if (response.statusCode == 200 || response.statusCode == 204) {
        // Success
        Logger.apiSuccess(
          method: 'DELETE',
          endpoint: endpoint,
          statusCode: response.statusCode,
          duration: duration,
          responseData: responseData,
        );
        
        return responseData;
      } else {
        // Error
        Logger.apiError(
          method: 'DELETE',
          endpoint: endpoint,
          statusCode: response.statusCode,
          duration: duration,
          errorMessage: responseData['message'] ?? responseData['error'],
          responseData: responseData,
        );
        
        throw Exception(responseData['message'] ?? 'Delete failed');
      }
    } on http.ClientException catch (e) {
      Logger.networkError(
        method: 'DELETE',
        endpoint: endpoint,
        url: '${ApiConstants.baseUrl}$endpoint',
        exception: e,
      );
      
      throw Exception('Network error: Failed to connect to server');
    } catch (e) {
      Logger.error('DELETE request failed', e);
      rethrow;
    }
  }
}
