import 'dart:typed_data';
import 'package:excel/excel.dart';
import '../core/constants/bpkp_constants.dart';
import '../data/normalized/normalized_models.dart';
import '../state/normalized_mr_provider.dart';

/// Generator Output Excel (.xlsx) Presisi 100% dari Database Ternormalisasi (3NF).
/// Menghasilkan seluruh sheet resmi sesuai format MR-DINSOS.xlsx (Tahun 2026)
/// lengkap dengan validasi otomatis (Form 5/7/8/9 hanya skor >= Selera Risiko) & blok TTD Kepala OPD.
class NormalizedExcelService {
  static Uint8List generateForActiveOpd(NormalizedMrProvider prov) {
    final excel = Excel.createExcel();
    final opd = prov.activeOpd;
    final thn = prov.activeTahun;
    final per = prov.activePeriodeMr;

    _sheetReviu(excel, prov, opd, thn, per);
    _sheetFraud(excel, prov, opd, thn, per);
    _sheetKemitraan(excel, prov, opd, thn, per);
    _sheetForm2a(excel, prov, opd, thn);
    _sheetForm2b(excel, prov, opd, thn, per);
    _sheetForm2c(excel, prov, opd, thn, per);
    _sheetForm3ab(excel, prov, opd, thn, per, TipeRisiko.rsp, 'Form 3a Risk Pemda');
    _sheetForm3ab(excel, prov, opd, thn, per, TipeRisiko.rso, 'Form 3b Risk Str OPD');
    _sheetForm3c(excel, prov, opd, thn, per);
    _sheetKkka(excel, prov, opd, thn, per);
    _sheetForm4(excel, prov, opd, thn, per);
    _sheetForm5(excel, prov, opd, thn, per);
    _sheetForm7(excel, prov, opd, thn, per);
    _sheetForm8(excel, prov, opd, thn, per);
    _sheetForm9(excel, prov, opd, thn, per);
    _sheetForm10(excel, prov, opd, thn, per);

    if (excel.tables.containsKey('Sheet1')) {
      excel.delete('Sheet1');
    }

    return Uint8List.fromList(excel.encode() ?? []);
  }

  static CellValue _t(String v) => TextCellValue(v);
  static CellValue _i(int v) => IntCellValue(v);

  static void _header(Sheet s, String title, MasterOpd opd, MasterTahun thn) {
    s.appendRow([_t(title)]);
    s.appendRow([_t('Nama Pemda'), _t(': Kabupaten Lombok Tengah')]);
    s.appendRow([_t('OPD yang Dinilai'), _t(': ${opd.namaOpd}')]);
    s.appendRow([_t('Tahun Penilaian'), _t(': ${thn.tahun}')]);
    s.appendRow([_t('Periode Penilaian'), _t(': ${thn.periodeLabel}')]);
    s.appendRow([_t('Urusan Pemerintahan'), _t(': ${opd.urusanPemerintahan}')]);
    s.appendRow([_t('')]);
  }

  static void _signatureBlock(Sheet s, MasterOpd opd, OpdPeriodeMr per) {
    s.appendRow([_t('')]);
    s.appendRow([_t(''), _t(''), _t(''), _t(''), _t(per.tanggalTtd)]);
    s.appendRow([_t(''), _t(''), _t(''), _t(''), _t(opd.jabatanTtd)]);
    s.appendRow([_t(''), _t(''), _t(''), _t(''), _t('Kabupaten Lombok Tengah,')]);
    s.appendRow([_t('')]);
    s.appendRow([_t('')]);
    s.appendRow([_t(''), _t(''), _t(''), _t(''), _t(opd.namaKepala)]);
    if (opd.pangkatGol.isNotEmpty) {
      s.appendRow([_t(''), _t(''), _t(''), _t(''), _t(opd.pangkatGol)]);
    }
    if (opd.nipKepala.isNotEmpty) {
      s.appendRow([_t(''), _t(''), _t(''), _t(''), _t('NIP. ${opd.nipKepala}')]);
    }
  }

