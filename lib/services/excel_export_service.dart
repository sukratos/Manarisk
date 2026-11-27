import 'dart:typed_data';
import 'package:excel/excel.dart';
import '../core/constants/bpkp_constants.dart';
import '../core/utils/risk_calculator.dart';
import '../data/models/risk_models.dart';

/// Menghasilkan file Excel (.xlsx) lengkap berisi seluruh Kertas Kerja Manajemen Risiko
/// sesuai format Lampiran 5 BPKP (Form 1.a sampai Form 10 + KKKA + Evaluasi RTP).
class ExcelExportService {
  static Uint8List generateWorkbookBytes(AssessmentDocument doc) {
    final excel = Excel.createExcel();

    // Hapus sheet default setelah sheet pertama dibuat
    _buildForm1a(excel, doc);
    _buildForm1b(excel, doc);
    _buildForm1c(excel, doc);
    _buildForm2a(excel, doc);
    _buildForm2b(excel, doc);
    _buildForm2c(excel, doc);
    _buildForm3(excel, doc, RiskCategory.strategisPemda, 'Form 3.a Risk Pemda');
    _buildForm3(excel, doc, RiskCategory.strategisOpd, 'Form 3.b Risk Str OPD');
    _buildForm3c(excel, doc);
    _buildKkka(excel, doc);
    _buildForm4(excel, doc);
    _buildForm5(excel, doc);
    _buildForm6(excel, doc);
    _buildForm7(excel, doc);
    _buildEvaluasiRtp(excel, doc);
    _buildForm8(excel, doc);
    _buildForm9(excel, doc);
    _buildForm10(excel, doc);

    if (excel.tables.containsKey('Sheet1')) {
      excel.delete('Sheet1');
    }

    final encoded = excel.encode();
    return Uint8List.fromList(encoded ?? []);
  }

  static CellValue _t(String val) => TextCellValue(val);
  static CellValue _i(int val) => IntCellValue(val);

  static void _appendHeaderInfo(Sheet s, String formTitle, AssessmentProfile p) {
    s.appendRow([_t(formTitle)]);
    s.appendRow([_t('Nama Pemda'), _t(': ${p.namaPemda}')]);
    s.appendRow([_t('Nama OPD'), _t(': ${p.namaOpd}')]);
    s.appendRow([_t('Tahun Penilaian'), _t(': ${p.tahunPenilaian}')]);
    s.appendRow([_t('Periode'), _t(': ${p.periode}')]);
    s.appendRow([_t('Urusan Pemerintahan'), _t(': ${p.urusanPemerintahan}')]);
    s.appendRow([_t('')]);
  }

  static void _buildForm1a(Excel excel, AssessmentDocument doc) {
    final s = excel['Form 1.a CEE Persepsi'];
    _appendHeaderInfo(
      s,
      'FORM 1.a - REKAPITULASI KUESIONER PERSEPSI LINGKUNGAN PENGENDALIAN (CEE)',
      doc.profile,
    );
    s.appendRow([
      _t('Sub'),
      _t('No'),
      _t('Pertanyaan Kuesioner'),
      _t('R1'),
      _t('R2'),
      _t('R3'),
      _t('R4'),
      _t('R5'),
      _t('R6'),
      _t('Modus'),
      _t('Simpulan'),
    ]);

    for (final su in BpkpConstants.ceeSubUnsur) {
      final code = su['code']!;
      final qs = BpkpConstants.ceeQuestions.where((q) => q['sub'] == code);
      final modes = qs
          .map((q) => RiskCalculator.calculateMode(doc.ceeAnswers[q['id']!] ?? []))
          .toList();
      final subConclusion = RiskCalculator.ceeSubUnsurConclusion(modes);

      s.appendRow([
        _t(code),
        _t(''),
        _t(su['name']!.toUpperCase()),
        _t(''), _t(''), _t(''), _t(''), _t(''), _t(''), _t(''),
        _t(subConclusion),
      ]);

      for (final q in qs) {
        final ans = doc.ceeAnswers[q['id']!] ?? [0, 0, 0, 0, 0, 0];
        final padded = List<int>.generate(6, (idx) => idx < ans.length ? ans[idx] : 0);
        final mode = RiskCalculator.calculateMode(padded);
        s.appendRow([
          _t(code),
          _t(q['no']!),
          _t(q['text']!),
          _i(padded[0]),
          _i(padded[1]),
          _i(padded[2]),
          _i(padded[3]),
          _i(padded[4]),
          _i(padded[5]),
          _i(mode),
          _t(RiskCalculator.ceeQuestionConclusion(mode)),
        ]);
      }
    }
  }

