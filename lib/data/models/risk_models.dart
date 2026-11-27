import '../../core/utils/risk_calculator.dart';

enum RiskCategory {
  strategisPemda('Strategis Pemda', 'RSP'),
  strategisOpd('Strategis OPD', 'RSO'),
  operasionalOpd('Operasional OPD', 'ROO');

  final String label;
  final String prefix;
  const RiskCategory(this.label, this.prefix);

  static RiskCategory fromName(String? name) {
    return RiskCategory.values.firstWhere(
      (e) => e.name == name,
      orElse: () => RiskCategory.operasionalOpd,
    );
  }
}

/// Profil Pemda / OPD untuk satu Dokumen Penilaian Risiko
class AssessmentProfile {
  String namaPemda;
  String namaOpd;
  String tahunPenilaian;
  String periode;
  String urusanPemerintahan;
  String namaPimpinan;
  String jabatanPimpinan;
  String nipPimpinan;
  int seleraRisiko;

  AssessmentProfile({
    this.namaPemda = 'Kabupaten Lombok Tengah',
    this.namaOpd = 'BAPPERIDA',
    this.tahunPenilaian = '2024',
    this.periode = 'Tahun Anggaran 2024',
    this.urusanPemerintahan = 'Penunjang',
    this.namaPimpinan = 'LALU WIRANATA, S.IP, MA',
    this.jabatanPimpinan = 'Kepala Badan Perencanaan, Penelitian dan Pengembangan Daerah',
    this.nipPimpinan = '197611282005011006',
    this.seleraRisiko = 12,
  });

  Map<String, dynamic> toJson() => {
        'namaPemda': namaPemda,
        'namaOpd': namaOpd,
        'tahunPenilaian': tahunPenilaian,
        'periode': periode,
        'urusanPemerintahan': urusanPemerintahan,
        'namaPimpinan': namaPimpinan,
        'jabatanPimpinan': jabatanPimpinan,
        'nipPimpinan': nipPimpinan,
        'seleraRisiko': seleraRisiko,
      };

  factory AssessmentProfile.fromJson(Map<String, dynamic> j) => AssessmentProfile(
        namaPemda: j['namaPemda'] ?? '',
        namaOpd: j['namaOpd'] ?? '',
        tahunPenilaian: j['tahunPenilaian'] ?? '2024',
        periode: j['periode'] ?? '',
        urusanPemerintahan: j['urusanPemerintahan'] ?? '',
        namaPimpinan: j['namaPimpinan'] ?? '',
        jabatanPimpinan: j['jabatanPimpinan'] ?? '',
        nipPimpinan: j['nipPimpinan'] ?? '',
        seleraRisiko: j['seleraRisiko'] ?? 12,
      );
}

/// Form 1.b: Temuan Kelemahan CEE Berdasarkan Dokumen
class CeeDocFinding {
  String id;
  String sumberData;
  String uraianKelemahan;
  String subUnsurCode; // A..H

  CeeDocFinding({
    required this.id,
    required this.sumberData,
    required this.uraianKelemahan,
    required this.subUnsurCode,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'sumberData': sumberData,
        'uraianKelemahan': uraianKelemahan,
        'subUnsurCode': subUnsurCode,
      };

  factory CeeDocFinding.fromJson(Map<String, dynamic> j) => CeeDocFinding(
        id: j['id'] ?? '',
        sumberData: j['sumberData'] ?? '',
        uraianKelemahan: j['uraianKelemahan'] ?? '',
        subUnsurCode: j['subUnsurCode'] ?? 'A',
      );
}

/// Form 1.c: Simpulan CEE per Sub-Unsur (Dokumen + Persepsi)
class CeeSummaryItem {
  String subUnsurCode; // A..H
  String hasilDokumen; // Memadai / Kurang Memadai
  String uraianDokumen;
  String simpulanAkhir; // Memadai / Kurang Memadai
  String penjelasan;

  CeeSummaryItem({
    required this.subUnsurCode,
    this.hasilDokumen = 'Memadai',
    this.uraianDokumen = '',
    this.simpulanAkhir = 'Memadai',
    this.penjelasan = '',
  });

