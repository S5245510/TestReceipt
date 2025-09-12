import 'package:flutter/foundation.dart';
import '../models/recipe.dart';
import '../models/category.dart';
import '../services/api_service.dart';

class RecipeProvider with ChangeNotifier {
  List<Recipe> _recipes = [];
  List<Category> _categories = [];
  Recipe? _selectedRecipe;
  bool _isLoading = false;
  String? _error;
  
  // Pagination
  int _currentPage = 1;
  bool _hasMoreData = true;
  
  // Filters
  int? _selectedCategoryId;
  String _searchQuery = '';

  // Getters
  List<Recipe> get recipes => _recipes;
  List<Category> get categories => _categories;
  Recipe? get selectedRecipe => _selectedRecipe;
  bool get isLoading => _isLoading;
  String? get error => _error;
  int? get selectedCategoryId => _selectedCategoryId;
  String get searchQuery => _searchQuery;
  bool get hasMoreData => _hasMoreData;

  // Load initial data
  Future<void> initialize() async {
    await Future.wait([
      loadCategories(),
      loadRecipes(refresh: true),
    ]);
  }

  // Load categories
  Future<void> loadCategories() async {
    try {
      _setLoading(true);
      _categories = await ApiService.getCategories();
      _clearError();
    } catch (e) {
      _setError('Failed to load categories: ${e.toString()}');
    } finally {
      _setLoading(false);
    }
  }

  // Load recipes with optional filtering
  Future<void> loadRecipes({
    bool refresh = false,
    int? categoryId,
    String? search,
  }) async {
    if (refresh) {
      _currentPage = 1;
      _hasMoreData = true;
      _recipes.clear();
    }
    
    if (!_hasMoreData && !refresh) return;
    
    try {
      _setLoading(true);
      
      // Update filters if provided
      if (categoryId != null) _selectedCategoryId = categoryId;
      if (search != null) _searchQuery = search;
      
      final newRecipes = await ApiService.getRecipes(
        categoryId: _selectedCategoryId,
        search: _searchQuery.isNotEmpty ? _searchQuery : null,
        page: _currentPage,
        limit: 20,
      );
      
      if (newRecipes.isEmpty) {
        _hasMoreData = false;
      } else {
        if (refresh) {
          _recipes = newRecipes;
        } else {
          _recipes.addAll(newRecipes);
        }
        _currentPage++;
      }
      
      _clearError();
    } catch (e) {
      _setError('Failed to load recipes: ${e.toString()}');
    } finally {
      _setLoading(false);
    }
  }

  // Load more recipes (pagination)
  Future<void> loadMoreRecipes() async {
    await loadRecipes(refresh: false);
  }

  // Search recipes
  Future<void> searchRecipes(String query) async {
    _searchQuery = query;
    await loadRecipes(refresh: true, search: query);
  }

  // Filter by category
  Future<void> filterByCategory(int? categoryId) async {
    _selectedCategoryId = categoryId;
    await loadRecipes(refresh: true, categoryId: categoryId);
  }

  // Clear filters
  Future<void> clearFilters() async {
    _selectedCategoryId = null;
    _searchQuery = '';
    await loadRecipes(refresh: true);
  }

  // Load single recipe
  Future<void> loadRecipe(int id) async {
    try {
      _setLoading(true);
      _selectedRecipe = await ApiService.getRecipe(id);
      _clearError();
    } catch (e) {
      _setError('Failed to load recipe: ${e.toString()}');
    } finally {
      _setLoading(false);
    }
  }

  // Get recipes by category
  Future<List<Recipe>> getRecipesByCategory(int categoryId) async {
    try {
      return await ApiService.getCategoryRecipes(categoryId);
    } catch (e) {
      _setError('Failed to load category recipes: ${e.toString()}');
      return [];
    }
  }

  // Get recipe by ID from local list
  Recipe? getRecipeById(int id) {
    try {
      return _recipes.firstWhere((recipe) => recipe.id == id);
    } catch (e) {
      return null;
    }
  }

  // Get category by ID
  Category? getCategoryById(int id) {
    try {
      return _categories.firstWhere((category) => category.id == id);
    } catch (e) {
      return null;
    }
  }

  // Get recipes by difficulty
  List<Recipe> getRecipesByDifficulty(String difficulty) {
    return _recipes.where((recipe) => 
      recipe.difficultyLevel.toLowerCase() == difficulty.toLowerCase()
    ).toList();
  }

  // Get popular recipes (most recent for now)
  List<Recipe> getPopularRecipes({int limit = 10}) {
    final sorted = List<Recipe>.from(_recipes);
    sorted.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return sorted.take(limit).toList();
  }

  // Refresh all data
  Future<void> refresh() async {
    await initialize();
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

  // Clear selected recipe
  void clearSelectedRecipe() {
    _selectedRecipe = null;
    notifyListeners();
  }

  // Check if recipe exists in local list
  bool hasRecipe(int id) {
    return _recipes.any((recipe) => recipe.id == id);
  }

  // Update recipe in local list
  void updateLocalRecipe(Recipe updatedRecipe) {
    final index = _recipes.indexWhere((recipe) => recipe.id == updatedRecipe.id);
    if (index != -1) {
      _recipes[index] = updatedRecipe;
      notifyListeners();
    }
  }

  // Add recipe to local list
  void addLocalRecipe(Recipe recipe) {
    _recipes.insert(0, recipe);
    notifyListeners();
  }

  // Remove recipe from local list
  void removeLocalRecipe(int id) {
    _recipes.removeWhere((recipe) => recipe.id == id);
    notifyListeners();
  }
}