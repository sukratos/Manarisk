# Aplikasi Manajemen Risiko Pemerintah Daerah (SPIP Terintegrasi BPKP)

Aplikasi lintas platform berbasis **Flutter** (**Android `.apk`**, **Web**, dan **Windows `.exe`**) yang dirancang mengikuti struktur kertas kerja `MR.xlsx` (Lampiran 5 BPKP — Form 1.a hingga Form 10, KKKA, Peta Risiko 5×5, dan Evaluasi RTP).

## Fitur Utama
- **Multi-Dokumen (Multi-OPD / Multi-Tahun)** dengan penyimpanan lokal otomatis (offline-first) + **Backup & Restore JSON**.
- **Form 1.a, 1.b, 1.c (CEE)**: 37 pertanyaan standar BPKP (8 sub-unsur A–H), hitung **Modus** otomatis, simpulan *Memadai / Kurang Memadai* otomatis, reviu dokumen, dan simpulan gabungan.
- **Form 2.a, 2.b, 2.c (Penetapan Konteks)**: Konteks Strategis Pemda (RPJMD), Strategis OPD (Renstra & IKU), dan Operasional OPD (Renja, Program, Kegiatan).
- **Form 3.a, 3.b, 3.c (Identifikasi Risiko)**: CRUD lengkap Pernyataan Risiko, Kode Risiko, Pemilik, Sebab, Sumber, C/UC, Dampak, Pihak Terkena, Pengendalian Existing, Efektivitas, dan Risiko Tersisa.
- **KKKA & Form 4 (Analisis Risiko)**: Penilaian FGD multi-responden dengan **Modus otomatis** + skor **Matriks 5×5 BPKP** (1–25, mis. K=4, D=4 → skor 19) + **Peta Risiko (Heatmap 5×5) Interaktif** & Pedoman Kriteria Kemungkinan/Dampak.
- **Form 5, 6, 7 & Evaluasi RTP**: Daftar Risiko Prioritas terurut otomatis dari skor tertinggi, RTP Lingkungan Pengendalian (CE), RTP Risiko, serta Evaluasi RTP tahun sebelumnya (Preventif/Detektif/Korektif).
- **Form 8, 9, 10 (Infokom & Pemantauan)**: Pengkomunikasian pengendalian, rencana monitoring PI, serta pencatatan kejadian risiko (*Risk Event*) & realisasi RTP.
- **Ekspor Excel (`.xlsx`)**: Menghasilkan workbook Excel berisi seluruh sheet Form 1.a–10 + KKKA + Evaluasi RTP langsung dari aplikasi.
- **Siap Dikembangkan ke Cloud/Server**: Menggunakan pola `RiskRepository` (`lib/data/repositories/risk_repository.dart`) sehingga mudah disambungkan ke Supabase, Firebase, atau REST API di kemudian hari.

---

## Panduan Instalasi Flutter SDK & Build (Windows, Web, Android)

### 1. Instalasi Flutter SDK di Windows
1. Unduh **Flutter SDK for Windows** dari situs resmi: https://docs.flutter.dev/get-started/install/windows/desktop
2. Ekstrak ke folder tanpa spasi, misalnya: `C:\src\flutter`
3. Tambahkan `C:\src\flutter\bin` ke **System Environment Variables → Path**.
4. Buka PowerShell baru, lalu cek instalasi:
   ```powershell
   flutter doctor
   ```
5. Kebutuhan tambahan per target platform:
   - **Web (Chrome/Edge)**: sudah siap begitu browser Chrome/Edge terpasang.
   - **Windows (`.exe`)**: instal **Visual Studio 2022** dengan workload **"Desktop development with C++"**.
   - **Android (`.apk`)**: instal **Android Studio** + Android SDK & jalankan `flutter doctor --android-licenses`.

### 2. Inisialisasi Folder Platform & Jalankan Aplikasi
Masuk ke folder proyek `mr_app` di PowerShell, lalu jalankan perintah berikut **satu kali** untuk men-generate file runner `android/`, `web/`, dan `windows/`:

```powershell
cd C:\Data\Aplikasi\MR\mr_app
flutter create . --platforms=android,web,windows
flutter pub get
flutter test
```

### 3. Menjalankan Aplikasi (Mode Pengembangan)
- **Web (Chrome/Edge)**:
  ```powershell
  flutter run -d edge
  ```
- **Windows Desktop**:
  ```powershell
  flutter run -d windows
  ```
- **Android (Emulator / HP via USB Debugging)**:
  ```powershell
  flutter run -d android
  ```

### 4. Build File Rilis (Siap Pakai / Distribusi)
- **File `.exe` Windows**:
  ```powershell
  flutter build windows --release
  ```
  Hasil build berada di: `build\windows\x64\runner\Release\` (salin seluruh folder `Release` tersebut saat memindahkan ke komputer lain).

- **Aplikasi Web (Static Hosting / Nginx / Apache / IIS)**:
  ```powershell
  flutter build web --release
  ```
  Hasil build berada di: `build\web\`

- **File `.apk` Android**:
  ```powershell
  flutter build apk --release
  ```
  Hasil build berada di: `build\app\outputs\flutter-apk\app-release.apk`
