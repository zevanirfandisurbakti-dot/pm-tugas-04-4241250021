# Tugas Rutin 4: Sistem Parkir Kampus (Console)

## Identitas

- Nama: Zevan Irfandi Surbakti
- NIM: 4241250021
- Kelas: PSIK24C

## Deskripsi

Program console Dart yang mensimulasikan sistem parkir kampus. Kendaraan masuk
dan keluar melalui palang otomatis dengan `Future.delayed`; biaya dihitung
berdasarkan jenis kendaraan dan durasi parkir, sedangkan aktivitas disiarkan
melalui `Stream` broadcast untuk ditampilkan di pos jaga.

Dari folder proyek `tugas_rutin_04`, jalankan:

```powershell
dart pub get
dart run
dart test
```

## Diagram Kelas

```mermaid
classDiagram
  class Kendaraan {
    <<abstract>>
    +String nomorPolisi
    +DateTime waktuMasuk
    +int tarifPerJam
    +hitungBiayaParkir(DateTime) int
  }
  class Mobil
  class Motor
  class Truk
  class MobilAnggota
  class DiskonAnggota {
    <<mixin>>
    +hitungBiayaParkir(DateTime) int
  }
  class Parkiran {
    -Map kendaraanAktif
    -int totalPendapatan
    +Stream aktivitas
    +masuk(Kendaraan) Future
    +keluar(String) Future
  }
  class ParkirPenuh {
    <<exception>>
    +int kapasitas
  }
  Kendaraan <|-- Mobil
  Kendaraan <|-- Motor
  Kendaraan <|-- Truk
  Mobil <|-- MobilAnggota
  DiskonAnggota .. MobilAnggota : diterapkan
  Parkiran o-- Kendaraan
  Parkiran ..> ParkirPenuh : melempar
```

## Tangkapan Layar Keluaran

Jalankan program dan simpan tangkapan layar terminal sebagai
![Keluaran program](screenshot/keluaran.png)

<img width="606" height="412" alt="image" src="https://github.com/user-attachments/assets/93bb0d3b-c67e-4b84-88a6-927b0c2e1704" />


## Penjelasan (enkapsulasi, polimorfisme, async)

**Enkapsulasi.** Kelas `Parkiran` menyimpan kendaraan aktif dan pendapatan pada
field privat `_kendaraanAktif` dan `_totalPendapatan`. Perubahan dilakukan
melalui method `masuk()` dan `keluar()` agar aturan kapasitas dan pembayaran
tetap diperiksa. Getter `kendaraanAktif` memberikan salinan yang tidak dapat
diubah, sedangkan jumlah kendaraan dan pendapatan dapat dibaca lewat getter.

**Polimorfisme.** Kelas `Mobil`, `Motor`, dan `Truk` mewarisi kelas abstrak
`Kendaraan` dengan tarif berbeda. Program menyimpan ketiganya sebagai
`List<Kendaraan>` dan perhitungan `hitungBiayaParkir()` memakai tarif objek
masing-masing. `MobilAnggota` menerapkan mixin `DiskonAnggota` untuk mendapat
diskon 10 persen. Durasi parkir dibulatkan ke atas dengan minimum satu jam.

**Async.** Method `masuk()` dan `keluar()` memakai `Future.delayed` untuk
mensimulasikan palang otomatis. Setiap kejadian dikirim lewat
`StreamController.broadcast()` dan diterima listener di program utama.
`Future.delayed(Duration.zero)` memberi kesempatan event stream terakhir
ditampilkan sebelum total pendapatan dicetak.

## Pernyataan Penggunaan AI

Saya menggunakan Copilot SDK di VS Code untuk membantu merancang implementasi,
meninjau kesesuaian program dengan persyaratan, dan menyusun draf dokumentasi.
Saya menjalankan program dan tes untuk memeriksa perilaku sistem parkir.
