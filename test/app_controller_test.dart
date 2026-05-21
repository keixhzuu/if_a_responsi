import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:hive_test/hive_test.dart';
import 'package:hive_flutter/hive_flutter.dart';

import 'package:lat_res2/controllers/app_controller.dart';
import 'package:lat_res2/models/food_model.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('AppController TDD Tests', () {
    setUp(() async {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(
            const MethodChannel('plugins.flutter.io/path_provider'),
            (MethodCall methodCall) async {
              if (methodCall.method == 'getApplicationDocumentsDirectory') {
                return '.';
              }
              return null;
            },
          );

      SharedPreferences.setMockInitialValues({});
      await setUpTestHive();
      Get.testMode = true;
    });

    tearDown(() async {
      await tearDownTestHive();
      Get.reset();
    });

    // =========================================================================
    // KELOMPOK UJI 1: VALIDASI LOGIN & SESSION
    // =========================================================================
    group('Fitur Autentikasi', () {
      testWidgets('GREEN: Login gagal jika password bukan 3 digit angka (NIM)', (
        WidgetTester tester,
      ) async {
        await tester.pumpWidget(
          GetMaterialApp(
            initialRoute: '/login',
            getPages: [
              GetPage(
                name: '/login',
                page: () => const Scaffold(body: Text('Login')),
              ),
              GetPage(
                name: '/home',
                page: () => const Scaffold(body: Text('Home')),
              ),
            ],
          ),
        );

        final controller = Get.put(AppController());

        // Aksi: Mengisi password salah
        await controller.login('melania', '1234');

        await tester.pump();
        await tester.pump(const Duration(seconds: 5));

        // Ekspektasi
        expect(controller.currentUsername.value, '');
      });

      testWidgets(
        'GREEN: Login sukses jika username diisi dan password tepat 3 digit angka',
        (WidgetTester tester) async {
          await tester.pumpWidget(
            GetMaterialApp(
              initialRoute: '/login',
              getPages: [
                GetPage(
                  name: '/login',
                  page: () => const Scaffold(body: Text('Login')),
                ),
                GetPage(
                  name: '/home',
                  page: () => const Scaffold(body: Text('Home')),
                ),
              ],
            ),
          );

          final controller = Get.put(AppController());
          const String nimPassword = '123'; 

          // Amankan proses login menggunakan runAsync karena memicu pembukaan Box Hive di dalamnya
          await tester.runAsync(() async {
            await controller.login('melania', nimPassword);
          });

          await tester.pump(const Duration(milliseconds: 500));

          expect(controller.currentUsername.value, 'melania');

          final prefs = await SharedPreferences.getInstance();
          expect(prefs.getBool('isLoggedIn'), true);
          expect(prefs.getString('username'), 'melania');
        },
      );
    });

    // =========================================================================
    // KELOMPOK UJI 2: MANAJEMEN FAVORIT (HIVE) & SESSION LOGOUT
    // =========================================================================
    group('Fitur Makanan Favorit (Hive)', () {
      final dummyMeal = MealModel(
        idMeal: '52772',
        strMeal: 'Teriyaki Chicken Casserole',
        strMealThumb:
            'https://www.themealdb.com/images/media/meals/wvpsxx1468256321.jpg',
        strCategory: 'Chicken',
        strArea: 'Japanese',
        strInstructions: 'Preheat oven...',
        strSource: 'https://example.com',
      );

      testWidgets(
        'GREEN: Makanan bisa ditambahkan ke favorit dan tersimpan di Hive',
        (WidgetTester tester) async {
          await tester.pumpWidget(
            GetMaterialApp(
              initialRoute: '/login',
              getPages: [
                GetPage(
                  name: '/login',
                  page: () => const Scaffold(body: Text('Login')),
                ),
                GetPage(
                  name: '/home',
                  page: () => const Scaffold(body: Text('Home')),
                ),
              ],
            ),
          );

          final controller = Get.put(AppController());
          controller.currentUsername.value = 'melania';
          
          // Membuka box tiruan dengan aman melalui runAsync
          await tester.runAsync(() async {
            controller.favoriteBox = await Hive.openBox('fav_melania');
          });

          expect(controller.isFavorite('52772'), false);

          // Aksi: Menjalankan toggle favorit asinkronus di dalam runAsync
          await tester.runAsync(() async {
            await controller.toggleFavorite(dummyMeal);
          });

          await tester.pump(const Duration(milliseconds: 500));

          // Ekspektasi
          expect(controller.isFavorite('52772'), true);

          final listFav = controller.getFavoriteMeals();
          expect(listFav.length, 1);
          expect(listFav.first.strMeal, 'Teriyaki Chicken Casserole');
        },
      );

      testWidgets(
        'GREEN: Makanan bisa dihapus dari favorit jika di-toggle dua kali',
        (WidgetTester tester) async {
          await tester.pumpWidget(
            GetMaterialApp(
              initialRoute: '/login',
              getPages: [
                GetPage(name: '/login', page: () => const Scaffold(body: Text('Login'))),
                GetPage(name: '/home', page: () => const Scaffold(body: Text('Home'))),
              ],
            ),
          );

          final controller = Get.put(AppController());
          controller.currentUsername.value = 'melania';

          await tester.runAsync(() async {
            controller.favoriteBox = await Hive.openBox('fav_melania');
          });

          // Toggle pertama: Menambahkan makanan ke favorit
          await tester.runAsync(() async {
            await controller.toggleFavorite(dummyMeal);
          });
          expect(controller.isFavorite('52772'), true);

          // Toggle kedua: Menghapus kembali dari favorit
          await tester.runAsync(() async {
            await controller.toggleFavorite(dummyMeal);
          });
          await tester.pump(const Duration(milliseconds: 500));

          // Ekspektasi: Data harus terhapus bersih dari Hive lokal
          expect(controller.isFavorite('52772'), false);
          expect(controller.getFavoriteMeals().length, 0);
        },
      );

      testWidgets(
        'GREEN: Clear session berhasil mengosongkan data login dan menutup Box Hive',
        (WidgetTester tester) async {
          await tester.pumpWidget(
            GetMaterialApp(
              initialRoute: '/login',
              getPages: [
                GetPage(name: '/login', page: () => const Scaffold(body: Text('Login'))),
                GetPage(name: '/home', page: () => const Scaffold(body: Text('Home'))),
              ],
            ),
          );

          final controller = Get.put(AppController());
          controller.currentUsername.value = 'melania';

          await tester.runAsync(() async {
            controller.favoriteBox = await Hive.openBox('fav_melania');
          });

          // Mengeset data session tiruan aktif terlebih dahulu
          final prefs = await SharedPreferences.getInstance();
          await prefs.setString('username', 'melania');
          await prefs.setBool('isLoggedIn', true);

          // Aksi: Melakukan logout
          await tester.runAsync(() async {
            await controller.clearSession();
          });
          await tester.pump(const Duration(milliseconds: 500));

          // 🛠️ PERBAIKAN: Diubah menjadi null karena prefs.clear() menghapus key secara total dari storage
          expect(controller.currentUsername.value, '');
          expect(prefs.getBool('isLoggedIn'), null); 
          expect(prefs.getString('username'), null);
        },
      );
    });
  });
}