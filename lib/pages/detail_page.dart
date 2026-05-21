import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/app_controller.dart';
import '../models/food_model.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:flutter/services.dart';

class DetailPage extends StatefulWidget {
  const DetailPage({super.key});

  @override
  State<DetailPage> createState() => _DetailPageState();
}

class _DetailPageState extends State<DetailPage> {
  final AppController controller = Get.find<AppController>();
  late String mealId;
  
  // 🛠️ FIX 1: Amankan Future di tingkat State agar tidak re-fetch saat rebuild
  late Future<MealModel?> _mealFuture;

  @override
  void initState() {
    super.initState();
    mealId = Get.parameters['idMeal'] ?? '';
    
    // Inisialisasi future di sini (hanya dieksekusi 1 kali saat page dibuka)
    _mealFuture = controller.fetchMealDetails(mealId);
  }

  Future<void> _launchUrl(String? urlString) async {
    if (urlString == null || urlString.isEmpty) {
      Get.snackbar("Error", "URL tidak tersedia untuk makanan ini.",
          snackPosition: SnackPosition.BOTTOM);
      return;
    }

    final Uri url = Uri.parse(urlString);
    try {
      if (await canLaunchUrl(url)) {
        await launchUrl(url, mode: LaunchMode.externalApplication);
      } else {
        Get.snackbar("Error", "Tidak dapat membuka URL: $urlString",
            snackPosition: SnackPosition.BOTTOM);
      }
    } on PlatformException catch (e) {
      Get.snackbar("Error", "Gagal membuka URL: ${e.message}",
          snackPosition: SnackPosition.BOTTOM);
    }
  }

  void _copyToClipboard(String? text) {
    if (text == null || text.isEmpty) {
      Get.snackbar("Error", "Tidak ada teks untuk disalin.",
          snackPosition: SnackPosition.BOTTOM);
      return;
    }

    Clipboard.setData(ClipboardData(text: text)).then((_) {
      Get.snackbar("Sukses", "Text instruksi berhasil disalin ke clipboard!",
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.green.withValues(alpha: 0.8),
          colorText: Colors.white);
    }).catchError((e) {
      Get.snackbar("Error", "Gagal menyalin teks: $e",
          snackPosition: SnackPosition.BOTTOM);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Detail Makanan", style: TextStyle(color: Colors.white)),
        backgroundColor: Colors.blue,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: FutureBuilder<MealModel?>(
        future: _mealFuture, // 🛠️ FIX 2: Menggunakan variabel mengunci state future
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError || !snapshot.hasData || snapshot.data == null) {
            return const Center(child: Text("Gagal memuat detail makanan."));
          }

          final meal = snapshot.data!;

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Image.network(
                    meal.strMealThumb,
                    width: double.infinity,
                    height: 250,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) =>
                        const Icon(Icons.broken_image, size: 80),
                  ),
                ),
                const SizedBox(height: 16),

                // 🛠️ OPTIMASI 3: Row untuk Judul + Tombol Favorit (Hasil Tes TDD Hive)
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        meal.strMeal,
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    // Widget reaktif memantau status database Hive lokal
                    Obx(() {
                      final isFav = controller.isFavorite(meal.idMeal);
                      return IconButton(
                        icon: Icon(
                          isFav ? Icons.favorite : Icons.favorite_border,
                          color: isFav ? Colors.red : Colors.grey,
                          size: 30,
                        ),
                        onPressed: () => controller.toggleFavorite(meal),
                      );
                    }),
                  ],
                ),
                const SizedBox(height: 8),

                Text(
                  "Category: ${meal.strCategory ?? '-'}",
                  style: const TextStyle(fontSize: 16, color: Colors.grey),
                ),
                const SizedBox(height: 4),
                Text(
                  "Area: ${meal.strArea ?? '-'}",
                  style: const TextStyle(fontSize: 16, color: Colors.grey),
                ),
                const SizedBox(height: 16),

                const Text(
                  "Instructions:",
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                Text(
                  meal.strInstructions ?? "No instructions available.",
                  style: const TextStyle(fontSize: 14, height: 1.5),
                  textAlign: TextAlign.justify,
                ),
                const SizedBox(height: 24),
                
                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: () => _launchUrl(meal.strSource),
                        style: ElevatedButton.styleFrom(backgroundColor: Colors.blue, foregroundColor: Colors.white),
                        icon: const Icon(Icons.link),
                        label: const Text("Resep Asli"),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: () => _copyToClipboard(meal.strInstructions),
                        style: ElevatedButton.styleFrom(backgroundColor: Colors.grey[200], foregroundColor: Colors.black87),
                        icon: const Icon(Icons.copy),
                        label: const Text("Salin Instruksi"),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}