  Map<String, dynamic> toJson() => {
        'subUnsurCode': subUnsurCode,
        'hasilDokumen': hasilDokumen,
        'uraianDokumen': uraianDokumen,
        'simpulanAkhir': simpulanAkhir,
        'penjelasan': penjelasan,
      };

  factory CeeSummaryItem.fromJson(Map<String, dynamic> j) => CeeSummaryItem(
        subUnsurCode: j['subUnsurCode'] ?? 'A',
        hasilDokumen: j['hasilDokumen'] ?? 'Memadai',
        uraianDokumen: j['uraianDokumen'] ?? '',
        simpulanAkhir: j['simpulanAkhir'] ?? 'Memadai',
        penjelasan: j['penjelasan'] ?? '',
      );
}

/// Item IKU pada Form 2.b
class IkuItem {
  String id;
  String nomor;
  String uraian;
  String target;
  bool terpilih;

  IkuItem({
    required this.id,
    required this.nomor,
    required this.uraian,
    required this.target,
    this.terpilih = true,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'nomor': nomor,
        'uraian': uraian,
        'target': target,
        'terpilih': terpilih,
      };

  factory IkuItem.fromJson(Map<String, dynamic> j) => IkuItem(
        id: j['id'] ?? '',
        nomor: j['nomor'] ?? '',
        uraian: j['uraian'] ?? '',
        target: j['target'] ?? '',
        terpilih: j['terpilih'] ?? true,
      );
}

/// Item Kegiatan Operasional pada Form 2.c
class KegiatanItem {
  String id;
  String nomor;
  String program;
  String namaKegiatan;
  String indikator;
  String target;
  bool terpilih;

  KegiatanItem({
    required this.id,
    required this.nomor,
    required this.program,
    required this.namaKegiatan,
    required this.indikator,
    required this.target,
    this.terpilih = true,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'nomor': nomor,
        'program': program,
        'namaKegiatan': namaKegiatan,
        'indikator': indikator,
        'target': target,
        'terpilih': terpilih,
      };

  factory KegiatanItem.fromJson(Map<String, dynamic> j) => KegiatanItem(
        id: j['id'] ?? '',
        nomor: j['nomor'] ?? '',
        program: j['program'] ?? '',
        namaKegiatan: j['namaKegiatan'] ?? '',
        indikator: j['indikator'] ?? '',
        target: j['target'] ?? '',
        terpilih: j['terpilih'] ?? true,
      );
}

/// Form 2.a, 2.b, 2.c: Penetapan Konteks
class ContextData {
  // Form 2.a Strategis Pemda
  String sumberDataPemda;
  String tujuanStrategisPemda;
  String sasaranRpjmd;
  String ikuRpjmd;
  String prioritasPembangunan;
  String dinasTerkait;

  // Form 2.b Strategis OPD
  String sumberDataOpd;
  String tujuanStrategisOpd;
  List<String> sasaranStrategisOpd;
  List<IkuItem> ikuOpdList;

  // Form 2.c Operasional OPD
  String sumberDataOperasional;
  List<KegiatanItem> kegiatanList;

  ContextData({
    this.sumberDataPemda = 'RPJMD Kabupaten Lombok Tengah',
    this.tujuanStrategisPemda = '',
    this.sasaranRpjmd = '',
    this.ikuRpjmd = '',
    this.prioritasPembangunan = '',
    this.dinasTerkait = '',
    this.sumberDataOpd = 'Renstra BAPPERIDA',
    this.tujuanStrategisOpd = '',
    List<String>? sasaranStrategisOpd,
    List<IkuItem>? ikuOpdList,
    this.sumberDataOperasional = 'Renja Tahun 2024',
    List<KegiatanItem>? kegiatanList,
  })  : sasaranStrategisOpd = sasaranStrategisOpd ?? [],
        ikuOpdList = ikuOpdList ?? [],
        kegiatanList = kegiatanList ?? [];

