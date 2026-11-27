import 'dart:convert';
import 'dart:typed_data';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/utils/file_export_helper.dart';
import '../../state/normalized_mr_provider.dart';

class NormBackupRestoreScreen extends StatefulWidget {
  const NormBackupRestoreScreen({super.key});

  @override
  State<NormBackupRestoreScreen> createState() =>
      _NormBackupRestoreScreenState();
}

class _NormBackupRestoreScreenState extends State<NormBackupRestoreScreen> {
  String? _selectedOpdId;

  @override
  Widget build(BuildContext context) {
    final prov = context.watch<NormalizedMrProvider>();
    if (!prov.canEditMasterPemda) {
      return const Center(
        child: Text(
          'Akses ditolak: Backup & Restore data hanya dapat diakses oleh Admin Pemda.',
          style: TextStyle(fontWeight: FontWeight.w700, color: Color(0xFFDC2626)),
        ),
      );
    }

    if (_selectedOpdId == null ||
        !prov.db.opdList.any((o) => o.id == _selectedOpdId)) {
      _selectedOpdId =
          prov.db.opdList.isNotEmpty ? prov.db.opdList.first.id : null;
    }

    final opdStats = _selectedOpdId != null
        ? prov.opdStatsSummary(_selectedOpdId!)
        : null;
    final selectedOpd = prov.db.opdList
        .where((o) => o.id == _selectedOpdId)
        .firstOrNull;

    final totalRisikoAktif =
        prov.db.risikoList.where((r) => !r.isDeleted).length;
    final totalRtpAktif = prov.db.rtpList.where((r) => !r.isDeleted).length;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const Row(
          children: [
            Icon(Icons.backup_outlined, color: Color(0xFF0F3D6E), size: 26),
            SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Backup & Restore Database (Full / Per OPD)',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      color: Color(0xFF0F3D6E),
                    ),
                  ),
                  Text(
                    'Ekspor dan pulihkan data 3NF secara menyeluruh (Full) atau terisolasi untuk satu OPD tertentu tanpa mengganggu OPD lain.',
                    style: TextStyle(fontSize: 12, color: Color(0xFF64748B)),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),

        // 1. BACKUP FULL DATABASE
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Row(
                  children: [
                    Icon(Icons.storage_outlined, color: Color(0xFF0F3D6E)),
                    SizedBox(width: 8),
                    Text(
                      '1. Backup Full Database (Semua OPD)',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        color: Color(0xFF0F3D6E),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  'Mencakup seluruh ${prov.db.opdList.length} OPD, $totalRisikoAktif risiko aktif, $totalRtpAktif RTP, ${prov.activeUsers.length} user aktif, dan ${prov.db.auditTrailList.length} catatan Audit Trail.',
                  style: const TextStyle(fontSize: 12, color: Color(0xFF475569)),
                ),
                const SizedBox(height: 12),
                FilledButton.icon(
                  onPressed: () => _downloadFullBackup(context, prov),
                  icon: const Icon(Icons.download, size: 18),
                  label: const Text('Download Backup Full (.json)'),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),

        // 2. BACKUP PER OPD
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Row(
                  children: [
                    Icon(Icons.apartment_outlined, color: Color(0xFF15803D)),
                    SizedBox(width: 8),
                    Text(
                      '2. Backup Data Per OPD',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        color: Color(0xFF15803D),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                const Text(
                  'Hanya mengekspor data lengkap (Pohon Kinerja, Risiko, FGD, RTP, Infokom, Monitoring, Kejadian, Reviu, & User) milik 1 OPD terpilih.',
                  style: TextStyle(fontSize: 12, color: Color(0xFF475569)),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  initialValue: _selectedOpdId,
                  decoration: const InputDecoration(
                    labelText: 'Pilih OPD yang akan di-backup',
                    border: OutlineInputBorder(),
                    isDense: true,
                  ),
                  items: prov.db.opdList
                      .map((o) => DropdownMenuItem(
                            value: o.id,
                            child: Text('${o.kodeOpd} — ${o.namaOpd}'),
                          ))
                      .toList(),
                  onChanged: (v) => setState(() => _selectedOpdId = v),
                ),
                if (opdStats != null) ...[
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 6,
                    children: [
                      _statChip('Unit/Tim: ${opdStats.unitCount}'),
                      _statChip('Periode MR: ${opdStats.periodeCount}'),
                      _statChip('Program: ${opdStats.programCount}'),
                      _statChip('Kegiatan: ${opdStats.kegiatanCount}'),
                      _statChip('Risiko: ${opdStats.risikoCount}'),
                      _statChip('RTP: ${opdStats.rtpCount}'),
                      _statChip('User OPD: ${opdStats.userCount}'),
                    ],
                  ),
                ],
                const SizedBox(height: 12),
                FilledButton.icon(
                  style: FilledButton.styleFrom(
                    backgroundColor: const Color(0xFF15803D),
                  ),
                  onPressed: selectedOpd == null
                      ? null
                      : () => _downloadOpdBackup(context, prov, selectedOpd.id,
                          selectedOpd.kodeOpd, selectedOpd.namaOpd),
                  icon: const Icon(Icons.download_for_offline_outlined, size: 18),
                  label: Text(
                    selectedOpd == null
                        ? 'Download Backup OPD (.json)'
                        : 'Download Backup ${selectedOpd.kodeOpd} (.json)',
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),

        // 3. RESTORE DATA (AUTO-DETECT FULL / PER OPD)
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Row(
                  children: [
                    Icon(Icons.restore_page_outlined, color: Color(0xFFD97706)),
                    SizedBox(width: 8),
                    Text(
                      '3. Restore Data (Otomatis Deteksi Full atau Per OPD)',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        color: Color(0xFFB45309),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                const Text(
                  'Unggah file backup JSON (baik Full Database maupun Per OPD). Sistem akan menampilkan pratinjau isi file sebelum melakukan restore:\n'
                  '• Jika file berupa Backup Per OPD, hanya data OPD tersebut yang diperbarui — OPD lain tetap aman tidak berubah.\n'
                  '• Jika file berupa Backup Full, seluruh database akan diganti sesuai file backup.',
                  style: TextStyle(fontSize: 12, color: Color(0xFF475569)),
                ),
                const SizedBox(height: 12),
                OutlinedButton.icon(
                  onPressed: () => _pickAndRestore(context, prov),
                  icon: const Icon(Icons.upload_file_outlined, size: 18),
                  label: const Text('Pilih File Backup JSON untuk Restore'),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),

        // 4. RESET SIMULASI
        Card(
          color: const Color(0xFFFEF2F2),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                const Icon(Icons.warning_amber_rounded,
                    color: Color(0xFFDC2626)),
                const SizedBox(width: 12),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Reset ke Data Simulasi Awal',
                        style: TextStyle(
                          fontWeight: FontWeight.w800,
                          color: Color(0xFF991B1B),
                        ),
                      ),
                      Text(
                        'Mengembalikan database ke data awal (BPS Kab. Lombok Tengah 2027, Dinas Sosial 2026, & BAPPERIDA 2026).',
                        style: TextStyle(fontSize: 12, color: Color(0xFF7F1D1D)),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                OutlinedButton(
                  style: OutlinedButton.styleFrom(
                    foregroundColor: const Color(0xFFDC2626),
                    side: const BorderSide(color: Color(0xFFDC2626)),
                  ),
                  onPressed: () => _confirmReset(context, prov),
                  child: const Text('Reset Simulasi'),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _statChip(String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: const Color(0xFFF1F5F9),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: const Color(0xFFCBD5E1)),
      ),
      child: Text(
        label,
        style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600),
      ),
    );
  }

  String _dateStamp() {
    final now = DateTime.now();
    String two(int n) => n.toString().padLeft(2, '0');
    return '${now.year}${two(now.month)}${two(now.day)}_${two(now.hour)}${two(now.minute)}';
  }

  Future<void> _downloadFullBackup(
      BuildContext context, NormalizedMrProvider prov) async {
    final jsonStr = prov.exportFullBackupJson();
    final fileName = 'Backup_MR_FULL_SemuaOPD_${_dateStamp()}.json';
    final saved = await saveExportedFile(
      bytes: Uint8List.fromList(utf8.encode(jsonStr)),
      fileName: fileName,
      mimeType: 'application/json',
    );
    if (saved != null) {
      await prov.logExternalEvent(
        aksi: 'EXPORT',
        modul: 'BACKUP',
        ringkasan: 'Download Backup FULL Database ($fileName)',
      );
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Backup Full berhasil diunduh: $saved')),
        );
      }
    }
  }

  Future<void> _downloadOpdBackup(
    BuildContext context,
    NormalizedMrProvider prov,
    String opdId,
    String kodeOpd,
    String namaOpd,
  ) async {
    final jsonStr = prov.exportOpdBackupJson(opdId);
    final safeKode = kodeOpd.replaceAll(RegExp(r'[^a-zA-Z0-9_-]'), '_');
    final fileName = 'Backup_MR_OPD_${safeKode}_${_dateStamp()}.json';
    final saved = await saveExportedFile(
      bytes: Uint8List.fromList(utf8.encode(jsonStr)),
      fileName: fileName,
      mimeType: 'application/json',
    );
    if (saved != null) {
      await prov.logExternalEvent(
        aksi: 'EXPORT',
        modul: 'BACKUP',
        entitasId: opdId,
        ringkasan: 'Download Backup Per-OPD ($namaOpd — $fileName)',
      );
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Backup OPD "$namaOpd" berhasil diunduh: $saved')),
        );
      }
    }
  }

  Future<void> _pickAndRestore(
      BuildContext context, NormalizedMrProvider prov) async {
    final res = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['json'],
      withData: true,
    );
    if (res == null || res.files.isEmpty || res.files.first.bytes == null) {
      return;
    }
    final raw = utf8.decode(res.files.first.bytes!);
    try {
      final info = prov.inspectBackupJson(raw);
      if (!context.mounted) return;
      final isPerOpd = info.backupType == 'PER_OPD';
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: Text(
            isPerOpd
                ? 'Konfirmasi Restore Per OPD'
                : 'Konfirmasi Restore FULL Database',
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Tipe Backup: ${info.backupType}',
                  style: const TextStyle(fontWeight: FontWeight.w700)),
              if (info.opdNama != null && isPerOpd)
                Text('OPD Target: ${info.opdNama}'),
              if (info.exportedAt != null)
                Text('Waktu Backup: ${info.exportedAt}'),
              const SizedBox(height: 8),
              Text('Isi file: ${info.opdCount} OPD • ${info.risikoCount} Risiko • ${info.rtpCount} RTP • ${info.userCount} User'),
              const SizedBox(height: 10),
              Text(
                isPerOpd
                    ? 'Hanya data OPD "${info.opdNama ?? info.opdId}" yang akan ditimpa. Data OPD lain tetap aman tidak berubah.'
                    : 'PERHATIAN: Seluruh database saat ini akan diganti dengan isi file backup ini.',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: isPerOpd
                      ? const Color(0xFF15803D)
                      : const Color(0xFFDC2626),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Batal'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Lanjutkan Restore'),
            ),
          ],
        ),
      );
      if (confirmed != true) return;
      final msg = await prov.restoreBackupJson(raw);
      if (context.mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(msg)));
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('File backup tidak valid / gagal restore: $e')),
        );
      }
    }
  }

  void _confirmReset(BuildContext context, NormalizedMrProvider prov) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Reset ke Data Simulasi Awal?'),
        content: const Text(
          'Semua perubahan data akan dikembalikan ke data simulasi awal (BPS 2027, DINSOS 2026, BAPPERIDA 2026). Disarankan unduh Backup Full terlebih dahulu.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Batal'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: const Color(0xFFDC2626)),
            onPressed: () async {
              await prov.resetToSimulationSeed();
              if (ctx.mounted) {
                Navigator.pop(ctx);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                      content: Text('Database berhasil di-reset ke data simulasi awal.')),
                );
              }
            },
            child: const Text('Ya, Reset'),
          ),
        ],
      ),
    );
  }
}
