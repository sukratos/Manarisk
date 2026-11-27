import '../../core/utils/risk_calculator.dart';

enum AppUserRole {
  adminPemda('Admin Pemda (BAPPERIDA)'),
  operatorOpd('Operator OPD (UPR)'),
  viewerData('Viewer Data (Read-Only)'),
  reviewerInspektorat('Reviewer Inspektorat (APIP)');

  final String label;
  const AppUserRole(this.label);
}

enum TipeRisiko {
  rsp('RSP', 'Risiko Strategis Pemda (Form 3.a)'),
  rso('RSO', 'Risiko Strategis OPD (Form 3.b)'),
  roo('ROO', 'Risiko Operasional OPD (Form 3.c)'),
  fraud('FRD', 'Risiko Kecurangan / Fraud'),
  kemitraan('KMT', 'Risiko Kemitraan');

  final String prefix;
  final String label;
  const TipeRisiko(this.prefix, this.label);

  static TipeRisiko fromName(String? name) => TipeRisiko.values
      .firstWhere((e) => e.name == name, orElse: () => TipeRisiko.roo);
}

// ============================================================================
// LAPISAN 1: MASTER DATA PEMDA
// ============================================================================

class MasterTahun {
  String id;
  int tahun;
  String periodeLabel;
  int seleraRisiko;
  bool isAktif;

  MasterTahun({
    required this.id,
    required this.tahun,
    required this.periodeLabel,
    this.seleraRisiko = 12,
    this.isAktif = true,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'tahun': tahun,
        'periodeLabel': periodeLabel,
        'seleraRisiko': seleraRisiko,
        'isAktif': isAktif,
      };

  factory MasterTahun.fromJson(Map<String, dynamic> j) => MasterTahun(
        id: j['id'],
        tahun: j['tahun'],
        periodeLabel: j['periodeLabel'] ?? '',
        seleraRisiko: j['seleraRisiko'] ?? 12,
        isAktif: j['isAktif'] ?? true,
      );
}

class MasterOpd {
  String id;
  String kodeOpd;
  String namaOpd;
  String urusanPemerintahan;
  String namaKepala;
  String pangkatGol;
  String nipKepala;
  String jabatanTtd;

  MasterOpd({
    required this.id,
    required this.kodeOpd,
    required this.namaOpd,
    this.urusanPemerintahan = 'Urusan Wajib',
    this.namaKepala = '',
    this.pangkatGol = '',
    this.nipKepala = '',
    this.jabatanTtd = '',
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'kodeOpd': kodeOpd,
        'namaOpd': namaOpd,
        'urusanPemerintahan': urusanPemerintahan,
        'namaKepala': namaKepala,
        'pangkatGol': pangkatGol,
        'nipKepala': nipKepala,
        'jabatanTtd': jabatanTtd,
      };

  factory MasterOpd.fromJson(Map<String, dynamic> j) => MasterOpd(
        id: j['id'],
        kodeOpd: j['kodeOpd'] ?? '',
        namaOpd: j['namaOpd'] ?? '',
        urusanPemerintahan: j['urusanPemerintahan'] ?? 'Urusan Wajib',
        namaKepala: j['namaKepala'] ?? '',
        pangkatGol: j['pangkatGol'] ?? '',
        nipKepala: j['nipKepala'] ?? '',
        jabatanTtd: j['jabatanTtd'] ?? '',
      );
}

class OpdUnitKerja {
  String id;
  String opdId;
  String namaUnit;

  OpdUnitKerja({
    required this.id,
    required this.opdId,
    required this.namaUnit,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'opdId': opdId,
        'namaUnit': namaUnit,
      };

  factory OpdUnitKerja.fromJson(Map<String, dynamic> j) => OpdUnitKerja(
        id: j['id'],
        opdId: j['opdId'],
        namaUnit: j['namaUnit'],
      );
}

class RpjmdTujuan {
  String id;
  String periodeRpjmd;
  String kode;
  String uraianTujuan;

  RpjmdTujuan({
    required this.id,
    this.periodeRpjmd = '2025-2029',
    required this.kode,
    required this.uraianTujuan,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'periodeRpjmd': periodeRpjmd,
        'kode': kode,
        'uraianTujuan': uraianTujuan,
      };

  factory RpjmdTujuan.fromJson(Map<String, dynamic> j) => RpjmdTujuan(
        id: j['id'],
        periodeRpjmd: j['periodeRpjmd'] ?? '2025-2029',
        kode: j['kode'] ?? '',
        uraianTujuan: j['uraianTujuan'] ?? '',
      );
}

class RpjmdSasaran {
  String id;
  String rpjmdTujuanId;
  String kode;
  String uraianSasaran;
  String ikuRpjmd;
  String targetIku;

  RpjmdSasaran({
    required this.id,
    required this.rpjmdTujuanId,
    required this.kode,
    required this.uraianSasaran,
    this.ikuRpjmd = '',
    this.targetIku = '',
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'rpjmdTujuanId': rpjmdTujuanId,
        'kode': kode,
        'uraianSasaran': uraianSasaran,
        'ikuRpjmd': ikuRpjmd,
        'targetIku': targetIku,
      };

  factory RpjmdSasaran.fromJson(Map<String, dynamic> j) => RpjmdSasaran(
        id: j['id'],
        rpjmdTujuanId: j['rpjmdTujuanId'],
        kode: j['kode'] ?? '',
        uraianSasaran: j['uraianSasaran'] ?? '',
        ikuRpjmd: j['ikuRpjmd'] ?? '',
        targetIku: j['targetIku'] ?? '',
      );
}

class OpdRpjmdMapping {
  String id;
  String opdId;
  String rpjmdSasaranId;

