import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jelajah_kerinci/models/rencana_trip_model.dart';
import 'package:jelajah_kerinci/utils/formatter.dart';
import 'package:jelajah_kerinci/utils/validator.dart';
import 'package:jelajah_kerinci/widgets/state_view.dart';

/// Pengujian otomatis (fitur pengayaan). Jalankan: flutter test
void main() {
  group('RencanaTripModel', () {
    test('toMap lalu fromMap menghasilkan data yang sama', () {
      final asli = RencanaTripModel(
        id: 1,
        destinasiId: 2,
        namaDestinasi: 'Danau Kaco',
        tanggalRencana: DateTime(2026, 12, 24),
        jumlahOrang: 4,
        estimasiBudget: 400000,
        catatan: 'Bawa jaket',
        createdAt: DateTime(2026, 12, 11),
      );
      final hasil = RencanaTripModel.fromMap(asli.toMap());

      expect(hasil.namaDestinasi, 'Danau Kaco');
      expect(hasil.tanggalRencana, DateTime(2026, 12, 24));
      expect(hasil.jumlahOrang, 4);
      expect(hasil.budgetPerOrang, 100000);
    });
  });

  group('Validator', () {
    test('nama destinasi kosong ditolak', () {
      expect(Validator.wajibIsi('', 'Nama destinasi'), isNotNull);
      expect(Validator.wajibIsi('Danau Kaco', 'Nama destinasi'), isNull);
    });

    test('jumlah orang harus angka positif', () {
      expect(Validator.angkaPositif('0', 'Jumlah orang'), isNotNull);
      expect(Validator.angkaPositif('abc', 'Jumlah orang'), isNotNull);
      expect(Validator.angkaPositif('3', 'Jumlah orang'), isNull);
    });

    test('catatan boleh kosong', () {
      expect(Validator.catatan(''), isNull);
      expect(Validator.catatan('ok'), isNotNull);
    });
  });

  test('formatRupiah memberi titik ribuan', () {
    expect(formatRupiah(250000), 'Rp 250.000');
    expect(formatRupiah(0), 'Gratis');
  });

  testWidgets('StateView menampilkan judul dan tombol aksi', (tester) async {
    var ditekan = false;
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: StateView(
          ikon: Icons.info,
          judul: 'Belum ada rencana trip',
          pesan: 'Tambah rencana pertama',
          labelAksi: 'Buat rencana',
          onAksi: () => ditekan = true,
        ),
      ),
    ));

    expect(find.text('Belum ada rencana trip'), findsOneWidget);
    await tester.tap(find.text('Buat rencana'));
    expect(ditekan, isTrue);
  });
}
