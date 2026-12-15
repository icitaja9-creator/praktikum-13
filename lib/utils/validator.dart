// Praktik 18 - assert hanya aktif di mode debug.
int bagi(int a, int b) {
  assert(b != 0, 'Pembagi tidak boleh nol');
  return a ~/ b;
}
