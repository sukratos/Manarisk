import 'dart:convert';
import 'dart:typed_data';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/utils/file_export_helper.dart';
import '../../services/normalized_excel_service.dart';
import '../../state/normalized_mr_provider.dart';

/// Menu Export Laporan (Mengadopsi menu Export Laporan E-Office BPHN + Output 16 Sheet MR-DINSOS.xlsx)
class NormExportScreen extends StatelessWidget {
  const NormExportScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final prov = context.watch<NormalizedMrProvider>();
    final opd = prov.activeOpd;
    final thn = prov.activeTahun;
    final per = prov.activePeriodeMr;

    final totalRisks = prov.risikoForPeriode(per.id).length;
    final prioritas = prov.priorityRisksForPeriode(per.id, includeFraudKemitraan: true).length;
    final rtps = prov.priorityRtpsForPeriode(per.id).length;
    final reviu = prov.reviuForPeriode(per.id).length;

    const sheets = [
      '1. Form Reviu Risk & RTP (Inspektorat — 14 Pos)',
      '2. Pemetaan Risiko Fraud',
      '3. Pemetaan Risiko Kemitraan',
      '4. Form 2.a Konteks Strategis Pemda (RPJMD Otomatis)',
      '5. Form 2.b Konteks Strategis OPD (Renstra & IKU)',
      '6. Form 2.c Konteks Operasional OPD (Program, Kegiatan, Sub Kegiatan)',
      '7. Form 3.a Identifikasi Risiko Strategis Pemda',
      '8. Form 3.b Identifikasi Risiko Strategis OPD',
      '9. Form 3.c Identifikasi Risiko Operasional OPD',
      '10. KKKA TERBARU (FGD Multi-Responden & Modus)',
      '11. Form 4 Kertas Kerja Analisis Risiko',
      '12. Form 5 Daftar Risiko Prioritas (Auto-Filter Skor ≥ 12)',
      '13. Form 7 Rencana Tindak Pengendalian (RTP & Target Residual)',
      '14. Form 8 Pengkomunikasian Pengendalian (Infokom)',
      '15. Form 9 Rencana & Realisasi Monitoring PI',
      '16. Form 10 Pencatatan Kejadian Risiko (Risk Event) & RTP',
    ];

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Card(
          color: const Color(0xFF0F3D6E),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Wrap(
              spacing: 16,
              runSpacing: 12,
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Export Laporan Manajemen Risiko — ${opd.namaOpd} (${thn.tahun})',
                      style: const TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.w800),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '$totalRisks Risiko Teridentifikasi • $prioritas Risiko Prioritas (≥ ${thn.seleraRisiko}) • $rtps RTP • $reviu Pos Reviu Inspektorat',
                      style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.85),
                          fontSize: 13),
                    ),
                  ],
                ),
                FilledButton.tonalIcon(
                  onPressed: () => _exportExcel(context, prov),
                  icon: const Icon(Icons.download_for_offline_outlined),
                  label: const Text('Export Excel (.xlsx)'),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Daftar 16 Sheet Otomatis dalam File Excel (Format MR-DINSOS.xlsx)',
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 10),
                for (final s in sheets)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 6),
                    child: Row(
                      children: [
                        const Icon(Icons.check_circle_outline,
                            size: 16, color: Color(0xFF15803D)),
                        const SizedBox(width: 8),
                        Expanded(
                            child: Text(s, style: const TextStyle(fontSize: 13))),
                      ],
                    ),
                  ),
                const Divider(height: 24),
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: [
                    FilledButton.icon(
                      onPressed: () => _exportExcel(context, prov),
                      icon: const Icon(Icons.table_view_outlined),
                      label: const Text('Unduh Laporan Excel (.xlsx)'),
                    ),
                    OutlinedButton.icon(
                      onPressed: () => _exportJson(context, prov),
                      icon: const Icon(Icons.save_alt_outlined),
                      label: const Text('Backup Database 3NF (JSON)'),
                    ),
                    OutlinedButton.icon(
                      onPressed: () => _importJson(context, prov),
                      icon: const Icon(Icons.upload_file_outlined),
                      label: const Text('Restore Database (JSON)'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Future<void> _exportExcel(
      BuildContext context, NormalizedMrProvider prov) async {
    try {
      final bytes = NormalizedExcelService.generateForActiveOpd(prov);
      final safeName =
          'MR_${prov.activeOpd.kodeOpd}_${prov.activeTahun.tahun}.xlsx';
      final saved = await saveExportedFile(
        bytes: bytes,
        fileName: safeName,
        mimeType:
            'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet',
      );
      if (context.mounted && saved != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Berhasil export Excel: $saved')),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('Gagal export Excel: $e')));
      }
    }
  }

  Future<void> _exportJson(
      BuildContext context, NormalizedMrProvider prov) async {
    final bytes = Uint8List.fromList(utf8.encode(prov.exportJson()));
    final saved = await saveExportedFile(
      bytes: bytes,
      fileName: 'Backup_MR_LombokTengah_3NF.json',
      mimeType: 'application/json',
    );
    if (context.mounted && saved != null) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Backup JSON: $saved')));
    }
  }

  Future<void> _importJson(
      BuildContext context, NormalizedMrProvider prov) async {
    final res = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['json'],
      withData: true,
    );
    if (res == null || res.files.isEmpty || res.files.first.bytes == null) {
      return;
    }
    await prov.importJson(utf8.decode(res.files.first.bytes!));
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Database 3NF berhasil di-restore')),
      );
    }
  }
}