  OpdRpjmdMapping({
    required this.id,
    required this.opdId,
    required this.rpjmdSasaranId,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'opdId': opdId,
        'rpjmdSasaranId': rpjmdSasaranId,
      };

  factory OpdRpjmdMapping.fromJson(Map<String, dynamic> j) => OpdRpjmdMapping(
        id: j['id'],
        opdId: j['opdId'],
        rpjmdSasaranId: j['rpjmdSasaranId'],
      );
}

// ============================================================================
// LAPISAN 2: POHON KINERJA OPD (FORM 2.b & 2.c)
// ============================================================================

class OpdPeriodeMr {
  String id;
  String tahunId;
  String opdId;
  String sumberRenstra;
  String sumberRenja;
  String statusDokumen; // DRAFT, DIAJUKAN, DIREVIU, FINAL
  String tanggalTtd;

  OpdPeriodeMr({
    required this.id,
    required this.tahunId,
    required this.opdId,
    this.sumberRenstra = 'Renstra OPD Tahun 2025-2029',
    this.sumberRenja = 'Renja Tahun 2026',
    this.statusDokumen = 'DRAFT',
    this.tanggalTtd = 'Praya, Desember 2025',
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'tahunId': tahunId,
        'opdId': opdId,
        'sumberRenstra': sumberRenstra,
        'sumberRenja': sumberRenja,
        'statusDokumen': statusDokumen,
        'tanggalTtd': tanggalTtd,
      };

  factory OpdPeriodeMr.fromJson(Map<String, dynamic> j) => OpdPeriodeMr(
        id: j['id'],
        tahunId: j['tahunId'],
        opdId: j['opdId'],
        sumberRenstra: j['sumberRenstra'] ?? '',
        sumberRenja: j['sumberRenja'] ?? '',
        statusDokumen: j['statusDokumen'] ?? 'DRAFT',
        tanggalTtd: j['tanggalTtd'] ?? '',
      );
}

class OpdTujuan {
  String id;
  String periodeMrId;
  String nomor;
  String uraianTujuan;
  bool dipilihMr;

  OpdTujuan({
    required this.id,
    required this.periodeMrId,
    required this.nomor,
    required this.uraianTujuan,
    this.dipilihMr = true,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'periodeMrId': periodeMrId,
        'nomor': nomor,
        'uraianTujuan': uraianTujuan,
        'dipilihMr': dipilihMr,
      };

  factory OpdTujuan.fromJson(Map<String, dynamic> j) => OpdTujuan(
        id: j['id'],
        periodeMrId: j['periodeMrId'],
        nomor: j['nomor'] ?? '',
        uraianTujuan: j['uraianTujuan'] ?? '',
        dipilihMr: j['dipilihMr'] ?? true,
      );
}

class OpdSasaran {
  String id;
  String opdTujuanId;
  String nomor;
  String uraianSasaran;
  bool dipilihMr;

  OpdSasaran({
    required this.id,
    required this.opdTujuanId,
    required this.nomor,
    required this.uraianSasaran,
    this.dipilihMr = true,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'opdTujuanId': opdTujuanId,
        'nomor': nomor,
        'uraianSasaran': uraianSasaran,
        'dipilihMr': dipilihMr,
      };

  factory OpdSasaran.fromJson(Map<String, dynamic> j) => OpdSasaran(
        id: j['id'],
        opdTujuanId: j['opdTujuanId'],
        nomor: j['nomor'] ?? '',
        uraianSasaran: j['uraianSasaran'] ?? '',
        dipilihMr: j['dipilihMr'] ?? true,
      );
}

class OpdIku {
  String id;
  String opdSasaranId;
  String nomor;
  String uraianIku;
  String target;
  bool dipilihMr;

  OpdIku({
    required this.id,
    required this.opdSasaranId,
    required this.nomor,
    required this.uraianIku,
    required this.target,
    this.dipilihMr = true,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'opdSasaranId': opdSasaranId,
        'nomor': nomor,
        'uraianIku': uraianIku,
        'target': target,
        'dipilihMr': dipilihMr,
      };

  factory OpdIku.fromJson(Map<String, dynamic> j) => OpdIku(
        id: j['id'],
        opdSasaranId: j['opdSasaranId'],
        nomor: j['nomor'] ?? '',
        uraianIku: j['uraianIku'] ?? '',
        target: j['target'] ?? '',
        dipilihMr: j['dipilihMr'] ?? true,
      );
}

class OpdProgram {
  String id;
  String opdSasaranId;
  String kode;
  String namaProgram;
  bool dipilihMr;
  List<String> picUnitIds; // PIC Unit Kerja pada Program/Strategi/Kegiatan (E-Office BPHN)

  OpdProgram({
    required this.id,
    required this.opdSasaranId,
    required this.kode,
    required this.namaProgram,
    this.dipilihMr = true,
    List<String>? picUnitIds,
  }) : picUnitIds = picUnitIds ?? [];

  Map<String, dynamic> toJson() => {
        'id': id,
        'opdSasaranId': opdSasaranId,
        'kode': kode,
        'namaProgram': namaProgram,
        'dipilihMr': dipilihMr,
        'picUnitIds': picUnitIds,
      };

  factory OpdProgram.fromJson(Map<String, dynamic> j) => OpdProgram(
        id: j['id'],
        opdSasaranId: j['opdSasaranId'],
        kode: j['kode'] ?? '',
        namaProgram: j['namaProgram'] ?? '',
        dipilihMr: j['dipilihMr'] ?? true,
        picUnitIds: List<String>.from(j['picUnitIds'] ?? []),
      );
}

/// Data Permasalahan pada Indikator Kinerja (mengadopsi alur E-Office BPHN)
class OpdPermasalahan {
  String id;
  String opdIkuId;
  String uraianPermasalahan;
  String? deletedAt;
  String? deletedBy;

  bool get isDeleted => deletedAt != null;

  OpdPermasalahan({
    required this.id,
    required this.opdIkuId,
    required this.uraianPermasalahan,
    this.deletedAt,
    this.deletedBy,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'opdIkuId': opdIkuId,
        'uraianPermasalahan': uraianPermasalahan,
        'deletedAt': deletedAt,
        'deletedBy': deletedBy,
      };

  factory OpdPermasalahan.fromJson(Map<String, dynamic> j) => OpdPermasalahan(
        id: j['id'],
        opdIkuId: j['opdIkuId'],
        uraianPermasalahan: j['uraianPermasalahan'] ?? '',
        deletedAt: j['deletedAt'],
        deletedBy: j['deletedBy'],
      );
}

class OpdKegiatan {
  String id;
  String opdProgramId;
  String kode;
  String namaKegiatan;
  String sasaranKegiatan;
  String indikatorKegiatan;
  String target;
  bool dipilihMr;