  Map<String, dynamic> toJson() => {
        'sumberDataPemda': sumberDataPemda,
        'tujuanStrategisPemda': tujuanStrategisPemda,
        'sasaranRpjmd': sasaranRpjmd,
        'ikuRpjmd': ikuRpjmd,
        'prioritasPembangunan': prioritasPembangunan,
        'dinasTerkait': dinasTerkait,
        'sumberDataOpd': sumberDataOpd,
        'tujuanStrategisOpd': tujuanStrategisOpd,
        'sasaranStrategisOpd': sasaranStrategisOpd,
        'ikuOpdList': ikuOpdList.map((e) => e.toJson()).toList(),
        'sumberDataOperasional': sumberDataOperasional,
        'kegiatanList': kegiatanList.map((e) => e.toJson()).toList(),
      };

  factory ContextData.fromJson(Map<String, dynamic> j) => ContextData(
        sumberDataPemda: j['sumberDataPemda'] ?? '',
        tujuanStrategisPemda: j['tujuanStrategisPemda'] ?? '',
        sasaranRpjmd: j['sasaranRpjmd'] ?? '',
        ikuRpjmd: j['ikuRpjmd'] ?? '',
        prioritasPembangunan: j['prioritasPembangunan'] ?? '',
        dinasTerkait: j['dinasTerkait'] ?? '',
        sumberDataOpd: j['sumberDataOpd'] ?? '',
        tujuanStrategisOpd: j['tujuanStrategisOpd'] ?? '',
        sasaranStrategisOpd: List<String>.from(j['sasaranStrategisOpd'] ?? []),
        ikuOpdList: (j['ikuOpdList'] as List? ?? [])
            .map((e) => IkuItem.fromJson(e))
            .toList(),
        sumberDataOperasional: j['sumberDataOperasional'] ?? '',
        kegiatanList: (j['kegiatanList'] as List? ?? [])
            .map((e) => KegiatanItem.fromJson(e))
            .toList(),
      );
}

/// Form 3.a, 3.b, 3.c + KKKA + Form 4 + Form 5 + Form 7 (Terintegrasi per Risiko)
class RiskItem {
  String id;
  RiskCategory category;
  String kodeRisiko;

  // Konteks terkait (Tujuan/Sasaran atau Kegiatan/Sub Kegiatan)
  String sasaranAtauKegiatan;
  String subKegiatan; // khusus Form 3.c
  String indikatorKinerja;

  // Identifikasi (Form 3)
  String pernyataanRisiko;
  String pemilikRisiko;
  String penyebab;
  String sumberPenyebab; // Internal / Eksternal / Internal & Eksternal
  String controllable; // C / UC
  String dampak;
  String pihakTerkena;
  String pengendalianExisting;
  String efektivitasExisting; // Memadai / Kurang Memadai / Belum Ada
  String risikoTersisa;

  // Analisis Risiko (KKKA & Form 4)
  List<int> kkkaKemungkinan; // Pendapat responden (1..5)
  List<int> kkkaDampak; // Pendapat responden (1..5)
  int skalaKemungkinan; // 1..5 (otomatis dari modus KKKA atau manual)
  int skalaDampak; // 1..5 (otomatis dari modus KKKA atau manual)

  // Evaluasi Risiko (SNI ISO 31000:2018 / Form 5)
  String opsiPerlakuan; // Mitigasi (Kurangi) / Hindari / Bagi (Transfer) / Terima

  // Rencana Tindak Pengendalian / Perlakuan Risiko (Form 7)
  String celahPengendalian;
  String rencanaTindakPengendalian;
  String penanggungJawabRtp;
  String targetWaktuRtp;
  String statusPelaksanaanRtp; // Belum Mulai / Berjalan / Selesai

  // Target Risiko Residual setelah Perlakuan (SNI ISO 31000:2018)
  int targetKemungkinanResidual; // 1..5
  int targetDampakResidual; // 1..5

