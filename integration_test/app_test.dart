import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:praktikum_12_media/main.dart' as app;

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('beranda, daftar laporan, kembali', (tester) async {
    app.main();
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Daftar Laporan'));
    await tester.pumpAndSettle();
    expect(find.text('Belum ada laporan'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('Laporan Media'), findsOneWidget);
  });
}
