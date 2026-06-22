import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:shared_preferences/shared_preferences.dart';

class FruitApiService {
  static const Map<String, String> _fruitNameMapping = {
    'Яблоко': 'apple',
    'Банан': 'banana',
    'Апельсин': 'orange',
    'Клубника': 'strawberry',
    'Арбуз': 'watermelon',
    'Ананас': 'pineapple',
    'Манго': 'mango',
    'Киви': 'kiwi',
    'Лимон': 'lemon',
    'Грейпфрут': 'grapefruit',
    'Гранат': 'pomegranate',
    'Груша': 'pear',
    'Персик': 'peach',
    'Слива': 'plum',
    'Виноград': 'grapes',
    'Дыня': 'melon',
    'Авокадо': 'avocado',
  };

  static String _getEnglishName(String russianName) {
    return _fruitNameMapping[russianName] ?? russianName.toLowerCase();
  }

  static Future<String?> fetchImageForFruit(String fruitName) async {
    final apiKey = dotenv.env['PEXELS_API_KEY'] ?? '';
    if (apiKey.isEmpty) return null;

    final prefs = await SharedPreferences.getInstance();
    final cacheKey = 'pexels_img_$fruitName';
    final cached = prefs.getString(cacheKey);
    if (cached != null && cached.isNotEmpty) return cached;

    final englishName = _getEnglishName(fruitName);
    final query = Uri.encodeComponent('$englishName fruit');
    final url = 'https://api.pexels.com/v1/search?query=$query&per_page=1';

    try {
      final response = await http.get(
        Uri.parse(url),
        headers: {'Authorization': apiKey},
      );
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final photos = data['photos'] as List;
        if (photos.isNotEmpty) {
          final imageUrl = photos[0]['src']['medium'] as String;
          await prefs.setString(cacheKey, imageUrl);
          return imageUrl;
        }
      }
    } catch (_) {
      return null;
    }
    return null;
  }

  static Future<Map<String, String>> fetchAllImages(List<String> fruitNames) async {
    final result = <String, String>{};
    for (final name in fruitNames) {
      final url = await fetchImageForFruit(name);
      if (url != null) {
        result[name] = url;
      }
    }
    return result;
  }
}
