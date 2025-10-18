import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import '../models/cat.dart';

class FavoritesService {
  static const String _favoritesKey = 'favorite_cats';

  static Future<List<Cat>> getFavorites() async {
    final prefs = await SharedPreferences.getInstance();
    final favoritesJson = prefs.getStringList(_favoritesKey) ?? [];

    return favoritesJson
        .map((jsonString) => Cat.fromJson(json.decode(jsonString)))
        .toList();
  }

  static Future<void> addToFavorites(Cat cat) async {
    final prefs = await SharedPreferences.getInstance();
    final favorites = await getFavorites();

    // Check if cat is already in favorites
    if (!favorites.any((favCat) => favCat.name == cat.name)) {
      favorites.add(cat);
      final favoritesJson = favorites
          .map((cat) => json.encode(cat.toJson()))
          .toList();

      await prefs.setStringList(_favoritesKey, favoritesJson);
    }
  }

  static Future<void> removeFromFavorites(Cat cat) async {
    final prefs = await SharedPreferences.getInstance();
    final favorites = await getFavorites();

    favorites.removeWhere((favCat) => favCat.name == cat.name);
    final favoritesJson = favorites
        .map((cat) => json.encode(cat.toJson()))
        .toList();

    await prefs.setStringList(_favoritesKey, favoritesJson);
  }

  static Future<bool> isFavorite(Cat cat) async {
    final favorites = await getFavorites();
    return favorites.any((favCat) => favCat.name == cat.name);
  }

  static Future<List<String>> getFavoriteIds() async {
    final favorites = await getFavorites();
    return favorites.map((cat) => cat.name).toList();
  }
}
