import 'dart:async';

abstract class Kendaraan {
  Kendaraan({
    required String nomorPolisi,
    required this.waktuMasuk,
  }) : nomorPolisi = nomorPolisi.trim().toUpperCase() {
    if (this.nomorPolisi.isEmpty) {
      throw ArgumentError.value(nomorPolisi, 'nomorPolisi', 'Tidak boleh kosong.');
    }
  }

  final String nomorPolisi;
  final DateTime waktuMasuk;

  int get tarifPerJam;

  int hitungBiayaParkir(DateTime waktuKeluar) {
    final durasi = waktuKeluar.difference(waktuMasuk);
    if (durasi.isNegative) {
      throw ArgumentError.value(
        waktuKeluar,
        'waktuKeluar',
        'Tidak boleh lebih awal daripada waktu masuk.',
      );
    }

    final totalMikrodetik = durasi.inMicroseconds;
    final jamPenuh = totalMikrodetik ~/ Duration.microsecondsPerHour;
    final adaSisa = totalMikrodetik % Duration.microsecondsPerHour != 0;
    final jumlahJam = jamPenuh == 0 ? 1 : jamPenuh + (adaSisa ? 1 : 0);
    return jumlahJam * tarifPerJam;
  }
}

mixin DiskonAnggota on Kendaraan {
  @override
  int hitungBiayaParkir(DateTime waktuKeluar) {
    final biayaNormal = super.hitungBiayaParkir(waktuKeluar);
    return biayaNormal * 90 ~/ 100;
  }
}

class Mobil extends Kendaraan {
  Mobil({required super.nomorPolisi, required super.waktuMasuk});

  @override
  int get tarifPerJam => 5000;
}

class Motor extends Kendaraan {
  Motor({required super.nomorPolisi, required super.waktuMasuk});

  @override
  int get tarifPerJam => 3000;
}

class Truk extends Kendaraan {
  Truk({required super.nomorPolisi, required super.waktuMasuk});

  @override
  int get tarifPerJam => 10000;
}

class MobilAnggota extends Mobil with DiskonAnggota {
  MobilAnggota({required super.nomorPolisi, required super.waktuMasuk});
}

class ParkirPenuh implements Exception {
  const ParkirPenuh(this.kapasitas);

  final int kapasitas;

  @override
  String toString() => 'Parkiran penuh (kapasitas $kapasitas kendaraan).';
}

class Parkiran {
  Parkiran({
    required this.kapasitas,
    this.waktuPalang = const Duration(milliseconds: 300),
  }) {
    if (kapasitas < 1) {
      throw ArgumentError.value(kapasitas, 'kapasitas', 'Harus lebih dari 0.');
    }
    if (waktuPalang.isNegative) {
      throw ArgumentError.value(waktuPalang, 'waktuPalang', 'Tidak boleh negatif.');
    }
  }

  final int kapasitas;
  final Duration waktuPalang;
  final Map<String, Kendaraan> _kendaraanAktif = {};
  final StreamController<String> _aktivitasController =
      StreamController<String>.broadcast();
  int _totalPendapatan = 0;
  bool _ditutup = false;

  Stream<String> get aktivitas => _aktivitasController.stream;
  int get jumlahKendaraan => _kendaraanAktif.length;
  int get totalPendapatan => _totalPendapatan;
  Map<String, Kendaraan> get kendaraanAktif =>
      Map<String, Kendaraan>.unmodifiable(_kendaraanAktif);

  Future<void> masuk(Kendaraan kendaraan) async {
    _pastikanTerbuka();
    _pastikanBelumTerparkir(kendaraan.nomorPolisi);
    await Future<void>.delayed(waktuPalang);
    _pastikanTerbuka();
    _pastikanBelumTerparkir(kendaraan.nomorPolisi);

    if (_kendaraanAktif.length >= kapasitas) {
      _terbitkan('Kendaraan ${kendaraan.nomorPolisi} ditolak: parkiran penuh.');
      throw ParkirPenuh(kapasitas);
    }

    _kendaraanAktif[kendaraan.nomorPolisi] = kendaraan;
    _terbitkan('Kendaraan ${kendaraan.nomorPolisi} masuk.');
  }

  Future<int> keluar(
    String nomorPolisi, {
    DateTime? waktuKeluar,
  }) async {
    _pastikanTerbuka();
    final nomor = nomorPolisi.trim().toUpperCase();
    if (nomor.isEmpty) {
      throw ArgumentError.value(nomorPolisi, 'nomorPolisi', 'Tidak boleh kosong.');
    }

    final kendaraan = _kendaraanAktif[nomor];
    if (kendaraan == null) {
      throw StateError('Kendaraan $nomor tidak ditemukan di parkiran.');
    }

    final waktu = waktuKeluar ?? DateTime.now();
    final biaya = kendaraan.hitungBiayaParkir(waktu);
    await Future<void>.delayed(waktuPalang);
    _pastikanTerbuka();
    if (!identical(_kendaraanAktif[nomor], kendaraan)) {
      throw StateError('Kendaraan $nomor sudah tidak berada di parkiran.');
    }

    _kendaraanAktif.remove(nomor);
    _totalPendapatan += biaya;
    _terbitkan('Kendaraan $nomor keluar. Biaya parkir: Rp$biaya.');
    return biaya;
  }

  Future<void> tutup() async {
    if (_ditutup) return;
    _ditutup = true;
    await _aktivitasController.close();
  }

  void _pastikanTerbuka() {
    if (_ditutup) {
      throw StateError('Layanan parkir sudah ditutup.');
    }
  }

  void _pastikanBelumTerparkir(String nomorPolisi) {
    if (_kendaraanAktif.containsKey(nomorPolisi)) {
      throw StateError('Kendaraan $nomorPolisi sudah berada di parkiran.');
    }
  }

  void _terbitkan(String pesan) {
    _aktivitasController.add(pesan);
  }
}
