import 'package:flutter/material.dart';

/// Konstanta standar Manajemen Risiko Pemerintah Daerah (SPIP Terintegrasi - BPKP)
/// bersumber dari MR.xlsx (Form 1a - Form 10, Matriks 5x5, Kriteria Kemungkinan & Dampak).
class BpkpConstants {
  /// Matriks Analisis Risiko 5x5 BPKP
  /// Indeks: [kemungkinan 1..5][dampak 1..5] (0-indexed: [k-1][d-1])
  /// Sumber: Peta Risiko BPKP NTB di MR.xlsx
  static const List<List<int>> riskMatrix5x5 = [
    // D1, D2, D3, D4, D5
    [1, 3, 5, 8, 20],   // K1: Hampir Tidak Terjadi
    [2, 7, 11, 13, 21], // K2: Jarang Terjadi
    [4, 10, 14, 17, 22],// K3: Kadang Terjadi
    [6, 12, 16, 19, 24],// K4: Sering Terjadi
    [9, 15, 18, 23, 25],// K5: Hampir Pasti Terjadi
  ];

  /// Batas default Selera Risiko (garis ungu pada Peta Risiko BPKP: skor >= 12)
  static const int defaultRiskAppetite = 12;

  /// Label Skala Kemungkinan (1-5)
  static const Map<int, String> likelihoodLabels = {
    1: 'Hampir Tidak Terjadi',
    2: 'Jarang Terjadi',
    3: 'Kadang Terjadi',
    4: 'Sering Terjadi',
    5: 'Hampir Pasti Terjadi',
  };

  /// Label Skala Dampak (1-5)
  static const Map<int, String> impactLabels = {
    1: 'Tidak Signifikan',
    2: 'Minor',
    3: 'Moderat',
    4: 'Signifikan',
    5: 'Sangat Signifikan',
  };

  /// Detail Kriteria Kemungkinan (image1.jpg MR.xlsx)
  static const List<Map<String, String>> likelihoodCriteria = [
    {
      'level': '1',
      'label': 'Hampir Tidak Terjadi',
      'persentase': '0% < x ≤ 5%',
      'frekuensi': 'Sangat jarang: < 2 kali / tahun',
      'toleransi': '1 kejadian dalam 5 tahun terakhir',
    },
    {
      'level': '2',
      'label': 'Jarang Terjadi',
      'persentase': '5% < x ≤ 10%',
      'frekuensi': 'Jarang: 2 s.d. 5 kali / tahun',
      'toleransi': '1 kejadian dalam 4 tahun terakhir',
    },
    {
      'level': '3',
      'label': 'Kadang Terjadi',
      'persentase': '10% < x ≤ 20%',
      'frekuensi': 'Cukup sering: 6 s.d. 9 kali / tahun',
      'toleransi': '1 kejadian dalam 3 tahun terakhir',
    },
    {
      'level': '4',
      'label': 'Sering Terjadi',
      'persentase': '20% < x ≤ 50%',
      'frekuensi': 'Sering: 10 s.d. 12 kali / tahun',
      'toleransi': '1 kejadian dalam 2 tahun terakhir',
    },
    {
      'level': '5',
      'label': 'Hampir Pasti Terjadi',
      'persentase': '50% < x < 100%',
      'frekuensi': 'Sangat sering: > 12 kali / tahun',
      'toleransi': '1 kejadian dalam 1 tahun terakhir',
    },
  ];

