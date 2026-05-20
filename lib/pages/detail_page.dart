import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/app_controller.dart';
import '../models/food_model.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:flutter/services.dart';

class DetailPage extends StatefulWidget {
  // Sesuai saran: Konstruktor sekarang bersih, tidak meminta 'meal' lagi sehingga main.dart bebas error!
  const DetailPage({super.key});

  @override
  State<DetailPage> createState() => _DetailPageState();
}

class _DetailPageState extends State<DetailPage> {
  // Mencari instance AppController yang sudah di-put di HomePage
  final AppController controller = Get.find<AppController>();
  late String mealId;

  @override
  void initState() {
    super.initState();
    // Menangkap parameter idMeal yang dikirim lewat URL rute GetX (misal: /meal/52772)
    mealId = Get.parameters['idMeal'] ?? '';
  }

  Future<void> _launchUrl(String? urlString) async {
    if (urlString == null || urlString.isEmpty) {
      Get.snackbar("Error", "URL tidak tersedia untuk makanan ini.");
      return;
    }

    final Uri url = Uri.parse(urlString);
    try {
      if (await canLaunchUrl(url)) {
        await launchUrl(url, mode: LaunchMode.externalApplication);
      } else {
        Get.snackbar("Error", "Tidak dapat membuka URL: $urlString");
      }
    } on PlatformException catch (e) {
      Get.snackbar("Error", "Gagal membuka URL: ${e.message}");
    }
  }

  void _copyToClipboard(String? text) {
    if (text == null || text.isEmpty) {
      Get.snackbar("Error", "Tidak ada teks untuk disalin.");
      return;
    }

    Clipboard.setData(ClipboardData(text: text))
        .then((_) {
          Get.snackbar("Sukses", "Teks berhasil disalin ke clipboard.");
        })
        .catchError((e) {
          Get.snackbar("Error", "Gagal menyalin teks: $e");
        });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Detail Makanan"),
        backgroundColor: Colors.blue,
      ),
      // Menggunakan FutureBuilder untuk mengambil detail makanan secara asinkron dari API
      body: FutureBuilder<MealModel?>(
        future: controller.fetchMealDetails(mealId),
        builder: (context, snapshot) {
          // 1. Kondisi ketika data sedang di-fetch/loading dari API
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          // 2. Kondisi jika terjadi error atau data kosong
          if (snapshot.hasError || !snapshot.hasData || snapshot.data == null) {
            return const Center(child: Text("Gagal memuat detail makanan."));
          }

          // 3. Data berhasil didapatkan, masukkan ke variabel 'meal'
          final meal = snapshot.data!;

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Menampilkan gambar makanan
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

                // Menampilkan nama makanan
                Text(
                  meal.strMeal,
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),

                // Menampilkan Kategori makanan
                Text(
                  "Category: ${meal.strCategory ?? '-'}",
                  style: const TextStyle(fontSize: 16),
                ),
                const SizedBox(height: 8),

                // Menampilkan Asal Negara makanan (strArea)
                Text(
                  "Area: ${meal.strArea ?? '-'}",
                  style: const TextStyle(fontSize: 16),
                ),
                const SizedBox(height: 16),

                // Menampilkan Instruksi Pembuatan (Aman dari null-safety)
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
                const SizedBox(height: 16),
                Row(
                  children: [
                    ElevatedButton.icon(
                      onPressed: () => _launchUrl(meal.strSource),
                      icon: const Icon(Icons.link),
                      label: const Text("Lihat Resep Asli"),
                    ),
                    const SizedBox(width: 12),
                    ElevatedButton.icon(
                      onPressed: () => _copyToClipboard(meal.strInstructions),
                      icon: const Icon(Icons.copy),
                      label: const Text("Salin Instruksi"),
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
