# Aplikasi Rapor Sekolah Dasar (UAS Pemrograman Mobile)

**Mahasiswa:** 2401020071 – I Made Sukarta  
**Mata kuliah:** Pemrograman Mobile (IF23P1903)

## Fitur
- CRUD data siswa (NIS, nama, kelas).
- CRUD mata pelajaran dan KKM.
- Input dan ubah nilai 3 tugas, UTS, dan UAS untuk setiap siswa/mapel.
- Perhitungan nilai akhir, predikat, dan status ketuntasan.
- Ranking kelas berdasarkan rata-rata nilai akhir; jika seri, rata-rata UAS lebih tinggi diutamakan.
- Rapor per siswa.
- Penyimpanan lokal SQLite, state management Provider, validasi form, serta unit test.

## Aturan nilai
Nilai akhir = 30% rata-rata tiga nilai tugas + 30% UTS + 40% UAS, dibulatkan ke bilangan bulat terdekat.
Predikat A (90–100), B (80–89), C (70–79), D (<70). Tuntas jika nilai akhir >= KKM.

## Menjalankan
Pastikan Flutter stable dan Dart 3 sudah terpasang. Ekstrak ZIP, buka folder proyek di VS Code/Android Studio, lalu jalankan:

```bash
flutter pub get
flutter test
flutter analyze
flutter run
```

Untuk Android, jalankan pada emulator atau perangkat fisik dengan USB debugging aktif.

## Struktur
```text
lib/
  logic/       # aturan bisnis murni Dart
  models/      # Student, Subject, Grade + map serialization
  providers/   # state management Provider
  screens/     # dashboard, siswa, mapel, input nilai, rapor
  services/    # SQLite
  widgets/     # komponen tampilan reusable
test/          # unit test aturan bisnis
```

## Catatan
- Database `rapor_sd.db` dibuat otomatis pada perangkat dan bertahan setelah aplikasi ditutup.
- Data nilai untuk pasangan siswa dan mata pelajaran bersifat satu record; input ulang akan memperbarui nilai sebelumnya.
- Hapus siswa/mapel juga menghapus nilai terkait.
- Jika ada error dependency saat `flutter pub get`, jalankan `flutter upgrade` untuk memperbarui Flutter stable, lalu ulangi perintah tersebut.