  static void _sheetReviu(Excel excel, NormalizedMrProvider prov, MasterOpd opd,
      MasterTahun thn, OpdPeriodeMr per) {
    final s = excel['Form Reviu Risk & RTP'];
    _header(s, 'KERTAS KERJA REVIU DAFTAR RISIKO & RTP — INSPEKTORAT KAB. LOMBOK TENGAH', opd, thn);
    s.appendRow([
      _t('No'),
      _t('Formulir'),
      _t('Catatan Inspektorat'),
      _t('Rekomendasi Inspektorat'),
      _t('Uraian Tindak Lanjut OPD'),
      _t('Status Tindak Lanjut'),
    ]);
    for (final rev in prov.reviuForPeriode(per.id)) {
      s.appendRow([
        _i(rev.urutan),
        _t(rev.namaFormulir),
        _t(rev.catatanInspektorat),
        _t(rev.rekomendasiInspektorat),
        _t(rev.uraianTindakLanjut),
        _t(rev.statusTindakLanjut),
      ]);
    }
  }

  static void _sheetFraud(Excel excel, NormalizedMrProvider prov, MasterOpd opd,
      MasterTahun thn, OpdPeriodeMr per) {
    final s = excel['Risiko Fraud'];
    _header(s, 'PEMETAAN RISIKO KECURANGAN (FRAUD) — ${opd.namaOpd.toUpperCase()}', opd, thn);
    s.appendRow([
      _t('No'),
      _t('Kode'),
      _t('Tahapan Proses'),
      _t('Nama Risiko'),
      _t('Skenario Risiko'),
      _t('Kelompok Kecurangan'),
      _t('Pemilik Risiko'),
      _t('Penyebab Risiko'),
      _t('Pengendalian Terpasang'),
      _t('Kemungkinan'),
      _t('Dampak'),
      _t('Besaran'),
      _t('Tingkat Risiko'),
      _t('Uraian Dampak'),
      _t('Rencana Mitigasi'),
      _t('Jadwal RTP'),
      _t('Penanggung Jawab'),
    ]);
    final list = prov.risikoForPeriode(per.id, tipe: TipeRisiko.fraud);
    for (var i = 0; i < list.length; i++) {
      final r = list[i];
      final rtp = prov.rtpForRisiko(r.id).firstOrNull;
      s.appendRow([
        _i(i + 1),
        _t(r.kodeRisiko),
        _t(r.tahapanProses),
        _t(r.pernyataanRisiko),
        _t(r.skenarioFraud),
        _t(r.kelompokFraud),
        _t(prov.unitName(r.pemilikUnitId)),
        _t(r.uraianSebab),
        _t(r.pengendalianExisting),
        _i(r.skalaKemungkinan),
        _i(r.skalaDampak),
        _i(r.skorRisiko),
        _t(BpkpConstants.levelNameForScore(r.skorRisiko)),
        _t(r.uraianDampak),
        _t(rtp?.rencanaTindak ?? '-'),
        _t(rtp?.targetWaktu ?? '-'),
        _t(rtp != null ? prov.unitName(rtp.pjUnitId) : prov.unitName(r.pemilikUnitId)),
      ]);
    }
    _signatureBlock(s, opd, per);
  }

