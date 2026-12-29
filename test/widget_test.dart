import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:myportofolio_mobile/main.dart';
import 'package:myportofolio_mobile/menu.dart';

void main() {
  testWidgets('Profil dan warna setiap aksi sesuai', (tester) async {
    await tester.pumpWidget(const MyApp());
    expect(find.byType(InfoCard), findsNWidgets(3));
    for (final value in [
      '2506623925',
      'Muhammad Fatahillah Widodo',
      'PBP C',
    ]) {
      expect(find.text(value), findsOneWidget);
    }

    final cards = tester.widgetList<ItemCard>(find.byType(ItemCard)).toList();
    expect(cards.length, 3);
    expect(cards.map((card) => card.item.color).toSet().length, 3);
    for (final card in cards) {
      final surface = tester.widget<Material>(
        find.descendant(
          of: find.byWidget(card),
          matching: find.byType(Material),
        ),
      );
      expect(surface.color, card.item.color);
    }
  });

  for (final name in ['Lihat Proyek', 'Tambah Proyek', 'Logout']) {
    testWidgets('SnackBar untuk $name', (tester) async {
      await tester.pumpWidget(const MyApp());
      await tester.ensureVisible(find.text(name));
      await tester.tap(find.text(name));
      await tester.pumpAndSettle();
      expect(find.text('Kamu telah menekan tombol $name!'), findsOneWidget);
    });
  }

  testWidgets('Profil tetap terbaca pada layar ponsel sempit', (tester) async {
    await tester.binding.setSurfaceSize(const Size(320, 640));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(const MyApp());
    expect(find.text('Muhammad Fatahillah Widodo'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
