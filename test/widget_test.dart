import 'package:flutter_test/flutter_test.dart';
import 'package:praktikum_12_media/main.dart';
import 'package:praktikum_12_media/providers/laporan_provider.dart';
import 'package:provider/provider.dart';

void main() {
  testWidgets('simpan tanpa foto menampilkan pesan', (tester) async {
    await tester.pumpWidget(ChangeNotifierProvider(
      create: (_) => LaporanProvider(),
      child: const MyApp(),
    ));
    await tester.ensureVisible(find.text('Simpan Laporan'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Simpan Laporan'));
    await tester.pump();
    expect(find.text('Foto belum diambil'), findsOneWidget);
  });
}
