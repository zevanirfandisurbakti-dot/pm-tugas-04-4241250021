import 'package:pm_tugas_04_4241250021/sistem_parkir.dart';

Future<void> main() async {
  final parkiran = Parkiran(kapasitas: 3);
  final langgananAktivitas = parkiran.aktivitas.listen(
    (pesan) => print('[AKTIVITAS] $pesan'),
  );
  final sekarang = DateTime.now();

  final mobil = Mobil(
    nomorPolisi: 'B 1234 CD',
    waktuMasuk: sekarang.subtract(const Duration(hours: 2, minutes: 10)),
  );
  final motor = Motor(
    nomorPolisi: 'B 5678 EF',
    waktuMasuk: sekarang.subtract(const Duration(hours: 1)),
  );
  final truk = Truk(
    nomorPolisi: 'D 9012 GH',
    waktuMasuk: sekarang.subtract(const Duration(hours: 3)),
  );
  final mobilAnggota = MobilAnggota(
    nomorPolisi: 'F 3456 IJ',
    waktuMasuk: sekarang.subtract(const Duration(hours: 2)),
  );

  try {
    print('SISTEM PARKIR KAMPUS');
    print('Kapasitas parkir: ${parkiran.kapasitas} kendaraan');

    final kendaraanAwal = <Kendaraan>[mobil, motor, truk];
    for (final kendaraan in kendaraanAwal) {
      await parkiran.masuk(kendaraan);
    }

    try {
      await parkiran.masuk(mobilAnggota);
    } on ParkirPenuh catch (error) {
      print('Peringatan: $error');
    }

    await parkiran.keluar(truk.nomorPolisi, waktuKeluar: sekarang);
    await parkiran.masuk(mobilAnggota);

    print('\nRincian kendaraan keluar:');
    await parkiran.keluar(mobil.nomorPolisi, waktuKeluar: sekarang);
    await parkiran.keluar(motor.nomorPolisi, waktuKeluar: sekarang);
    await parkiran.keluar(mobilAnggota.nomorPolisi, waktuKeluar: sekarang);

    await Future<void>.delayed(Duration.zero);
    print('\nTotal pendapatan parkir: Rp${parkiran.totalPendapatan}');
  } finally {
    await langgananAktivitas.cancel();
    await parkiran.tutup();
  }
}