  OpdKegiatan({
    required this.id,
    required this.opdProgramId,
    required this.kode,
    required this.namaKegiatan,
    this.sasaranKegiatan = '',
    this.indikatorKegiatan = '',
    this.target = '',
    this.dipilihMr = true,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'opdProgramId': opdProgramId,
        'kode': kode,
        'namaKegiatan': namaKegiatan,
        'sasaranKegiatan': sasaranKegiatan,
        'indikatorKegiatan': indikatorKegiatan,
        'target': target,
        'dipilihMr': dipilihMr,
      };

  factory OpdKegiatan.fromJson(Map<String, dynamic> j) => OpdKegiatan(
        id: j['id'],
        opdProgramId: j['opdProgramId'],
        kode: j['kode'] ?? '',
        namaKegiatan: j['namaKegiatan'] ?? '',
        sasaranKegiatan: j['sasaranKegiatan'] ?? '',
        indikatorKegiatan: j['indikatorKegiatan'] ?? '',
        target: j['target'] ?? '',
        dipilihMr: j['dipilihMr'] ?? true,
      );
}

class OpdSubKegiatan {
  String id;
  String opdKegiatanId;
  String kode;
  String namaSubKegiatan;
  String indikatorSubKegiatan;
  String target;
  bool dipilihMr;

  OpdSubKegiatan({
    required this.id,
    required this.opdKegiatanId,
    required this.kode,
    required this.namaSubKegiatan,
    this.indikatorSubKegiatan = '',
    this.target = '',
    this.dipilihMr = true,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'opdKegiatanId': opdKegiatanId,
        'kode': kode,
        'namaSubKegiatan': namaSubKegiatan,
        'indikatorSubKegiatan': indikatorSubKegiatan,
        'target': target,
        'dipilihMr': dipilihMr,
      };

  factory OpdSubKegiatan.fromJson(Map<String, dynamic> j) => OpdSubKegiatan(
        id: j['id'],
        opdKegiatanId: j['opdKegiatanId'],
        kode: j['kode'] ?? '',
        namaSubKegiatan: j['namaSubKegiatan'] ?? '',
        indikatorSubKegiatan: j['indikatorSubKegiatan'] ?? '',
        target: j['target'] ?? '',
        dipilihMr: j['dipilihMr'] ?? true,
      );
}

class OpdProsesBisnis {
  String id;
  String opdSubKegiatanId;
  int urutan;
  String namaAktivitas;

  OpdProsesBisnis({
    required this.id,
    required this.opdSubKegiatanId,
    this.urutan = 1,
    required this.namaAktivitas,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'opdSubKegiatanId': opdSubKegiatanId,
        'urutan': urutan,
        'namaAktivitas': namaAktivitas,
      };

  factory OpdProsesBisnis.fromJson(Map<String, dynamic> j) => OpdProsesBisnis(
        id: j['id'],
        opdSubKegiatanId: j['opdSubKegiatanId'],
        urutan: j['urutan'] ?? 1,
        namaAktivitas: j['namaAktivitas'] ?? '',
      );
}

// ============================================================================
// LAPISAN 3: REGISTER RISIKO TERPUSAT & KKKA
// ============================================================================

class RisikoRecord {
  String id;
  String periodeMrId;
  TipeRisiko tipeRisiko;
  String kodeRisiko;

  // Foreign Keys ke Pohon Kinerja (ternormalisasi!)
  String? rpjmdSasaranId; // RSP (3.a)
  String? opdIkuId; // RSO (3.b)
  String? prosesBisnisId; // ROO (3.c)

  // Khusus Fraud & Kemitraan
  String tahapanProses;
  String skenarioFraud;
  String kelompokFraud;

  // Identifikasi Risiko
  String pernyataanRisiko;
  String? pemilikUnitId;
  String uraianSebab;
  String sumberPenyebab; // Internal / Eksternal / Internal & Eksternal
  String controllable; // C / UC
  String uraianDampak;
  String pihakTerkena;
  String pengendalianExisting;
  String efektivitasExisting; // Memadai / Kurang Memadai / Belum
  String risikoTersisa;

  // Analisis (3NF -> skor dihitung dari ref_matriks_risiko)
  int skalaKemungkinan; // 1..5
  int skalaDampak; // 1..5

  // Evaluasi SNI ISO 31000:2018
  String opsiPerlakuan; // Mitigasi / Hindari / Bagi / Terima
  String? deletedAt;
  String? deletedBy;

  bool get isDeleted => deletedAt != null;

  RisikoRecord({
    required this.id,
    required this.periodeMrId,
    required this.tipeRisiko,
    required this.kodeRisiko,
    this.rpjmdSasaranId,
    this.opdIkuId,
    this.prosesBisnisId,
    this.tahapanProses = '',
    this.skenarioFraud = '',
    this.kelompokFraud = '',
    required this.pernyataanRisiko,
    this.pemilikUnitId,
    this.uraianSebab = '',
    this.sumberPenyebab = 'Internal',
    this.controllable = 'C',
    this.uraianDampak = '',
    this.pihakTerkena = '',
    this.pengendalianExisting = '',
    this.efektivitasExisting = 'Belum',
    this.risikoTersisa = '',
    this.skalaKemungkinan = 3,
    this.skalaDampak = 3,
    this.opsiPerlakuan = 'Mitigasi',
    this.deletedAt,
    this.deletedBy,
  });

  int get skorRisiko =>
      RiskCalculator.calculateScore(skalaKemungkinan, skalaDampak);

