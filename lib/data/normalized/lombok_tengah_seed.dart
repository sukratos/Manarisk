import 'normalized_models.dart';

/// Data simulasi ternormalisasi (3NF) bersumber langsung dari:
/// 1. MR-DINSOS.xlsx (Dinas Sosial Kab. Lombok Tengah Tahun 2026)
/// 2. MR.xlsx (BAPPERIDA Kab. Lombok Tengah)
class LombokTengahSeed {
  static NormalizedDatabase create() {
    // 1. Master Tahun
    const t2026Id = 'thn-2026';
    const t2027Id = 'thn-2027';
    final tahunList = [
      MasterTahun(
        id: t2026Id,
        tahun: 2026,
        periodeLabel: 'Januari s.d. Desember 2026',
        seleraRisiko: 12,
        isAktif: true,
      ),
      MasterTahun(
        id: t2027Id,
        tahun: 2027,
        periodeLabel: 'Januari s.d. Desember 2027',
        seleraRisiko: 12,
        isAktif: true,
      ),
    ];

    // 2. Master OPD / Instansi Kabupaten Lombok Tengah
    const opdDinsos = 'opd-dinsos';
    const opdBapperida = 'opd-bapperida';
    const opdBps = 'opd-bps-loteng';
    const opdDikes = 'opd-dikes';
    const opdInspektorat = 'opd-inspektorat';

    final opdList = [
      MasterOpd(
        id: opdBps,
        kodeOpd: 'BPS-429281',
        namaOpd: 'BPS Kabupaten Lombok Tengah',
        urusanPemerintahan: 'Statistik (Satker 429281 • Alokasi Rp 11,95 M)',
        namaKepala: 'MUHAMMAD JUPRI SARDI',
        pangkatGol: 'Pembina / Kepala BPS Kab. Lombok Tengah',
        nipKepala: '198004182003121007',
        jabatanTtd: 'Kepala BPS Kabupaten Lombok Tengah',
      ),
      MasterOpd(
        id: opdDinsos,
        kodeOpd: 'DINSOS',
        namaOpd: 'Dinas Sosial',
        urusanPemerintahan: 'Urusan Wajib',
        namaKepala: 'H. MASNUN, S.Pd., M.Pd.',
        pangkatGol: 'Pembina Utama Muda (IV/c)',
        nipKepala: '196812311993021013',
        jabatanTtd: 'Kepala Dinas Sosial',
      ),
      MasterOpd(
        id: opdBapperida,
        kodeOpd: 'BAPPERIDA',
        namaOpd: 'Badan Perencanaan Pembangunan, Riset dan Inovasi Daerah',
        urusanPemerintahan: 'Urusan Penunjang',
        namaKepala: 'LALU WIRANATA, S.IP, MA',
        pangkatGol: 'Pembina Utama Muda (IV/c)',
        nipKepala: '197611282005011006',
        jabatanTtd: 'Kepala BAPPERIDA',
      ),
      MasterOpd(
        id: opdDikes,
        kodeOpd: 'DIKES',
        namaOpd: 'Dinas Kesehatan',
        urusanPemerintahan: 'Urusan Wajib',
        jabatanTtd: 'Kepala Dinas Kesehatan',
      ),
      MasterOpd(
        id: opdInspektorat,
        kodeOpd: 'INSPEKTORAT',
        namaOpd: 'Inspektorat Daerah',
        urusanPemerintahan: 'Urusan Pengawasan',
        jabatanTtd: 'Inspektur Daerah',
      ),
    ];

    // 3. Unit Kerja / Bidang (Dropdown Pemilik Risiko & PJ RTP)
    final unitKerjaList = [
      // Dinas Sosial
      OpdUnitKerja(id: 'u-ds-kadis', opdId: opdDinsos, namaUnit: 'Kepala Dinas Sosial'),
      OpdUnitKerja(id: 'u-ds-dayasos', opdId: opdDinsos, namaUnit: 'Kabid Pemberdayaan Sosial'),
      OpdUnitKerja(id: 'u-ds-rehsos', opdId: opdDinsos, namaUnit: 'Kabid Rehabilitasi Sosial'),
      OpdUnitKerja(id: 'u-ds-linjam', opdId: opdDinsos, namaUnit: 'Kabid Perlindungan & Jaminan Sosial'),
      OpdUnitKerja(id: 'u-ds-adum', opdId: opdDinsos, namaUnit: 'Subbag Adum & Keuangan'),
      // BAPPERIDA
      OpdUnitKerja(id: 'u-bp-kaban', opdId: opdBapperida, namaUnit: 'Kepala BAPPERIDA'),
      OpdUnitKerja(id: 'u-bp-infra', opdId: opdBapperida, namaUnit: 'Kabid Infrastruktur & Kewilayahan'),
      OpdUnitKerja(id: 'u-bp-litbang', opdId: opdBapperida, namaUnit: 'Kabid Riset & Inovasi Daerah'),
      // BPS Kabupaten Lombok Tengah (Tim Kerja 2027)
      OpdUnitKerja(id: 'u-bps-kepala', opdId: opdBps, namaUnit: 'Kepala BPS Kab. Lombok Tengah'),
      OpdUnitKerja(id: 'u-bps-umum', opdId: opdBps, namaUnit: 'Subbagian Umum'),
      OpdUnitKerja(id: 'u-bps-sosial', opdId: opdBps, namaUnit: 'Tim Statistik Sosial'),
      OpdUnitKerja(id: 'u-bps-prod', opdId: opdBps, namaUnit: 'Tim Statistik Produksi'),
      OpdUnitKerja(id: 'u-bps-dist', opdId: opdBps, namaUnit: 'Tim Statistik Distribusi & Jasa'),
      OpdUnitKerja(id: 'u-bps-nerwilis', opdId: opdBps, namaUnit: 'Tim Nerwilis & Analisis'),
      OpdUnitKerja(id: 'u-bps-ipds', opdId: opdBps, namaUnit: 'Tim IPDS (Pengolahan & Diseminasi)'),
      OpdUnitKerja(id: 'u-bps-epss', opdId: opdBps, namaUnit: 'Tim Pembinaan Sektoral (EPSS & Desa Cantik)'),
    ];

    // 4. Master RPJMD 2025-2029 Kabupaten Lombok Tengah
    final rpjmdTujuanList = [
      RpjmdTujuan(id: 'rt-1', kode: '1.1', uraianTujuan: 'Terwujudnya Kualitas Sumber Daya Manusia Menuju Generasi Emas, Sehat dan Cerdas'),
      RpjmdTujuan(id: 'rt-2', kode: '2.1', uraianTujuan: 'Terwujudnya Birokrasi dan Tata Kelola Pemerintahan yang Akuntabel, Efektif, Efisien dan Inovatif'),
      RpjmdTujuan(id: 'rt-3', kode: '3.1', uraianTujuan: 'Terwujudnya Ekonomi Daerah yang Inklusif dan Berkelanjutan'),
      RpjmdTujuan(id: 'rt-4', kode: '4.1', uraianTujuan: 'Terwujudnya Pembangunan Infrastruktur Antarwilayah Secara Seimbang dan Berkelanjutan'),
      RpjmdTujuan(id: 'rt-5', kode: '5.1', uraianTujuan: 'Terwujudnya Masyarakat yang Harmonis'),
    ];

    final rpjmdSasaranList = [
      RpjmdSasaran(
        id: 'rs-31',
        rpjmdTujuanId: 'rt-3',
        kode: '3.1.6',
        uraianSasaran: 'Penurunan Kemiskinan Melalui Graduasi',
        ikuRpjmd: 'Persentase Penduduk Miskin / Tingkat Graduasi PPKS',
        targetIku: 'Menurun',
      ),
      RpjmdSasaran(
        id: 'rs-21',
        rpjmdTujuanId: 'rt-2',
        kode: '2.1.1',
        uraianSasaran: 'Meningkatnya Kualitas Perencanaan dan Akuntabilitas Kinerja Daerah',
        ikuRpjmd: 'Indeks Perencanaan Pembangunan Daerah',
        targetIku: 'A',
      ),
    ];

    final opdRpjmdMappingList = [
      OpdRpjmdMapping(id: 'map-1', opdId: opdDinsos, rpjmdSasaranId: 'rs-31'),
      OpdRpjmdMapping(id: 'map-2', opdId: opdBapperida, rpjmdSasaranId: 'rs-21'),
      OpdRpjmdMapping(id: 'map-3', opdId: opdBps, rpjmdSasaranId: 'rs-21'),
    ];

    // 5. Periode MR per OPD (2026 & 2027)
    const perDinsos = 'per-dinsos-2026';
    const perBapperida = 'per-bapperida-2026';
    const perBps2027 = 'per-bps-2027';
    final periodeMrList = [
      OpdPeriodeMr(
        id: perBps2027,
        tahunId: t2027Id,
        opdId: opdBps,
        sumberRenstra: 'Renstra BPS Tahun 2025-2029',
        sumberRenja: 'RKKS / DIPA BPS Kab. Lombok Tengah (429281) T.A. 2027 — Rp 11.956.733.000',
        statusDokumen: 'DRAFT',
        tanggalTtd: 'Praya, 3 November 2026',
      ),
      OpdPeriodeMr(
        id: perDinsos,
        tahunId: t2026Id,
        opdId: opdDinsos,
        sumberRenstra: 'Renstra Dinas Sosial Tahun 2025-2029',
        sumberRenja: 'Renja Tahun 2026',
        statusDokumen: 'DIREVIU',
        tanggalTtd: 'Praya, Desember 2025',
      ),
      OpdPeriodeMr(
        id: perBapperida,
        tahunId: t2026Id,
        opdId: opdBapperida,
        sumberRenstra: 'Renstra BAPPERIDA Tahun 2025-2029',
        sumberRenja: 'Renja Tahun 2026',
        statusDokumen: 'DRAFT',
        tanggalTtd: 'Praya, Desember 2025',
      ),
    ];

    // 6. Pohon Kinerja OPD (DINSOS + BAPPERIDA)
    final opdTujuanList = [
      OpdTujuan(
        id: 'ot-ds-1',
        periodeMrId: perDinsos,
        nomor: '1',
        uraianTujuan: 'Meningkatnya Kesejahteraan Sosial Yang Inklusif',
      ),
      OpdTujuan(
        id: 'ot-bp-1',
        periodeMrId: perBapperida,
        nomor: '1',
        uraianTujuan: 'Meningkatnya Kualitas Perencanaan, Penelitian dan Pengembangan Daerah',
      ),
      OpdTujuan(
        id: 'ot-bps-1',
        periodeMrId: perBps2027,
        nomor: '1',
        uraianTujuan: 'Menyediakan Data Statistik Berkualitas untuk Pembangunan Daerah Kabupaten Lombok Tengah',
      ),
    ];

    final opdSasaranList = [
      OpdSasaran(
        id: 'os-ds-1',
        opdTujuanId: 'ot-ds-1',
        nomor: '1.1',
        uraianSasaran: 'Meningkatnya Pelayanan Sosial bagi Pemerlu Pelayanan Kesejahteraan Sosial (PPKS)',
      ),
      OpdSasaran(
        id: 'os-bp-1',
        opdTujuanId: 'ot-bp-1',
        nomor: '1.1',
        uraianSasaran: 'Meningkatnya Keselarasan dan Sinergi Perencanaan Daerah serta Inovasi Daerah',
      ),
      OpdSasaran(
        id: 'os-bps-1',
        opdTujuanId: 'ot-bps-1',
        nomor: '1.1',
        uraianSasaran: 'Meningkatnya kualitas data statistik dasar dan pembinaan statistik sektoral Kab. Lombok Tengah',
      ),
      OpdSasaran(
        id: 'os-bps-2',
        opdTujuanId: 'ot-bps-1',
        nomor: '1.2',
        uraianSasaran: 'Meningkatnya tata kelola pemerintahan yang bersih, akuntabel, dan berkinerja tinggi',
      ),
    ];

    final opdIkuList = [
      OpdIku(id: 'iku-ds-1', opdSasaranId: 'os-ds-1', nomor: '1.1.1', uraianIku: 'Indeks Kesejahteraan Sosial', target: '57,61'),
      OpdIku(id: 'iku-ds-2', opdSasaranId: 'os-ds-1', nomor: '1.1.2', uraianIku: 'Persentase PPKS Yang Graduasi', target: '3,26%'),
      OpdIku(id: 'iku-ds-3', opdSasaranId: 'os-ds-1', nomor: '1.1.3', uraianIku: 'Persentase PPKS Yang Terpenuhi Kebutuhan Dasarnya', target: '81%'),
      OpdIku(id: 'iku-bp-1', opdSasaranId: 'os-bp-1', nomor: '2.2', uraianIku: 'Persentase keselarasan kinerja program prioritas OPD dengan prioritas daerah', target: '100%'),
      // BPS Lombok Tengah 2027
      OpdIku(id: 'iku-bps-1', opdSasaranId: 'os-bps-1', nomor: '1.1.1', uraianIku: 'Persentase pengguna data yang menggunakan data BPS untuk perencanaan & evaluasi', target: '95%'),
      OpdIku(id: 'iku-bps-2', opdSasaranId: 'os-bps-1', nomor: '1.1.2', uraianIku: 'Indeks Pembangunan Statistik (IPS) Pemda Kabupaten Lombok Tengah', target: '3,20 (Baik)'),
      OpdIku(id: 'iku-bps-3', opdSasaranId: 'os-bps-2', nomor: '1.2.1', uraianIku: 'Nilai SAKIP & Capaian Pembangunan Zona Integritas (WBK)', target: 'BB / WBK'),
    ];

    final opdPermasalahanList = [
      OpdPermasalahan(
        id: 'msl-bps-1',
        opdIkuId: 'iku-bps-1',
        uraianPermasalahan: 'Tingkat non-respons rumah tangga sampel di wilayah perkotaan & wisata cenderung meningkat',
      ),
      OpdPermasalahan(
        id: 'msl-bps-2',
        opdIkuId: 'iku-bps-2',
        uraianPermasalahan: 'Belum seluruh OPD menyampaikan rekomendasi kegiatan statistik (Romantik) & metadata sektoral',
      ),
      OpdPermasalahan(
        id: 'msl-bps-3',
        opdIkuId: 'iku-bps-1',
        uraianPermasalahan: 'Gangguan aplikasi FASIH saat pendataan lapangan (force close, gagal sinkronisasi, error validasi/server pusat) menghambat progres pencacahan',
      ),
      OpdPermasalahan(
        id: 'msl-bps-4',
        opdIkuId: 'iku-bps-1',
        uraianPermasalahan: 'Kendala aplikasi pengolahan data (web entry lambat, bug aturan validasi, anomali/downtime server pengolahan) menunda finalisasi data statistik',
      ),
    ];

    final opdProgramList = [
      OpdProgram(id: 'pr-ds-1', opdSasaranId: 'os-ds-1', kode: '1.1.1', namaProgram: 'Program Pemberdayaan Sosial', picUnitIds: ['u-ds-dayasos']),
      OpdProgram(id: 'pr-ds-2', opdSasaranId: 'os-ds-1', kode: '1.1.3', namaProgram: 'Program Rehabilitasi Sosial', picUnitIds: ['u-ds-rehsos']),
      OpdProgram(id: 'pr-ds-3', opdSasaranId: 'os-ds-1', kode: '1.1.4', namaProgram: 'Program Perlindungan dan Jaminan Sosial', picUnitIds: ['u-ds-linjam']),
      OpdProgram(id: 'pr-bp-1', opdSasaranId: 'os-bp-1', kode: '2.0', namaProgram: 'Program Koordinasi dan Sinkronisasi Perencanaan Pembangunan Daerah', picUnitIds: ['u-bp-infra']),
      // BPS Lombok Tengah 2027 (Sesuai RKKS 429281 T.A. 2027)
      OpdProgram(
        id: 'pr-bps-1',
        opdSasaranId: 'os-bps-1',
        kode: '054.01.GG',
        namaProgram: 'Program Penyediaan dan Pelayanan Informasi Statistik (Rp 5,35 M)',
        picUnitIds: ['u-bps-sosial', 'u-bps-prod', 'u-bps-dist', 'u-bps-nerwilis', 'u-bps-ipds', 'u-bps-epss'],
      ),
      OpdProgram(
        id: 'pr-bps-2',
        opdSasaranId: 'os-bps-2',
        kode: '054.01.WA',
        namaProgram: 'Program Dukungan Manajemen (Rp 6,61 M)',
        picUnitIds: ['u-bps-umum', 'u-bps-kepala'],
      ),
    ];

    final opdKegiatanList = [
      OpdKegiatan(
        id: 'kg-ds-1',
        opdProgramId: 'pr-ds-1',
        kode: '1.1.1.1',
        namaKegiatan: 'Pengumpulan Sumbangan dalam Daerah Kabupaten/Kota',
        sasaranKegiatan: 'Terselenggaranya pengumpulan sumbangan dalam daerah',
        indikatorKegiatan: 'Jumlah lembaga yang menyelenggarakan PUB/UGB',
        target: '5 Lembaga',
      ),
      OpdKegiatan(
        id: 'kg-ds-2',
        opdProgramId: 'pr-ds-2',
        kode: '1.1.3.1',
        namaKegiatan: 'Rehabilitasi Sosial Dasar Penyandang Disabilitas, Anak, Lansia Terlantar',
        sasaranKegiatan: 'Terwujudnya Rehabilitasi Sosial Dasar PPKS',
        indikatorKegiatan: 'Jumlah orang yang mendapatkan pelayanan rehabilitasi sosial',
        target: '712 Orang',
      ),
      OpdKegiatan(
        id: 'kg-ds-3',
        opdProgramId: 'pr-ds-3',
        kode: '1.1.4.1',
        namaKegiatan: 'Pengelolaan Data Fakir Miskin Cakupan Daerah Kabupaten/Kota',
        sasaranKegiatan: 'Terwujudnya Pengelolaan Data Fakir Miskin yang Akurat',
        indikatorKegiatan: 'Jumlah data fakir miskin yang dikelola',
        target: '1 Dokumen',
      ),
      OpdKegiatan(
        id: 'kg-bp-1',
        opdProgramId: 'pr-bp-1',
        kode: '2.1',
        namaKegiatan: 'Koordinasi Perencanaan Bidang Infrastruktur dan Kewilayahan',
        sasaranKegiatan: 'Tersusunnya dokumen perencanaan infrastruktur yang selaras',
        indikatorKegiatan: 'Dokumen perencanaan, monev dan harmonisasi',
        target: '8 Dokumen',
      ),
      // BPS Lombok Tengah 2027 (16 Kegiatan Resmi RKKS T.A. 2027 + Rutin PST & TI)
      OpdKegiatan(
        id: 'kg-bps-2896',
        opdProgramId: 'pr-bps-1',
        kode: '2896',
        namaKegiatan: 'Analisis Statistik, Tata Kelola Data Pembangunan & Neraca Satelit (SEEA)',
        indikatorKegiatan: 'Publikasi/Laporan Analisis Statistik & Neraca Satelit',
        target: '3 Dok (Rp 13,88 jt)',
      ),
      OpdKegiatan(
        id: 'kg-bps-2897',
        opdProgramId: 'pr-bps-1',
        kode: '2897',
        namaKegiatan: 'Diseminasi, Pemberdayaan & Evaluasi Statistik (PST, Pojok Statistik, EPSS)',
        indikatorKegiatan: 'Layanan PST, Edukasi, Laporan EPSS & Pembinaan Sektoral',
        target: '5 Output (Rp 14,40 jt)',
      ),
      OpdKegiatan(
        id: 'kg-bps-2898',
        opdProgramId: 'pr-bps-1',
        kode: '2898',
        namaKegiatan: 'Statistik Neraca Pengeluaran (PMTB, SKSPPI, SKLNP, LNPRT, SKPS)',
        indikatorKegiatan: 'Publikasi/Laporan Neraca Pengeluaran',
        target: '6 Dok (Rp 50,10 jt)',
      ),
      OpdKegiatan(
        id: 'kg-bps-2899',
        opdProgramId: 'pr-bps-1',
        kode: '2899',
        namaKegiatan: 'Statistik Neraca Produksi (SKSJ, SKNP, SKTNP Triwulanan)',
        indikatorKegiatan: 'Publikasi/Laporan Neraca Produksi',
        target: '4 Dok (Rp 32,15 jt)',
      ),
      OpdKegiatan(
        id: 'kg-bps-2900',
        opdProgramId: 'pr-bps-1',
        kode: '2900',
        namaKegiatan: 'Pengembangan Metodologi & Sains Data (SPKD SBR, MFD/MSLS, Mixed Method)',
        indikatorKegiatan: 'Dokumen Pengembangan Metodologi & Peta SLS',
        target: '3 Dok (Rp 59,05 jt)',
      ),
      OpdKegiatan(
        id: 'kg-bps-2901',
        opdProgramId: 'pr-bps-1',
        kode: '2901',
        namaKegiatan: 'Pengembangan Sistem Informasi Statistik (Infrastruktur & Layanan TI Rutin)',
        indikatorKegiatan: 'Sarana Infrastruktur & Layanan TI + Software Publikasi',
        target: '1 Unit (Rp 20,00 jt)',
      ),
      OpdKegiatan(
        id: 'kg-bps-2902',
        opdProgramId: 'pr-bps-1',
        kode: '2902',
        namaKegiatan: 'Statistik Distribusi & SENSUS EKONOMI (Survei Ekonomi Terintegrasi)',
        indikatorKegiatan: 'Publikasi Distribusi & Laporan Sensus Ekonomi',
        target: '7 Dok (Rp 802,34 jt)',
      ),
      OpdKegiatan(
        id: 'kg-bps-2903',
        opdProgramId: 'pr-bps-1',
        kode: '2903',
        namaKegiatan: 'Statistik Harga & SPKRT 2027 (Survei Pola Konsumsi Rumah Tangga)',
        indikatorKegiatan: 'Laporan SPKRT 2027 & Publikasi Statistik Harga (IHPB/SHKK/HP/HKD)',
        target: '6 Dok (Rp 2,04 M)',
      ),
      OpdKegiatan(
        id: 'kg-bps-2904',
        opdProgramId: 'pr-bps-1',
        kode: '2904',
        namaKegiatan: 'Statistik Industri (IBS Triwulanan, STPIM, IMK Tahunan & Triwulanan)',
        indikatorKegiatan: 'Publikasi/Laporan Statistik Industri',
        target: '4 Dok (Rp 236,30 jt)',
      ),
      OpdKegiatan(
        id: 'kg-bps-2905',
        opdProgramId: 'pr-bps-1',
        kode: '2905',
        namaKegiatan: 'Statistik Kependudukan & Ketenagakerjaan (SAKERNAS Feb, Mei, Agt, Nov)',
        indikatorKegiatan: 'Publikasi/Laporan SAKERNAS 4 Triwulan',
        target: '4 Dok (Rp 174,63 jt)',
      ),
      OpdKegiatan(
        id: 'kg-bps-2906',
        opdProgramId: 'pr-bps-1',
        kode: '2906',
        namaKegiatan: 'Statistik Kesejahteraan Rakyat (SUSENAS Mar/Sep, SERUTI, DTSEN 2027)',
        indikatorKegiatan: 'Publikasi Kesra, DTSEN & SUSENAS/SERUTI',
        target: '8 Dok (Rp 611,80 jt)',
      ),
      OpdKegiatan(
        id: 'kg-bps-2907',
        opdProgramId: 'pr-bps-1',
        kode: '2907',
        namaKegiatan: 'Statistik Ketahanan Sosial (SPAK, PODES 2027, Pembinaan Desa Cantik)',
        indikatorKegiatan: 'Publikasi SPAK, PODES & Pembinaan Desa Cantik',
        target: '4 Output (Rp 42,53 jt)',
      ),
      OpdKegiatan(
        id: 'kg-bps-2908',
        opdProgramId: 'pr-bps-1',
        kode: '2908',
        namaKegiatan: 'Statistik Jasa (PES 2027, VHTS/VHTL/VREST/VDTW, SLK, E-Commerce)',
        indikatorKegiatan: 'Publikasi Statistik Jasa, Pariwisata, PES & E-Commerce',
        target: '6 Dok (Rp 505,02 jt)',
      ),
      OpdKegiatan(
        id: 'kg-bps-8130',
        opdProgramId: 'pr-bps-1',
        kode: '8130',
        namaKegiatan: 'Statistik Sumber Daya Hayati (KSA Padi/Jagung, Ubinan, Horti, Perkebunan, SKP)',
        indikatorKegiatan: 'Publikasi Tanaman Pangan, Hortikultura & Peternakan/Perikanan',
        target: '8 Dok (Rp 688,07 jt)',
      ),
      OpdKegiatan(
        id: 'kg-bps-8131',
        opdProgramId: 'pr-bps-1',
        kode: '8131',
        namaKegiatan: 'Statistik Sumber Daya Mineral & Konstruksi (UDP, SKTH/SKTR, Penggalian, Air)',
        indikatorKegiatan: 'Publikasi/Laporan Statistik SDM & Konstruksi',
        target: '2 Dok (Rp 56,68 jt)',
      ),
      OpdKegiatan(
        id: 'kg-bps-2886',
        opdProgramId: 'pr-bps-2',
        kode: '2886',
        namaKegiatan: 'Dukungan Manajemen (Perkantoran, BMN, Umum, Keuangan SAI, Reformasi Kinerja)',
        indikatorKegiatan: 'Layanan Perkantoran, Manajemen Keuangan & Reformasi Kinerja',
        target: '7 Layanan (Rp 6,61 M)',
      ),
    ];

    final opdSubKegiatanList = [
      OpdSubKegiatan(
        id: 'sk-ds-1',
        opdKegiatanId: 'kg-ds-1',
        kode: '1.1.1.1.1',
        namaSubKegiatan: 'Koordinasi dan Sinkronisasi Penerbitan Izin UGB dan PUB',
        indikatorSubKegiatan: 'Jumlah Dokumen Hasil Koordinasi Penerbitan Izin UGB dan PUB',
        target: '5 Dokumen',
      ),
      OpdSubKegiatan(
        id: 'sk-ds-2',
        opdKegiatanId: 'kg-ds-2',
        kode: '1.1.3.1.1',
        namaSubKegiatan: 'Penyediaan Permakanan',
        indikatorSubKegiatan: 'Jumlah Orang yang Mendapatkan Pemenuhan Kebutuhan Permakanan',
        target: '360 Orang',
      ),
      OpdSubKegiatan(
        id: 'sk-ds-3',
        opdKegiatanId: 'kg-ds-3',
        kode: '1.1.4.1.1',
        namaSubKegiatan: 'Pengelolaan Data Fakir Miskin & Fasilitasi Bansos Keluarga',
        indikatorSubKegiatan: 'Jumlah Usulan Terverifikasi dan Tervalidasi (Musdes/Muskel)',
        target: '1 Dokumen',
      ),
      OpdSubKegiatan(
        id: 'sk-bp-1',
        opdKegiatanId: 'kg-bp-1',
        kode: '2.1.1',
        namaSubKegiatan: 'Koordinasi Penyusunan Dokumen Perencanaan Infrastruktur',
        indikatorSubKegiatan: 'Dokumen Harmonisasi Perencanaan Infrastruktur',
        target: '8 Dokumen',
      ),
      // Sub Kegiatan / RO Kunci BPS Lombok Tengah T.A. 2027
      OpdSubKegiatan(
        id: 'sk-bps-pst',
        opdKegiatanId: 'kg-bps-2897',
        kode: '2897.BMA.004',
        namaSubKegiatan: 'Layanan Statistik Terpadu (PST) & Quality Gates + EPSS (2897.FAE.005)',
        indikatorSubKegiatan: 'Layanan PST, Pojok Statistik & Laporan EPSS',
        target: '100% SLA',
      ),
      OpdSubKegiatan(
        id: 'sk-bps-ti',
        opdKegiatanId: 'kg-bps-2901',
        kode: '2901.CAN.004',
        namaSubKegiatan: 'Pengembangan Infrastruktur & Layanan Teknologi Informasi (Rutin TI)',
        indikatorSubKegiatan: 'Ketersediaan jaringan, perangkat & software perwajahan publikasi',
        target: '1 Unit / 99% Uptime',
      ),
      OpdSubKegiatan(
        id: 'sk-bps-se',
        opdKegiatanId: 'kg-bps-2902',
        kode: '2902.BMA.006',
        namaSubKegiatan: 'Sensus Ekonomi — Pendataan & Pengolahan Survei Ekonomi Terintegrasi',
        indikatorSubKegiatan: 'Pelatihan Fullboard (732 OP), Pendataan & Pengolahan Clean',
        target: '2 Dok (Rp 775,99 jt)',
      ),
      OpdSubKegiatan(
        id: 'sk-bps-spkrt',
        opdKegiatanId: 'kg-bps-2903',
        kode: '2903.BMA.007',
        namaSubKegiatan: 'Survei Pola Konsumsi Rumah Tangga (SPKRT 2027 — VPKRT27 S/BL/HR/LK)',
        indikatorSubKegiatan: '2.280 Dok VPKRT-S, 6.840 Dok Bulanan & Updating TW II-IV',
        target: '1 Dok (Rp 1,79 M)',
      ),
      OpdSubKegiatan(
        id: 'sk-bps-susenas',
        opdKegiatanId: 'kg-bps-2906',
        kode: '2906.BMA.006',
        namaSubKegiatan: 'SUSENAS Maret (870 Ruta), September (200 Ruta), SERUTI & DTSEN 2027',
        indikatorSubKegiatan: 'Penyelesaian seluruh ruta sampel & verifikasi DTSEN',
        target: '7 Dok (Rp 610,10 jt)',
      ),
      OpdSubKegiatan(
        id: 'sk-bps-pes',
        opdKegiatanId: 'kg-bps-2908',
        kode: '2908.BMA.004',
        namaSubKegiatan: 'Pendataan PES 2027 (2.247 Dok), VHTS/VHTL Pariwisata & E-Commerce',
        indikatorSubKegiatan: 'Cakupan dokumen PES 2027, VHTS (1.860 dok) & E-Commerce (151 dok)',
        target: '6 Dok (Rp 505,02 jt)',
      ),
      OpdSubKegiatan(
        id: 'sk-bps-ksa',
        opdKegiatanId: 'kg-bps-8130',
        kode: '8130.BMA.007',
        namaSubKegiatan: 'KSA Padi (1.416 Segmen), KSA Jagung (576 Segmen), Ubinan & Hortikultura',
        indikatorSubKegiatan: 'Ketepatan amatan segmen KSA & ubinan padi/palawija/horti',
        target: '5 Dok (Rp 598,83 jt)',
      ),
      OpdSubKegiatan(
        id: 'sk-bps-dukman',
        opdKegiatanId: 'kg-bps-2886',
        kode: '2886.EBD.955',
        namaSubKegiatan: 'Layanan Manajemen Keuangan (SAI), Perkantoran, BMN & Reformasi Kinerja',
        indikatorSubKegiatan: 'Nilai IKPA, ketepatan pembayaran honor mitra & laporan BMN',
        target: 'IKPA ≥ 95',
      ),
    ];

    final opdProsesBisnisList = [
      OpdProsesBisnis(id: 'pb-ds-1', opdSubKegiatanId: 'sk-ds-1', urutan: 1, namaAktivitas: 'Permohonan rekomendasi izin PUB/UGB dari perusahaan/lembaga penyelenggara'),
      OpdProsesBisnis(id: 'pb-ds-2', opdSubKegiatanId: 'sk-ds-1', urutan: 2, namaAktivitas: 'Pelaporan hasil penyelenggaraan kegiatan PUB/UGB dari penyelenggara'),
      OpdProsesBisnis(id: 'pb-ds-3', opdSubKegiatanId: 'sk-ds-2', urutan: 1, namaAktivitas: 'Pemberian bantuan permakanan bagi anak, lansia, dan disabilitas di luar panti'),
      OpdProsesBisnis(id: 'pb-ds-4', opdSubKegiatanId: 'sk-ds-3', urutan: 1, namaAktivitas: 'Pelaksanaan Musdes/Muskel dalam rangka pengusulan/penonaktifan Bansos'),
      OpdProsesBisnis(id: 'pb-ds-5', opdSubKegiatanId: 'sk-ds-3', urutan: 2, namaAktivitas: 'Verifikasi proposal & komitmen KUBe calon penerima bantuan'),
      OpdProsesBisnis(id: 'pb-bp-1', opdSubKegiatanId: 'sk-bp-1', urutan: 1, namaAktivitas: 'Sinkronisasi usulan infrastruktur OPD dengan kebijakan pusat dan provinsi'),
      // Proses Bisnis Kunci BPS Lombok Tengah T.A. 2027
      OpdProsesBisnis(id: 'pb-bps-spkrt', opdSubKegiatanId: 'sk-bps-spkrt', urutan: 1, namaAktivitas: 'Pencetakan 280.000+ lembar kuesioner & pencacahan harian/bulanan SPKRT 2027'),
      OpdProsesBisnis(id: 'pb-bps-se', opdSubKegiatanId: 'sk-bps-se', urutan: 1, namaAktivitas: 'Pelatihan Fullboard (183 petugas) & pendataan lapangan Survei Ekonomi Terintegrasi'),
      OpdProsesBisnis(id: 'pb-bps-susenas', opdSubKegiatanId: 'sk-bps-susenas', urutan: 1, namaAktivitas: 'Pencacahan CAPI/FASIH SUSENAS Maret/Sep, SERUTI & uji petik DTSEN 2027'),
      OpdProsesBisnis(id: 'pb-bps-ksa', opdSubKegiatanId: 'sk-bps-ksa', urutan: 1, namaAktivitas: 'Observasi segmen KSA Padi (1.416) & Jagung (576) serta pengukuran ubinan'),
      OpdProsesBisnis(id: 'pb-bps-pes', opdSubKegiatanId: 'sk-bps-pes', urutan: 1, namaAktivitas: 'Pendataan PES 2027 (2.247 dok), perizinan bandara/pelabuhan & survei VHTS'),
      OpdProsesBisnis(id: 'pb-bps-ti', opdSubKegiatanId: 'sk-bps-ti', urutan: 1, namaAktivitas: 'Pemeliharaan infrastruktur jaringan, layanan TI & dukungan PST rutin'),
      OpdProsesBisnis(id: 'pb-bps-dukman', opdSubKegiatanId: 'sk-bps-dukman', urutan: 1, namaAktivitas: 'Verifikasi BAST, pengadaan bahan/cetak & pembayaran honorarium mitra'),
    ];

    // 7. Register Risiko (DINSOS 2026 + BAPPERIDA 2026)
    final risikoList = [
      // --- DINSOS: RSO1 ---
      RisikoRecord(
        id: 'rk-ds-rso1',
        periodeMrId: perDinsos,
        tipeRisiko: TipeRisiko.rso,
        kodeRisiko: 'RSO1',
        opdIkuId: 'iku-ds-2',
        pernyataanRisiko: 'Kesenjangan Data Usulan dengan Data Penerima Bantuan',
        pemilikUnitId: 'u-ds-kadis',
        uraianSebab: 'Operator Desa/Kelurahan belum independen dalam mendata calon penerima bansos',
        sumberPenyebab: 'Internal',
        controllable: 'C',
        uraianDampak: 'Target penerima program bansos belum tepat sasaran',
        pihakTerkena: 'OPD, Masyarakat',
        pengendalianExisting: 'Melakukan Bimtek kepada Operator Desa/Kelurahan tentang mekanisme pengusulan',
        efektivitasExisting: 'Kurang Memadai',
        risikoTersisa: 'Kesenjangan Data Usulan dengan Data Penerima Bantuan',
        skalaKemungkinan: 4,
        skalaDampak: 4, // Skor 19 (Tinggi -> Prioritas!)
        opsiPerlakuan: 'Mitigasi',
      ),
      // --- DINSOS: ROO1 (Skor 19 - Prioritas) ---
      RisikoRecord(
        id: 'rk-ds-roo1',
        periodeMrId: perDinsos,
        tipeRisiko: TipeRisiko.roo,
        kodeRisiko: 'ROO1',
        prosesBisnisId: 'pb-ds-1',
        pernyataanRisiko: 'Jarak waktu antara pengajuan dan pelaksanaan kegiatan terlalu singkat',
        pemilikUnitId: 'u-ds-dayasos',
        uraianSebab: 'Belum ada SOP proses permohonan rekomendasi',
        sumberPenyebab: 'Internal',
        controllable: 'C',
        uraianDampak: 'Keterlambatan penerbitan rekomendasi',
        pihakTerkena: 'Pihak penyelenggara dan OPD',
        pengendalianExisting: 'Informasi lisan terkait waktu pengajuan serta sosialisasi',
        efektivitasExisting: 'Belum',
        risikoTersisa: 'Keterlambatan penerbitan rekomendasi',
        skalaKemungkinan: 4,
        skalaDampak: 4, // Skor 19
        opsiPerlakuan: 'Mitigasi',
      ),
      // --- DINSOS: ROO7 (Skor 19 - Prioritas) ---
      RisikoRecord(
        id: 'rk-ds-roo7',
        periodeMrId: perDinsos,
        tipeRisiko: TipeRisiko.roo,
        kodeRisiko: 'ROO7',
        prosesBisnisId: 'pb-ds-3',
        pernyataanRisiko: 'Kuantitas permakanan masih terbatas',
        pemilikUnitId: 'u-ds-rehsos',
        uraianSebab: 'Anggaran terbatas',
        sumberPenyebab: 'Internal',
        controllable: 'C',
        uraianDampak: 'Kebutuhan asupan gizi kurang dan sebagian penerima tidak terlayani',
        pihakTerkena: 'PD, AT, LUT dan GEPENG',
        pengendalianExisting: 'Koordinasi dan konsultasi dengan TAPD dan BANGGAR',
        efektivitasExisting: 'Belum',
        risikoTersisa: 'Sebagian penerima belum terlayani',
        skalaKemungkinan: 4,
        skalaDampak: 4, // Skor 19
        opsiPerlakuan: 'Mitigasi',
      ),
      // --- DINSOS: ROO15 (Skor 19 - Prioritas) ---
      RisikoRecord(
        id: 'rk-ds-roo15',
        periodeMrId: perDinsos,
        tipeRisiko: TipeRisiko.roo,
        kodeRisiko: 'ROO15',
        prosesBisnisId: 'pb-ds-4',
        pernyataanRisiko: 'Masih banyak keluarga miskin yang belum mendapat bansos',
        pemilikUnitId: 'u-ds-dayasos',
        uraianSebab: 'Opdes/Opkel masih kurang memahami kriteria kemiskinan',
        sumberPenyebab: 'Eksternal',
        controllable: 'C',
        uraianDampak: 'Keluarga miskin yang layak tidak mendapatkan bansos',
        pihakTerkena: 'Masyarakat, Pemda',
        pengendalianExisting: 'Bimtek terhadap operator SIKS-NG',
        efektivitasExisting: 'Belum',
        risikoTersisa: 'Keluarga miskin layak belum terakomodir',
        skalaKemungkinan: 4,
        skalaDampak: 4, // Skor 19
        opsiPerlakuan: 'Mitigasi',
      ),
      // --- DINSOS: ROO22 (Skor 7 - DITERIMA! Untuk membuktikan AUTO-FILTER Form 5 & 7!) ---
      RisikoRecord(
        id: 'rk-ds-roo22',
        periodeMrId: perDinsos,
        tipeRisiko: TipeRisiko.roo,
        kodeRisiko: 'ROO22',
        prosesBisnisId: 'pb-ds-5',
        pernyataanRisiko: 'Terjadi perubahan kegiatan usaha KUBe yang berbeda dengan Proposal awal',
        pemilikUnitId: 'u-ds-dayasos',
        uraianSebab: 'Anggota KUBe mengubah jenis usaha tanpa pemberitahuan',
        sumberPenyebab: 'Eksternal',
        controllable: 'C',
        uraianDampak: 'Terhambatnya penyaluran bantuan KUBe',
        pihakTerkena: 'Kelompok KUBe',
        pengendalianExisting: 'Verifikasi lapangan sebelum pencairan',
        efektivitasExisting: 'Memadai',
        risikoTersisa: 'Rendah (dapat diterima)',
        skalaKemungkinan: 2,
        skalaDampak: 2, // Skor 7 (< 12 => OTOMATIS TIDAK MASUK FORM 5 & 7!)
        opsiPerlakuan: 'Terima',
      ),
      // --- DINSOS: RISIKO FRAUD (dari MR-DINSOS.xlsx) ---
      RisikoRecord(
        id: 'rk-ds-frd1',
        periodeMrId: perDinsos,
        tipeRisiko: TipeRisiko.fraud,
        kodeRisiko: 'FRD1',
        tahapanProses: 'Pengelolaan keuangan/kegiatan, Perencanaan dan penganggaran',
        pernyataanRisiko: 'Permintaan imbalan / fasilitas dalam pemberian pelayanan',
        skenarioFraud: 'Pengelola keuangan/kegiatan meminta imbalan atau fasilitas dalam pemberian pelayanan kepada penerima layanan/penyedia',
        kelompokFraud: 'Pemerasan',
        pemilikUnitId: 'u-ds-adum',
        uraianSebab: 'Kurangnya integritas pengelola keuangan (bendahara), PPTK, Staf PPTK',
        sumberPenyebab: 'Internal',
        controllable: 'C',
        uraianDampak: 'Menurunnya kepercayaan masyarakat',
        pihakTerkena: 'Masyarakat & OPD',
        pengendalianExisting: 'Kode etik pegawai, Whistleblowing System (WBS), Unit Pengendalian Gratifikasi',
        efektivitasExisting: 'Kurang Memadai',
        skalaKemungkinan: 2,
        skalaDampak: 4, // Skor 13 (Sedang -> Prioritas!)
        opsiPerlakuan: 'Mitigasi',
      ),
      RisikoRecord(
        id: 'rk-ds-frd2',
        periodeMrId: perDinsos,
        tipeRisiko: TipeRisiko.fraud,
        kodeRisiko: 'FRD2',
        tahapanProses: 'Pengelolaan keuangan/kegiatan, Perencanaan dan penganggaran',
        pernyataanRisiko: 'Penggelapan / pencurian kas dan pengeluaran tidak sah',
        skenarioFraud: 'Pengelola keuangan/kegiatan melakukan pencurian kas melalui penyalahgunaan SPJ atau pengeluaran fiktif',
        kelompokFraud: 'Penggelapan dalam Jabatan',
        pemilikUnitId: 'u-ds-adum',
        uraianSebab: 'Kurangnya integritas & lemahnya pengawasan melekat atasan langsung',
        sumberPenyebab: 'Internal',
        controllable: 'C',
        uraianDampak: 'Kerugian keuangan daerah & menurunnya kepercayaan publik',
        pihakTerkena: 'Pemda & Masyarakat',
        pengendalianExisting: 'Verifikasi SPJ berjenjang, otorisasi pencairan, WBS',
        efektivitasExisting: 'Kurang Memadai',
        skalaKemungkinan: 2,
        skalaDampak: 4, // Skor 13
        opsiPerlakuan: 'Mitigasi',
      ),
      // --- DINSOS: RISIKO KEMITRAAN (dari MR-DINSOS.xlsx) ---
      RisikoRecord(
        id: 'rk-ds-kmt1',
        periodeMrId: perDinsos,
        tipeRisiko: TipeRisiko.kemitraan,
        kodeRisiko: 'KMT1',
        tahapanProses: 'Pelaksanaan Kegiatan Kemitraan',
        pernyataanRisiko: 'Adanya konflik kepentingan antara pemerintah dengan mitra',
        pemilikUnitId: 'u-ds-kadis',
        uraianSebab: 'Keputusan yang dipengaruhi kepentingan pribadi atau kelompok tertentu',
        sumberPenyebab: 'Internal & Eksternal',
        controllable: 'C',
        uraianDampak: 'Program tidak berjalan sesuai rencana, penurunan kepercayaan publik',
        pihakTerkena: 'OPD & Mitra',
        pengendalianExisting: 'Menerapkan kebijakan identifikasi & deklarasi konflik kepentingan',
        efektivitasExisting: 'Memadai',
        skalaKemungkinan: 2,
        skalaDampak: 3, // Skor 11 (Rendah -> Dapat Diterima)
        opsiPerlakuan: 'Terima',
      ),
      // --- BAPPERIDA: RSO1 & ROO1 (OPD Kedua untuk Simulasi Multi-OPD) ---
      RisikoRecord(
        id: 'rk-bp-rso1',
        periodeMrId: perBapperida,
        tipeRisiko: TipeRisiko.rso,
        kodeRisiko: 'RSO1',
        opdIkuId: 'iku-bp-1',
        pernyataanRisiko: 'Program prioritas OPD belum sepenuhnya selaras dengan prioritas daerah dalam RKPD',
        pemilikUnitId: 'u-bp-kaban',
        uraianSebab: 'Waktu konsolidasi sinkronisasi usulan antar OPD terbatas',
        sumberPenyebab: 'Internal & Eksternal',
        controllable: 'C',
        uraianDampak: 'Target IKU keselarasan program prioritas tidak tercapai optimal',
        pihakTerkena: 'BAPPERIDA & Seluruh OPD',
        pengendalianExisting: 'Forum OPD & Musrenbang RKPD',
        efektivitasExisting: 'Kurang Memadai',
        skalaKemungkinan: 4,
        skalaDampak: 4, // Skor 19
        opsiPerlakuan: 'Mitigasi',
      ),
      RisikoRecord(
        id: 'rk-bp-roo1',
        periodeMrId: perBapperida,
        tipeRisiko: TipeRisiko.roo,
        kodeRisiko: 'ROO1',
        prosesBisnisId: 'pb-bp-1',
        pernyataanRisiko: 'Keterlambatan penyelarasan data usulan infrastruktur dengan kebijakan pusat & provinsi',
        pemilikUnitId: 'u-bp-infra',
        uraianSebab: 'Perubahan regulasi/prioritas nasional dan provinsi yang mendadak',
        sumberPenyebab: 'Eksternal',
        controllable: 'UC',
        uraianDampak: 'Penyelesaian dokumen perencanaan & harmonisasi tertunda',
        pihakTerkena: 'Bidang Infrastruktur & OPD Teknis',
        pengendalianExisting: 'Rapat koordinasi berkala bidang',
        efektivitasExisting: 'Kurang Memadai',
        skalaKemungkinan: 5,
        skalaDampak: 5, // Skor 25
        opsiPerlakuan: 'Mitigasi',
      ),
      // --- BPS KABUPATEN LOMBOK TENGAH (TAHUN 2027) ---
      RisikoRecord(
        id: 'rk-bps-rsp1',
        periodeMrId: perBps2027,
        tipeRisiko: TipeRisiko.rsp,
        kodeRisiko: 'RSP1',
        rpjmdSasaranId: 'rs-21',
        pernyataanRisiko: 'Ketidaksinkronan data statistik sektoral antar-OPD dengan standar Satu Data Indonesia (SDI)',
        pemilikUnitId: 'u-bps-epss',
        uraianSebab: 'Belum semua produsen data OPD menerapkan metadata & standar data statistik secara konsisten',
        sumberPenyebab: 'Eksternal',
        controllable: 'C',
        uraianDampak: 'Kualitas perencanaan pembangunan daerah & nilai IPS Kabupaten Lombok Tengah kurang optimal',
        pihakTerkena: 'Pemda Kab. Lombok Tengah & BPS',
        pengendalianExisting: 'Forum Satu Data Daerah & sosialisasi Romantik',
        efektivitasExisting: 'Kurang Memadai',
        risikoTersisa: 'Masih ada kegiatan statistik OPD tanpa rekomendasi',
        skalaKemungkinan: 4,
        skalaDampak: 4, // Skor 19 (Tinggi -> Prioritas)
        opsiPerlakuan: 'Mitigasi',
      ),
      RisikoRecord(
        id: 'rk-bps-rso1',
        periodeMrId: perBps2027,
        tipeRisiko: TipeRisiko.rso,
        kodeRisiko: 'RSO1',
        opdIkuId: 'iku-bps-2',
        pernyataanRisiko: 'Capaian Indeks Pembangunan Statistik (IPS) Kabupaten Lombok Tengah 2027 tidak mencapai target 3,20',
        pemilikUnitId: 'u-bps-kepala',
        uraianSebab: 'Bukti dukung domain EPSS pada OPD lokus belum terdokumentasi lengkap sebelum penilaian',
        sumberPenyebab: 'Internal & Eksternal',
        controllable: 'C',
        uraianDampak: 'Predikat pembinaan statistik sektoral daerah stagnan pada kategori Cukup',
        pihakTerkena: 'BPS & Pemda Lombok Tengah',
        pengendalianExisting: 'Pembinaan EPSS triwulanan',
        efektivitasExisting: 'Kurang Memadai',
        risikoTersisa: 'Kesenjangan kelengkapan bukti dukung OPD lokus',
        skalaKemungkinan: 3,
        skalaDampak: 4, // Skor 17 (Tinggi -> Prioritas)
        opsiPerlakuan: 'Mitigasi',
      ),
      RisikoRecord(
        id: 'rk-bps-roo1',
        periodeMrId: perBps2027,
        tipeRisiko: TipeRisiko.roo,
        kodeRisiko: 'ROO1',
        prosesBisnisId: 'pb-bps-spkrt',
        pernyataanRisiko: 'Keterlambatan pencetakan 280.000+ lembar kuesioner & tingginya drop-out responden pencacahan harian/bulanan SPKRT 2027 (Rp 1,79 M)',
        pemilikUnitId: 'u-bps-dist',
        uraianSebab: 'Beban pencatatan harian rumah tangga tinggi & keterlambatan distribusi dokumen VPKRT27-HR/BL/S',
        sumberPenyebab: 'Internal & Eksternal',
        controllable: 'C',
        uraianDampak: 'Kualitas diagram timbang IHK/SPKRT 2027 menurun & jadwal pengolahan terlambat',
        pihakTerkena: 'Tim Harga/Distribusi & Pengguna Data Inflasi',
        pengendalianExisting: 'Pelatihan intensif 92 petugas & pengawasan lapangan berkala',
        efektivitasExisting: 'Kurang Memadai',
        risikoTersisa: 'Potensi ketidaklengkapan isian harian rumah tangga',
        skalaKemungkinan: 4,
        skalaDampak: 5, // Skor 24 (Sangat Tinggi -> Prioritas #1!)
        opsiPerlakuan: 'Mitigasi',
      ),
      RisikoRecord(
        id: 'rk-bps-roo2',
        periodeMrId: perBps2027,
        tipeRisiko: TipeRisiko.roo,
        kodeRisiko: 'ROO2',
        prosesBisnisId: 'pb-bps-se',
        pernyataanRisiko: 'Penolakan responden pelaku usaha & keterlambatan penyelesaian Survei Ekonomi Terintegrasi / Sensus Ekonomi (Rp 775,99 jt)',
        pemilikUnitId: 'u-bps-dist',
        uraianSebab: 'Kekhawatiran pelaku usaha terkait data omzet/pajak serta jadwal padat 183 petugas lapangan',
        sumberPenyebab: 'Eksternal',
        controllable: 'C',
        uraianDampak: 'Cakupan usaha tidak lengkap & target publikasi Sensus Ekonomi tidak tercapai',
        pihakTerkena: 'Tim Distribusi, Tim Industri & Pemda Lombok Tengah',
        pengendalianExisting: 'Publisitas daerah (Rp 25 jt) & pelatihan Fullboard petugas',
        efektivitasExisting: 'Kurang Memadai',
        risikoTersisa: 'Masih ada usaha skala besar/wisata yang sulit diakses',
        skalaKemungkinan: 4,
        skalaDampak: 4, // Skor 19 (Tinggi -> Prioritas)
        opsiPerlakuan: 'Mitigasi',
      ),
      RisikoRecord(
        id: 'rk-bps-roo3',
        periodeMrId: perBps2027,
        tipeRisiko: TipeRisiko.roo,
        kodeRisiko: 'ROO3',
        prosesBisnisId: 'pb-bps-susenas',
        pernyataanRisiko: 'Tingkat non-respons SUSENAS Maret/Sep (1.070 Ruta) & kendala sinkronisasi DTSEN/SERUTI pada aplikasi FASIH',
        pemilikUnitId: 'u-bps-sosial',
        uraianSebab: 'Kesibukan responden perkotaan/wisata serta keterbatasan sinyal internet saat sinkronisasi FASIH',
        sumberPenyebab: 'Eksternal',
        controllable: 'C',
        uraianDampak: 'Bias estimasi angka kemiskinan & keterlambatan rilis indikator kesejahteraan rakyat',
        pihakTerkena: 'Tim Statistik Sosial & Pemda Lombok Tengah',
        pengendalianExisting: 'Kunjungan ulang PML & uji petik DTSEN',
        efektivitasExisting: 'Kurang Memadai',
        risikoTersisa: 'Penumpukan upload menjelang batas akhir',
        skalaKemungkinan: 4,
        skalaDampak: 4, // Skor 19 (Tinggi -> Prioritas)
        opsiPerlakuan: 'Mitigasi',
      ),
      RisikoRecord(
        id: 'rk-bps-roo4',
        periodeMrId: perBps2027,
        tipeRisiko: TipeRisiko.roo,
        kodeRisiko: 'ROO4',
        prosesBisnisId: 'pb-bps-ksa',
        pernyataanRisiko: 'Ketidaktepatan amatan 1.416 segmen KSA Padi & 576 segmen KSA Jagung serta ubinan akibat cuaca ekstrem/akses lahan',
        pemilikUnitId: 'u-bps-prod',
        uraianSebab: 'Hujan lebat/banjir lokal pada 7 hari terakhir bulan amatan & keterbatasan akses titik segmen',
        sumberPenyebab: 'Eksternal',
        controllable: 'UC',
        uraianDampak: 'Estimasi luas panen & produksi pangan kabupaten kurang presisi',
        pihakTerkena: 'Tim Statistik Produksi & Dinas Pertanian',
        pengendalianExisting: 'Validasi foto geotagging KSA oleh pengawas',
        efektivitasExisting: 'Kurang Memadai',
        risikoTersisa: 'Perlu verifikasi ulang titik segmen bermasalah',
        skalaKemungkinan: 3,
        skalaDampak: 3, // Skor 14 (Sedang -> Prioritas)
        opsiPerlakuan: 'Mitigasi',
      ),
      RisikoRecord(
        id: 'rk-bps-roo5',
        periodeMrId: perBps2027,
        tipeRisiko: TipeRisiko.roo,
        kodeRisiko: 'ROO5',
        prosesBisnisId: 'pb-bps-ti',
        pernyataanRisiko: 'Gangguan jaringan internet kantor, perangkat TI & downtime layanan PST rutin menghambat pelayanan publik',
        pemilikUnitId: 'u-bps-ipds',
        uraianSebab: 'Gangguan ISP/listrik lokal dan usia perangkat komputer/UPS',
        sumberPenyebab: 'Internal',
        controllable: 'C',
        uraianDampak: 'Pelayanan data PST & pengolahan survei terhenti sementara',
        pihakTerkena: 'Tim IPDS, Petugas PST & Pengguna Data',
        pengendalianExisting: 'Pemeliharaan genset/UPS/PC rutin & backup koneksi internet',
        efektivitasExisting: 'Memadai',
        risikoTersisa: 'Rendah (dapat diterima)',
        skalaKemungkinan: 2,
        skalaDampak: 2, // Skor 7 (< 12 -> Otomatis disaring keluar dari Form 5 & 7!)
        opsiPerlakuan: 'Terima',
      ),
      RisikoRecord(
        id: 'rk-bps-roo6',
        periodeMrId: perBps2027,
        tipeRisiko: TipeRisiko.roo,
        kodeRisiko: 'ROO6',
        prosesBisnisId: 'pb-bps-ti',
        pernyataanRisiko: 'Gangguan aplikasi FASIH saat pendataan lapangan (CAPI/sinkronisasi/force close) & kendala aplikasi pengolahan data (web entry/validasi/server lambat)',
        pemilikUnitId: 'u-bps-ipds',
        uraianSebab: 'Trafik server pusat padat saat puncak survei, pembaruan versi aplikasi/template mendadak, bug validasi, & variasi spesifikasi perangkat petugas',
        sumberPenyebab: 'Internal & Eksternal',
        controllable: 'C',
        uraianDampak: 'Pengiriman data lapangan tertunda, penumpukan pengolahan/clean data, & potensi mundurnya jadwal rilis publikasi BPS',
        pihakTerkena: 'Tim IPDS, Petugas Lapangan (PPL/PML), & Tim Teknis Survei',
        pengendalianExisting: 'Grup helpdesk IPDS kabupaten, panduan troubleshooting FASIH, & eskalasi tiket ke BPS Provinsi/Pusat',
        efektivitasExisting: 'Kurang Memadai',
        risikoTersisa: 'Ketergantungan stabilitas server aplikasi pusat pada masa cut-off',
        skalaKemungkinan: 4,
        skalaDampak: 4, // Skor 19 (Tinggi -> Otomatis masuk Form 5 Prioritas & Form 7 RTP!)
        opsiPerlakuan: 'Mitigasi',
      ),
      RisikoRecord(
        id: 'rk-bps-frd1',
        periodeMrId: perBps2027,
        tipeRisiko: TipeRisiko.fraud,
        kodeRisiko: 'FRD1',
        tahapanProses: 'Rekrutmen & Pembayaran Honorarium Mitra Statistik',
        pernyataanRisiko: 'Potensi pungutan/pemotongan honorarium mitra atau rekrutmen mitra tidak objektif',
        skenarioFraud: 'Oknum petugas/pengawas meminta imbalan atau mengutamakan kerabat tidak kompeten dalam penugasan survei',
        kelompokFraud: 'Penyalahgunaan Wewenang / Pungli',
        pemilikUnitId: 'u-bps-umum',
        uraianSebab: 'Kurangnya transparansi alokasi beban tugas & integritas individu',
        sumberPenyebab: 'Internal',
        controllable: 'C',
        uraianDampak: 'Menurunnya integritas lembaga & menggagalkan predikat Zona Integritas WBK',
        pihakTerkena: 'BPS Kab. Lombok Tengah & Mitra',
        pengendalianExisting: 'Transfer langsung ke rekening mitra (non-tunai), aplikasi SOBAT BPS, WBS & Pakta Integritas',
        efektivitasExisting: 'Kurang Memadai',
        skalaKemungkinan: 2,
        skalaDampak: 4, // Skor 13 (Sedang -> Prioritas)
        opsiPerlakuan: 'Mitigasi',
      ),
      RisikoRecord(
        id: 'rk-bps-kmt1',
        periodeMrId: perBps2027,
        tipeRisiko: TipeRisiko.kemitraan,
        kodeRisiko: 'KMT1',
        tahapanProses: 'Pelaksanaan Pencacahan Lapangan oleh Mitra Statistik',
        pernyataanRisiko: 'Mitra statistik mengundurkan diri mendadak di tengah periode pencacahan lapangan',
        pemilikUnitId: 'u-bps-sosial',
        uraianSebab: 'Mitra menerima pekerjaan tetap lain atau kendala kesehatan/mobilitas',
        sumberPenyebab: 'Eksternal',
        controllable: 'C',
        uraianDampak: 'Beban kerja pengawas meningkat & potensi keterlambatan penyelesaian sampel',
        pihakTerkena: 'Tim Survei & Mitra Statistik',
        pengendalianExisting: 'Daftar cadangan mitra terlatih di database SOBAT BPS',
        efektivitasExisting: 'Kurang Memadai',
        skalaKemungkinan: 3,
        skalaDampak: 4, // Skor 17 (Tinggi -> Prioritas)
        opsiPerlakuan: 'Mitigasi',
      ),
    ];

    // 8. Peserta FGD (KKKA - 8 Responden Dinsos)
    final fgdRespondenList = List.generate(
      8,
      (i) => FgdResponden(
        id: 'fgd-ds-${i + 1}',
        periodeMrId: perDinsos,
        urutan: i + 1,
        namaResponden: 'Peserta FGD ${i + 1}',
      ),
    );

    final fgdNilaiList = <RisikoFgdNilai>[];
    final rso1K = [4, 3, 4, 4, 4, 3, 4, 3];
    final rso1D = [3, 4, 4, 4, 4, 4, 3, 3];
    for (var i = 0; i < 8; i++) {
      fgdNilaiList.add(RisikoFgdNilai(
        risikoId: 'rk-ds-rso1',
        respondenId: 'fgd-ds-${i + 1}',
        nilaiKemungkinan: rso1K[i],
        nilaiDampak: rso1D[i],
      ));
    }

    // 9. RTP (Form 7 — HANYA untuk Risiko Prioritas skor >= 12!)
    final rtpList = [
      RtpRecord(
        id: 'rtp-ds-1',
        risikoId: 'rk-ds-rso1',
        celahPengendalian: 'Tidak semua OpDes/OpKel mengacu pada variabel & kriteria kemiskinan',
        rencanaTindak: 'Melaksanakan Muskel/Musdes dalam proses pengusulan, penghentian dan penonaktifan bansos',
        pjUnitId: 'u-ds-kadis',
        targetWaktu: '12 Bulan',
        statusPelaksanaan: 'Berjalan',
        targetKResidual: 2,
        targetDResidual: 3, // Residual 11 (Rendah!)
      ),
      RtpRecord(
        id: 'rtp-ds-2',
        risikoId: 'rk-ds-roo1',
        celahPengendalian: 'Ketidakpahaman masyarakat bahwa PUB/UGB memiliki aturan/legislasi',
        rencanaTindak: 'Sosialisasi terkait Aturan PUB/UGB dan penyusunan SOP batas waktu pengajuan',
        pjUnitId: 'u-ds-dayasos',
        targetWaktu: '12 Bulan',
        statusPelaksanaan: 'Berjalan',
        targetKResidual: 2,
        targetDResidual: 2, // Residual 7
      ),
      RtpRecord(
        id: 'rtp-ds-3',
        risikoId: 'rk-ds-roo7',
        celahPengendalian: 'Belum dipenuhinya usulan penambahan anggaran oleh TAPD/Banggar',
        rencanaTindak: 'Melakukan Koordinasi dan Konsultasi dengan TAPD dan BANGGAR DPRD',
        pjUnitId: 'u-ds-rehsos',
        targetWaktu: '12 Bulan',
        statusPelaksanaan: 'Berjalan',
        targetKResidual: 3,
        targetDResidual: 2, // Residual 10
      ),
      RtpRecord(
        id: 'rtp-ds-4',
        risikoId: 'rk-ds-roo15',
        celahPengendalian: 'Belum terpenuhinya pendataan keluarga miskin yang layak bansos',
        rencanaTindak: 'Menyelenggarakan Bimtek berkala terhadap operator SIKS-NG Desa/Kelurahan',
        pjUnitId: 'u-ds-dayasos',
        targetWaktu: '12 Bulan',
        statusPelaksanaan: 'Berjalan',
        targetKResidual: 2,
        targetDResidual: 3,
      ),
      RtpRecord(
        id: 'rtp-ds-5',
        risikoId: 'rk-ds-frd1',
        celahPengendalian: 'Pemahaman pegawai atas gratifikasi & WBS belum menyeluruh',
        rencanaTindak: 'Memberikan pemahaman berkala mengenai fraud, pakta integritas & penguatan WBS',
        pjUnitId: 'u-ds-kadis',
        targetWaktu: '12 Bulan',
        statusPelaksanaan: 'Berjalan',
        targetKResidual: 1,
        targetDResidual: 3, // Residual 5
      ),
      RtpRecord(
        id: 'rtp-bp-1',
        risikoId: 'rk-bp-roo1',
        celahPengendalian: 'Belum ada jadwal komunikasi rutin dengan kementerian/provinsi',
        rencanaTindak: 'Meningkatkan komunikasi dan sinkronisasi berkala dengan pemerintah pusat dan provinsi',
        pjUnitId: 'u-bp-infra',
        targetWaktu: '12 Bulan',
        statusPelaksanaan: 'Berjalan',
        targetKResidual: 3,
        targetDResidual: 3,
      ),
      // RTP BPS Kab. Lombok Tengah 2027
      RtpRecord(
        id: 'rtp-bps-1',
        risikoId: 'rk-bps-rsp1',
        celahPengendalian: 'Belum semua OPD memiliki wali data & rutin mengajukan Romantik',
        rencanaTindak: 'Menyelenggarakan klinik statistik sektoral & pendampingan langsung pengisian Romantik/Metadata pada 10 OPD prioritas',
        pjUnitId: 'u-bps-epss',
        targetWaktu: 'Triwulan I - III 2027',
        statusPelaksanaan: 'Berjalan',
        targetKResidual: 2,
        targetDResidual: 3, // Residual 11
      ),
      RtpRecord(
        id: 'rtp-bps-2',
        risikoId: 'rk-bps-roo1',
        celahPengendalian: 'Pencetakan 280.000+ lembar kuesioner & beban pencatatan harian rumah tangga SPKRT 2027 rawan terlambat/drop-out',
        rencanaTindak: 'Pengadaan cetak kuesioner VPKRT27 sejak awal Q1, pendampingan intensif 92 petugas, & pemeriksaan mingguan kelengkapan buku harian ruta',
        pjUnitId: 'u-bps-dist',
        targetWaktu: 'Januari s.d. Desember 2027',
        statusPelaksanaan: 'Berjalan',
        targetKResidual: 2,
        targetDResidual: 3, // Residual 11
      ),
      RtpRecord(
        id: 'rtp-bps-3',
        risikoId: 'rk-bps-roo2',
        celahPengendalian: 'Kekhawatiran pelaku usaha terhadap kerahasiaan data & jadwal padat 183 petugas Sensus Ekonomi',
        rencanaTindak: 'Publisitas terpadu dengan Pemda/asosiasi usaha, surat jaminan kerahasiaan UU Statistik, & supervisi lapangan berjenjang',
        pjUnitId: 'u-bps-dist',
        targetWaktu: 'Triwulan II - IV 2027',
        statusPelaksanaan: 'Berjalan',
        targetKResidual: 2,
        targetDResidual: 2, // Residual 7
      ),
      RtpRecord(
        id: 'rtp-bps-susenas',
        risikoId: 'rk-bps-roo3',
        celahPengendalian: 'Kunjungan responden perkotaan/wisata terbatas & upload FASIH menumpuk di akhir periode SUSENAS/DTSEN',
        rencanaTindak: 'Koordinasi awal dengan Kadus/RT, penjadwalan janji temu akhir pekan, serta cut-off sinkronisasi FASIH harian per 3 hari',
        pjUnitId: 'u-bps-sosial',
        targetWaktu: 'Maret & September 2027',
        statusPelaksanaan: 'Berjalan',
        targetKResidual: 2,
        targetDResidual: 2, // Residual 7
      ),
      RtpRecord(
        id: 'rtp-bps-fasih',
        risikoId: 'rk-bps-roo6',
        celahPengendalian: 'Belum ada SOP baku penanganan error FASIH/pengolahan, uji kompatibilitas perangkat petugas sebelum turun lapangan, & penjadwalan sinkronisasi di luar jam puncak',
        rencanaTindak: 'Uji perangkat & versi FASIH saat pelatihan petugas, aktifkan posko helpdesk IPDS (SLA < 4 jam), backup berkala hasil pencacahan/kuesioner cadangan, serta penjadwalan entry/validasi pengolahan bertahap di luar jam sibuk',
        pjUnitId: 'u-bps-ipds',
        targetWaktu: 'Sepanjang 2027 (Setiap Periode Survei)',
        statusPelaksanaan: 'Berjalan',
        targetKResidual: 2,
        targetDResidual: 3, // Residual 11 (Rendah!)
      ),
      RtpRecord(
        id: 'rtp-bps-4',
        risikoId: 'rk-bps-frd1',
        celahPengendalian: 'Sosialisasi anti-pungli ke mitra baru belum rutin sebelum kontrak',
        rencanaTindak: 'Penandatanganan Pakta Integritas digital pada SOBAT BPS & sosialisasi kanal pengaduan WBS pada setiap pelatihan petugas',
        pjUnitId: 'u-bps-umum',
        targetWaktu: 'Setiap Pelatihan 2027',
        statusPelaksanaan: 'Berjalan',
        targetKResidual: 1,
        targetDResidual: 3, // Residual 5
      ),
      RtpRecord(
        id: 'rtp-bps-5',
        risikoId: 'rk-bps-kmt1',
        celahPengendalian: 'Belum semua mitra cadangan mengikuti pelatihan materi survei terbaru',
        rencanaTindak: 'Menyiapkan kuota 10% mitra cadangan terlatih per kecamatan dan monitoring absensi lapangan H+2',
        pjUnitId: 'u-bps-sosial',
        targetWaktu: 'Sebelum Pencacahan 2027',
        statusPelaksanaan: 'Berjalan',
        targetKResidual: 2,
        targetDResidual: 2, // Residual 7
      ),
    ];

    // 10. Infokom (Form 8 — FK ke rtpId!)
    final infokomList = [
      RtpInfokomRecord(
        id: 'inf-ds-1',
        rtpId: 'rtp-ds-1',
        mediaSarana: 'Surat, Rapat / Pertemuan',
        penyediaInformasi: 'Dinas Sosial',
        penerimaInformasi: 'Masyarakat & Pemerintah Desa/Kelurahan',
        rencanaWaktu: 'Januari s.d. Desember 2026',
        realisasiWaktu: 'Triwulan I 2026',
      ),
      RtpInfokomRecord(
        id: 'inf-ds-2',
        rtpId: 'rtp-ds-2',
        mediaSarana: 'Surat, Rapat / Pertemuan',
        penyediaInformasi: 'Dinas Sosial',
        penerimaInformasi: 'Lembaga Penyelenggara PUB/UGB & Masyarakat',
        rencanaWaktu: 'Januari s.d. Desember 2026',
        realisasiWaktu: 'Triwulan I 2026',
      ),
      RtpInfokomRecord(
        id: 'inf-bps-1',
        rtpId: 'rtp-bps-2',
        mediaSarana: 'Surat Resmi, Rapat Koordinasi 92 Petugas SPKRT, & Grup WhatsApp PML/PPL',
        penyediaInformasi: 'BPS Kabupaten Lombok Tengah (Tim Harga/Distribusi)',
        penerimaInformasi: 'Camat, Kepala Desa/Lurah, Responden Ruta SPKRT, & Petugas Lapangan',
        rencanaWaktu: 'Januari s.d. Desember 2027',
        realisasiWaktu: 'Terjadwal 2027',
      ),
      RtpInfokomRecord(
        id: 'inf-bps-2',
        rtpId: 'rtp-bps-3',
        mediaSarana: 'Publisitas Daerah, Surat Jaminan Kerahasiaan Data, & Forum Asosiasi Usaha',
        penyediaInformasi: 'BPS Kabupaten Lombok Tengah',
        penerimaInformasi: 'Pelaku Usaha, Pemda Lombok Tengah, & 183 Petugas Sensus Ekonomi',
        rencanaWaktu: 'Triwulan II - IV 2027',
        realisasiWaktu: 'Terjadwal 2027',
      ),
    ];

    // 11. Monitoring PI (Form 9 — FK ke rtpId!)
    final monitoringList = [
      RtpMonitoringRecord(
        id: 'mon-ds-1',
        rtpId: 'rtp-ds-2',
        metodePemantauan: 'Sosialisasi berupa pertemuan dengan lembaga terkait PUB/UGB',
        pjPemantauan: 'Kadis dan Kabid Dayasos',
        rencanaWaktu: 'Januari s.d. Desember 2026',
        realisasiWaktu: 'Triwulan I 2026',
      ),
      RtpMonitoringRecord(
        id: 'mon-ds-2',
        rtpId: 'rtp-ds-4',
        metodePemantauan: 'Evaluasi hasil Bimtek & audit kualitas data SIKS-NG',
        pjPemantauan: 'Kadis dan Kabid Dayasos',
        rencanaWaktu: 'Setiap Triwulan 2026',
        realisasiWaktu: 'Triwulan I 2026',
      ),
      RtpMonitoringRecord(
        id: 'mon-bps-1',
        rtpId: 'rtp-bps-2',
        metodePemantauan: 'Pemeriksaan mingguan kelengkapan dokumen VPKRT27-HR/BL/S & supervisi lapangan SPKRT 2027',
        pjPemantauan: 'Ketua Tim Harga/Distribusi & Kepala BPS',
        rencanaWaktu: 'Mingguan sepanjang 2027',
        realisasiWaktu: 'Terjadwal 2027',
      ),
      RtpMonitoringRecord(
        id: 'mon-bps-2',
        rtpId: 'rtp-bps-susenas',
        metodePemantauan: 'Dashboard monitoring progres harian FASIH (SUSENAS/DTSEN) & evaluasi mingguan Tim IPDS',
        pjPemantauan: 'Ketua Tim Statistik Sosial & Tim IPDS',
        rencanaWaktu: 'Maret & September 2027',
        realisasiWaktu: 'Terjadwal 2027',
      ),
      RtpMonitoringRecord(
        id: 'mon-bps-fasih',
        rtpId: 'rtp-bps-fasih',
        metodePemantauan: 'Log tiket gangguan FASIH & aplikasi pengolahan, monitoring SLA penyelesaian helpdesk IPDS, serta laporan anomali validasi mingguan',
        pjPemantauan: 'Ketua Tim IPDS & Kepala BPS',
        rencanaWaktu: 'Mingguan selama periode pendataan & pengolahan 2027',
        realisasiWaktu: 'Terjadwal 2027',
      ),
    ];

    // 12. Kejadian Risiko (Form 10 — FK ke risikoId & rtpId!)
    final kejadianList = [
      KejadianRisikoRecord(
        id: 'kj-ds-1',
        risikoId: 'rk-ds-rso1',
        rtpId: 'rtp-ds-1',
        periodeTerjadi: 'Januari - Maret 2026',
        sebabKejadian: 'Masih ditemukan usulan desa yang belum melalui berita acara Musdes',
        dampakKejadian: 'Sebagian usulan dikembalikan untuk verifikasi ulang',
        rencanaPelaksanaanRtp: 'Januari - Desember 2026',
        realisasiPelaksanaanRtp: 'Sudah dilaksanakan pada 40% desa/kelurahan',
      ),
    ];

    // 13. Reviu Inspektorat (14 Pos sesuai MR-DINSOS.xlsx!)
    final reviuList = _defaultReviuItems(perDinsos, withDinsosNotes: true)
      ..addAll(_defaultReviuItems(perBapperida, withDinsosNotes: false))
      ..addAll(_defaultReviuItems(perBps2027, withDinsosNotes: false));

    // 14. Default Users (Isolasi Data per OPD — hanya Admin/Inspektorat melihat semua OPD)
    final userList = defaultUsers();

    // 15. Audit Trail awal
    final auditTrailList = [
      AuditTrailRecord(
        id: 'aud-init-1',
        createdAt: '2026-11-26T08:00:00.000Z',
        userId: 'usr-admin',
        username: 'admin',
        userRole: 'ADMIN_PEMDA',
        opdId: null,
        aksi: 'CREATE',
        modul: 'SYSTEM',
        entitasId: 'seed-v5',
        ringkasan: 'Inisialisasi database 3NF Multi-OPD (DINSOS 2026, BAPPERIDA 2026, BPS Kab. Lombok Tengah 2027) & aktivasi isolasi user per OPD',
      ),
    ];

    return NormalizedDatabase(
      tahunList: tahunList,
      opdList: opdList,
      unitKerjaList: unitKerjaList,
      rpjmdTujuanList: rpjmdTujuanList,
      rpjmdSasaranList: rpjmdSasaranList,
      opdRpjmdMappingList: opdRpjmdMappingList,
      periodeMrList: periodeMrList,
      opdTujuanList: opdTujuanList,
      opdSasaranList: opdSasaranList,
      opdIkuList: opdIkuList,
      opdProgramList: opdProgramList,
      opdPermasalahanList: opdPermasalahanList,
      opdKegiatanList: opdKegiatanList,
      opdSubKegiatanList: opdSubKegiatanList,
      opdProsesBisnisList: opdProsesBisnisList,
      risikoList: risikoList,
      fgdRespondenList: fgdRespondenList,
      fgdNilaiList: fgdNilaiList,
      rtpList: rtpList,
      infokomList: infokomList,
      monitoringList: monitoringList,
      kejadianList: kejadianList,
      reviuList: reviuList,
      userList: userList,
      auditTrailList: auditTrailList,
    );
  }