  RiskItem({
    required this.id,
    required this.category,
    required this.kodeRisiko,
    this.sasaranAtauKegiatan = '',
    this.subKegiatan = '',
    this.indikatorKinerja = '',
    required this.pernyataanRisiko,
    this.pemilikRisiko = '',
    this.penyebab = '',
    this.sumberPenyebab = 'Internal',
    this.controllable = 'C',
    this.dampak = '',
    this.pihakTerkena = '',
    this.pengendalianExisting = '',
    this.efektivitasExisting = 'Kurang Memadai',
    this.risikoTersisa = '',
    List<int>? kkkaKemungkinan,
    List<int>? kkkaDampak,
    this.skalaKemungkinan = 3,
    this.skalaDampak = 3,
    this.opsiPerlakuan = 'Mitigasi (Kurangi)',
    this.celahPengendalian = '',
    this.rencanaTindakPengendalian = '',
    this.penanggungJawabRtp = '',
    this.targetWaktuRtp = '12 Bulan',
    this.statusPelaksanaanRtp = 'Berjalan',
    int? targetKemungkinanResidual,
    int? targetDampakResidual,
  })  : kkkaKemungkinan = kkkaKemungkinan ?? [],
        kkkaDampak = kkkaDampak ?? [],
        targetKemungkinanResidual = targetKemungkinanResidual ??
            (skalaKemungkinan > 1 ? skalaKemungkinan - 1 : 1),
        targetDampakResidual =
            targetDampakResidual ?? (skalaDampak > 1 ? skalaDampak - 1 : 1);

  int get effectiveKemungkinan {
    final mode = RiskCalculator.calculateMode(kkkaKemungkinan);
    return mode > 0 ? mode : skalaKemungkinan.clamp(1, 5);
  }

  int get effectiveDampak {
    final mode = RiskCalculator.calculateMode(kkkaDampak);
    return mode > 0 ? mode : skalaDampak.clamp(1, 5);
  }

  int get skorRisiko =>
      RiskCalculator.calculateScore(effectiveKemungkinan, effectiveDampak);

  int get skorResidual => RiskCalculator.calculateScore(
        targetKemungkinanResidual.clamp(1, 5),
        targetDampakResidual.clamp(1, 5),
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'category': category.name,
        'kodeRisiko': kodeRisiko,
        'sasaranAtauKegiatan': sasaranAtauKegiatan,
        'subKegiatan': subKegiatan,
        'indikatorKinerja': indikatorKinerja,
        'pernyataanRisiko': pernyataanRisiko,
        'pemilikRisiko': pemilikRisiko,
        'penyebab': penyebab,
        'sumberPenyebab': sumberPenyebab,
        'controllable': controllable,
        'dampak': dampak,
        'pihakTerkena': pihakTerkena,
        'pengendalianExisting': pengendalianExisting,
        'efektivitasExisting': efektivitasExisting,
        'risikoTersisa': risikoTersisa,
        'kkkaKemungkinan': kkkaKemungkinan,
        'kkkaDampak': kkkaDampak,
        'skalaKemungkinan': skalaKemungkinan,
        'skalaDampak': skalaDampak,
        'opsiPerlakuan': opsiPerlakuan,
        'celahPengendalian': celahPengendalian,
        'rencanaTindakPengendalian': rencanaTindakPengendalian,
        'penanggungJawabRtp': penanggungJawabRtp,
        'targetWaktuRtp': targetWaktuRtp,
        'statusPelaksanaanRtp': statusPelaksanaanRtp,
        'targetKemungkinanResidual': targetKemungkinanResidual,
        'targetDampakResidual': targetDampakResidual,
      };

