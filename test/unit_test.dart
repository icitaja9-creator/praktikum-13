import 'package:flutter_test/flutter_test.dart';

int tambah(int a, int b) => a + b;
int kurang(int a, int b) => a - b;
double rataRata(List<int> nilai) {
  if (nilai.isEmpty) return 0;
  return nilai.reduce((a, b) => a + b) / nilai.length;
}

void main() {
  group('Fungsi tambah', () {
    test('positif + positif', () {
      expect(tambah(2, 3), 5);
    });
    test('negatif + positif', () {
      expect(tambah(-2, 3), 1);
    });
    test('nol + nol', () {
      expect(tambah(0, 0), 0);
    });
  });

  group('Fungsi kurang', () {
    test('5 - 3 = 2', () {
      expect(kurang(5, 3), 2);
    });
    test('3 - 5 = -2', () {
      expect(kurang(3, 5), -2);
    });
  });

  group('Fungsi rataRata', () {
    test('list kosong', () {
      expect(rataRata([]), 0);
    });
    test('list [10, 20, 30]', () {
      expect(rataRata([10, 20, 30]), 20);
    });
  });
}