  static List<AppUserRecord> defaultUsers() => [
        AppUserRecord(
          id: 'usr-admin',
          username: 'admin',
          namaLengkap: 'Administrator Pemda Lombok Tengah',
          passwordHash: PasswordUtil.hash('admin123'),
          role: AppUserRole.adminPemda,
          opdId: null,
        ),
        AppUserRecord(
          id: 'usr-inspektorat',
          username: 'inspektorat',
          namaLengkap: 'Reviewer APIP / Inspektorat Daerah',
          passwordHash: PasswordUtil.hash('apip123'),
          role: AppUserRole.reviewerInspektorat,
          opdId: null,
        ),
        AppUserRecord(
          id: 'usr-bps',
          username: 'bps_loteng',
          namaLengkap: 'Operator MR BPS Kab. Lombok Tengah',
          passwordHash: PasswordUtil.hash('bps2027'),
          role: AppUserRole.operatorOpd,
          opdId: 'opd-bps-loteng',
        ),
        AppUserRecord(
          id: 'usr-viewer-bps',
          username: 'viewer_bps',
          namaLengkap: 'Viewer Data BPS Kab. Lombok Tengah (Read-Only)',
          passwordHash: PasswordUtil.hash('viewer2027'),
          role: AppUserRole.viewerData,
          opdId: 'opd-bps-loteng',
        ),
        AppUserRecord(
          id: 'usr-dinsos',
          username: 'dinsos_loteng',
          namaLengkap: 'Operator MR Dinas Sosial',
          passwordHash: PasswordUtil.hash('dinsos2026'),
          role: AppUserRole.operatorOpd,
          opdId: 'opd-dinsos',
        ),
        AppUserRecord(
          id: 'usr-bapperida',
          username: 'bapperida_loteng',
          namaLengkap: 'Operator MR BAPPERIDA',
          passwordHash: PasswordUtil.hash('bapperida2026'),
          role: AppUserRole.operatorOpd,
          opdId: 'opd-bapperida',
        ),
      ];