  factory RiskItem.fromJson(Map<String, dynamic> j) => RiskItem(
        id: j['id'] ?? '',
        category: RiskCategory.fromName(j['category']),
        kodeRisiko: j['kodeRisiko'] ?? '',
        sasaranAtauKegiatan: j['sasaranAtauKegiatan'] ?? '',
        subKegiatan: j['subKegiatan'] ?? '',
        indikatorKinerja: j['indikatorKinerja'] ?? '',
        pernyataanRisiko: j['pernyataanRisiko'] ?? '',
        pemilikRisiko: j['pemilikRisiko'] ?? '',
        penyebab: j['penyebab'] ?? '',
        sumberPenyebab: j['sumberPenyebab'] ?? 'Internal',
        controllable: j['controllable'] ?? 'C',
        dampak: j['dampak'] ?? '',
        pihakTerkena: j['pihakTerkena'] ?? '',
        pengendalianExisting: j['pengendalianExisting'] ?? '',
        efektivitasExisting: j['efektivitasExisting'] ?? 'Kurang Memadai',
        risikoTersisa: j['risikoTersisa'] ?? '',
        kkkaKemungkinan: List<int>.from(j['kkkaKemungkinan'] ?? []),
        kkkaDampak: List<int>.from(j['kkkaDampak'] ?? []),
        skalaKemungkinan: j['skalaKemungkinan'] ?? 3,
        skalaDampak: j['skalaDampak'] ?? 3,
        opsiPerlakuan: j['opsiPerlakuan'] ?? 'Mitigasi (Kurangi)',
        celahPengendalian: j['celahPengendalian'] ?? '',
        rencanaTindakPengendalian: j['rencanaTindakPengendalian'] ?? '',
        penanggungJawabRtp: j['penanggungJawabRtp'] ?? '',
        targetWaktuRtp: j['targetWaktuRtp'] ?? '12 Bulan',
        statusPelaksanaanRtp: j['statusPelaksanaanRtp'] ?? 'Berjalan',
        targetKemungkinanResidual: j['targetKemungkinanResidual'],
        targetDampakResidual: j['targetDampakResidual'],
      );
}

/// Form 6: RTP Lingkungan Pengendalian (CE)
class RtpCeItem {
  String id;
  String kondisiKurangMemadai;
  String rencanaTindakPerbaikan;
  String penanggungJawab;
  String targetWaktu;

  RtpCeItem({
    required this.id,
    required this.kondisiKurangMemadai,
    required this.rencanaTindakPerbaikan,
    required this.penanggungJawab,
    required this.targetWaktu,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'kondisiKurangMemadai': kondisiKurangMemadai,
        'rencanaTindakPerbaikan': rencanaTindakPerbaikan,
        'penanggungJawab': penanggungJawab,
        'targetWaktu': targetWaktu,
      };

  factory RtpCeItem.fromJson(Map<String, dynamic> j) => RtpCeItem(
        id: j['id'] ?? '',
        kondisiKurangMemadai: j['kondisiKurangMemadai'] ?? '',
        rencanaTindakPerbaikan: j['rencanaTindakPerbaikan'] ?? '',
        penanggungJawab: j['penanggungJawab'] ?? '',
        targetWaktu: j['targetWaktu'] ?? '',
      );
}

/// Evaluasi RTP Tahun Sebelumnya
class RtpEvaluationItem {
  String id;
  String kegiatan;
  String kodeRisiko;
  String pernyataanRisiko;
  String pemilikRisiko;
  String penyebab;
  String dampak;
  String pengendalianExisting;
  String jenisPengendalian; // P (Preventif) / D (Detektif) / C (Korektif)
  String efektivitasExisting; // Memadai / Kurang Memadai
  String pengendalianDibutuhkan;
  String hasilEvaluasiRtp;
  String efektivitasRtp; // Efektif / Kurang Efektif / Belum Dilaksanakan

