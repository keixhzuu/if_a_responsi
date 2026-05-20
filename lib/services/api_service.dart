import 'dart:convert';
import 'package:http/http.dart' as http;

class MealService {
  static const String baseUrl = 'https://www.themealdb.com/api/json/v1/1';

  // 1. Mengambil list makanan berdasarkan kategori (Beef, Chicken, Pork)
  Future<List<dynamic>> getMealsByCategory(String category) async {
    final response = await http.get(Uri.parse('$baseUrl/filter.php?c=$category'));
    if (response.statusCode == 200) {
      final Map<String, dynamic> data = json.decode(response.body);
      return data['meals'] ?? []; // Pastikan mengambil key 'meals'
    }
    return [];
  }

  // 2. Mengambil detail lengkap makanan berdasarkan ID
  Future<Map<String, dynamic>?> getMealDetails(String mealId) async {
    final response = await http.get(Uri.parse('$baseUrl/lookup.php?i=$mealId'));
    if (response.statusCode == 200) {
      final Map<String, dynamic> data = json.decode(response.body);
      if (data['meals'] != null && data['meals'].isNotEmpty) {
        return data['meals'][0];
      }
    }
    return null;
  }
}