  /// Detail Kriteria Dampak (image2.jpg MR.xlsx)
  static const List<Map<String, dynamic>> impactCriteria = [
    {
      'area': 'Beban Keuangan Negara',
      'levels': [
        '≤ 0,01% dari total anggaran non belanja pegawai pada unit pemilik risiko',
        '> 0,01% - 0,1% dari total anggaran non belanja pegawai',
        '> 0,1% - 1% dari total anggaran non belanja pegawai',
        '> 1% - 5% dari total anggaran non belanja pegawai',
        '> 5% dari total anggaran non belanja pegawai',
      ],
    },
    {
      'area': 'Penurunan Reputasi',
      'levels': [
        'Jumlah keluhan pemangku kepentingan (stakeholder) ≤ 10',
        'Jumlah keluhan pemangku kepentingan 10 s.d. 20',
        'Jumlah keluhan pemangku kepentingan > 20',
        'Pemberitaan negatif di media lokal / media sosial sesuai fakta',
        'Pemberitaan negatif di media nasional/internasional atau trending topic',
      ],
    },
    {
      'area': 'Kesehatan & Keselamatan Kerja',
      'levels': [
        'Tidak berbahaya',
        'Gangguan kesehatan fisik ringan (mampu bekerja di hari yang sama)',
        'Gangguan kesehatan fisik/mental sedang (tidak mampu tugas >1 hari s.d. 3 minggu)',
        'Gangguan fisik/mental berat (tidak mampu tugas >3 minggu / cacat tetap)',
        'Kejadian fatal / kematian',
      ],
    },
    {
      'area': 'Realisasi Capaian Kinerja Sasaran Strategis',
      'levels': [
        '100% > Capaian IKU ≥ 97%',
        '97% > Capaian IKU ≥ 92%',
        '92% > Capaian IKU ≥ 87%',
        '87% > Capaian IKU ≥ 80%',
        '80% > Capaian IKU ≥ 70%',
      ],
    },
  ];

  /// 8 Sub-Unsur Lingkungan Pengendalian Intern (CEE)
  static const List<Map<String, String>> ceeSubUnsur = [
    {'code': 'A', 'name': 'Penegakan Integritas dan Nilai Etika'},
    {'code': 'B', 'name': 'Komitmen Terhadap Kompetensi'},
    {'code': 'C', 'name': 'Kepemimpinan yang Kondusif'},
    {'code': 'D', 'name': 'Pembentukan Struktur Organisasi yang Sesuai dengan Kebutuhan'},
    {'code': 'E', 'name': 'Pendelegasian Wewenang dan Tanggung Jawab yang Tepat'},
    {'code': 'F', 'name': 'Penyusunan dan Penerapan Kebijakan yang Sehat tentang Pembinaan SDM'},
    {'code': 'G', 'name': 'Perwujudan Peran Aparat Pengawasan Intern Pemerintah (APIP) yang Efektif'},
    {'code': 'H', 'name': 'Hubungan Kerja yang Baik dengan Instansi Pemerintah Terkait'},
  ];

  /// Skala Jawaban Kuesioner Form 1.a (1-4)
  static const Map<int, String> ceeLikertLabels = {
    1: 'Tidak Setuju / Belum ada / Belum dibangun',
    2: 'Kurang Setuju / Telah dibangun namun belum konsisten',
    3: 'Setuju / Sudah diterapkan dengan baik, masih bisa ditingkatkan',
    4: 'Sangat Setuju / Sudah diterapkan sangat baik & dapat ditularkan',
  };