  Map<String, dynamic> toJson() => {
        'id': id,
        'periodeMrId': periodeMrId,
        'tipeRisiko': tipeRisiko.name,
        'kodeRisiko': kodeRisiko,
        'rpjmdSasaranId': rpjmdSasaranId,
        'opdIkuId': opdIkuId,
        'prosesBisnisId': prosesBisnisId,
        'tahapanProses': tahapanProses,
        'skenarioFraud': skenarioFraud,
        'kelompokFraud': kelompokFraud,
        'pernyataanRisiko': pernyataanRisiko,
        'pemilikUnitId': pemilikUnitId,
        'uraianSebab': uraianSebab,
        'sumberPenyebab': sumberPenyebab,
        'controllable': controllable,
        'uraianDampak': uraianDampak,
        'pihakTerkena': pihakTerkena,
        'pengendalianExisting': pengendalianExisting,
        'efektivitasExisting': efektivitasExisting,
        'risikoTersisa': risikoTersisa,
        'skalaKemungkinan': skalaKemungkinan,
        'skalaDampak': skalaDampak,
        'opsiPerlakuan': opsiPerlakuan,
        'deletedAt': deletedAt,
        'deletedBy': deletedBy,
      };

  factory RisikoRecord.fromJson(Map<String, dynamic> j) => RisikoRecord(
        id: j['id'],
        periodeMrId: j['periodeMrId'],
        tipeRisiko: TipeRisiko.fromName(j['tipeRisiko']),
        kodeRisiko: j['kodeRisiko'] ?? '',
        rpjmdSasaranId: j['rpjmdSasaranId'],
        opdIkuId: j['opdIkuId'],
        prosesBisnisId: j['prosesBisnisId'],
        tahapanProses: j['tahapanProses'] ?? '',
        skenarioFraud: j['skenarioFraud'] ?? '',
        kelompokFraud: j['kelompokFraud'] ?? '',
        pernyataanRisiko: j['pernyataanRisiko'] ?? '',
        pemilikUnitId: j['pemilikUnitId'],
        uraianSebab: j['uraianSebab'] ?? '',
        sumberPenyebab: j['sumberPenyebab'] ?? 'Internal',
        controllable: j['controllable'] ?? 'C',
        uraianDampak: j['uraianDampak'] ?? '',
        pihakTerkena: j['pihakTerkena'] ?? '',
        pengendalianExisting: j['pengendalianExisting'] ?? '',
        efektivitasExisting: j['efektivitasExisting'] ?? 'Belum',
        risikoTersisa: j['risikoTersisa'] ?? '',
        skalaKemungkinan: j['skalaKemungkinan'] ?? 3,
        skalaDampak: j['skalaDampak'] ?? 3,
        opsiPerlakuan: j['opsiPerlakuan'] ?? 'Mitigasi',
        deletedAt: j['deletedAt'],
        deletedBy: j['deletedBy'],
      );
}

class FgdResponden {
  String id;
  String periodeMrId;
  int urutan;
  String namaResponden;
  String jabatan;

  FgdResponden({
    required this.id,
    required this.periodeMrId,
    required this.urutan,
    required this.namaResponden,
    this.jabatan = '',
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'periodeMrId': periodeMrId,
        'urutan': urutan,
        'namaResponden': namaResponden,
        'jabatan': jabatan,
      };

  factory FgdResponden.fromJson(Map<String, dynamic> j) => FgdResponden(
        id: j['id'],
        periodeMrId: j['periodeMrId'],
        urutan: j['urutan'] ?? 1,
        namaResponden: j['namaResponden'] ?? '',
        jabatan: j['jabatan'] ?? '',
      );
}

class RisikoFgdNilai {
  String risikoId;
  String respondenId;
  int nilaiKemungkinan;
  int nilaiDampak;

  RisikoFgdNilai({
    required this.risikoId,
    required this.respondenId,
    required this.nilaiKemungkinan,
    required this.nilaiDampak,
  });

  Map<String, dynamic> toJson() => {
        'risikoId': risikoId,
        'respondenId': respondenId,
        'nilaiKemungkinan': nilaiKemungkinan,
        'nilaiDampak': nilaiDampak,
      };

  factory RisikoFgdNilai.fromJson(Map<String, dynamic> j) => RisikoFgdNilai(
        risikoId: j['risikoId'],
        respondenId: j['respondenId'],
        nilaiKemungkinan: j['nilaiKemungkinan'] ?? 3,
        nilaiDampak: j['nilaiDampak'] ?? 3,
      );
}

// ============================================================================
// LAPISAN 4: PERLAKUAN (RTP), INFOKOM, MONITORING & KEJADIAN RISIKO
// ============================================================================

class RtpRecord {
  String id;
  String risikoId; // FK -> RisikoRecord
  String celahPengendalian;
  String rencanaTindak;
  String? pjUnitId; // FK -> OpdUnitKerja
  String targetWaktu;
  String statusPelaksanaan; // Belum Mulai / Berjalan / Selesai
  int targetKResidual;
  int targetDResidual;
  String? deletedAt;
  String? deletedBy;

  bool get isDeleted => deletedAt != null;

  RtpRecord({
    required this.id,
    required this.risikoId,
    this.celahPengendalian = '',
    required this.rencanaTindak,
    this.pjUnitId,
    this.targetWaktu = '12 Bulan',
    this.statusPelaksanaan = 'Berjalan',
    this.targetKResidual = 2,
    this.targetDResidual = 2,
    this.deletedAt,
    this.deletedBy,
  });

  int get skorResidual =>
      RiskCalculator.calculateScore(targetKResidual, targetDResidual);

  Map<String, dynamic> toJson() => {
        'id': id,
        'risikoId': risikoId,
        'celahPengendalian': celahPengendalian,
        'rencanaTindak': rencanaTindak,
        'pjUnitId': pjUnitId,
        'targetWaktu': targetWaktu,
        'statusPelaksanaan': statusPelaksanaan,
        'targetKResidual': targetKResidual,
        'targetDResidual': targetDResidual,
        'deletedAt': deletedAt,
        'deletedBy': deletedBy,
      };

