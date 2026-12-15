import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

class SimpleCounter extends StatefulWidget {
  const SimpleCounter({super.key});

  @override
  State<SimpleCounter> createState() => _SimpleCounterState();
}

class _SimpleCounterState extends State<SimpleCounter> {
  int counter = 0;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: Scaffold(
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text('$counter', key: const Key('counterText')),
              ElevatedButton(
                key: const Key('tambahButton'),
                onPressed: () => setState(() => counter++),
                child: const Text('Tambah'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

void main() {
  testWidgets('Counter bertambah saat tombol ditekan',
      (WidgetTester tester) async {
    await tester.pumpWidget(const SimpleCounter());

    // Cek awal
    expect(find.text('0'), findsOneWidget);

    // Tekan tombol
    await tester.tap(find.byKey(const Key('tambahButton')));
    await tester.pump();

    // Cek hasil
    expect(find.text('1'), findsOneWidget);

    // Tekan lagi
    await tester.tap(find.byKey(const Key('tambahButton')));
    await tester.pump();
    expect(find.text('2'), findsOneWidget);
  });
}
