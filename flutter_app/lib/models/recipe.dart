import 'package:flutter/material.dart';

class Recipe {
  final int id;
  final String title;
  final String description;
  final List<String> ingredients;
  final List<String> instructions;
  final int? prepTime;
  final int? cookTime;
  final int? servings;
  final int? categoryId;
  final String? categoryName;
  final String? imageUrl;
  final String? categoryImage;
  final String? videoUrl;
  final String difficultyLevel;
  final DateTime createdAt;
  final DateTime updatedAt;

  Recipe({
    required this.id,
    required this.title,
    required this.description,
    required this.ingredients,
    required this.instructions,
    this.prepTime,
    this.cookTime,
    this.servings,
    this.categoryId,
    this.categoryName,
    this.imageUrl,
    this.categoryImage,
    this.videoUrl,
    this.difficultyLevel = 'Medium',
    required this.createdAt,
    required this.updatedAt,
  });

  factory Recipe.fromJson(Map<String, dynamic> json) {
    return Recipe(
      id: json['id'] ?? 0,
      title: json['title'] ?? '',
      description: json['description'] ?? '',
      ingredients: _parseStringList(json['ingredients']),
      instructions: _parseStringList(json['instructions']),
      prepTime: json['prep_time'],
      cookTime: json['cook_time'],
      servings: json['servings'],
      categoryId: json['category_id'],
      categoryName: json['category_name'],
      imageUrl: json['image_url'],
      categoryImage: json['category_image'],
      videoUrl: json['video_url'],
      difficultyLevel: json['difficulty_level'] ?? 'Medium',
      createdAt: DateTime.tryParse(json['created_at'] ?? '') ?? DateTime.now(),
      updatedAt: DateTime.tryParse(json['updated_at'] ?? '') ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'ingredients': ingredients,
      'instructions': instructions,
      'prep_time': prepTime,
      'cook_time': cookTime,
      'servings': servings,
      'category_id': categoryId,
      'category_name': categoryName,
      'image_url': imageUrl,
      'category_image': categoryImage,
      'video_url': videoUrl,
      'difficulty_level': difficultyLevel,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  static List<String> _parseStringList(dynamic value) {
    if (value == null) return [];
    if (value is List) {
      return value.map((e) => e.toString()).toList();
    }
    if (value is String) {
      try {
        // Try to parse as JSON array
        final decoded = value.startsWith('[') ? value : '[]';
        final List<dynamic> parsed = List.from(
          decoded.split(',').map((s) => s.trim().replaceAll(RegExp(r'[\[\]"]'), ''))
        );
        return parsed.map((e) => e.toString()).toList();
      } catch (e) {
        return [value];
      }
    }
    return [];
  }

  // Utility getters
  int get totalTime => (prepTime ?? 0) + (cookTime ?? 0);
  
  String get totalTimeString {
    if (totalTime == 0) return 'Time not specified';
    if (totalTime < 60) return '${totalTime}min';
    final hours = totalTime ~/ 60;
    final minutes = totalTime % 60;
    return minutes > 0 ? '${hours}h ${minutes}min' : '${hours}h';
  }

  String get servingsString {
    if (servings == null) return 'Servings not specified';
    return '$servings serving${servings! > 1 ? 's' : ''}';
  }

  Color get difficultyColor {
    switch (difficultyLevel.toLowerCase()) {
      case 'easy':
        return const Color(0xFF27AE60); // Green
      case 'medium':
        return const Color(0xFFF39C12); // Orange
      case 'hard':
        return const Color(0xFFE74C3C); // Red
      default:
        return const Color(0xFF7F8C8D); // Gray
    }
  }

  Recipe copyWith({
    int? id,
    String? title,
    String? description,
    List<String>? ingredients,
    List<String>? instructions,
    int? prepTime,
    int? cookTime,
    int? servings,
    int? categoryId,
    String? categoryName,
    String? imageUrl,
    String? categoryImage,
    String? videoUrl,
    String? difficultyLevel,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Recipe(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      ingredients: ingredients ?? this.ingredients,
      instructions: instructions ?? this.instructions,
      prepTime: prepTime ?? this.prepTime,
      cookTime: cookTime ?? this.cookTime,
      servings: servings ?? this.servings,
      categoryId: categoryId ?? this.categoryId,
      categoryName: categoryName ?? this.categoryName,
      imageUrl: imageUrl ?? this.imageUrl,
      categoryImage: categoryImage ?? this.categoryImage,
      videoUrl: videoUrl ?? this.videoUrl,
      difficultyLevel: difficultyLevel ?? this.difficultyLevel,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  String toString() {
    return 'Recipe{id: $id, title: $title, category: $categoryName}';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Recipe && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;
}