  factory RtpRecord.fromJson(Map<String, dynamic> j) => RtpRecord(
        id: j['id'],
        risikoId: j['risikoId'],
        celahPengendalian: j['celahPengendalian'] ?? '',
        rencanaTindak: j['rencanaTindak'] ?? '',
        pjUnitId: j['pjUnitId'],
        targetWaktu: j['targetWaktu'] ?? '12 Bulan',
        statusPelaksanaan: j['statusPelaksanaan'] ?? 'Berjalan',
        targetKResidual: j['targetKResidual'] ?? 2,
        targetDResidual: j['targetDResidual'] ?? 2,
        deletedAt: j['deletedAt'],
        deletedBy: j['deletedBy'],
      );
}

class RtpInfokomRecord {
  String id;
  String rtpId; // FK -> RtpRecord (ANTI-DUPLIKASI!)
  String mediaSarana;
  String penyediaInformasi;
  String penerimaInformasi;
  String rencanaWaktu;
  String realisasiWaktu;
  String keterangan;
  String? deletedAt;
  String? deletedBy;

  bool get isDeleted => deletedAt != null;

  RtpInfokomRecord({
    required this.id,
    required this.rtpId,
    required this.mediaSarana,
    required this.penyediaInformasi,
    required this.penerimaInformasi,
    required this.rencanaWaktu,
    this.realisasiWaktu = '',
    this.keterangan = '',
    this.deletedAt,
    this.deletedBy,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'rtpId': rtpId,
        'mediaSarana': mediaSarana,
        'penyediaInformasi': penyediaInformasi,
        'penerimaInformasi': penerimaInformasi,
        'rencanaWaktu': rencanaWaktu,
        'realisasiWaktu': realisasiWaktu,
        'keterangan': keterangan,
        'deletedAt': deletedAt,
        'deletedBy': deletedBy,
      };

  factory RtpInfokomRecord.fromJson(Map<String, dynamic> j) => RtpInfokomRecord(
        id: j['id'],
        rtpId: j['rtpId'],
        mediaSarana: j['mediaSarana'] ?? '',
        penyediaInformasi: j['penyediaInformasi'] ?? '',
        penerimaInformasi: j['penerimaInformasi'] ?? '',
        rencanaWaktu: j['rencanaWaktu'] ?? '',
        realisasiWaktu: j['realisasiWaktu'] ?? '',
        keterangan: j['keterangan'] ?? '',
        deletedAt: j['deletedAt'],
        deletedBy: j['deletedBy'],
      );
}

class RtpMonitoringRecord {
  String id;
  String rtpId; // FK -> RtpRecord
  String metodePemantauan;
  String pjPemantauan;
  String rencanaWaktu;
  String realisasiWaktu;
  String keterangan;
  String? deletedAt;
  String? deletedBy;

  bool get isDeleted => deletedAt != null;

  RtpMonitoringRecord({
    required this.id,
    required this.rtpId,
    required this.metodePemantauan,
    required this.pjPemantauan,
    required this.rencanaWaktu,
    this.realisasiWaktu = '',
    this.keterangan = '',
    this.deletedAt,
    this.deletedBy,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'rtpId': rtpId,
        'metodePemantauan': metodePemantauan,
        'pjPemantauan': pjPemantauan,
        'rencanaWaktu': rencanaWaktu,
        'realisasiWaktu': realisasiWaktu,
        'keterangan': keterangan,
        'deletedAt': deletedAt,
        'deletedBy': deletedBy,
      };

  factory RtpMonitoringRecord.fromJson(Map<String, dynamic> j) =>
      RtpMonitoringRecord(
        id: j['id'],
        rtpId: j['rtpId'],
        metodePemantauan: j['metodePemantauan'] ?? '',
        pjPemantauan: j['pjPemantauan'] ?? '',
        rencanaWaktu: j['rencanaWaktu'] ?? '',
        realisasiWaktu: j['realisasiWaktu'] ?? '',
        keterangan: j['keterangan'] ?? '',
        deletedAt: j['deletedAt'],
        deletedBy: j['deletedBy'],
      );
}

class KejadianRisikoRecord {
  String id;
  String risikoId; // FK -> RisikoRecord
  String? rtpId; // FK -> RtpRecord
  String periodeTerjadi;
  String sebabKejadian;
  String dampakKejadian;
  String keteranganKejadian;
  String rencanaPelaksanaanRtp;
  String realisasiPelaksanaanRtp;
  String rtpTambahan;
  String keteranganRtp;
  String? deletedAt;
  String? deletedBy;

  bool get isDeleted => deletedAt != null;

  KejadianRisikoRecord({
    required this.id,
    required this.risikoId,
    this.rtpId,
    required this.periodeTerjadi,
    this.sebabKejadian = '',
    this.dampakKejadian = '',
    this.keteranganKejadian = '',
    this.rencanaPelaksanaanRtp = '',
    this.realisasiPelaksanaanRtp = '',
    this.rtpTambahan = '',
    this.keteranganRtp = '',
    this.deletedAt,
    this.deletedBy,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'risikoId': risikoId,
        'rtpId': rtpId,
        'periodeTerjadi': periodeTerjadi,
        'sebabKejadian': sebabKejadian,
        'dampakKejadian': dampakKejadian,
        'keteranganKejadian': keteranganKejadian,
        'rencanaPelaksanaanRtp': rencanaPelaksanaanRtp,
        'realisasiPelaksanaanRtp': realisasiPelaksanaanRtp,
        'rtpTambahan': rtpTambahan,
        'keteranganRtp': keteranganRtp,
        'deletedAt': deletedAt,
        'deletedBy': deletedBy,
      };

  factory KejadianRisikoRecord.fromJson(Map<String, dynamic> j) =>
      KejadianRisikoRecord(
        id: j['id'],
        risikoId: j['risikoId'],
        rtpId: j['rtpId'],
        periodeTerjadi: j['periodeTerjadi'] ?? '',
        sebabKejadian: j['sebabKejadian'] ?? '',
        dampakKejadian: j['dampakKejadian'] ?? '',
        keteranganKejadian: j['keteranganKejadian'] ?? '',
        rencanaPelaksanaanRtp: j['rencanaPelaksanaanRtp'] ?? '',
        realisasiPelaksanaanRtp: j['realisasiPelaksanaanRtp'] ?? '',
        rtpTambahan: j['rtpTambahan'] ?? '',
        keteranganRtp: j['keteranganRtp'] ?? '',
        deletedAt: j['deletedAt'],
        deletedBy: j['deletedBy'],
      );
}

// ============================================================================
// LAPISAN 5: REVIU INSPEKTORAT (14 POS FORM REVIU RISK & RTP)
// ============================================================================

class ReviuInspektoratRecord {
  String id;
  String periodeMrId;
  int urutan;
  String kodeFormulir; // FRAUD, KEMITRAAN, FORM_2A..FORM_10
  String namaFormulir;
  String catatanInspektorat;
  String rekomendasiInspektorat;
  String uraianTindakLanjut;
  String statusTindakLanjut; // Sesuai / Dalam Proses / Telah Ditindaklanjuti / Belum

