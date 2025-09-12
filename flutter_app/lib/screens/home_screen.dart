import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/recipe_provider.dart';
import '../providers/favorites_provider.dart';
import '../providers/user_provider.dart';
import '../widgets/recipe_card.dart';
import '../widgets/category_chip.dart';
import '../models/recipe.dart';
import '../models/category.dart';
import 'recipe_detail_screen.dart';
import 'favorites_screen.dart';
import 'profile_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({Key? key}) : super(key: key);

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final PageController _pageController = PageController();
  final TextEditingController _searchController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  int _currentIndex = 0;
  bool _isSearching = false;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _initializeData();
    });
  }

  void _initializeData() {
    final recipeProvider = context.read<RecipeProvider>();
    if (recipeProvider.recipes.isEmpty) {
      recipeProvider.initialize();
    }
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 200) {
      // Load more recipes when near bottom
      context.read<RecipeProvider>().loadMoreRecipes();
    }
  }

  @override
  void dispose() {
    _pageController.dispose();
    _searchController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _onTabTapped(int index) {
    setState(() {
      _currentIndex = index;
    });
    _pageController.animateToPage(
      index,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: PageView(
        controller: _pageController,
        onPageChanged: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
        children: [
          _buildHomeTab(),
          _buildFavoritesTab(),
          _buildProfileTab(),
        ],
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: _onTabTapped,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home_outlined),
            activeIcon: Icon(Icons.home),
            label: 'Home',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.favorite_outline),
            activeIcon: Icon(Icons.favorite),
            label: 'Favorites',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person_outline),
            activeIcon: Icon(Icons.person),
            label: 'Profile',
          ),
        ],
      ),
    );
  }

  Widget _buildHomeTab() {
    return Consumer<RecipeProvider>(
      builder: (context, recipeProvider, child) {
        return CustomScrollView(
          controller: _scrollController,
          slivers: [
            // App Bar
            SliverAppBar(
              expandedHeight: _isSearching ? 120 : 80,
              floating: true,
              pinned: true,
              backgroundColor: Colors.white,
              elevation: 0,
              flexibleSpace: FlexibleSpaceBar(
                background: Container(
                  color: Colors.white,
                  child: SafeArea(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Greeting and Search
                          Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Consumer<UserProvider>(
                                      builder: (context, userProvider, child) {
                                        return Text(
                                          'Hello, ${userProvider.displayName}!',
                                          style: Theme.of(context).textTheme.headlineSmall,
                                        );
                                      },
                                    ),
                                    Text(
                                      'What would you like to cook today?',
                                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                        color: Colors.grey[600],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              IconButton(
                                icon: Icon(_isSearching ? Icons.close : Icons.search),
                                onPressed: () {
                                  setState(() {
                                    _isSearching = !_isSearching;
                                    if (!_isSearching) {
                                      _searchController.clear();
                                      recipeProvider.clearFilters();
                                    }
                                  });
                                },
                              ),
                            ],
                          ),
                          
                          // Search Bar
                          if (_isSearching) ...[
                            const SizedBox(height: 12),
                            TextField(
                              controller: _searchController,
                              decoration: InputDecoration(
                                hintText: 'Search recipes...',
                                prefixIcon: const Icon(Icons.search),
                                suffixIcon: _searchController.text.isNotEmpty
                                    ? IconButton(
                                        icon: const Icon(Icons.clear),
                                        onPressed: () {
                                          _searchController.clear();
                                          recipeProvider.clearFilters();
                                        },
                                      )
                                    : null,
                              ),
                              onChanged: (query) {
                                recipeProvider.searchRecipes(query);
                              },
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),

            // Categories
            SliverToBoxAdapter(
              child: SizedBox(
                height: 50,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: recipeProvider.categories.length + 1,
                  itemBuilder: (context, index) {
                    if (index == 0) {
                      return CategoryChip(
                        category: null,
                        isSelected: recipeProvider.selectedCategoryId == null,
                        onTap: () => recipeProvider.clearFilters(),
                      );
                    }
                    
                    final category = recipeProvider.categories[index - 1];
                    return CategoryChip(
                      category: category,
                      isSelected: recipeProvider.selectedCategoryId == category.id,
                      onTap: () => recipeProvider.filterByCategory(category.id),
                    );
                  },
                ),
              ),
            ),

            // Recipes Grid
            if (recipeProvider.isLoading && recipeProvider.recipes.isEmpty)
              const SliverFillRemaining(
                child: Center(child: CircularProgressIndicator()),
              )
            else if (recipeProvider.error != null)
              SliverFillRemaining(
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.error_outline,
                        size: 64,
                        color: Colors.grey[400],
                      ),
                      const SizedBox(height: 16),
                      Text(
                        recipeProvider.error!,
                        textAlign: TextAlign.center,
                        style: TextStyle(color: Colors.grey[600]),
                      ),
                      const SizedBox(height: 16),
                      ElevatedButton(
                        onPressed: () => recipeProvider.refresh(),
                        child: const Text('Retry'),
                      ),
                    ],
                  ),
                ),
              )
            else if (recipeProvider.recipes.isEmpty)
              const SliverFillRemaining(
                child: Center(
                  child: Text('No recipes found'),
                ),
              )
            else
              SliverPadding(
                padding: const EdgeInsets.all(16),
                sliver: SliverGrid(
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                    childAspectRatio: 0.75,
                  ),
                  delegate: SliverChildBuilderDelegate(
                    (context, index) {
                      if (index < recipeProvider.recipes.length) {
                        final recipe = recipeProvider.recipes[index];
                        return RecipeCard(
                          recipe: recipe,
                          onTap: () => _navigateToRecipeDetail(recipe),
                        );
                      } else if (recipeProvider.isLoading) {
                        return const Center(child: CircularProgressIndicator());
                      }
                      return null;
                    },
                    childCount: recipeProvider.recipes.length + 
                        (recipeProvider.isLoading ? 1 : 0),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }

  Widget _buildFavoritesTab() {
    return const FavoritesScreen();
  }

  Widget _buildProfileTab() {
    return const ProfileScreen();
  }

  void _navigateToRecipeDetail(Recipe recipe) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => RecipeDetailScreen(recipe: recipe),
      ),
    );
  }
}