  RtpEvaluationItem({
    required this.id,
    required this.kegiatan,
    required this.kodeRisiko,
    required this.pernyataanRisiko,
    this.pemilikRisiko = '',
    this.penyebab = '',
    this.dampak = '',
    this.pengendalianExisting = '',
    this.jenisPengendalian = 'P',
    this.efektivitasExisting = 'Kurang Memadai',
    this.pengendalianDibutuhkan = '',
    this.hasilEvaluasiRtp = '',
    this.efektivitasRtp = 'Efektif',
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'kegiatan': kegiatan,
        'kodeRisiko': kodeRisiko,
        'pernyataanRisiko': pernyataanRisiko,
        'pemilikRisiko': pemilikRisiko,
        'penyebab': penyebab,
        'dampak': dampak,
        'pengendalianExisting': pengendalianExisting,
        'jenisPengendalian': jenisPengendalian,
        'efektivitasExisting': efektivitasExisting,
        'pengendalianDibutuhkan': pengendalianDibutuhkan,
        'hasilEvaluasiRtp': hasilEvaluasiRtp,
        'efektivitasRtp': efektivitasRtp,
      };

  factory RtpEvaluationItem.fromJson(Map<String, dynamic> j) => RtpEvaluationItem(
        id: j['id'] ?? '',
        kegiatan: j['kegiatan'] ?? '',
        kodeRisiko: j['kodeRisiko'] ?? '',
        pernyataanRisiko: j['pernyataanRisiko'] ?? '',
        pemilikRisiko: j['pemilikRisiko'] ?? '',
        penyebab: j['penyebab'] ?? '',
        dampak: j['dampak'] ?? '',
        pengendalianExisting: j['pengendalianExisting'] ?? '',
        jenisPengendalian: j['jenisPengendalian'] ?? 'P',
        efektivitasExisting: j['efektivitasExisting'] ?? 'Kurang Memadai',
        pengendalianDibutuhkan: j['pengendalianDibutuhkan'] ?? '',
        hasilEvaluasiRtp: j['hasilEvaluasiRtp'] ?? '',
        efektivitasRtp: j['efektivitasRtp'] ?? 'Efektif',
      );
}

/// Form 8: Pengkomunikasian Pengendalian yang Dibangun (Infokom)
class InfokomItem {
  String id;
  String kegiatanPengendalian;
  String mediaSarana;
  String penyediaInformasi;
  String penerimaInformasi;
  String rencanaWaktu;
  String realisasiWaktu;
  String keterangan;

  InfokomItem({
    required this.id,
    required this.kegiatanPengendalian,
    required this.mediaSarana,
    required this.penyediaInformasi,
    required this.penerimaInformasi,
    required this.rencanaWaktu,
    this.realisasiWaktu = '',
    this.keterangan = '',
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'kegiatanPengendalian': kegiatanPengendalian,
        'mediaSarana': mediaSarana,
        'penyediaInformasi': penyediaInformasi,
        'penerimaInformasi': penerimaInformasi,
        'rencanaWaktu': rencanaWaktu,
        'realisasiWaktu': realisasiWaktu,
        'keterangan': keterangan,
      };

  factory InfokomItem.fromJson(Map<String, dynamic> j) => InfokomItem(
        id: j['id'] ?? '',
        kegiatanPengendalian: j['kegiatanPengendalian'] ?? '',
        mediaSarana: j['mediaSarana'] ?? '',
        penyediaInformasi: j['penyediaInformasi'] ?? '',
        penerimaInformasi: j['penerimaInformasi'] ?? '',
        rencanaWaktu: j['rencanaWaktu'] ?? '',
        realisasiWaktu: j['realisasiWaktu'] ?? '',
        keterangan: j['keterangan'] ?? '',
      );
}

/// Form 9: Rancangan Pemantauan atas Pengendalian Intern (PI)
class MonitoringPiItem {
  String id;
  String kegiatanPengendalian;
  String metodePemantauan;
  String penanggungJawab;
  String rencanaWaktu;
  String realisasiWaktu;
  String keterangan;

  MonitoringPiItem({
    required this.id,
    required this.kegiatanPengendalian,
    required this.metodePemantauan,
    required this.penanggungJawab,
    required this.rencanaWaktu,
    this.realisasiWaktu = '',
    this.keterangan = '',
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'kegiatanPengendalian': kegiatanPengendalian,
        'metodePemantauan': metodePemantauan,
        'penanggungJawab': penanggungJawab,
        'rencanaWaktu': rencanaWaktu,
        'realisasiWaktu': realisasiWaktu,
        'keterangan': keterangan,
      };

  factory MonitoringPiItem.fromJson(Map<String, dynamic> j) => MonitoringPiItem(
        id: j['id'] ?? '',
        kegiatanPengendalian: j['kegiatanPengendalian'] ?? '',
        metodePemantauan: j['metodePemantauan'] ?? '',
        penanggungJawab: j['penanggungJawab'] ?? '',
        rencanaWaktu: j['rencanaWaktu'] ?? '',
        realisasiWaktu: j['realisasiWaktu'] ?? '',
        keterangan: j['keterangan'] ?? '',
      );
}

/// Form 10: Pencatatan Kejadian Risiko (Risk Event) & Realisasi RTP
class RiskEventItem {
  String id;
  String riskId; // mengacu ke RiskItem.id (opsional)
  String kodeRisiko;
  String pernyataanRisiko;
  String tanggalTerjadi;
  String sebabKejadian;
  String dampakKejadian;
  String keteranganKejadian;
  String rtpTerkait;
  String rencanaPelaksanaanRtp;
  String realisasiPelaksanaanRtp;
  String keteranganRtp;