  ReviuInspektoratRecord({
    required this.id,
    required this.periodeMrId,
    required this.urutan,
    required this.kodeFormulir,
    required this.namaFormulir,
    this.catatanInspektorat = '',
    this.rekomendasiInspektorat = '-',
    this.uraianTindakLanjut = '-',
    this.statusTindakLanjut = 'Sesuai',
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'periodeMrId': periodeMrId,
        'urutan': urutan,
        'kodeFormulir': kodeFormulir,
        'namaFormulir': namaFormulir,
        'catatanInspektorat': catatanInspektorat,
        'rekomendasiInspektorat': rekomendasiInspektorat,
        'uraianTindakLanjut': uraianTindakLanjut,
        'statusTindakLanjut': statusTindakLanjut,
      };

  factory ReviuInspektoratRecord.fromJson(Map<String, dynamic> j) =>
      ReviuInspektoratRecord(
        id: j['id'],
        periodeMrId: j['periodeMrId'],
        urutan: j['urutan'] ?? 1,
        kodeFormulir: j['kodeFormulir'] ?? '',
        namaFormulir: j['namaFormulir'] ?? '',
        catatanInspektorat: j['catatanInspektorat'] ?? '',
        rekomendasiInspektorat: j['rekomendasiInspektorat'] ?? '-',
        uraianTindakLanjut: j['uraianTindakLanjut'] ?? '-',
        statusTindakLanjut: j['statusTindakLanjut'] ?? 'Sesuai',
      );
}

// ============================================================================
// LAPISAN 5: MANAJEMEN USER (ISOLASI OPD) & AUDIT TRAIL / LOG AKTIVITAS
// ============================================================================

/// Helper hash password deterministik (tanpa dependensi eksternal)
class PasswordUtil {
  static String hash(String plain) {
    const salt = 'MR_LOTENG_3NF_2026::';
    final bytes = '$salt$plain'.codeUnits;
    var h1 = 0x811c9dc5;
    var h2 = 0x01000193;
    for (final b in bytes) {
      h1 ^= b;
      h1 = (h1 * 0x01000193) & 0xFFFFFFFF;
      h2 ^= (b + 31);
      h2 = (h2 * 0x85ebca6b) & 0xFFFFFFFF;
    }
    return 'h1_${h1.toRadixString(16).padLeft(8, '0')}${h2.toRadixString(16).padLeft(8, '0')}';
  }

  static bool verify(String plain, String stored) {
    if (stored == plain) return true; // fallback kompatibilitas seed manual SQL
    return hash(plain) == stored;
  }
}

class AppUserRecord {
  String id;
  String username;
  String namaLengkap;
  String passwordHash;
  AppUserRole role;
  String? opdId; // WAJIB diisi untuk OPERATOR_OPD agar data terisolasi per OPD
  bool isAktif;
  String createdAt;
  String? deletedAt;
  String? deletedBy;

  bool get isDeleted => deletedAt != null;

  AppUserRecord({
    required this.id,
    required this.username,
    required this.namaLengkap,
    required this.passwordHash,
    required this.role,
    this.opdId,
    this.isAktif = true,
    String? createdAt,
    this.deletedAt,
    this.deletedBy,
  }) : createdAt = createdAt ?? DateTime.now().toIso8601String();

  static String roleToCode(AppUserRole r) {
    switch (r) {
      case AppUserRole.adminPemda:
        return 'ADMIN_PEMDA';
      case AppUserRole.operatorOpd:
        return 'OPERATOR_OPD';
      case AppUserRole.viewerData:
        return 'VIEWER_DATA';
      case AppUserRole.reviewerInspektorat:
        return 'REVIEWER_INSPEKTORAT';
    }
  }

  static AppUserRole roleFromCode(String? code) {
    switch (code) {
      case 'ADMIN_PEMDA':
        return AppUserRole.adminPemda;
      case 'VIEWER_DATA':
        return AppUserRole.viewerData;
      case 'REVIEWER_INSPEKTORAT':
        return AppUserRole.reviewerInspektorat;
      default:
        return AppUserRole.operatorOpd;
    }
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'username': username,
        'namaLengkap': namaLengkap,
        'passwordHash': passwordHash,
        'role': roleToCode(role),
        'opdId': opdId,
        'isAktif': isAktif,
        'createdAt': createdAt,
        'deletedAt': deletedAt,
        'deletedBy': deletedBy,
      };

  factory AppUserRecord.fromJson(Map<String, dynamic> j) => AppUserRecord(
        id: j['id'],
        username: j['username'] ?? '',
        namaLengkap: j['namaLengkap'] ?? '',
        passwordHash: j['passwordHash'] ?? '',
        role: roleFromCode(j['role']),
        opdId: j['opdId'],
        isAktif: j['isAktif'] ?? true,
        createdAt: j['createdAt'] ?? DateTime.now().toIso8601String(),
        deletedAt: j['deletedAt'],
        deletedBy: j['deletedBy'],
      );
}

class AuditTrailRecord {
  String id;
  String createdAt;
  String userId;
  String username;
  String userRole;
  String? opdId;
  String aksi; // LOGIN, LOGOUT, CREATE, UPDATE, DELETE, EXPORT, SYNC_PUSH, SYNC_PULL, RESET, USER_MGMT
  String modul; // AUTH, MASTER_OPD, POHON_KINERJA, RISIKO, FGD, RTP, INFOKOM, MONITORING, KEJADIAN, REVIU, EXPORT, SYNC, USER
  String? entitasId;
  String ringkasan;
  String detailJson;

