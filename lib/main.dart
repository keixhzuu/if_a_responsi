import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:get/get.dart';
import 'controllers/app_controller.dart';
import 'pages/login_page.dart'; // 📌 Pastikan nama file ini sesuai (login_page.dart / login_view.dart)
import 'pages/home_page.dart';
import 'pages/detail_page.dart';
import 'pages/favorite_page.dart';

void main() async {
  // Menjamin semua widget binding Flutter siap sebelum inisialisasi pihak ketiga
  WidgetsFlutterBinding.ensureInitialized();
  
  // Inisialisasi database lokal Hive
  await Hive.initFlutter();


  runApp(const MainApp());
}

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Makanan App',
      
      // Mengunci AppController agar hidup di sepanjang siklus hidup aplikasi
      initialBinding: BindingsBuilder(() {
        Get.put(AppController());
      }),
      
      initialRoute: '/login',
      getPages: [
        GetPage(name: '/login', page: () => const LoginView()),
        GetPage(name: '/home', page: () => HomePage()),
        GetPage(name: '/favorites', page: () => const FavoritePage()),
        // Menangkap idMeal secara dinamis dari halaman Home/Favorite
        GetPage(name: '/meal/:idMeal', page: () => const DetailPage()),
      ],
    );
  }
}