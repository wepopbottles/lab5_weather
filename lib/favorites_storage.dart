import 'package:shared_preferences/shared_preferences.dart';

class FavoritesStorage {
  const FavoritesStorage();

  static const _key = 'favorites';

  Future<List<String>> load() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getStringList(_key) ?? [];
  }

  Future<void> save(List<String> favorites) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_key, favorites);
  }
}