  static void _sheetKemitraan(Excel excel, NormalizedMrProvider prov,
      MasterOpd opd, MasterTahun thn, OpdPeriodeMr per) {
    final s = excel['Risiko Kemitraan'];
    _header(s, 'PEMETAAN RISIKO KEMITRAAN — ${opd.namaOpd.toUpperCase()}', opd, thn);
    s.appendRow([
      _t('No'),
      _t('Kode'),
      _t('Tahapan Proses'),
      _t('Nama Risiko'),
      _t('Pemilik Risiko'),
      _t('Penyebab Risiko'),
      _t('Pengendalian Terpasang'),
      _t('Kemungkinan'),
      _t('Dampak'),
      _t('Besaran'),
      _t('Tingkat Risiko'),
      _t('Uraian Dampak'),
      _t('Rencana Mitigasi'),
      _t('Jadwal RTP'),
      _t('Penanggung Jawab'),
    ]);
    final list = prov.risikoForPeriode(per.id, tipe: TipeRisiko.kemitraan);
    for (var i = 0; i < list.length; i++) {
      final r = list[i];
      final rtp = prov.rtpForRisiko(r.id).firstOrNull;
      s.appendRow([
        _i(i + 1),
        _t(r.kodeRisiko),
        _t(r.tahapanProses),
        _t(r.pernyataanRisiko),
        _t(prov.unitName(r.pemilikUnitId)),
        _t(r.uraianSebab),
        _t(r.pengendalianExisting),
        _i(r.skalaKemungkinan),
        _i(r.skalaDampak),
        _i(r.skorRisiko),
        _t(BpkpConstants.levelNameForScore(r.skorRisiko)),
        _t(r.uraianDampak),
        _t(rtp?.rencanaTindak ?? '-'),
        _t(rtp?.targetWaktu ?? '-'),
        _t(rtp != null ? prov.unitName(rtp.pjUnitId) : prov.unitName(r.pemilikUnitId)),
      ]);
    }
    _signatureBlock(s, opd, per);
  }

  static void _sheetForm2a(Excel excel, NormalizedMrProvider prov,
      MasterOpd opd, MasterTahun thn) {
    final s = excel['Form 2a Konteks Pemda'];
    _header(s, 'FORM 2.a — PENETAPAN KONTEKS RISIKO STRATEGIS PEMDA (RPJMD 2025-2029)', opd, thn);
    s.appendRow([_t('Kode'), _t('Tujuan Strategis RPJMD')]);
    for (final t in prov.db.rpjmdTujuanList) {
      s.appendRow([_t(t.kode), _t(t.uraianTujuan)]);
    }
    s.appendRow([_t('')]);
    s.appendRow([_t('Sasaran RPJMD yang Diampu ${opd.namaOpd}'), _t('IKU RPJMD'), _t('Target')]);
    for (final sas in prov.rpjmdSasaranForOpd(opd.id)) {
      s.appendRow([_t('${sas.kode} ${sas.uraianSasaran}'), _t(sas.ikuRpjmd), _t(sas.targetIku)]);
    }
  }

  static void _sheetForm2b(Excel excel, NormalizedMrProvider prov,
      MasterOpd opd, MasterTahun thn, OpdPeriodeMr per) {
    final s = excel['Form 2b Konteks Str OPD'];
    _header(s, 'FORM 2.b — PENETAPAN KONTEKS RISIKO STRATEGIS OPD', opd, thn);
    s.appendRow([_t('Sumber Data'), _t(per.sumberRenstra)]);
    s.appendRow([_t('')]);
    s.appendRow([_t('Tujuan'), _t('Sasaran Strategis'), _t('No IKU'), _t('IKU Renstra OPD'), _t('Target')]);
    for (final t in prov.tujuanForPeriode(per.id)) {
      for (final sas in prov.sasaranForTujuan(t.id)) {
        final ikus = prov.db.opdIkuList.where((i) => i.opdSasaranId == sas.id);
        for (final iku in ikus) {
          s.appendRow([
            _t('${t.nomor}. ${t.uraianTujuan}'),
            _t('${sas.nomor}. ${sas.uraianSasaran}'),
            _t(iku.nomor),
            _t(iku.uraianIku),
            _t(iku.target),
          ]);
        }
      }
    }
    _signatureBlock(s, opd, per);
  }