  static void _buildForm1b(Excel excel, AssessmentDocument doc) {
    final s = excel['Form 1.b CEE Dokumen'];
    _appendHeaderInfo(s, 'FORM 1.b - CEE BERDASARKAN REVIU DOKUMEN', doc.profile);
    s.appendRow([_t('No'), _t('Sumber Data'), _t('Uraian Kelemahan'), _t('Klasifikasi Sub Unsur')]);
    for (var i = 0; i < doc.ceeDocFindings.length; i++) {
      final f = doc.ceeDocFindings[i];
      s.appendRow([_i(i + 1), _t(f.sumberData), _t(f.uraianKelemahan), _t(f.subUnsurCode)]);
    }
  }

  static void _buildForm1c(Excel excel, AssessmentDocument doc) {
    final s = excel['Form 1.c Simpulan CEE'];
    _appendHeaderInfo(s, 'FORM 1.c - SIMPULAN PENILAIAN LINGKUNGAN PENGENDALIAN INTERN', doc.profile);
    s.appendRow([
      _t('No'),
      _t('Sub Unsur'),
      _t('Hasil Reviu Dokumen'),
      _t('Uraian Dokumen'),
      _t('Hasil Survei Persepsi'),
      _t('Simpulan Akhir'),
      _t('Penjelasan'),
    ]);
    for (var i = 0; i < BpkpConstants.ceeSubUnsur.length; i++) {
      final su = BpkpConstants.ceeSubUnsur[i];
      final code = su['code']!;
      final sum = doc.ceeSummaries.firstWhere(
        (e) => e.subUnsurCode == code,
        orElse: () => CeeSummaryItem(subUnsurCode: code),
      );
      final qs = BpkpConstants.ceeQuestions.where((q) => q['sub'] == code);
      final modes = qs
          .map((q) => RiskCalculator.calculateMode(doc.ceeAnswers[q['id']!] ?? []))
          .toList();
      final persepsi = RiskCalculator.ceeSubUnsurConclusion(modes);
      s.appendRow([
        _i(i + 1),
        _t('$code. ${su['name']}'),
        _t(sum.hasilDokumen),
        _t(sum.uraianDokumen),
        _t(persepsi),
        _t(sum.simpulanAkhir),
        _t(sum.penjelasan),
      ]);
    }
  }

  static void _buildForm2a(Excel excel, AssessmentDocument doc) {
    final s = excel['Form 2.a Konteks Pemda'];
    _appendHeaderInfo(s, 'FORM 2.a - PENETAPAN KONTEKS RISIKO STRATEGIS PEMDA', doc.profile);
    final c = doc.context;
    s.appendRow([_t('Sumber Data'), _t(c.sumberDataPemda)]);
    s.appendRow([_t('Tujuan Strategis RPJMD'), _t(c.tujuanStrategisPemda)]);
    s.appendRow([_t('Sasaran RPJMD'), _t(c.sasaranRpjmd)]);
    s.appendRow([_t('IKU Sasaran RPJMD'), _t(c.ikuRpjmd)]);
    s.appendRow([_t('Prioritas Pembangunan'), _t(c.prioritasPembangunan)]);
    s.appendRow([_t('Nama Dinas Terkait'), _t(c.dinasTerkait)]);
  }