  AuditTrailRecord({
    required this.id,
    String? createdAt,
    required this.userId,
    required this.username,
    required this.userRole,
    this.opdId,
    required this.aksi,
    required this.modul,
    this.entitasId,
    required this.ringkasan,
    this.detailJson = '{}',
  }) : createdAt = createdAt ?? DateTime.now().toIso8601String();

  Map<String, dynamic> toJson() => {
        'id': id,
        'createdAt': createdAt,
        'userId': userId,
        'username': username,
        'userRole': userRole,
        'opdId': opdId,
        'aksi': aksi,
        'modul': modul,
        'entitasId': entitasId,
        'ringkasan': ringkasan,
        'detailJson': detailJson,
      };

  factory AuditTrailRecord.fromJson(Map<String, dynamic> j) => AuditTrailRecord(
        id: j['id'],
        createdAt: j['createdAt'] ?? DateTime.now().toIso8601String(),
        userId: j['userId'] ?? 'system',
        username: j['username'] ?? 'system',
        userRole: j['userRole'] ?? 'SYSTEM',
        opdId: j['opdId'],
        aksi: j['aksi'] ?? 'UPDATE',
        modul: j['modul'] ?? 'SYSTEM',
        entitasId: j['entitasId'],
        ringkasan: j['ringkasan'] ?? '',
        detailJson: j['detailJson'] ?? '{}',
      );
}

/// Container Database Ternormalisasi Lengkap (Siap Serialize ke JSON / Sync Supabase)
class NormalizedDatabase {
  List<MasterTahun> tahunList;
  List<MasterOpd> opdList;
  List<OpdUnitKerja> unitKerjaList;
  List<RpjmdTujuan> rpjmdTujuanList;
  List<RpjmdSasaran> rpjmdSasaranList;
  List<OpdRpjmdMapping> opdRpjmdMappingList;

  List<OpdPeriodeMr> periodeMrList;
  List<OpdTujuan> opdTujuanList;
  List<OpdSasaran> opdSasaranList;
  List<OpdIku> opdIkuList;
  List<OpdProgram> opdProgramList;
  List<OpdPermasalahan> opdPermasalahanList;
  List<OpdKegiatan> opdKegiatanList;
  List<OpdSubKegiatan> opdSubKegiatanList;
  List<OpdProsesBisnis> opdProsesBisnisList;

  List<RisikoRecord> risikoList;
  List<FgdResponden> fgdRespondenList;
  List<RisikoFgdNilai> fgdNilaiList;

  List<RtpRecord> rtpList;
  List<RtpInfokomRecord> infokomList;
  List<RtpMonitoringRecord> monitoringList;
  List<KejadianRisikoRecord> kejadianList;
  List<ReviuInspektoratRecord> reviuList;

  List<AppUserRecord> userList;
  List<AuditTrailRecord> auditTrailList;

  NormalizedDatabase({
    List<MasterTahun>? tahunList,
    List<MasterOpd>? opdList,
    List<OpdUnitKerja>? unitKerjaList,
    List<RpjmdTujuan>? rpjmdTujuanList,
    List<RpjmdSasaran>? rpjmdSasaranList,
    List<OpdRpjmdMapping>? opdRpjmdMappingList,
    List<OpdPeriodeMr>? periodeMrList,
    List<OpdTujuan>? opdTujuanList,
    List<OpdSasaran>? opdSasaranList,
    List<OpdIku>? opdIkuList,
    List<OpdProgram>? opdProgramList,
    List<OpdPermasalahan>? opdPermasalahanList,
    List<OpdKegiatan>? opdKegiatanList,
    List<OpdSubKegiatan>? opdSubKegiatanList,
    List<OpdProsesBisnis>? opdProsesBisnisList,
    List<RisikoRecord>? risikoList,
    List<FgdResponden>? fgdRespondenList,
    List<RisikoFgdNilai>? fgdNilaiList,
    List<RtpRecord>? rtpList,
    List<RtpInfokomRecord>? infokomList,
    List<RtpMonitoringRecord>? monitoringList,
    List<KejadianRisikoRecord>? kejadianList,
    List<ReviuInspektoratRecord>? reviuList,
    List<AppUserRecord>? userList,
    List<AuditTrailRecord>? auditTrailList,
  })  : tahunList = tahunList ?? [],
        opdList = opdList ?? [],
        unitKerjaList = unitKerjaList ?? [],
        rpjmdTujuanList = rpjmdTujuanList ?? [],
        rpjmdSasaranList = rpjmdSasaranList ?? [],
        opdRpjmdMappingList = opdRpjmdMappingList ?? [],
        periodeMrList = periodeMrList ?? [],
        opdTujuanList = opdTujuanList ?? [],
        opdSasaranList = opdSasaranList ?? [],
        opdIkuList = opdIkuList ?? [],
        opdProgramList = opdProgramList ?? [],
        opdPermasalahanList = opdPermasalahanList ?? [],
        opdKegiatanList = opdKegiatanList ?? [],
        opdSubKegiatanList = opdSubKegiatanList ?? [],
        opdProsesBisnisList = opdProsesBisnisList ?? [],
        risikoList = risikoList ?? [],
        fgdRespondenList = fgdRespondenList ?? [],
        fgdNilaiList = fgdNilaiList ?? [],
        rtpList = rtpList ?? [],
        infokomList = infokomList ?? [],
        monitoringList = monitoringList ?? [],
        kejadianList = kejadianList ?? [],
        reviuList = reviuList ?? [],
        userList = userList ?? [],
        auditTrailList = auditTrailList ?? [];