  static void _sheetForm2c(Excel excel, NormalizedMrProvider prov,
      MasterOpd opd, MasterTahun thn, OpdPeriodeMr per) {
    final s = excel['Form 2c Konteks Ops OPD'];
    _header(s, 'FORM 2.c — PENETAPAN KONTEKS RISIKO OPERASIONAL OPD', opd, thn);
    s.appendRow([_t('Sumber Data'), _t(per.sumberRenja)]);
    s.appendRow([_t('')]);
    s.appendRow([
      _t('Program'),
      _t('Kegiatan'),
      _t('Sub Kegiatan'),
      _t('Indikator Sub Kegiatan'),
      _t('Target'),
    ]);
    for (final pr in prov.allProgramForPeriode(per.id)) {
      for (final kg in prov.kegiatanForProgram(pr.id)) {
        for (final sk in prov.subKegiatanForKegiatan(kg.id)) {
          s.appendRow([
            _t('${pr.kode} ${pr.namaProgram}'),
            _t('${kg.kode} ${kg.namaKegiatan}'),
            _t('${sk.kode} ${sk.namaSubKegiatan}'),
            _t(sk.indikatorSubKegiatan),
            _t(sk.target),
          ]);
        }
      }
    }
    _signatureBlock(s, opd, per);
  }

  static void _sheetForm3ab(
    Excel excel,
    NormalizedMrProvider prov,
    MasterOpd opd,
    MasterTahun thn,
    OpdPeriodeMr per,
    TipeRisiko tipe,
    String sheetName,
  ) {
    final s = excel[sheetName];
    _header(s, 'IDENTIFIKASI ${tipe.label.toUpperCase()}', opd, thn);
    s.appendRow([
      _t('No'),
      _t('Sasaran / IKU Terkait'),
      _t('Pernyataan Risiko'),
      _t('Kode Risiko'),
      _t('Pemilik'),
      _t('Uraian Sebab'),
      _t('Sumber'),
      _t('C/UC'),
      _t('Uraian Dampak'),
      _t('Pihak Terkena'),
      _t('Pengendalian Existing'),
      _t('Efektivitas'),
      _t('Risiko Tersisa'),
    ]);
    final list = prov.risikoForPeriode(per.id, tipe: tipe);
    for (var i = 0; i < list.length; i++) {
      final r = list[i];
      final konteks = tipe == TipeRisiko.rsp
          ? prov.describeRpjmdSasaran(r.rpjmdSasaranId)
          : prov.describeIku(r.opdIkuId);
      s.appendRow([
        _i(i + 1),
        _t(konteks),
        _t(r.pernyataanRisiko),
        _t(r.kodeRisiko),
        _t(prov.unitName(r.pemilikUnitId)),
        _t(r.uraianSebab),
        _t(r.sumberPenyebab),
        _t(r.controllable),
        _t(r.uraianDampak),
        _t(r.pihakTerkena),
        _t(r.pengendalianExisting),
        _t(r.efektivitasExisting),
        _t(r.risikoTersisa),
      ]);
    }
    _signatureBlock(s, opd, per);
  }

  static void _sheetForm3c(Excel excel, NormalizedMrProvider prov,
      MasterOpd opd, MasterTahun thn, OpdPeriodeMr per) {
    final s = excel['Form 3c Risk Ops OPD'];
    _header(s, 'FORM 3.c — IDENTIFIKASI RISIKO OPERASIONAL OPD', opd, thn);
    s.appendRow([
      _t('No'),
      _t('Program › Kegiatan › Sub Kegiatan › Proses Bisnis'),
      _t('Pernyataan Risiko'),
      _t('Kode Risiko'),
      _t('Pemilik'),
      _t('Uraian Sebab'),
      _t('Sumber'),
      _t('C/UC'),
      _t('Uraian Dampak'),
      _t('Pihak Terkena'),
      _t('Pengendalian Existing'),
      _t('Efektivitas'),
      _t('Risiko Tersisa'),
    ]);
    final list = prov.risikoForPeriode(per.id, tipe: TipeRisiko.roo);
    for (var i = 0; i < list.length; i++) {
      final r = list[i];
      s.appendRow([
        _i(i + 1),
        _t(prov.describeProsesBisnis(r.prosesBisnisId)),
        _t(r.pernyataanRisiko),
        _t(r.kodeRisiko),
        _t(prov.unitName(r.pemilikUnitId)),
        _t(r.uraianSebab),
        _t(r.sumberPenyebab),
        _t(r.controllable),
        _t(r.uraianDampak),
        _t(r.pihakTerkena),
        _t(r.pengendalianExisting),
        _t(r.efektivitasExisting),
        _t(r.risikoTersisa),
      ]);
    }
    _signatureBlock(s, opd, per);
  }

