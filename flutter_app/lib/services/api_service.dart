import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/recipe.dart';
import '../models/category.dart';

class ApiService {
  static const String baseUrl = 'http://10.0.2.2:3000/api'; // Android emulator
  // For iOS simulator or physical devices, use: http://localhost:3000/api
  
  static const Duration timeoutDuration = Duration(seconds: 30);
  
  // Helper method to make HTTP requests with error handling
  static Future<http.Response> _makeRequest(
    String endpoint, {
    String method = 'GET',
    Map<String, dynamic>? body,
    Map<String, String>? headers,
  }) async {
    final uri = Uri.parse('$baseUrl$endpoint');
    final defaultHeaders = {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    };
    
    if (headers != null) {
      defaultHeaders.addAll(headers);
    }

    try {
      http.Response response;
      
      switch (method.toUpperCase()) {
        case 'GET':
          response = await http.get(uri, headers: defaultHeaders)
              .timeout(timeoutDuration);
          break;
        case 'POST':
          response = await http.post(
            uri,
            headers: defaultHeaders,
            body: body != null ? jsonEncode(body) : null,
          ).timeout(timeoutDuration);
          break;
        case 'PUT':
          response = await http.put(
            uri,
            headers: defaultHeaders,
            body: body != null ? jsonEncode(body) : null,
          ).timeout(timeoutDuration);
          break;
        case 'DELETE':
          response = await http.delete(uri, headers: defaultHeaders)
              .timeout(timeoutDuration);
          break;
        default:
          throw Exception('Unsupported HTTP method: $method');
      }

      if (response.statusCode >= 200 && response.statusCode < 300) {
        return response;
      } else {
        throw ApiException(
          'Request failed with status ${response.statusCode}',
          response.statusCode,
          response.body,
        );
      }
    } catch (e) {
      if (e is ApiException) rethrow;
      throw ApiException('Network error: ${e.toString()}', 0, '');
    }
  }

  // Recipe endpoints
  static Future<List<Recipe>> getRecipes({
    int? categoryId,
    String? search,
    int page = 1,
    int limit = 20,
  }) async {
    final queryParams = <String, String>{
      'page': page.toString(),
      'limit': limit.toString(),
    };
    
    if (categoryId != null) {
      queryParams['category'] = categoryId.toString();
    }
    
    if (search != null && search.isNotEmpty) {
      queryParams['search'] = search;
    }

    final query = queryParams.entries
        .map((e) => '${e.key}=${Uri.encodeComponent(e.value)}')
        .join('&');
    
    final response = await _makeRequest('/recipes?$query');
    final data = jsonDecode(response.body);
    
    final recipesJson = data['recipes'] as List;
    return recipesJson.map((json) => Recipe.fromJson(json)).toList();
  }

  static Future<Recipe> getRecipe(int id) async {
    final response = await _makeRequest('/recipes/$id');
    final data = jsonDecode(response.body);
    return Recipe.fromJson(data);
  }

  static Future<Recipe> createRecipe(Map<String, dynamic> recipeData) async {
    final response = await _makeRequest('/recipes', method: 'POST', body: recipeData);
    final data = jsonDecode(response.body);
    return Recipe.fromJson(data);
  }

  static Future<Recipe> updateRecipe(int id, Map<String, dynamic> recipeData) async {
    final response = await _makeRequest('/recipes/$id', method: 'PUT', body: recipeData);
    final data = jsonDecode(response.body);
    return Recipe.fromJson(data);
  }

  static Future<void> deleteRecipe(int id) async {
    await _makeRequest('/recipes/$id', method: 'DELETE');
  }

  // Category endpoints
  static Future<List<Category>> getCategories() async {
    final response = await _makeRequest('/categories');
    final data = jsonDecode(response.body) as List;
    return data.map((json) => Category.fromJson(json)).toList();
  }

  static Future<Category> getCategory(int id) async {
    final response = await _makeRequest('/categories/$id');
    final data = jsonDecode(response.body);
    return Category.fromJson(data);
  }

  static Future<List<Recipe>> getCategoryRecipes(int categoryId, {
    int page = 1,
    int limit = 20,
  }) async {
    final query = 'page=$page&limit=$limit';
    final response = await _makeRequest('/categories/$categoryId/recipes?$query');
    final data = jsonDecode(response.body);
    
    final recipesJson = data['recipes'] as List;
    return recipesJson.map((json) => Recipe.fromJson(json)).toList();
  }

  // Favorites endpoints
  static Future<List<Recipe>> getFavorites(int userId) async {
    final response = await _makeRequest('/favorites?user_id=$userId');
    final data = jsonDecode(response.body) as List;
    return data.map((json) => Recipe.fromJson(json)).toList();
  }

  static Future<void> addToFavorites(int userId, int recipeId) async {
    await _makeRequest('/favorites', method: 'POST', body: {
      'user_id': userId,
      'recipe_id': recipeId,
    });
  }

  static Future<void> removeFromFavorites(int userId, int recipeId) async {
    await _makeRequest('/favorites/recipe/$recipeId?user_id=$userId', method: 'DELETE');
  }

  static Future<bool> isFavorited(int userId, int recipeId) async {
    try {
      final response = await _makeRequest('/favorites/check?user_id=$userId&recipe_id=$recipeId');
      final data = jsonDecode(response.body);
      return data['is_favorited'] ?? false;
    } catch (e) {
      return false;
    }
  }

  // User endpoints
  static Future<Map<String, dynamic>> registerUser(String email, String password) async {
    final response = await _makeRequest('/users/register', method: 'POST', body: {
      'email': email,
      'password': password,
    });
    return jsonDecode(response.body);
  }

  static Future<Map<String, dynamic>> loginUser(String email, String password) async {
    final response = await _makeRequest('/users/login', method: 'POST', body: {
      'email': email,
      'password': password,
    });
    return jsonDecode(response.body);
  }

  static Future<Map<String, dynamic>> getUser(int userId) async {
    final response = await _makeRequest('/users/$userId');
    return jsonDecode(response.body);
  }

  static Future<Map<String, dynamic>> getUserStats(int userId) async {
    final response = await _makeRequest('/users/$userId/stats');
    return jsonDecode(response.body);
  }

  // Health check
  static Future<bool> checkHealth() async {
    try {
      final response = await _makeRequest('/health');
      return response.statusCode == 200;
    } catch (e) {
      return false;
    }
  }
}

// Custom exception for API errors
class ApiException implements Exception {
  final String message;
  final int statusCode;
  final String body;

  ApiException(this.message, this.statusCode, this.body);

  @override
  String toString() {
    return 'ApiException: $message (Status: $statusCode)';
  }

  bool get isNetworkError => statusCode == 0;
  bool get isServerError => statusCode >= 500;
  bool get isClientError => statusCode >= 400 && statusCode < 500;
}