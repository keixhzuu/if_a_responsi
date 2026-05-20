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
        title: const Text("Favorite Meals"),
        backgroundColor: Colors.redAccent,
      ),
      // PERBAIKAN UTAMA: Dibungkus GetBuilder supaya UI mendengarkan fungsi update() dari controller
      body: GetBuilder<AppController>(
        builder: (auth) {
          // Mengambil list data ter-update langsung di dalam builder
          final List<MealModel> favorites = auth.getFavoriteMeals();

          if (favorites.isEmpty) {
            return const Center(
              child: Text("Belum ada makanan favorit."),
            );
          }

          return ListView.builder(
            itemCount: favorites.length,
            itemBuilder: (context, index) {
              final meal = favorites[index];
              return Card(
                margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                child: ListTile(
                  leading: ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: Image.network(
                      meal.strMealThumb,
                      width: 50,
                      height: 50,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) =>
                          const Icon(Icons.broken_image),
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
                      // Menghapus data dari Hive & otomatis memicu refresh UI karena ada GetBuilder
                      auth.toggleFavorite(meal);
                      auth.update(); // Memanggil update() untuk refresh UI setelah toggle favorit
                      Get.snackbar(
                        "Removed",
                        "${meal.strMeal} dihapus dari favorit",
                        snackPosition: SnackPosition.BOTTOM,
                        backgroundColor: Colors.red,
                        colorText: Colors.white,
                      );
                    },
                  ),
                  onTap: () async {
                    // Berpindah ke detail dan menunggu re-update saat kembali
                    await Get.toNamed('/meal/${meal.idMeal}');
                    auth.update(); // Memanggil update() untuk refresh UI setelah kembali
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