  static void _sheetKkka(Excel excel, NormalizedMrProvider prov, MasterOpd opd,
      MasterTahun thn, OpdPeriodeMr per) {
    final s = excel['KKKA TERBARU'];
    _header(s, 'KKKA — KERTAS KERJA PENILAIAN FGD SKALA KEMUNGKINAN & DAMPAK', opd, thn);
    final resp = prov.fgdRespondenForPeriode(per.id);
    final hdr = <CellValue>[_t('Kode Risiko'), _t('Pernyataan Risiko')];
    for (final r in resp) {
      hdr.add(_t('K-${r.urutan}'));
    }
    hdr.add(_t('Modus K'));
    for (final r in resp) {
      hdr.add(_t('D-${r.urutan}'));
    }
    hdr.add(_t('Modus D'));
    hdr.add(_t('Skor 5x5'));
    s.appendRow(hdr);

    for (final r in prov.risikoForPeriode(per.id)) {
      if (r.tipeRisiko == TipeRisiko.fraud || r.tipeRisiko == TipeRisiko.kemitraan) {
        continue;
      }
      final row = <CellValue>[_t(r.kodeRisiko), _t(r.pernyataanRisiko)];
      for (final p in resp) {
        row.add(_i(prov.getFgdNilai(r.id, p.id)?.nilaiKemungkinan ?? 0));
      }
      row.add(_i(r.skalaKemungkinan));
      for (final p in resp) {
        row.add(_i(prov.getFgdNilai(r.id, p.id)?.nilaiDampak ?? 0));
      }
      row.add(_i(r.skalaDampak));
      row.add(_i(r.skorRisiko));
      s.appendRow(row);
    }
  }

  static void _sheetForm4(Excel excel, NormalizedMrProvider prov, MasterOpd opd,
      MasterTahun thn, OpdPeriodeMr per) {
    final s = excel['Form 4 Analisis Risiko'];
    _header(s, 'FORM 4 — KERTAS KERJA HASIL ANALISIS RISIKO', opd, thn);
    s.appendRow([
      _t('No'),
      _t('Tipe'),
      _t('Risiko yang Teridentifikasi'),
      _t('Kode Risiko'),
      _t('Skala Dampak'),
      _t('Skala Kemungkinan'),
      _t('Skala Risiko (5x5)'),
      _t('Tingkat Risiko'),
      _t('Status Selera (≥ ${thn.seleraRisiko})'),
    ]);
    final list = prov.risikoForPeriode(per.id).where((r) =>
        r.tipeRisiko != TipeRisiko.fraud && r.tipeRisiko != TipeRisiko.kemitraan).toList();
    for (var i = 0; i < list.length; i++) {
      final r = list[i];
      s.appendRow([
        _i(i + 1),
        _t(r.tipeRisiko.prefix),
        _t(r.pernyataanRisiko),
        _t(r.kodeRisiko),
        _i(r.skalaDampak),
        _i(r.skalaKemungkinan),
        _i(r.skorRisiko),
        _t(BpkpConstants.levelNameForScore(r.skorRisiko)),
        _t(r.skorRisiko >= thn.seleraRisiko ? 'Prioritas (Dimitigasi)' : 'Diterima'),
      ]);
    }
    _signatureBlock(s, opd, per);
  }

