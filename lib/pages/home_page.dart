import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/app_controller.dart';
import '../models/food_model.dart';

class HomePage extends StatelessWidget {
  HomePage({super.key}) {
    // Memanggil API pertama kali menggunakan String biasa dari controller-mu
    controller.fetchMealsByCategory(controller.selectedCategory);
  }

  final AppController controller = Get.put(AppController());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        // currentUsername tetap menggunakan .value karena di controller-mu tipenya .obs
        title: Obx(() => Text("Halo , ${controller.currentUsername.value}")),
        backgroundColor: Colors.blue,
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
              Get.snackbar("Logged Out", "Berhasil keluar dari akun");
            },
          ),
        ],
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.all(10),
            child: Text(
              "Makan Bang!",
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
          ),

          // PILIHAN KATEGORI (Menggunakan GetBuilder karena selectedCategory bukan .obs)
          GetBuilder<AppController>(
            builder: (auth) {
              return Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: auth.categories.map((category) {
                  // Membandingkan String biasa tanpa .value
                  bool isSelected = auth.selectedCategory == category;
                  return ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: isSelected ? Colors.blue : Colors.grey,
                      foregroundColor: Colors.white,
                    ),
                    onPressed: () {
                      // Set kategori baru secara manual lalu panggil API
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

          // DAFTAR MAKANAN (Menggunakan GetBuilder mengikuti fungsi update() di controller-mu)
          Expanded(
            child: GetBuilder<AppController>(
              builder: (auth) {
                //bebas mau pakai nama apa saja, karena ini bukan .obs
                // Membaca boolean biasa tanpa .value
                if (auth.isLoading) {
                  return const Center(child: CircularProgressIndicator());
                }

                // Membaca List biasa tanpa .value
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
                      margin: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 6,
                      ),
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
                        // Subtitle menampilkan String biasa dari controller
                        subtitle: Text(auth.selectedCategory),

                        trailing: IconButton(
                          icon: Icon(
                            isFav ? Icons.favorite : Icons.favorite_border,
                            color: isFav ? Colors.red : Colors.grey,
                          ),
                          onPressed: () {
                            bool akanDitambahkan = !isFav;
                            auth.toggleFavorite(meal);
                            auth.update(); // Memanggil update() untuk refresh UI setelah toggle favorit
                            
                            Get.snackbar(
                              akanDitambahkan
                                  ? "Added to Favorites"
                                  : "Removed from Favorites",
                              "${meal.strMeal} ${akanDitambahkan ? 'ditambahkan ke' : 'dihapus dari'} favorit",
                              snackPosition: SnackPosition.BOTTOM,
                              backgroundColor: akanDitambahkan
                                  ? Colors.green
                                  : Colors.red,
                              colorText: Colors.white,
                              duration: const Duration(seconds: 1),
                            );
                          },
                        ),
                        onTap: () {
                          Get.toNamed('/meal/${meal.idMeal}');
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