  static void _buildForm2b(Excel excel, AssessmentDocument doc) {
    final s = excel['Form 2.b Konteks Str OPD'];
    _appendHeaderInfo(s, 'FORM 2.b - PENETAPAN KONTEKS RISIKO STRATEGIS OPD', doc.profile);
    final c = doc.context;
    s.appendRow([_t('Sumber Data'), _t(c.sumberDataOpd)]);
    s.appendRow([_t('Tujuan Strategis OPD'), _t(c.tujuanStrategisOpd)]);
    s.appendRow([_t('Sasaran Strategis OPD'), _t(c.sasaranStrategisOpd.join('\n'))]);
    s.appendRow([_t('')]);
    s.appendRow([_t('No'), _t('IKU Renstra OPD'), _t('Target'), _t('Dipilih Penilaian Risiko')]);
    for (final iku in c.ikuOpdList) {
      s.appendRow([_t(iku.nomor), _t(iku.uraian), _t(iku.target), _t(iku.terpilih ? 'Ya' : 'Tidak')]);
    }
  }

  static void _buildForm2c(Excel excel, AssessmentDocument doc) {
    final s = excel['Form 2.c Konteks Ops OPD'];
    _appendHeaderInfo(s, 'FORM 2.c - PENETAPAN KONTEKS RISIKO OPERASIONAL OPD', doc.profile);
    s.appendRow([_t('Sumber Data'), _t(doc.context.sumberDataOperasional)]);
    s.appendRow([_t('')]);
    s.appendRow([_t('No'), _t('Program'), _t('Kegiatan'), _t('Indikator'), _t('Target'), _t('Dipilih')]);
    for (final k in doc.context.kegiatanList) {
      s.appendRow([
        _t(k.nomor),
        _t(k.program),
        _t(k.namaKegiatan),
        _t(k.indikator),
        _t(k.target),
        _t(k.terpilih ? 'Ya' : 'Tidak'),
      ]);
    }
  }