  static void _sheetForm5(Excel excel, NormalizedMrProvider prov, MasterOpd opd,
      MasterTahun thn, OpdPeriodeMr per) {
    final s = excel['Form 5 Risk Prioritas'];
    _header(s, 'FORM 5 — DAFTAR RISIKO PRIORITAS (OTOMATIS SKOR ≥ ${thn.seleraRisiko})', opd, thn);
    s.appendRow([
      _t('No'),
      _t('Tipe'),
      _t('Risiko Prioritas'),
      _t('Kode Risiko'),
      _t('Skala Risiko'),
      _t('Opsi Perlakuan (ISO 31000)'),
      _t('Pemilik Risiko'),
      _t('Penyebab'),
      _t('Dampak'),
    ]);
    final list = prov.priorityRisksForPeriode(per.id);
    for (var i = 0; i < list.length; i++) {
      final r = list[i];
      s.appendRow([
        _i(i + 1),
        _t(r.tipeRisiko.prefix),
        _t(r.pernyataanRisiko),
        _t(r.kodeRisiko),
        _i(r.skorRisiko),
        _t(r.opsiPerlakuan),
        _t(prov.unitName(r.pemilikUnitId)),
        _t(r.uraianSebab),
        _t(r.uraianDampak),
      ]);
    }
    _signatureBlock(s, opd, per);
  }

  static void _sheetForm7(Excel excel, NormalizedMrProvider prov, MasterOpd opd,
      MasterTahun thn, OpdPeriodeMr per) {
    final s = excel['Form 7 RTP Risk'];
    _header(s, 'FORM 7 — RENCANA TINDAK PENGENDALIAN (RTP) & TARGET RESIDUAL (SKOR ≥ ${thn.seleraRisiko})', opd, thn);
    s.appendRow([
      _t('No'),
      _t('Kode Risiko'),
      _t('Risiko Prioritas'),
      _t('Skor Saat Ini'),
      _t('Pengendalian Existing'),
      _t('Celah Pengendalian'),
      _t('Rencana Tindak Pengendalian (RTP)'),
      _t('Penanggung Jawab'),
      _t('Target Waktu'),
      _t('Status'),
      _t('Target Skor Residual'),
    ]);
    final rtps = prov.priorityRtpsForPeriode(per.id);
    for (var i = 0; i < rtps.length; i++) {
      final rtp = rtps[i];
      final r = prov.risikoById(rtp.risikoId);
      if (r == null) continue;
      s.appendRow([
        _i(i + 1),
        _t(r.kodeRisiko),
        _t(r.pernyataanRisiko),
        _i(r.skorRisiko),
        _t(r.pengendalianExisting),
        _t(rtp.celahPengendalian),
        _t(rtp.rencanaTindak),
        _t(prov.unitName(rtp.pjUnitId)),
        _t(rtp.targetWaktu),
        _t(rtp.statusPelaksanaan),
        _i(rtp.skorResidual),
      ]);
    }
    _signatureBlock(s, opd, per);
  }

