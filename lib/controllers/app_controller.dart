import 'package:get/get.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/api_service.dart';
import '../models/food_model.dart';
import 'package:hive_flutter/hive_flutter.dart';

class AppController extends GetxController {
  final MealService _mealService = MealService();

  // State untuk manajemen Box Hive
  Box? favoriteBox; 

  // State untuk halaman Home Makanan
  bool isLoading = false;
  List<MealModel> meals = [];
  String selectedCategory = 'Beef';
  final List<String> categories = ['Beef', 'Chicken', 'Pork'];

  // State untuk username login yang aktif
  var currentUsername = ''.obs;

  @override
  void onInit() {
    super.onInit();
    _initHiveAndSession();
  }

  void _initHiveAndSession() async {
    // Proteksi: Jangan jalankan initFlutter asli jika sedang mode testing
    if (!Get.testMode) {
      await Hive.initFlutter();
    }

    SharedPreferences prefs = await SharedPreferences.getInstance();
    bool isLoggedIn = prefs.getBool('isLoggedIn') ?? false;
    
    if (isLoggedIn) {
      String? username = prefs.getString('username');
      if (username != null) {
        currentUsername.value = username;
        
        favoriteBox = await Hive.openBox('fav_$username');
        
        if (!Get.testMode) {
          await fetchMealsByCategory(selectedCategory);
        }
        Get.offAllNamed('/home');
      }
    }
  }

  Future<void> login(String user, String pass) async {
    if (user.isEmpty || pass.isEmpty) {
      Get.snackbar("Error", "Username dan Password tidak boleh kosong");
      return;
    }

    final nimRegex = RegExp(r'^\d{3}$'); 
    if (!nimRegex.hasMatch(pass)) {
      Get.snackbar("Error", "Password harus 3 digit terakhir NIM (Angka)!");
      return;
    }

    await saveLoginSession(user);
    currentUsername.value = user;

    favoriteBox = await Hive.openBox('fav_$user');

    if (!Get.testMode) {
      await fetchMealsByCategory(selectedCategory);
    }
    
    Get.offAllNamed('/home');
  }

  Future<void> fetchMealsByCategory(String category) async {
    if (Get.testMode) {
      meals = [];
      return;
    }

    try {
      isLoading = true;
      update(); 

      List<dynamic> dataMentah = await _mealService.getMealsByCategory(category);
      meals = dataMentah.map((json) => MealModel.fromJson(json, fallbackCategory: category)).toList();

      isLoading = false;
      update(); 
    } catch (e) {
      debugPrint("Error Fetching Meals: $e");
    }
  }

  Future<MealModel?> fetchMealDetails(String mealId) async {
    if (Get.testMode) return null;

    try {
      final data = await _mealService.getMealDetails(mealId);
      if (data != null) {
        return MealModel.fromJson(data);
      }
    } catch (e) {
      debugPrint("Error Fetching Meal Details: $e");
    }
    return null;
  }

  // ---------------- HIVE LOCAL STORAGE ----------------
  List<MealModel> getFavoriteMeals() {
    if (favoriteBox == null || !Hive.isBoxOpen('fav_${currentUsername.value}')) {
      if (Hive.isBoxOpen('fav_${currentUsername.value}')) {
        favoriteBox = Hive.box('fav_${currentUsername.value}');
      } else {
        return [];
      }
    }
    
    try {
      return favoriteBox!.values
          .map((map) => MealModel.fromMap(Map<dynamic, dynamic>.from(map)))
          .toList();
    } catch (e) {
      return [];
    }
  }

  bool isFavorite(String mealId) {
    if (favoriteBox == null || !Hive.isBoxOpen('fav_${currentUsername.value}')) {
      if (Hive.isBoxOpen('fav_${currentUsername.value}')) {
        favoriteBox = Hive.box('fav_${currentUsername.value}');
      } else {
        return false;
      }
    }

    try {
      return favoriteBox!.containsKey(mealId.toString().trim());
    } catch (e) {
      return false;
    }
  }

  // PERBAIKAN: Diubah menjadi Future<void> asinkronus agar proses tulis/hapus bisa ditunggu (await) saat unit testing
  Future<void> toggleFavorite(MealModel meal) async {
    if (favoriteBox == null || !Hive.isBoxOpen('fav_${currentUsername.value}')) {
      return; 
    }

    try {
      String cleanId = meal.idMeal.toString().trim();

      if (isFavorite(cleanId)) {
        await favoriteBox!.delete(cleanId);
      } else {
        await favoriteBox!.put(cleanId, meal.toMap());
      }
      update(); // Memicu pembaruan UI pada GetBuilder / GetX Widget
    } catch (e) {
      debugPrint("Gagal mengubah status favorit: $e");
    }
  }

  // ---------------- SHARED PREFERENCES ----------------
  Future<bool> saveLoginSession(String username) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('username', username);
    return await prefs.setBool('isLoggedIn', true);
  }

  Future<void> clearSession() async {
    if (favoriteBox != null && Hive.isBoxOpen('fav_${currentUsername.value}')) {
      await favoriteBox!.close();
    }

    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
    
    currentUsername.value = '';
    Get.offAllNamed('/login');
  }
}