  static void _buildForm3(
    Excel excel,
    AssessmentDocument doc,
    RiskCategory category,
    String sheetName,
  ) {
    final s = excel[sheetName];
    _appendHeaderInfo(s, 'IDENTIFIKASI RISIKO - ${category.label.toUpperCase()}', doc.profile);
    s.appendRow([
      _t('No'),
      _t('Tujuan/Sasaran Strategis'),
      _t('Indikator Kinerja'),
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
    final items = doc.risks.where((r) => r.category == category).toList();
    for (var i = 0; i < items.length; i++) {
      final r = items[i];
      s.appendRow([
        _i(i + 1),
        _t(r.sasaranAtauKegiatan),
        _t(r.indikatorKinerja),
        _t(r.pernyataanRisiko),
        _t(r.kodeRisiko),
        _t(r.pemilikRisiko),
        _t(r.penyebab),
        _t(r.sumberPenyebab),
        _t(r.controllable),
        _t(r.dampak),
        _t(r.pihakTerkena),
        _t(r.pengendalianExisting),
        _t(r.efektivitasExisting),
        _t(r.risikoTersisa),
      ]);
    }
  }

  static void _buildForm3c(Excel excel, AssessmentDocument doc) {
    final s = excel['Form 3.c Risk Ops OPD'];
    _appendHeaderInfo(s, 'FORM 3.c - IDENTIFIKASI RISIKO OPERASIONAL OPD', doc.profile);
    s.appendRow([
      _t('No'),
      _t('Kegiatan'),
      _t('Sub Kegiatan'),
      _t('Indikator Sub Kegiatan'),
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
    final items =
        doc.risks.where((r) => r.category == RiskCategory.operasionalOpd).toList();
    for (var i = 0; i < items.length; i++) {
      final r = items[i];
      s.appendRow([
        _i(i + 1),
        _t(r.sasaranAtauKegiatan),
        _t(r.subKegiatan),
        _t(r.indikatorKinerja),
        _t(r.pernyataanRisiko),
        _t(r.kodeRisiko),
        _t(r.pemilikRisiko),
        _t(r.penyebab),
        _t(r.sumberPenyebab),
        _t(r.controllable),
        _t(r.dampak),
        _t(r.pihakTerkena),
        _t(r.pengendalianExisting),
        _t(r.efektivitasExisting),
        _t(r.risikoTersisa),
      ]);
    }
  }

  static void _buildKkka(Excel excel, AssessmentDocument doc) {
    final s = excel['KKKA Skala FGD'];
    _appendHeaderInfo(s, 'KKKA - KERTAS KERJA PENGISIAN SKALA KEMUNGKINAN & DAMPAK', doc.profile);
    final n = doc.kkkaRespondents.length;
    final header = <CellValue>[_t('Kode Risiko')];
    for (var i = 0; i < n; i++) {
      header.add(_t('K-R${i + 1}'));
    }
    header.add(_t('Modus Kemungkinan'));
    for (var i = 0; i < n; i++) {
      header.add(_t('D-R${i + 1}'));
    }
    header.add(_t('Modus Dampak'));
    header.add(_t('Skor Risiko (5x5)'));
    s.appendRow(header);

    for (final r in doc.risks) {
      final row = <CellValue>[_t(r.kodeRisiko)];
      for (var i = 0; i < n; i++) {
        row.add(_i(i < r.kkkaKemungkinan.length ? r.kkkaKemungkinan[i] : 0));
      }
      row.add(_i(r.effectiveKemungkinan));
      for (var i = 0; i < n; i++) {
        row.add(_i(i < r.kkkaDampak.length ? r.kkkaDampak[i] : 0));
      }
      row.add(_i(r.effectiveDampak));
      row.add(_i(r.skorRisiko));
      s.appendRow(row);
    }
  }

  static void _buildForm4(Excel excel, AssessmentDocument doc) {
    final s = excel['Form 4 Analisis Risiko'];
    _appendHeaderInfo(s, 'FORM 4 - KERTAS KERJA HASIL ANALISIS RISIKO', doc.profile);
    s.appendRow([
      _t('No'),
      _t('Kategori'),
      _t('Risiko yang Teridentifikasi'),
      _t('Kode Risiko'),
      _t('Skala Dampak'),
      _t('Skala Kemungkinan'),
      _t('Skala Risiko (Matriks BPKP)'),
      _t('Level Risiko'),
    ]);
    for (var i = 0; i < doc.risks.length; i++) {
      final r = doc.risks[i];
      s.appendRow([
        _i(i + 1),
        _t(r.category.label),
        _t(r.pernyataanRisiko),
        _t(r.kodeRisiko),
        _i(r.effectiveDampak),
        _i(r.effectiveKemungkinan),
        _i(r.skorRisiko),
        _t(BpkpConstants.levelNameForScore(r.skorRisiko)),
      ]);
    }
  }

  static void _buildForm5(Excel excel, AssessmentDocument doc) {
    final s = excel['Form 5 Evaluasi & Prioritas'];
    _appendHeaderInfo(s, 'FORM 5 - EVALUASI RISIKO & DAFTAR RISIKO PRIORITAS (SNI ISO 31000:2018)', doc.profile);
    s.appendRow([
      _t('No'),
      _t('Kategori'),
      _t('Risiko Prioritas'),
      _t('Kode Risiko'),
      _t('Skala Risiko'),
      _t('Level'),
      _t('Keputusan Evaluasi'),
      _t('Opsi Perlakuan (ISO 31000)'),
      _t('Pemilik Risiko'),
      _t('Penyebab'),
      _t('Dampak'),
    ]);
    final sorted = List<RiskItem>.from(doc.risks)
      ..sort((a, b) => b.skorRisiko.compareTo(a.skorRisiko));
    for (var i = 0; i < sorted.length; i++) {
      final r = sorted[i];
      final keputusan = r.skorRisiko >= doc.profile.seleraRisiko
          ? 'Di atas Selera Risiko (Perlu Perlakuan)'
          : 'Dalam Selera Risiko (Dapat Diterima)';
      s.appendRow([
        _i(i + 1),
        _t(r.category.label),
        _t(r.pernyataanRisiko),
        _t(r.kodeRisiko),
        _i(r.skorRisiko),
        _t(BpkpConstants.levelNameForScore(r.skorRisiko)),
        _t(keputusan),
        _t(r.opsiPerlakuan),
        _t(r.pemilikRisiko),
        _t(r.penyebab),
        _t(r.dampak),
      ]);
    }
  }

  static void _buildForm6(Excel excel, AssessmentDocument doc) {
    final s = excel['Form 6 RTP CE'];
    _appendHeaderInfo(s, 'FORM 6 - RENCANA TINDAK PERBAIKAN LINGKUNGAN PENGENDALIAN (CE)', doc.profile);
    s.appendRow([
      _t('No'),
      _t('Kondisi Lingkungan Pengendalian yang Kurang Memadai'),
      _t('Rencana Tindak Perbaikan'),
      _t('Penanggung Jawab'),
      _t('Target Waktu Penyelesaian'),
    ]);
    for (var i = 0; i < doc.rtpCeList.length; i++) {
      final item = doc.rtpCeList[i];
      s.appendRow([
        _i(i + 1),
        _t(item.kondisiKurangMemadai),
        _t(item.rencanaTindakPerbaikan),
        _t(item.penanggungJawab),
        _t(item.targetWaktu),
      ]);
    }
  }

  static void _buildForm7(Excel excel, AssessmentDocument doc) {
    final s = excel['Form 7 Perlakuan & RTP'];
    _appendHeaderInfo(s, 'FORM 7 - RENCANA PERLAKUAN RISIKO (RTP) & TARGET RISIKO RESIDUAL', doc.profile);
    s.appendRow([
      _t('No'),
      _t('Risiko Prioritas'),
      _t('Kode Risiko'),
      _t('Skor Saat Ini'),
      _t('Opsi Perlakuan'),
      _t('Pengendalian yang Sudah Ada'),
      _t('Celah Pengendalian'),
      _t('Rencana Perlakuan / RTP'),
      _t('Penanggung Jawab'),
      _t('Target Waktu'),
      _t('Status'),
      _t('Target K Residual'),
      _t('Target D Residual'),
      _t('Target Skor Residual'),
    ]);
    final sorted = List<RiskItem>.from(doc.risks)
      ..sort((a, b) => b.skorRisiko.compareTo(a.skorRisiko));
    for (var i = 0; i < sorted.length; i++) {
      final r = sorted[i];
      s.appendRow([
        _i(i + 1),
        _t(r.pernyataanRisiko),
        _t(r.kodeRisiko),
        _i(r.skorRisiko),
        _t(r.opsiPerlakuan),
        _t(r.pengendalianExisting),
        _t(r.celahPengendalian),
        _t(r.rencanaTindakPengendalian),
        _t(r.penanggungJawabRtp.isNotEmpty ? r.penanggungJawabRtp : r.pemilikRisiko),
        _t(r.targetWaktuRtp),
        _t(r.statusPelaksanaanRtp),
        _i(r.targetKemungkinanResidual),
        _i(r.targetDampakResidual),
        _i(r.skorResidual),
      ]);
    }
  }

  static void _buildEvaluasiRtp(Excel excel, AssessmentDocument doc) {
    final s = excel['Evaluasi RTP'];
    _appendHeaderInfo(s, 'EVALUASI RENCANA TINDAK PENGENDALIAN (RTP)', doc.profile);
    s.appendRow([
      _t('No'),
      _t('Kegiatan'),
      _t('Kode Risiko'),
      _t('Pernyataan Risiko'),
      _t('Pemilik Risiko'),
      _t('Penyebab'),
      _t('Dampak'),
      _t('Pengendalian Existing'),
      _t('P/D/C'),
      _t('Efektivitas Existing'),
      _t('Pengendalian Dibutuhkan'),
      _t('Hasil Evaluasi RTP'),
      _t('Efektivitas RTP'),
    ]);
    for (var i = 0; i < doc.rtpEvaluations.length; i++) {
      final e = doc.rtpEvaluations[i];
      s.appendRow([
        _i(i + 1),
        _t(e.kegiatan),
        _t(e.kodeRisiko),
        _t(e.pernyataanRisiko),
        _t(e.pemilikRisiko),
        _t(e.penyebab),
        _t(e.dampak),
        _t(e.pengendalianExisting),
        _t(e.jenisPengendalian),
        _t(e.efektivitasExisting),
        _t(e.pengendalianDibutuhkan),
        _t(e.hasilEvaluasiRtp),
        _t(e.efektivitasRtp),
      ]);
    }
  }

  static void _buildForm8(Excel excel, AssessmentDocument doc) {
    final s = excel['Form 8 Infokom'];
    _appendHeaderInfo(s, 'FORM 8 - PENGKOMUNIKASIAN PENGENDALIAN YANG DIBANGUN', doc.profile);
    s.appendRow([
      _t('No'),
      _t('Kegiatan Pengendalian yang Dibutuhkan'),
      _t('Media/Sarana Pengkomunikasian'),
      _t('Penyedia Informasi'),
      _t('Penerima Informasi'),
      _t('Rencana Waktu'),
      _t('Realisasi Waktu'),
      _t('Keterangan'),
    ]);
    for (var i = 0; i < doc.infokomList.length; i++) {
      final item = doc.infokomList[i];
      s.appendRow([
        _i(i + 1),
        _t(item.kegiatanPengendalian),
        _t(item.mediaSarana),
        _t(item.penyediaInformasi),
        _t(item.penerimaInformasi),
        _t(item.rencanaWaktu),
        _t(item.realisasiWaktu),
        _t(item.keterangan),
      ]);
    }
  }

  static void _buildForm9(Excel excel, AssessmentDocument doc) {
    final s = excel['Form 9 Monitoring PI'];
    _appendHeaderInfo(s, 'FORM 9 - RANCANGAN PEMANTAUAN ATAS PENGENDALIAN INTERN', doc.profile);
    s.appendRow([
      _t('No'),
      _t('Kegiatan Pengendalian yang Dibutuhkan'),
      _t('Bentuk/Metode Pemantauan'),
      _t('Penanggung Jawab'),
      _t('Rencana Waktu'),
      _t('Realisasi Waktu'),
      _t('Keterangan'),
    ]);
    for (var i = 0; i < doc.monitoringPiList.length; i++) {
      final item = doc.monitoringPiList[i];
      s.appendRow([
        _i(i + 1),
        _t(item.kegiatanPengendalian),
        _t(item.metodePemantauan),
        _t(item.penanggungJawab),
        _t(item.rencanaWaktu),
        _t(item.realisasiWaktu),
        _t(item.keterangan),
      ]);
    }
  }

  static void _buildForm10(Excel excel, AssessmentDocument doc) {
    final s = excel['Form 10 Risk Event'];
    _appendHeaderInfo(s, 'FORM 10 - PENCATATAN KEJADIAN RISIKO (RISK EVENT) & REALISASI RTP', doc.profile);
    s.appendRow([
      _t('No'),
      _t('Kode Risiko'),
      _t('Risiko yang Teridentifikasi'),
      _t('Tanggal Terjadi'),
      _t('Sebab Kejadian'),
      _t('Dampak Kejadian'),
      _t('Keterangan Kejadian'),
      _t('RTP'),
      _t('Rencana Pelaksanaan RTP'),
      _t('Realisasi Pelaksanaan RTP'),
      _t('Keterangan RTP'),
    ]);
    for (var i = 0; i < doc.riskEventList.length; i++) {
      final e = doc.riskEventList[i];
      s.appendRow([
        _i(i + 1),
        _t(e.kodeRisiko),
        _t(e.pernyataanRisiko),
        _t(e.tanggalTerjadi),
        _t(e.sebabKejadian),
        _t(e.dampakKejadian),
        _t(e.keteranganKejadian),
        _t(e.rtpTerkait),
        _t(e.rencanaPelaksanaanRtp),
        _t(e.realisasiPelaksanaanRtp),
        _t(e.keteranganRtp),
      ]);
    }
  }
}
