import 'package:pm_tugas_04_4241250021/sistem_parkir.dart';
import 'package:test/test.dart';

void main() {
  final waktuMasuk = DateTime(2026, 1, 1, 8);

  group('perhitungan biaya kendaraan', () {
    test('membulatkan durasi ke atas dan mengenakan minimum satu jam', () {
      final mobil = Mobil(nomorPolisi: 'B 1234 CD', waktuMasuk: waktuMasuk);

      expect(mobil.hitungBiayaParkir(waktuMasuk), 5000);
      expect(
        mobil.hitungBiayaParkir(waktuMasuk.add(const Duration(hours: 1))),
        5000,
      );
      expect(
        mobil.hitungBiayaParkir(
          waktuMasuk.add(const Duration(hours: 1, minutes: 1)),
        ),
        10000,
      );
    });

    test('menggunakan tarif per jenis dan diskon anggota 10 persen', () {
      final motor = Motor(nomorPolisi: 'B 2222 CD', waktuMasuk: waktuMasuk);
      final truk = Truk(nomorPolisi: 'B 3333 CD', waktuMasuk: waktuMasuk);
      final anggota = MobilAnggota(
        nomorPolisi: 'B 4444 CD',
        waktuMasuk: waktuMasuk,
      );
      final waktuKeluar = waktuMasuk.add(const Duration(hours: 2));

      expect(motor.hitungBiayaParkir(waktuKeluar), 6000);
      expect(truk.hitungBiayaParkir(waktuKeluar), 20000);
      expect(anggota.hitungBiayaParkir(waktuKeluar), 9000);
    });

    test('menolak waktu keluar yang lebih awal dari waktu masuk', () {
      final mobil = Mobil(nomorPolisi: 'B 1234 CD', waktuMasuk: waktuMasuk);

      expect(
        () => mobil.hitungBiayaParkir(
          waktuMasuk.subtract(const Duration(seconds: 1)),
        ),
        throwsArgumentError,
      );
    });
  });

  group('layanan parkiran', () {
    test('menolak kendaraan saat penuh dan mempertahankan kendaraan aktif', () async {
      final parkiran = Parkiran(kapasitas: 1, waktuPalang: Duration.zero);
      addTearDown(parkiran.tutup);
      final kendaraanPertama = Mobil(
        nomorPolisi: 'B 1234 CD',
        waktuMasuk: waktuMasuk,
      );
      final kendaraanKedua = Motor(
        nomorPolisi: 'B 5678 EF',
        waktuMasuk: waktuMasuk,
      );

      await parkiran.masuk(kendaraanPertama);

      await expectLater(parkiran.masuk(kendaraanKedua), throwsA(isA<ParkirPenuh>()));
      expect(parkiran.jumlahKendaraan, 1);
      expect(parkiran.kendaraanAktif.keys, contains('B 1234 CD'));
    });

    test('menyiarkan aktivitas ke pelanggan dan mengakumulasi pendapatan', () async {
      final parkiran = Parkiran(kapasitas: 2, waktuPalang: Duration.zero);
      addTearDown(parkiran.tutup);
      final aktivitasPertama = <String>[];
      final aktivitasKedua = <String>[];
      final langgananPertama = parkiran.aktivitas.listen(aktivitasPertama.add);
      final langgananKedua = parkiran.aktivitas.listen(aktivitasKedua.add);
      addTearDown(langgananPertama.cancel);
      addTearDown(langgananKedua.cancel);
      final mobil = Mobil(nomorPolisi: 'B 1234 CD', waktuMasuk: waktuMasuk);

      await parkiran.masuk(mobil);
      final biaya = await parkiran.keluar(
        mobil.nomorPolisi,
        waktuKeluar: waktuMasuk.add(const Duration(hours: 2)),
      );
      await Future<void>.delayed(Duration.zero);

      expect(biaya, 10000);
      expect(parkiran.totalPendapatan, 10000);
      expect(parkiran.jumlahKendaraan, 0);
      expect(aktivitasPertama, hasLength(2));
      expect(aktivitasKedua, aktivitasPertama);
      expect(aktivitasPertama.first, contains('masuk'));
      expect(aktivitasPertama.last, contains('keluar'));
    });
  });
}