  static List<ReviuInspektoratRecord> _defaultReviuItems(
    String periodeMrId, {
    required bool withDinsosNotes,
  }) {
    final specs = [
      ('FRAUD', 'I. Form Risiko Fraud'),
      ('KEMITRAAN', 'II. Form Risiko Kemitraan'),
      ('FORM_2A', 'III. Form 2.a Konteks Strategis Pemda'),
      ('FORM_2B', 'IV. Form 2.b Konteks Strategis OPD'),
      ('FORM_2C', 'V. Form 2.c Konteks Operasional OPD'),
      ('FORM_3A', 'VI. Form 3.a Identifikasi Risiko Strategis Pemda'),
      ('FORM_3B', 'VII. Form 3.b Identifikasi Risiko Strategis OPD'),
      ('FORM_3C', 'VIII. Form 3.c Identifikasi Risiko Operasional OPD'),
      ('FORM_4', 'IX. Form 4 Analisis Risiko'),
      ('FORM_5', 'X. Form 5 Daftar Risiko Prioritas'),
      ('FORM_7', 'XI. Form 7 Rencana Tindak Pengendalian (RTP)'),
      ('FORM_8', 'XII. Form 8 Pengkomunikasian (Infokom)'),
      ('FORM_9', 'XIII. Form 9 Rencana Monitoring PI'),
      ('FORM_10', 'XIV. Form 10 Pencatatan Kejadian Risiko & RTP'),
    ];

    return List.generate(specs.length, (i) {
      final code = specs[i].$1;
      final name = specs[i].$2;
      if (withDinsosNotes && code == 'FORM_3A') {
        return ReviuInspektoratRecord(
          id: 'rev-$periodeMrId-$code',
          periodeMrId: periodeMrId,
          urutan: i + 1,
          kodeFormulir: code,
          namaFormulir: name,
          catatanInspektorat: 'Form identifikasi risiko strategis Pemda belum disusun',
          rekomendasiInspektorat: 'Agar OPD segera melakukan pengisian Form 3.a',
          uraianTindakLanjut: 'OPD akan melakukan perbaikan sesuai rekomendasi',
          statusTindakLanjut: 'Dalam Proses',
        );
      }
      return ReviuInspektoratRecord(
        id: 'rev-$periodeMrId-$code',
        periodeMrId: periodeMrId,
        urutan: i + 1,
        kodeFormulir: code,
        namaFormulir: name,
        catatanInspektorat: withDinsosNotes ? 'Pengisian formulir telah sesuai' : '-',
        rekomendasiInspektorat: '-',
        uraianTindakLanjut: '-',
        statusTindakLanjut: withDinsosNotes ? 'Sesuai' : 'Belum',
      );
    });
  }
}
