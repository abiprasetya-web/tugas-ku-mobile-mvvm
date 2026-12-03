// Smoke test: aplikasi bisa ter-build, halaman utama + navigasi bawah muncul.

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tugas_ku_mobile/main.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('Aplikasi ter-build dan menampilkan beranda TugasKu',
      (tester) async {
    await tester.pumpWidget(const TugasKuApp());

    // Biarkan seed data awal + load selesai.
    await tester.pumpAndSettle(const Duration(milliseconds: 100));

    expect(find.text('TugasKu Mobile'), findsWidgets);
    expect(find.text('Today'), findsWidgets);
    expect(find.text('Upcoming'), findsWidgets);
    expect(find.text('Smart Capture'), findsWidgets);
    expect(find.text('Courses'), findsWidgets);
  });

  testWidgets('Menavigasi ke tab Upcoming lewat bottom nav',
      (tester) async {
    await tester.pumpWidget(const TugasKuApp());
    await tester.pumpAndSettle(const Duration(milliseconds: 100));

    await tester.tap(find.text('Upcoming'));
    await tester.pumpAndSettle(const Duration(milliseconds: 100));

    // Teks empty state Upcoming muncul (belum ada tugas).
    expect(find.text('Belum ada tugas mendatang'), findsOneWidget);
  });

  testWidgets('Menavigasi ke tab Courses dan menampilkan seed awal',
      (tester) async {
    await tester.pumpWidget(const TugasKuApp());
    await tester.pumpAndSettle(const Duration(milliseconds: 100));

    await tester.tap(find.text('Courses'));
    await tester.pumpAndSettle(const Duration(milliseconds: 100));

    // Mata kuliah seed tampil.
    expect(find.text('Pemrograman Mobile'), findsOneWidget);
    expect(find.text('Basis Data'), findsOneWidget);
  });
}