  static void _sheetForm8(Excel excel, NormalizedMrProvider prov, MasterOpd opd,
      MasterTahun thn, OpdPeriodeMr per) {
    final s = excel['Form 8 Infokom'];
    _header(s, 'FORM 8 — RENCANA & REALISASI PENGKOMUNIKASIAN PENGENDALIAN (INFOKOM)', opd, thn);
    s.appendRow([
      _t('No'),
      _t('Kode Risiko'),
      _t('Kegiatan Pengendalian yang Dibutuhkan (dari RTP)'),
      _t('Media/Sarana'),
      _t('Penyedia Informasi'),
      _t('Penerima Informasi'),
      _t('Rencana Waktu'),
      _t('Realisasi Waktu'),
      _t('Keterangan'),
    ]);
    final list = prov.infokomForPeriode(per.id);
    for (var i = 0; i < list.length; i++) {
      final inf = list[i];
      final rtp = prov.rtpById(inf.rtpId);
      final r = rtp != null ? prov.risikoById(rtp.risikoId) : null;
      s.appendRow([
        _i(i + 1),
        _t(r?.kodeRisiko ?? '-'),
        _t(rtp?.rencanaTindak ?? '-'),
        _t(inf.mediaSarana),
        _t(inf.penyediaInformasi),
        _t(inf.penerimaInformasi),
        _t(inf.rencanaWaktu),
        _t(inf.realisasiWaktu),
        _t(inf.keterangan),
      ]);
    }
    _signatureBlock(s, opd, per);
  }

  static void _sheetForm9(Excel excel, NormalizedMrProvider prov, MasterOpd opd,
      MasterTahun thn, OpdPeriodeMr per) {
    final s = excel['Form 9 Monitoring PI'];
    _header(s, 'FORM 9 — RENCANA & REALISASI PEMANTAUAN PENGENDALIAN INTERN', opd, thn);
    s.appendRow([
      _t('No'),
      _t('Kode Risiko'),
      _t('Kegiatan Pengendalian yang Dibutuhkan (dari RTP)'),
      _t('Bentuk/Metode Pemantauan'),
      _t('Penanggung Jawab'),
      _t('Rencana Waktu'),
      _t('Realisasi Waktu'),
      _t('Keterangan'),
    ]);
    final list = prov.monitoringForPeriode(per.id);
    for (var i = 0; i < list.length; i++) {
      final mon = list[i];
      final rtp = prov.rtpById(mon.rtpId);
      final r = rtp != null ? prov.risikoById(rtp.risikoId) : null;
      s.appendRow([
        _i(i + 1),
        _t(r?.kodeRisiko ?? '-'),
        _t(rtp?.rencanaTindak ?? '-'),
        _t(mon.metodePemantauan),
        _t(mon.pjPemantauan),
        _t(mon.rencanaWaktu),
        _t(mon.realisasiWaktu),
        _t(mon.keterangan),
      ]);
    }
    _signatureBlock(s, opd, per);
  }

  static void _sheetForm10(Excel excel, NormalizedMrProvider prov,
      MasterOpd opd, MasterTahun thn, OpdPeriodeMr per) {
    final s = excel['Form 10 Risk Event'];
    _header(s, 'FORM 10 — PEMANTAUAN KETERJADIAN RISIKO (RISK EVENT) & REALISASI RTP', opd, thn);
    s.appendRow([
      _t('No'),
      _t('Kode Risiko'),
      _t('Risiko yang Teridentifikasi'),
      _t('Periode Terjadi'),
      _t('Sebab Kejadian'),
      _t('Dampak Kejadian'),
      _t('RTP Terkait'),
      _t('Rencana Pelaksanaan RTP'),
      _t('Realisasi Pelaksanaan RTP'),
      _t('RTP Tambahan'),
    ]);
    final list = prov.kejadianForPeriode(per.id);
    for (var i = 0; i < list.length; i++) {
      final k = list[i];
      final r = prov.risikoById(k.risikoId);
      final rtp = k.rtpId != null ? prov.rtpById(k.rtpId!) : null;
      s.appendRow([
        _i(i + 1),
        _t(r?.kodeRisiko ?? '-'),
        _t(r?.pernyataanRisiko ?? '-'),
        _t(k.periodeTerjadi),
        _t(k.sebabKejadian),
        _t(k.dampakKejadian),
        _t(rtp?.rencanaTindak ?? '-'),
        _t(k.rencanaPelaksanaanRtp),
        _t(k.realisasiPelaksanaanRtp),
        _t(k.rtpTambahan),
      ]);
    }
    _signatureBlock(s, opd, per);
  }
}
