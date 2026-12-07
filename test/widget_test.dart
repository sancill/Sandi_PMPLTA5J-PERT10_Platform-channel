import 'package:battery_level_native_toast/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('Menampilkan kontrol utama dan layar About NIM + Nama', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MyApp());

    expect(find.text('Cek Level Baterai (Native)'), findsOneWidget);
    expect(find.text('Tampilkan Native Toast'), findsOneWidget);
    expect(find.text('2411500011 - Sandi Kurniawan'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.info_outline));
    await tester.pumpAndSettle();

    expect(find.text('About Aplikasi'), findsOneWidget);
    expect(find.text('2411500011 - Sandi Kurniawan'), findsOneWidget);
    expect(find.text('1.0.1+2'), findsOneWidget);
    expect(find.text('com.a2411500011.battery'), findsOneWidget);
  });
}