  RiskEventItem({
    required this.id,
    this.riskId = '',
    required this.kodeRisiko,
    required this.pernyataanRisiko,
    required this.tanggalTerjadi,
    this.sebabKejadian = '',
    this.dampakKejadian = '',
    this.keteranganKejadian = '',
    this.rtpTerkait = '',
    this.rencanaPelaksanaanRtp = '',
    this.realisasiPelaksanaanRtp = '',
    this.keteranganRtp = '',
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'riskId': riskId,
        'kodeRisiko': kodeRisiko,
        'pernyataanRisiko': pernyataanRisiko,
        'tanggalTerjadi': tanggalTerjadi,
        'sebabKejadian': sebabKejadian,
        'dampakKejadian': dampakKejadian,
        'keteranganKejadian': keteranganKejadian,
        'rtpTerkait': rtpTerkait,
        'rencanaPelaksanaanRtp': rencanaPelaksanaanRtp,
        'realisasiPelaksanaanRtp': realisasiPelaksanaanRtp,
        'keteranganRtp': keteranganRtp,
      };

  factory RiskEventItem.fromJson(Map<String, dynamic> j) => RiskEventItem(
        id: j['id'] ?? '',
        riskId: j['riskId'] ?? '',
        kodeRisiko: j['kodeRisiko'] ?? '',
        pernyataanRisiko: j['pernyataanRisiko'] ?? '',
        tanggalTerjadi: j['tanggalTerjadi'] ?? '',
        sebabKejadian: j['sebabKejadian'] ?? '',
        dampakKejadian: j['dampakKejadian'] ?? '',
        keteranganKejadian: j['keteranganKejadian'] ?? '',
        rtpTerkait: j['rtpTerkait'] ?? '',
        rencanaPelaksanaanRtp: j['rencanaPelaksanaanRtp'] ?? '',
        realisasiPelaksanaanRtp: j['realisasiPelaksanaanRtp'] ?? '',
        keteranganRtp: j['keteranganRtp'] ?? '',
      );
}

/// Dokumen Penilaian Manajemen Risiko Lengkap (1 OPD / 1 Tahun Penilaian)
class AssessmentDocument {
  String id;
  String title;
  DateTime updatedAt;
  AssessmentProfile profile;

  // Form 1.a: Map<questionId (mis. 'A1'), List<int> jawaban R1..R6>
  Map<String, List<int>> ceeAnswers;
  // Form 1.b
  List<CeeDocFinding> ceeDocFindings;
  // Form 1.c
  List<CeeSummaryItem> ceeSummaries;

  // Form 2.a, 2.b, 2.c
  ContextData context;

  // KKKA Responden names
  List<String> kkkaRespondents;

  // Form 3, 4, 5, 7 (terintegrasi)
  List<RiskItem> risks;

  // Form 6
  List<RtpCeItem> rtpCeList;

  // Evaluasi RTP
  List<RtpEvaluationItem> rtpEvaluations;

  // Form 8, 9, 10
  List<InfokomItem> infokomList;
  List<MonitoringPiItem> monitoringPiList;
  List<RiskEventItem> riskEventList;

