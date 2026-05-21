import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/app_controller.dart';
import '../models/food_model.dart';

class HomePage extends StatelessWidget {
  HomePage({super.key}) {
    // Memanggil API pertama kali menggunakan String kategori default dari controller
    controller.fetchMealsByCategory(controller.selectedCategory);
  }

  // Mencari instance controller yang sudah ada atau membuat baru jika belum di-inject
  final AppController controller = Get.put(AppController());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Obx(() => Text("Halo, ${controller.currentUsername.value}", style: const TextStyle(color: Colors.white))),
        backgroundColor: Colors.blue,
        iconTheme: const IconThemeData(color: Colors.white),
        actions: [
          IconButton(
            icon: const Icon(Icons.favorite),
            onPressed: () {
              Get.toNamed('/favorites');
            },
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () {
              controller.clearSession();
              Get.offAllNamed('/login');
              Get.snackbar("Logged Out", "Berhasil keluar dari akun", snackPosition: SnackPosition.BOTTOM);
            },
          ),
        ],
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.all(16),
            child: Text(
              "Makan Bang!",
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
          ),

          // PILIHAN KATEGORI
          GetBuilder<AppController>(
            builder: (auth) {
              return Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: auth.categories.map((category) {
                  bool isSelected = auth.selectedCategory == category;
                  return ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: isSelected ? Colors.blue : Colors.grey[300],
                      foregroundColor: isSelected ? Colors.white : Colors.black87,
                    ),
                    onPressed: () {
                      auth.selectedCategory = category;
                      auth.fetchMealsByCategory(category);
                    },
                    child: Text(category),
                  );
                }).toList(),
              );
            },
          ),
          const SizedBox(height: 10),

          // DAFTAR MAKANAN
          Expanded(
            child: GetBuilder<AppController>(
              builder: (auth) {
                if (auth.isLoading) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (auth.meals.isEmpty) {
                  return const Center(
                    child: Text("Tidak ada makanan ditemukan."),
                  );
                }

                return ListView.builder(
                  itemCount: auth.meals.length,
                  itemBuilder: (context, index) {
                    MealModel meal = auth.meals[index];
                    bool isFav = auth.isFavorite(meal.idMeal);

                    return Card(
                      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                      elevation: 2,
                      child: ListTile(
                        leading: ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: Image.network(
                            meal.strMealThumb,
                            width: 60,
                            height: 60,
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) =>
                                const Icon(Icons.broken_image),
                          ),
                        ),
                        title: Text(
                          meal.strMeal,
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        subtitle: Text(auth.selectedCategory),
                        trailing: IconButton(
                          icon: Icon(
                            isFav ? Icons.favorite : Icons.favorite_border,
                            color: isFav ? Colors.red : Colors.grey,
                          ),
                          onPressed: () {
                            bool akanDitambahkan = !isFav;
                            auth.toggleFavorite(meal);
                            auth.update(); 
                            
                            Get.snackbar(
                              akanDitambahkan ? "Added to Favorites" : "Removed from Favorites",
                              "${meal.strMeal} ${akanDitambahkan ? 'ditambahkan ke' : 'dihapus dari'} favorit",
                              snackPosition: SnackPosition.BOTTOM,
                              backgroundColor: akanDitambahkan ? Colors.green : Colors.red,
                              colorText: Colors.white,
                              duration: const Duration(seconds: 1),
                            );
                          },
                        ),
                        onTap: () async {
                          // 🛠️ FIX: Menggunakan async-await agar ketika kembali dari DetailPage, 
                          // halaman Home otomatis me-refresh tampilan ikon hatinya.
                          await Get.toNamed('/meal/${meal.idMeal}');
                          auth.update(); 
                        },
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}