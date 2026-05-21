import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/app_controller.dart';
import '../models/food_model.dart';

class FavoritePage extends StatelessWidget {
  const FavoritePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Favorite Meals", style: TextStyle(color: Colors.white)),
        backgroundColor: Colors.redAccent,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: GetBuilder<AppController>(
        builder: (auth) {
          final List<MealModel> favorites = auth.getFavoriteMeals();

          if (favorites.isEmpty) {
            return const Center(
              child: Text(
                "Belum ada makanan favorit.",
                style: TextStyle(fontSize: 16, color: Colors.grey),
              ),
            );
          }

          return ListView.builder(
            itemCount: favorites.length,
            itemBuilder: (context, index) {
              final meal = favorites[index];
              return Card(
                margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                elevation: 2,
                child: ListTile(
                  leading: ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: Image.network(
                      meal.strMealThumb,
                      width: 50,
                      height: 50,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) =>
                          const Icon(Icons.broken_image, size: 40),
                    ),
                  ),
                  title: Text(
                    meal.strMeal,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: Text(
                    meal.strCategory ?? "Kategori tidak diketahui",
                  ),
                  trailing: IconButton(
                    icon: const Icon(Icons.delete, color: Colors.red),
                    onPressed: () {
                      // Aksi hapus data 
                      auth.toggleFavorite(meal);
                      
                      // Jika update() sudah ditaruh di dalam controller, baris di bawah ini bisa dihapus:
                      auth.update(); 

                      Get.snackbar(
                        "Removed",
                        "${meal.strMeal} dihapus dari favorit",
                        snackPosition: SnackPosition.BOTTOM,
                        backgroundColor: Colors.red.withValues(alpha: 0.9),
                        colorText: Colors.white,
                        margin: const EdgeInsets.all(10),
                      );
                    },
                  ),
                  onTap: () async {
                    // Berpindah ke detail dan otomatis refresh saat kembali
                    await Get.toNamed('/meal/${meal.idMeal}');
                    auth.update(); 
                  },
                ),
              );
            },
          );
        },
      ),
    );
  }
}