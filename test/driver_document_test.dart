import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:ngangkot_mobile_pengemudi/models/driver_document.dart';

void main() {
  const limit = 2 * 1024 * 1024;

  test('Nama dan seluruh byte dokumen dipertahankan untuk unggahan', () async {
    for (final name in ['ktp.JPG', 'foto.sim.jpeg', 'SIM.png']) {
      final document = await DriverDocument.fromStream(
        name,
        Stream.fromIterable([
          Uint8List.fromList([1, 2]),
          Uint8List.fromList([3]),
        ]),
      );
      expect(document.name, name);
      expect(document.bytes, [1, 2, 3]);
    }
  });

  test('Batas 2 MB juga berlaku untuk file tanpa metadata ukuran', () async {
    final data = Uint8List(limit);
    final document =
        await DriverDocument.fromStream('sim.png', Stream.value(data));
    expect(document.bytes.length, limit);
    await expectLater(
      DriverDocument.fromStream(
          'ktp.jpg', Stream.fromIterable([data, Uint8List(1)])),
      throwsFormatException,
    );
  });

  test('Tolak dokumen kosong atau format selain JPG, JPEG dan PNG', () async {
    await expectLater(
      DriverDocument.fromStream('foto.png', const Stream.empty()),
      throwsFormatException,
    );
    for (final name in ['ktp.pdf', 'ktp.jpg.zip', 'png']) {
      await expectLater(
        DriverDocument.fromStream(name, Stream.value(Uint8List(1))),
        throwsFormatException,
      );
    }
  });
}