  AssessmentDocument({
    required this.id,
    required this.title,
    DateTime? updatedAt,
    AssessmentProfile? profile,
    Map<String, List<int>>? ceeAnswers,
    List<CeeDocFinding>? ceeDocFindings,
    List<CeeSummaryItem>? ceeSummaries,
    ContextData? context,
    List<String>? kkkaRespondents,
    List<RiskItem>? risks,
    List<RtpCeItem>? rtpCeList,
    List<RtpEvaluationItem>? rtpEvaluations,
    List<InfokomItem>? infokomList,
    List<MonitoringPiItem>? monitoringPiList,
    List<RiskEventItem>? riskEventList,
  })  : updatedAt = updatedAt ?? DateTime.now(),
        profile = profile ?? AssessmentProfile(),
        ceeAnswers = ceeAnswers ?? {},
        ceeDocFindings = ceeDocFindings ?? [],
        ceeSummaries = ceeSummaries ?? [],
        context = context ?? ContextData(),
        kkkaRespondents = kkkaRespondents ??
            ['Responden 1', 'Responden 2', 'Responden 3', 'Responden 4', 'Responden 5', 'Responden 6'],
        risks = risks ?? [],
        rtpCeList = rtpCeList ?? [],
        rtpEvaluations = rtpEvaluations ?? [],
        infokomList = infokomList ?? [],
        monitoringPiList = monitoringPiList ?? [],
        riskEventList = riskEventList ?? [];

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'updatedAt': updatedAt.toIso8601String(),
        'profile': profile.toJson(),
        'ceeAnswers': ceeAnswers,
        'ceeDocFindings': ceeDocFindings.map((e) => e.toJson()).toList(),
        'ceeSummaries': ceeSummaries.map((e) => e.toJson()).toList(),
        'context': context.toJson(),
        'kkkaRespondents': kkkaRespondents,
        'risks': risks.map((e) => e.toJson()).toList(),
        'rtpCeList': rtpCeList.map((e) => e.toJson()).toList(),
        'rtpEvaluations': rtpEvaluations.map((e) => e.toJson()).toList(),
        'infokomList': infokomList.map((e) => e.toJson()).toList(),
        'monitoringPiList': monitoringPiList.map((e) => e.toJson()).toList(),
        'riskEventList': riskEventList.map((e) => e.toJson()).toList(),
      };

  factory AssessmentDocument.fromJson(Map<String, dynamic> j) {
    final rawCee = (j['ceeAnswers'] as Map<String, dynamic>? ?? {});
    final ceeMap = <String, List<int>>{};
    rawCee.forEach((k, v) {
      ceeMap[k] = List<int>.from(v as List);
    });

    return AssessmentDocument(
      id: j['id'] ?? '',
      title: j['title'] ?? 'Dokumen MR',
      updatedAt: DateTime.tryParse(j['updatedAt'] ?? '') ?? DateTime.now(),
      profile: j['profile'] != null
          ? AssessmentProfile.fromJson(j['profile'])
          : AssessmentProfile(),
      ceeAnswers: ceeMap,
      ceeDocFindings: (j['ceeDocFindings'] as List? ?? [])
          .map((e) => CeeDocFinding.fromJson(e))
          .toList(),
      ceeSummaries: (j['ceeSummaries'] as List? ?? [])
          .map((e) => CeeSummaryItem.fromJson(e))
          .toList(),
      context: j['context'] != null
          ? ContextData.fromJson(j['context'])
          : ContextData(),
      kkkaRespondents: List<String>.from(j['kkkaRespondents'] ?? []),
      risks: (j['risks'] as List? ?? []).map((e) => RiskItem.fromJson(e)).toList(),
      rtpCeList: (j['rtpCeList'] as List? ?? [])
          .map((e) => RtpCeItem.fromJson(e))
          .toList(),
      rtpEvaluations: (j['rtpEvaluations'] as List? ?? [])
          .map((e) => RtpEvaluationItem.fromJson(e))
          .toList(),
      infokomList: (j['infokomList'] as List? ?? [])
          .map((e) => InfokomItem.fromJson(e))
          .toList(),
      monitoringPiList: (j['monitoringPiList'] as List? ?? [])
          .map((e) => MonitoringPiItem.fromJson(e))
          .toList(),
      riskEventList: (j['riskEventList'] as List? ?? [])
          .map((e) => RiskEventItem.fromJson(e))
          .toList(),
    );
  }
}
