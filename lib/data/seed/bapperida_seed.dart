import '../../core/constants/bpkp_constants.dart';
import '../models/risk_models.dart';

/// Data contoh awal bersumber langsung dari file MR.xlsx (BAPPERIDA Kabupaten Lombok Tengah Tahun 2024).
class BapperidaSeed {
  static AssessmentDocument createDefaultDocument() {
    // Inisialisasi jawaban Form 1.a (default 6 responden)
    final ceeAnswers = <String, List<int>>{};
    for (final q in BpkpConstants.ceeQuestions) {
      final id = q['id']!;
      // Simulasi beberapa butir kurang memadai agar terlihat di Form 1.c & Form 6
      if (id == 'B4' || id == 'C7' || id == 'F4' || id == 'F5') {
        ceeAnswers[id] = [2, 2, 3, 2, 2, 2];
      } else {
        ceeAnswers[id] = [3, 3, 4, 3, 3, 4];
      }
    }

    final ceeSummaries = BpkpConstants.ceeSubUnsur.map((su) {
      final code = su['code']!;
      final isWeak = code == 'B' || code == 'C' || code == 'F';
      return CeeSummaryItem(
        subUnsurCode: code,
        hasilDokumen: isWeak ? 'Kurang Memadai' : 'Memadai',
        uraianDokumen: isWeak
            ? 'Belum seluruh dokumen perencanaan dan pengembangan SDM mengintegrasikan budaya sadar risiko.'
            : 'Dokumen kebijakan dan prosedur terkait sub-unsur telah tersedia dan diterapkan.',
        simpulanAkhir: isWeak ? 'Kurang Memadai' : 'Memadai',
        penjelasan: isWeak
            ? 'Perlu penguatan melalui RTP Lingkungan Pengendalian (Form 6).'
            : 'Lingkungan pengendalian berjalan sesuai ketentuan.',
      );
    }).toList();

    return AssessmentDocument(
      id: 'seed-bapperida-2024',
      title: 'BAPPERIDA Kab. Lombok Tengah (2024)',
      profile: AssessmentProfile(
        namaPemda: 'Kabupaten Lombok Tengah',
        namaOpd: 'BAPPERIDA',
        tahunPenilaian: '2024',
        periode: 'Tahun Anggaran 2024',
        urusanPemerintahan: 'Penunjang',
        namaPimpinan: 'LALU WIRANATA, S.IP, MA',
        jabatanPimpinan:
            'Kepala Badan Perencanaan, Penelitian dan Pengembangan Daerah',
        nipPimpinan: '197611282005011006',
        seleraRisiko: 12,
      ),
      ceeAnswers: ceeAnswers,
      ceeDocFindings: [
        CeeDocFinding(
          id: 'doc-1',
          sumberData: 'Dokumen Renstra & Renja 2024',
          uraianKelemahan:
              'Dokumen Renstra/Renja belum menyajikan informasi analisis risiko secara eksplisit.',
          subUnsurCode: 'C',
        ),
        CeeDocFinding(
          id: 'doc-2',
          sumberData: 'Laporan Pengembangan SDM',
          uraianKelemahan:
              'Pelatihan khusus pengelolaan risiko belum terjadwal secara berkala bagi seluruh pegawai.',
          subUnsurCode: 'B',
        ),
      ],
      ceeSummaries: ceeSummaries,
      context: ContextData(
        sumberDataPemda: 'RPJMD Kabupaten Lombok Tengah',
        tujuanStrategisPemda:
            'Meningkatnya tata kelola pemerintahan yang efektif, akuntabel, dan inovatif',
        sasaranRpjmd:
            'Meningkatnya kualitas perencanaan pembangunan daerah yang selaras dan berkelanjutan',
        ikuRpjmd: 'Indeks Perencanaan Pembangunan Daerah',
        prioritasPembangunan:
            'Sinkronisasi perencanaan daerah dan penguatan ekosistem inovasi daerah',
        dinasTerkait: 'BAPPERIDA dan Seluruh OPD Kabupaten Lombok Tengah',
        sumberDataOpd: 'Renstra BAPPERIDA',
        tujuanStrategisOpd:
            'MENINGKATNYA KUALITAS PERENCANAAN, PENELITIAN DAN PENGEMBANGAN DAERAH',
        sasaranStrategisOpd: [
          '1. MENINGKATNYA EFEKTIFITAS PERENCANAAN, PENGENDALIAN, DAN EVALUASI PEMBANGUNAN DAERAH',
          '2. MENINGKATNYA KESELARASAN DAN SINERGI PERENCANAAN DAERAH',
          '3. TERWUJUDNYA INOVASI DAERAH YANG BERKUALITAS',
        ],
        ikuOpdList: [
          IkuItem(
            id: 'iku-1',
            nomor: '2.1',
            uraian: 'Persentase keselarasan prioritas daerah dengan sasaran RPJMD',
            target: '100%',
            terpilih: false,
          ),
          IkuItem(
            id: 'iku-2',
            nomor: '2.2',
            uraian:
                'Persentase keselarasan kinerja program prioritas OPD dengan prioritas pembangunan daerah',
            target: '100%',
            terpilih: true,
          ),
          IkuItem(
            id: 'iku-3',
            nomor: '2.3',
            uraian: 'Persentase OPD dengan rata-rata capaian kinerja tinggi',
            target: '100%',
            terpilih: false,
          ),
          IkuItem(
            id: 'iku-4',
            nomor: '3.1',
            uraian: 'Persentase keselarasan Renstra dengan RKPD',
            target: '100%',
            terpilih: false,
          ),
          IkuItem(
            id: 'iku-5',
            nomor: '3.2',
            uraian: 'Persentase keselarasan Renja dengan RKPD',
            target: '100%',
            terpilih: false,
          ),
          IkuItem(
            id: 'iku-6',
            nomor: '3.3',
            uraian:
                'Persentase inovasi daerah yang dimanfaatkan dan/atau yang direplikasi',
            target: '100%',
            terpilih: true,
          ),
        ],
        sumberDataOperasional: 'Renja Tahun 2024',
        kegiatanList: [
          KegiatanItem(
            id: 'keg-1',
            nomor: '2.1',
            program:
                'PROGRAM KOORDINASI DAN SINKRONISASI PERENCANAAN PEMBANGUNAN DAERAH',
            namaKegiatan:
                'Koordinasi Perencanaan Bidang Infrastruktur dan Kewilayahan',
            indikator:
                'Dokumen perencanaan, dokumen monev dan dokumen harmonisasi bidang Infrastruktur dan Kewilayahan',
            target: '8 Dok',
            terpilih: true,
          ),
          KegiatanItem(
            id: 'keg-2',
            nomor: '2.2',
            program:
                'PROGRAM KOORDINASI DAN SINKRONISASI PERENCANAAN PEMBANGUNAN DAERAH',
            namaKegiatan:
                'Koordinasi Perencanaan Bidang Pemerintahan dan Pembangunan Manusia',
            indikator:
                'Dokumen perencanaan, dokumen monev dan dokumen harmonisasi bidang Pemerintahan dan PM',
            target: '8 Dok',
            terpilih: true,
          ),
          KegiatanItem(
            id: 'keg-3',
            nomor: '2.3',
            program:
                'PROGRAM KOORDINASI DAN SINKRONISASI PERENCANAAN PEMBANGUNAN DAERAH',
            namaKegiatan:
                'Koordinasi Perencanaan Bidang Perekonomian dan SDA (Sumber Daya Alam)',
            indikator:
                'Dokumen perencanaan, dokumen monev dan dokumen harmonisasi bidang Perekonomian dan SDA',
            target: '8 Dok',
            terpilih: true,
          ),
          KegiatanItem(
            id: 'keg-4',
            nomor: '3.3',
            program: 'PROGRAM PENELITIAN DAN PENGEMBANGAN DAERAH',
            namaKegiatan: 'Pengembangan Inovasi dan Teknologi',
            indikator: 'Dokumen Laporan Pengembangan Inovasi dan Teknologi',
            target: '1 Dok',
            terpilih: true,
          ),
        ],
      ),
      kkkaRespondents: [
        'Zarosihan',
        'Mintane',
        'Samsul Rizal',
        'drh Taufiq',
        'Ernie Isis',
        'Anusapati',
        'Henry Kadafi',
        'Farida Sakinah',
        'Prade',
        'Sri',
      ],
      risks: [
        RiskItem(
          id: 'risk-rso1',
          category: RiskCategory.strategisOpd,
          kodeRisiko: 'RSO1',
          sasaranAtauKegiatan:
              '2. MENINGKATNYA KESELARASAN DAN SINERGI PERENCANAAN DAERAH',
          indikatorKinerja:
              'Persentase keselarasan kinerja program prioritas OPD dengan prioritas pembangunan daerah',
          pernyataanRisiko:
              'Program prioritas OPD belum sepenuhnya selaras dengan prioritas pembangunan daerah dalam RKPD',
          pemilikRisiko: 'Kepala BAPPERIDA',
          penyebab:
              'Konsolidasi dan sinkronisasi usulan perencanaan antar OPD masih terbatas waktunya',
          sumberPenyebab: 'Internal/Eksternal',
          controllable: 'C',
          dampak:
              'Target IKU keselarasan program prioritas tidak tercapai optimal',
          pihakTerkena: 'BAPPERIDA dan Seluruh OPD',
          pengendalianExisting: 'Forum OPD dan Musrenbang RKPD',
          efektivitasExisting: 'Kurang Memadai',
          risikoTersisa: 'Masih terdapat usulan program yang kurang sinkron',
          kkkaKemungkinan: [4, 5, 5, 4, 4, 4, 5, 4, 4, 4],
          kkkaDampak: [4, 5, 5, 5, 4, 4, 4, 5, 4, 4],
          skalaKemungkinan: 4,
          skalaDampak: 4,
          celahPengendalian:
              'Intensitas rapat konsolidasi teknis lintas bidang masih kurang',
          rencanaTindakPengendalian: 'Meningkatkan intensitas konsolidasi',
          penanggungJawabRtp: 'Kepala BAPPERIDA / Kabid PPEPD',
          targetWaktuRtp: '12 Bulan',
        ),
        RiskItem(
          id: 'risk-roo1',
          category: RiskCategory.operasionalOpd,
          kodeRisiko: 'ROO1',
          sasaranAtauKegiatan:
              'Koordinasi Perencanaan Bidang Infrastruktur dan Kewilayahan',
          subKegiatan: 'Koordinasi Penyusunan Dokumen Perencanaan Infrastruktur',
          indikatorKinerja:
              'Dokumen perencanaan, monev dan harmonisasi bidang Infrastruktur (8 Dok)',
          pernyataanRisiko:
              'Keterlambatan penyelarasan data usulan infrastruktur dengan kebijakan pusat dan provinsi',
          pemilikRisiko: 'Kabid Infrastruktur dan Kewilayahan',
          penyebab:
              'Perubahan regulasi/prioritas nasional dan provinsi yang mendadak',
          sumberPenyebab: 'Eksternal',
          controllable: 'UC',
          dampak: 'Penyelesaian dokumen perencanaan dan harmonisasi tertunda',
          pihakTerkena: 'Bidang Infrastruktur & OPD Teknis',
          pengendalianExisting: 'Rapat koordinasi berkala bidang',
          efektivitasExisting: 'Kurang Memadai',
          risikoTersisa: 'Revisi dokumen berulang menjelang tenggat',
          kkkaKemungkinan: [5, 5, 5, 4, 4, 4, 5, 5, 5, 3],
          kkkaDampak: [5, 5, 5, 5, 5, 5, 4, 5, 5, 4],
          skalaKemungkinan: 5,
          skalaDampak: 5,
          celahPengendalian:
              'Belum ada jadwal komunikasi rutin dengan kementerian/provinsi',
          rencanaTindakPengendalian:
              'Meningkatkan komunikasi dengan pemerintah pusat dan provinsi',
          penanggungJawabRtp: 'Kabid Infrastruktur dan Kewilayahan',
          targetWaktuRtp: '12 Bulan',
        ),
        RiskItem(
          id: 'risk-roo2',
          category: RiskCategory.operasionalOpd,
          kodeRisiko: 'ROO2',
          sasaranAtauKegiatan:
              'Koordinasi Perencanaan Bidang Pemerintahan dan Pembangunan Manusia',
          subKegiatan: 'Koordinasi Penyusunan Dokumen Perencanaan PPM',
          indikatorKinerja:
              'Dokumen perencanaan, monev dan harmonisasi bidang PPM (8 Dok)',
          pernyataanRisiko:
              'Ketidaksinkronan indikator kinerja bidang PPM dengan target nasional dan provinsi',
          pemilikRisiko: 'Kabid Pemerintahan dan Pembangunan Manusia',
          penyebab:
              'Perbedaan pemutakhiran data sektoral antara OPD dengan pemerintah pusat/provinsi',
          sumberPenyebab: 'Internal/Eksternal',
          controllable: 'C',
          dampak: 'Kualitas dokumen harmonisasi bidang PPM menurun',
          pihakTerkena: 'Bidang PPM & OPD Layanan Dasar',
          pengendalianExisting: 'Desk verifikasi Renja OPD',
          efektivitasExisting: 'Kurang Memadai',
          risikoTersisa: 'Perlu penyesuaian berulang pada target indikator',
          kkkaKemungkinan: [5, 5, 5, 4, 4, 4, 5, 5, 5, 3],
          kkkaDampak: [5, 5, 5, 5, 5, 5, 4, 5, 5, 4],
          skalaKemungkinan: 5,
          skalaDampak: 5,
          celahPengendalian:
              'Koordinasi lintas jenjang pemerintahan belum terdokumentasi rutin',
          rencanaTindakPengendalian:
              'Meningkatkan komunikasi dengan pemerintah pusat dan provinsi',
          penanggungJawabRtp: 'Kabid Pemerintahan dan Pembangunan Manusia',
          targetWaktuRtp: '12 Bulan',
        ),
        RiskItem(
          id: 'risk-roo3',
          category: RiskCategory.operasionalOpd,
          kodeRisiko: 'ROO3',
          sasaranAtauKegiatan:
              'Koordinasi Perencanaan Bidang Perekonomian dan SDA',
          subKegiatan: 'Koordinasi Penyusunan Dokumen Perencanaan Perekonomian',
          indikatorKinerja:
              'Dokumen perencanaan, monev dan harmonisasi bidang Perekonomian & SDA (8 Dok)',
          pernyataanRisiko:
              'Ketidaksesuaian perencanaan program perekonomian & SDA dengan kebijakan makro daerah/pusat',
          pemilikRisiko: 'Kabid Perekonomian dan SDA',
          penyebab:
              'Dinamika kebijakan ekonomi pusat/provinsi dan data potensi daerah belum terintegrasi',
          sumberPenyebab: 'Eksternal',
          controllable: 'UC',
          dampak: 'Dokumen perencanaan ekonomi dan SDA kurang tepat sasaran',
          pihakTerkena: 'Bidang Perekonomian & OPD Ekonomi',
          pengendalianExisting: 'Rapat koordinasi sektoral',
          efektivitasExisting: 'Kurang Memadai',
          risikoTersisa: 'Kesenjangan data ekonomi lintas sektor',
          kkkaKemungkinan: [5, 5, 5, 4, 4, 4, 5, 5, 5, 3],
          kkkaDampak: [5, 5, 5, 5, 5, 5, 4, 5, 5, 4],
          skalaKemungkinan: 5,
          skalaDampak: 5,
          celahPengendalian:
              'Saluran komunikasi kebijakan sektoral dengan pusat/provinsi belum optimal',
          rencanaTindakPengendalian:
              'Meningkatkan komunikasi dengan pemerintah pusat dan provinsi',
          penanggungJawabRtp: 'Kabid Perekonomian dan SDA',
          targetWaktuRtp: '12 Bulan',
        ),
        RiskItem(
          id: 'risk-roo4',
          category: RiskCategory.operasionalOpd,
          kodeRisiko: 'ROO4',
          sasaranAtauKegiatan: 'Pengembangan Inovasi dan Teknologi',
          subKegiatan: 'Inventarisasi dan Fasilitasi Inovasi Daerah',
          indikatorKinerja:
              'Dokumen Laporan Pengembangan Inovasi dan Teknologi (1 Dok)',
          pernyataanRisiko:
              'Rendahnya jumlah inovasi daerah yang terdokumentasi, dimanfaatkan, dan direplikasi OPD',
          pemilikRisiko: 'Kabid Penelitian dan Pengembangan',
          penyebab:
              'OPD belum melaporkan seluruh inovasi yang telah berjalan secara sistematis',
          sumberPenyebab: 'Internal',
          controllable: 'C',
          dampak:
              'Capaian IKU pemanfaatan/replikasi inovasi daerah dan Indeks Inovasi Daerah tidak optimal',
          pihakTerkena: 'BAPPERIDA dan Pemda Kab. Lombok Tengah',
          pengendalianExisting: 'Surat edaran pelaporan inovasi tahunan',
          efektivitasExisting: 'Kurang Memadai',
          risikoTersisa: 'Masih ada inovasi OPD yang belum terinventarisasi',
          kkkaKemungkinan: [2, 4, 4, 4, 3, 4, 4, 4, 3, 4],
          kkkaDampak: [3, 4, 4, 4, 2, 4, 3, 4, 4, 3],
          skalaKemungkinan: 4,
          skalaDampak: 4,
          celahPengendalian:
              'Pendampingan inventarisasi dan klinik inovasi ke OPD belum merata',
          rencanaTindakPengendalian:
              'Melakukan inventarisasi inovasi secara maksimal',
          penanggungJawabRtp: 'Kabid Penelitian dan Pengembangan',
          targetWaktuRtp: '12 Bulan',
        ),
      ],
      rtpCeList: [
        RtpCeItem(
          id: 'rtpce-1',
          kondisiKurangMemadai:
              'Belum tersedianya pelatihan pengelolaan risiko secara berkala bagi pegawai',
          rencanaTindakPerbaikan:
              'Menyelenggarakan bimtek/sosialisasi SPIP dan Manajemen Risiko internal OPD',
          penanggungJawab: 'Sekretaris BAPPERIDA',
          targetWaktu: 'Triwulan II 2024',
        ),
        RtpCeItem(
          id: 'rtpce-2',
          kondisiKurangMemadai:
              'Dokumen Renja belum memuat informasi risiko operasional secara eksplisit',
          rencanaTindakPerbaikan:
              'Mengintegrasikan register risiko ke dalam proses penyusunan Renja tahunan',
          penanggungJawab: 'Kabid PPEPD',
          targetWaktu: 'Triwulan III 2024',
        ),
      ],
      rtpEvaluations: [
        RtpEvaluationItem(
          id: 'eval-1',
          kegiatan: 'Pengembangan Inovasi dan Teknologi',
          kodeRisiko: 'ROO4',
          pernyataanRisiko:
              'Rendahnya jumlah inovasi daerah yang terdokumentasi dan direplikasi',
          pemilikRisiko: 'Kabid Litbang',
          penyebab: 'Kurangnya pelaporan inovasi dari OPD',
          dampak: 'Skor Indeks Inovasi Daerah belum maksimal',
          pengendalianExisting: 'Surat edaran pelaporan inovasi',
          jenisPengendalian: 'P',
          efektivitasExisting: 'Kurang Memadai',
          pengendalianDibutuhkan:
              'Melakukan inventarisasi inovasi secara maksimal & pendampingan OPD',
          hasilEvaluasiRtp:
              'Sudah dilakukan klinik inovasi pada 60% OPD, perlu dilanjutkan tahun berjalan',
          efektivitasRtp: 'Kurang Efektif',
        ),
      ],
      infokomList: [
        InfokomItem(
          id: 'info-1',
          kegiatanPengendalian: 'Meningkatkan intensitas konsolidasi perencanaan',
          mediaSarana: 'Rapat Koordinasi, Surat Edaran, dan Grup Koordinasi OPD',
          penyediaInformasi: 'BAPPERIDA',
          penerimaInformasi: 'Seluruh Kasubbag Perencanaan OPD',
          rencanaWaktu: 'Triwulan I - IV 2024',
          realisasiWaktu: 'Triwulan I 2024',
          keterangan: 'Berjalan sesuai jadwal',
        ),
      ],
      monitoringPiList: [
        MonitoringPiItem(
          id: 'mon-1',
          kegiatanPengendalian: 'Melakukan inventarisasi inovasi secara maksimal',
          metodePemantauan: 'Monitoring berkala & reviu daftar inovasi triwulanan',
          penanggungJawab: 'Kabid Litbang & Tim SPIP OPD',
          rencanaWaktu: 'Setiap Triwulan',
          realisasiWaktu: 'Triwulan I 2024',
          keterangan: 'Terdokumentasi dalam berita acara monev',
        ),
      ],
      riskEventList: [
        RiskEventItem(
          id: 'ev-1',
          riskId: 'risk-roo4',
          kodeRisiko: 'ROO4',
          pernyataanRisiko:
              'Rendahnya jumlah inovasi daerah yang terdokumentasi, dimanfaatkan, dan direplikasi OPD',
          tanggalTerjadi: '2024-03-15',
          sebabKejadian:
              'Beberapa OPD belum melengkapi dokumen bukti dukung inovasi tepat waktu',
          dampakKejadian: 'Rekapitulasi awal inovasi tertunda 2 minggu',
          keteranganKejadian: 'Telah ditindaklanjuti dengan pendampingan langsung',
          rtpTerkait: 'Melakukan inventarisasi inovasi secara maksimal',
          rencanaPelaksanaanRtp: 'Triwulan I - IV 2024',
          realisasiPelaksanaanRtp: 'Terlaksana 50% (pendampingan tahap 1)',
          keteranganRtp: 'Berlanjut pada triwulan berikutnya',
        ),
      ],
    );
  }
}
