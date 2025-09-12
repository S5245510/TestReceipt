import 'package:flutter/foundation.dart';
import '../models/recipe.dart';
import '../services/api_service.dart';

class FavoritesProvider with ChangeNotifier {
  List<Recipe> _favorites = [];
  bool _isLoading = false;
  String? _error;
  int? _currentUserId;

  // Getters
  List<Recipe> get favorites => _favorites;
  bool get isLoading => _isLoading;
  String? get error => _error;
  int get favoritesCount => _favorites.length;

  // Initialize with user ID
  void setUserId(int userId) {
    _currentUserId = userId;
    loadFavorites();
  }

  // Load user's favorite recipes
  Future<void> loadFavorites() async {
    if (_currentUserId == null) return;

    try {
      _setLoading(true);
      _favorites = await ApiService.getFavorites(_currentUserId!);
      _clearError();
    } catch (e) {
      _setError('Failed to load favorites: ${e.toString()}');
    } finally {
      _setLoading(false);
    }
  }

  // Add recipe to favorites
  Future<bool> addToFavorites(Recipe recipe) async {
    if (_currentUserId == null) {
      _setError('User not logged in');
      return false;
    }

    try {
      _setLoading(true);
      await ApiService.addToFavorites(_currentUserId!, recipe.id);
      
      // Add to local list if not already present
      if (!_favorites.any((fav) => fav.id == recipe.id)) {
        _favorites.insert(0, recipe);
      }
      
      _clearError();
      return true;
    } catch (e) {
      _setError('Failed to add to favorites: ${e.toString()}');
      return false;
    } finally {
      _setLoading(false);
    }
  }

  // Remove recipe from favorites
  Future<bool> removeFromFavorites(int recipeId) async {
    if (_currentUserId == null) {
      _setError('User not logged in');
      return false;
    }

    try {
      _setLoading(true);
      await ApiService.removeFromFavorites(_currentUserId!, recipeId);
      
      // Remove from local list
      _favorites.removeWhere((recipe) => recipe.id == recipeId);
      
      _clearError();
      return true;
    } catch (e) {
      _setError('Failed to remove from favorites: ${e.toString()}');
      return false;
    } finally {
      _setLoading(false);
    }
  }

  // Toggle favorite status
  Future<bool> toggleFavorite(Recipe recipe) async {
    if (isFavorite(recipe.id)) {
      return await removeFromFavorites(recipe.id);
    } else {
      return await addToFavorites(recipe);
    }
  }

  // Check if recipe is in favorites (local check)
  bool isFavorite(int recipeId) {
    return _favorites.any((recipe) => recipe.id == recipeId);
  }

  // Check if recipe is favorited (API check)
  Future<bool> checkIsFavorite(int recipeId) async {
    if (_currentUserId == null) return false;
    
    try {
      return await ApiService.isFavorited(_currentUserId!, recipeId);
    } catch (e) {
      return false;
    }
  }

  // Get favorite recipe by ID
  Recipe? getFavoriteById(int recipeId) {
    try {
      return _favorites.firstWhere((recipe) => recipe.id == recipeId);
    } catch (e) {
      return null;
    }
  }

  // Get favorites by category
  List<Recipe> getFavoritesByCategory(int categoryId) {
    return _favorites.where((recipe) => recipe.categoryId == categoryId).toList();
  }

  // Get favorites by difficulty
  List<Recipe> getFavoritesByDifficulty(String difficulty) {
    return _favorites.where((recipe) => 
      recipe.difficultyLevel.toLowerCase() == difficulty.toLowerCase()
    ).toList();
  }

  // Search within favorites
  List<Recipe> searchFavorites(String query) {
    if (query.isEmpty) return _favorites;
    
    final lowerQuery = query.toLowerCase();
    return _favorites.where((recipe) =>
      recipe.title.toLowerCase().contains(lowerQuery) ||
      recipe.description.toLowerCase().contains(lowerQuery) ||
      recipe.ingredients.any((ingredient) => 
        ingredient.toLowerCase().contains(lowerQuery))
    ).toList();
  }

  // Get recently added favorites
  List<Recipe> getRecentFavorites({int limit = 5}) {
    final sorted = List<Recipe>.from(_favorites);
    sorted.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return sorted.take(limit).toList();
  }

  // Clear all favorites (local only)
  void clearFavorites() {
    _favorites.clear();
    notifyListeners();
  }

  // Refresh favorites
  Future<void> refresh() async {
    await loadFavorites();
  }

  // Private helper methods
  void _setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }

  void _setError(String error) {
    _error = error;
    notifyListeners();
  }

  void _clearError() {
    _error = null;
    notifyListeners();
  }

  // Bulk operations
  Future<void> addMultipleToFavorites(List<Recipe> recipes) async {
    for (final recipe in recipes) {
      await addToFavorites(recipe);
    }
  }

  Future<void> removeMultipleFromFavorites(List<int> recipeIds) async {
    for (final recipeId in recipeIds) {
      await removeFromFavorites(recipeId);
    }
  }

  // Statistics
  Map<String, int> getFavoritesStatistics() {
    final categories = <String, int>{};
    final difficulties = <String, int>{};

    for (final recipe in _favorites) {
      // Count by category
      final categoryName = recipe.categoryName ?? 'Unknown';
      categories[categoryName] = (categories[categoryName] ?? 0) + 1;

      // Count by difficulty
      final difficulty = recipe.difficultyLevel;
      difficulties[difficulty] = (difficulties[difficulty] ?? 0) + 1;
    }

    return {
      'total': _favorites.length,
      ...categories,
      ...difficulties,
    };
  }
}