  Map<String, dynamic> toJson() => {
        'tahunList': tahunList.map((e) => e.toJson()).toList(),
        'opdList': opdList.map((e) => e.toJson()).toList(),
        'unitKerjaList': unitKerjaList.map((e) => e.toJson()).toList(),
        'rpjmdTujuanList': rpjmdTujuanList.map((e) => e.toJson()).toList(),
        'rpjmdSasaranList': rpjmdSasaranList.map((e) => e.toJson()).toList(),
        'opdRpjmdMappingList': opdRpjmdMappingList.map((e) => e.toJson()).toList(),
        'periodeMrList': periodeMrList.map((e) => e.toJson()).toList(),
        'opdTujuanList': opdTujuanList.map((e) => e.toJson()).toList(),
        'opdSasaranList': opdSasaranList.map((e) => e.toJson()).toList(),
        'opdIkuList': opdIkuList.map((e) => e.toJson()).toList(),
        'opdProgramList': opdProgramList.map((e) => e.toJson()).toList(),
        'opdPermasalahanList':
            opdPermasalahanList.map((e) => e.toJson()).toList(),
        'opdKegiatanList': opdKegiatanList.map((e) => e.toJson()).toList(),
        'opdSubKegiatanList': opdSubKegiatanList.map((e) => e.toJson()).toList(),
        'opdProsesBisnisList': opdProsesBisnisList.map((e) => e.toJson()).toList(),
        'risikoList': risikoList.map((e) => e.toJson()).toList(),
        'fgdRespondenList': fgdRespondenList.map((e) => e.toJson()).toList(),
        'fgdNilaiList': fgdNilaiList.map((e) => e.toJson()).toList(),
        'rtpList': rtpList.map((e) => e.toJson()).toList(),
        'infokomList': infokomList.map((e) => e.toJson()).toList(),
        'monitoringList': monitoringList.map((e) => e.toJson()).toList(),
        'kejadianList': kejadianList.map((e) => e.toJson()).toList(),
        'reviuList': reviuList.map((e) => e.toJson()).toList(),
        'userList': userList.map((e) => e.toJson()).toList(),
        'auditTrailList': auditTrailList.map((e) => e.toJson()).toList(),
      };

  factory NormalizedDatabase.fromJson(Map<String, dynamic> j) =>
      NormalizedDatabase(
        tahunList: (j['tahunList'] as List? ?? [])
            .map((e) => MasterTahun.fromJson(e))
            .toList(),
        opdList: (j['opdList'] as List? ?? [])
            .map((e) => MasterOpd.fromJson(e))
            .toList(),
        unitKerjaList: (j['unitKerjaList'] as List? ?? [])
            .map((e) => OpdUnitKerja.fromJson(e))
            .toList(),
        rpjmdTujuanList: (j['rpjmdTujuanList'] as List? ?? [])
            .map((e) => RpjmdTujuan.fromJson(e))
            .toList(),
        rpjmdSasaranList: (j['rpjmdSasaranList'] as List? ?? [])
            .map((e) => RpjmdSasaran.fromJson(e))
            .toList(),
        opdRpjmdMappingList: (j['opdRpjmdMappingList'] as List? ?? [])
            .map((e) => OpdRpjmdMapping.fromJson(e))
            .toList(),
        periodeMrList: (j['periodeMrList'] as List? ?? [])
            .map((e) => OpdPeriodeMr.fromJson(e))
            .toList(),
        opdTujuanList: (j['opdTujuanList'] as List? ?? [])
            .map((e) => OpdTujuan.fromJson(e))
            .toList(),
        opdSasaranList: (j['opdSasaranList'] as List? ?? [])
            .map((e) => OpdSasaran.fromJson(e))
            .toList(),
        opdIkuList: (j['opdIkuList'] as List? ?? [])
            .map((e) => OpdIku.fromJson(e))
            .toList(),
        opdProgramList: (j['opdProgramList'] as List? ?? [])
            .map((e) => OpdProgram.fromJson(e))
            .toList(),
        opdPermasalahanList: (j['opdPermasalahanList'] as List? ?? [])
            .map((e) => OpdPermasalahan.fromJson(e))
            .toList(),
        opdKegiatanList: (j['opdKegiatanList'] as List? ?? [])
            .map((e) => OpdKegiatan.fromJson(e))
            .toList(),
        opdSubKegiatanList: (j['opdSubKegiatanList'] as List? ?? [])
            .map((e) => OpdSubKegiatan.fromJson(e))
            .toList(),
        opdProsesBisnisList: (j['opdProsesBisnisList'] as List? ?? [])
            .map((e) => OpdProsesBisnis.fromJson(e))
            .toList(),
        risikoList: (j['risikoList'] as List? ?? [])
            .map((e) => RisikoRecord.fromJson(e))
            .toList(),
        fgdRespondenList: (j['fgdRespondenList'] as List? ?? [])
            .map((e) => FgdResponden.fromJson(e))
            .toList(),
        fgdNilaiList: (j['fgdNilaiList'] as List? ?? [])
            .map((e) => RisikoFgdNilai.fromJson(e))
            .toList(),
        rtpList: (j['rtpList'] as List? ?? [])
            .map((e) => RtpRecord.fromJson(e))
            .toList(),
        infokomList: (j['infokomList'] as List? ?? [])
            .map((e) => RtpInfokomRecord.fromJson(e))
            .toList(),
        monitoringList: (j['monitoringList'] as List? ?? [])
            .map((e) => RtpMonitoringRecord.fromJson(e))
            .toList(),
        kejadianList: (j['kejadianList'] as List? ?? [])
            .map((e) => KejadianRisikoRecord.fromJson(e))
            .toList(),
        reviuList: (j['reviuList'] as List? ?? [])
            .map((e) => ReviuInspektoratRecord.fromJson(e))
            .toList(),
        userList: (j['userList'] as List? ?? [])
            .map((e) => AppUserRecord.fromJson(e))
            .toList(),
        auditTrailList: (j['auditTrailList'] as List? ?? [])
            .map((e) => AuditTrailRecord.fromJson(e))
            .toList(),
      );
}
