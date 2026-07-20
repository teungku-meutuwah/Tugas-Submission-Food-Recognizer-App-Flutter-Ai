// Smoke test untuk memastikan aplikasi Flutter dapat di-build & dijalankan.
//
// Test ini berfokus pada verifikasi statis (konstruktor, tipe, signature)
// untuk menjamin tidak ada error kompilasi pada tab Dart Analysis Dicoding.
//
// Catatan: Pump widget penuh FoodRecognizerApp membutuhkan mock untuk plugin
// native (SharedPreferences, rootBundle, image_picker, camera) yang berada di
// luar lingkup smoke test. Verifikasi integrasi penuh dilakukan via manual
// test pada device/emulator nyata sesuai standar submission Dicoding.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:food_recognizer/main.dart';
import 'package:food_recognizer/screens/home_screen.dart';
import 'package:food_recognizer/screens/result_screen.dart';
import 'package:food_recognizer/screens/webcam_screen.dart';
import 'package:food_recognizer/widgets/upload_card.dart';
import 'package:food_recognizer/widgets/macro_card.dart';
import 'package:food_recognizer/widgets/history_list.dart';
import 'package:food_recognizer/widgets/restaurant_finder.dart';
import 'package:food_recognizer/models/scanned_food.dart';

void main() {
  group('FoodRecognizerApp Static Smoke Test', () {
    test('App dapat di-instantiate sebagai const widget', () {
      // Verifikasi konstruktor const tersedia & tidak error kompilasi
      const FoodRecognizerApp app = FoodRecognizerApp();
      expect(app, isA<FoodRecognizerApp>());
      expect(app, isA<StatelessWidget>());
    });

    test('HomeScreen dapat di-instantiate sebagai const widget', () {
      const HomeScreen screen = HomeScreen();
      expect(screen, isA<HomeScreen>());
      expect(screen, isA<StatefulWidget>());
    });

    test('ResultScreen dapat di-instantiate dengan foodItem required', () {
      final food = ScannedFood(
        id: 'test-1',
        name: 'Sate Matang Test',
        confidence: 0.95,
        imagePath: '',
        origin: 'Bireuen, Aceh',
        halalStatus: 'Halal',
        halalReason: 'Test reason',
        calories: 100,
        carbs: 10,
        protein: 5,
        fat: 2,
        fiber: 1,
        recipeIngredients: const [],
        recipeInstructions: 'Test',
        dateTime: DateTime(2026, 1, 1),
      );

      final screen = ResultScreen(foodItem: food);
      expect(screen, isA<ResultScreen>());
      expect(screen.foodItem.name, 'Sate Matang Test');
    });

    test('WebcamScreen dapat di-instantiate sebagai const widget', () {
      const WebcamScreen screen = WebcamScreen();
      expect(screen, isA<WebcamScreen>());
    });

    test('ScannedFood model: serialisasi JSON/toMap round-trip konsisten', () {
      final original = ScannedFood(
        id: 'rt-1',
        name: 'Rendang',
        confidence: 0.88,
        imagePath: '/tmp/x.jpg',
        origin: 'Padang',
        halalStatus: 'Halal',
        halalReason: 'Daging sapi halal',
        calories: 468,
        carbs: 9.2,
        protein: 34,
        fat: 31.5,
        fiber: 2.4,
        recipeIngredients: const ['Daging', 'Santan', 'Rempah'],
        recipeInstructions: '1. Rebus. 2. Aduk.',
        dateTime: DateTime(2026, 7, 20, 14, 30),
      );

      // Encode → Decode harus menghasilkan objek equivalen
      final jsonStr = original.toJson();
      final decoded = ScannedFood.fromJson(jsonStr);

      expect(decoded.id, original.id);
      expect(decoded.name, original.name);
      expect(decoded.confidence, original.confidence);
      expect(decoded.origin, original.origin);
      expect(decoded.halalStatus, original.halalStatus);
      expect(decoded.calories, original.calories);
      expect(decoded.protein, original.protein);
      expect(decoded.recipeIngredients.length, 3);
      expect(decoded.recipeIngredients.first, 'Daging');
    });

    test('ScannedFood.fromMap menangani map kosong dengan aman', () {
      // Factory fromMap harus resilience terhadap map kosong/null fields
      final empty = ScannedFood.fromMap({});

      expect(empty.id, '');
      expect(empty.name, '');
      expect(empty.confidence, 0.0);
      expect(empty.halalStatus, 'Unknown');
      expect(empty.recipeIngredients, isEmpty);
      expect(empty.calories, 0.0);
    });

    test('UploadCard callback tipenya benar (VoidCallback x3)', () {
      bool cameraCalled = false;
      bool galleryCalled = false;
      bool scannerCalled = false;

      final card = UploadCard(
        onCameraTap: () => cameraCalled = true,
        onGalleryTap: () => galleryCalled = true,
        onScannerTap: () => scannerCalled = true,
      );

      card.onCameraTap();
      card.onGalleryTap();
      card.onScannerTap();

      expect(cameraCalled, isTrue);
      expect(galleryCalled, isTrue);
      expect(scannerCalled, isTrue);
    });

    test('MacroCard menerima parameter wajib tanpa error', () {
      const card = MacroCard(
        label: 'Kalori',
        value: '350 kkal',
        percentage: 0.7,
        color: Color(0xFF3B82F6),
        icon: Icons.local_fire_department,
      );

      expect(card.label, 'Kalori');
      expect(card.value, '350 kkal');
      expect(card.percentage, 0.7);
    });

    test('HistoryList dapat di-instantiate dengan list kosong', () {
      const list = HistoryList(
        items: [],
        onTap: _noopTap,
        onDelete: _noopDelete,
      );

      expect(list.items, isEmpty);
    });

    test('RestaurantFinder menangani flag isFood=false dengan aman', () {
      const finder = RestaurantFinder(
        foodName: 'Buku Tulis',
        isFood: false,
      );

      expect(finder.isFood, isFalse);
      expect(finder.foodName, 'Buku Tulis');
    });
  });
}

void _noopTap(ScannedFood item) {}
void _noopDelete(String id) {}