  /// 37 Pertanyaan Standar Form 1.a CEE Persepsi dari MR.xlsx
  static const List<Map<String, String>> ceeQuestions = [
    // A. Penegakan Integritas dan Nilai Etika (4)
    {'id': 'A1', 'sub': 'A', 'no': '1', 'text': 'Pegawai mendapatkan pesan integritas & nilai etika secara rutin dari pimpinan instansi (misalnya keteladanan, pesan moral, dll)'},
    {'id': 'A2', 'sub': 'A', 'no': '2', 'text': 'Pemda telah memiliki aturan perilaku (misalnya kode etik, pakta integritas, dan aturan perilaku pegawai) yang telah dikomunikasikan kepada seluruh pegawai'},
    {'id': 'A3', 'sub': 'A', 'no': '3', 'text': 'Telah terdapat fungsi khusus di dalam instansi yang melayani pengaduan masyarakat atas pelanggaran aturan perilaku/kode etik'},
    {'id': 'A4', 'sub': 'A', 'no': '4', 'text': 'Pelanggaran aturan perilaku/kode etik telah ditindaklanjuti sesuai ketentuan yang berlaku'},
    // B. Komitmen Terhadap Kompetensi (4)
    {'id': 'B1', 'sub': 'B', 'no': '1', 'text': 'Standar kompetensi setiap pegawai/posisi jabatan telah ditentukan'},
    {'id': 'B2', 'sub': 'B', 'no': '2', 'text': 'Pegawai yang kompeten telah secara tepat mengisi posisi/jabatan'},
    {'id': 'B3', 'sub': 'B', 'no': '3', 'text': 'Pemda telah memiliki dan menerapkan strategi peningkatan kompetensi pegawai'},
    {'id': 'B4', 'sub': 'B', 'no': '4', 'text': 'Terdapat pelatihan terkait pengelolaan risiko, baik pelatihan khusus maupun pelatihan terintegrasi secara berkala'},
    // C. Kepemimpinan yang Kondusif (8)
    {'id': 'C1', 'sub': 'C', 'no': '1', 'text': 'Pimpinan telah menetapkan kebijakan pengelolaan risiko yang memberikan kejelasan arah pengelolaan risiko'},
    {'id': 'C2', 'sub': 'C', 'no': '2', 'text': 'Pimpinan menerapkan pengelolaan risiko dan pengendalian dalam pelaksanaan tugas dan pengambilan keputusan'},
    {'id': 'C3', 'sub': 'C', 'no': '3', 'text': 'Pimpinan membangun komunikasi yang baik dengan anggota organisasi untuk berani mengungkapkan risiko dan secara terbuka menerima/menggali pelaporan risiko/masalah'},
    {'id': 'C4', 'sub': 'C', 'no': '4', 'text': 'Gaya pimpinan dapat mendorong pegawai untuk meningkatkan kinerja'},
    {'id': 'C5', 'sub': 'C', 'no': '5', 'text': 'Pimpinan menetapkan sasaran strategis yang selaras dengan visi dan misi Pemda'},
    {'id': 'C6', 'sub': 'C', 'no': '6', 'text': 'Rencana/sasaran strategis pemda telah dijabarkan ke dalam sasaran OPD dan tingkat operasional OPD (cascading)'},
    {'id': 'C7', 'sub': 'C', 'no': '7', 'text': 'Rencana strategis dan rencana kerja pemda telah menyajikan informasi mengenai risiko'},
    {'id': 'C8', 'sub': 'C', 'no': '8', 'text': 'Pimpinan berperan serta dan mengikutsertakan pejabat dan pegawai terkait dalam proses pengelolaan risiko'},
    // D. Pembentukan Struktur Organisasi (4)
    {'id': 'D1', 'sub': 'D', 'no': '1', 'text': 'Setiap urusan telah dilaksanakan oleh OPD dan unit kerja yang tepat'},
    {'id': 'D2', 'sub': 'D', 'no': '2', 'text': 'Masing-masing pihak dalam organisasi telah memperoleh kejelasan dan memahami peran dan tanggung jawab masing-masing dalam pengelolaan risiko'},
    {'id': 'D3', 'sub': 'D', 'no': '3', 'text': 'Pegawai yang bertugas di OPD merupakan pegawai tetap dan bukan pegawai yang bersifat adhoc (sementara)'},
    {'id': 'D4', 'sub': 'D', 'no': '4', 'text': 'Adanya transparansi dan ketepatan waktu pelaporan pelaksanaan peran dan tanggung jawab masing-masing dalam pengelolaan risiko'},
    // E. Pendelegasian Wewenang (3)
    {'id': 'E1', 'sub': 'E', 'no': '1', 'text': 'Kriteria pendelegasian wewenang telah ditentukan dengan tepat'},
    {'id': 'E2', 'sub': 'E', 'no': '2', 'text': 'Pendelegasian wewenang dan tanggung jawab dilaksanakan secara tepat'},
    {'id': 'E3', 'sub': 'E', 'no': '3', 'text': 'Kewenangan direviu secara periodik'},
    // F. Pembinaan SDM (7)
    {'id': 'F1', 'sub': 'F', 'no': '1', 'text': 'Pemda telah memiliki kebijakan dan prosedur pengelolaan SDM yang lengkap (sejak rekrutmen sampai dengan pemberhentian pegawai)'},
    {'id': 'F2', 'sub': 'F', 'no': '2', 'text': 'Rekrutmen, retensi, mutasi, maupun promosi pemilihan SDM telah dilakukan dengan baik'},
    {'id': 'F3', 'sub': 'F', 'no': '3', 'text': 'Insentif pegawai telah sesuai dengan tanggung jawab dan kinerja'},
    {'id': 'F4', 'sub': 'F', 'no': '4', 'text': 'Pemda telah menginternalisasi budaya sadar risiko'},
    {'id': 'F5', 'sub': 'F', 'no': '5', 'text': 'Adanya pemberian reward dan/atau punishment atas pengelolaan risiko (misalnya mempertimbangkan pertanggungjawaban pengelolaan risiko dalam penilaian kinerja)'},
    {'id': 'F6', 'sub': 'F', 'no': '6', 'text': 'Terdapat evaluasi kinerja pegawai, dan telah dipertimbangkan dalam perhitungan penghasilan'},
    {'id': 'F7', 'sub': 'F', 'no': '7', 'text': 'Instansi telah mengalokasikan anggaran yang memadai untuk pengembangan SDM'},
    // G. Peran APIP Efektif (5)
    {'id': 'G1', 'sub': 'G', 'no': '1', 'text': 'Inspektorat Daerah melakukan reviu atas efisiensi/efektivitas pelaksanaan setiap urusan/program secara periodik'},
    {'id': 'G2', 'sub': 'G', 'no': '2', 'text': 'Inspektorat Daerah melakukan reviu atas kepatuhan hukum dan aturan lainnya'},
    {'id': 'G3', 'sub': 'G', 'no': '3', 'text': 'Inspektorat Daerah memberikan layanan fasilitasi penerapan pengelolaan risiko dan penyelenggaraan SPIP'},
    {'id': 'G4', 'sub': 'G', 'no': '4', 'text': 'APIP telah melaksanakan pengawasan berbasis risiko'},
    {'id': 'G5', 'sub': 'G', 'no': '5', 'text': 'Temuan dan saran/rekomendasi pengawasan APIP telah ditindaklanjuti'},
    // H. Hubungan Kerja yang Baik (2)
    {'id': 'H1', 'sub': 'H', 'no': '1', 'text': 'Hubungan kerja yang baik dengan instansi/organisasi lain yang memiliki keterkaitan operasional telah terbangun'},
    {'id': 'H2', 'sub': 'H', 'no': '2', 'text': 'Hubungan kerja yang baik dengan instansi yang terkait atas fungsi pengawasan/pemeriksaan (Inspektorat, BPKP, dan BPK) telah terbangun'},
  ];

  /// Warna resmi Level Risiko BPKP
  static Color colorForScore(int score) {
    if (score >= 20) return const Color(0xFFD32F2F); // Sangat Tinggi - Merah
    if (score >= 16) return const Color(0xFFF57C00); // Tinggi - Oranye
    if (score >= 12) return const Color(0xFFFBC02D); // Sedang - Kuning
    if (score >= 6) return const Color(0xFF388E3C);  // Rendah - Hijau
    return const Color(0xFF1976D2);                  // Sangat Rendah - Biru
  }

  static Color textColorForScore(int score) {
    if (score >= 12 && score <= 15) return const Color(0xFF1F2937);
    return Colors.white;
  }

  static String levelNameForScore(int score) {
    if (score >= 20) return 'Sangat Tinggi';
    if (score >= 16) return 'Tinggi';
    if (score >= 12) return 'Sedang';
    if (score >= 6) return 'Rendah';
    return 'Sangat Rendah';
  }
}
