import 'dart:convert';
import 'dart:typed_data';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/utils/file_export_helper.dart';
import '../../data/repositories/supabase_mr_service.dart';
import '../../services/normalized_excel_service.dart';
import '../../state/normalized_mr_provider.dart';
import 'norm_analisis_evaluasi_screen.dart';
import 'norm_audit_trail_screen.dart';
import 'norm_backup_restore_screen.dart';
import 'norm_dashboard_screen.dart';
import 'norm_export_screen.dart';
import 'norm_login_screen.dart';
import 'norm_master_screen.dart';
import 'norm_monev_reviu_screen.dart';
import 'norm_pohon_kinerja_screen.dart';
import 'norm_risiko_screen.dart';
import 'norm_user_management_screen.dart';

class NormAppShell extends StatefulWidget {
  const NormAppShell({super.key});

  @override
  State<NormAppShell> createState() => _NormAppShellState();
}

class _NormAppShellState extends State<NormAppShell> {
  // Default ke 1 (Penetapan Tujuan) atau 0 (Dashboard) — mengikuti alur 6 tahapan E-Office BPHN
  int _selectedIndex = 1;

  @override
  Widget build(BuildContext context) {
    final prov = context.watch<NormalizedMrProvider>();
    if (prov.isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    if (!prov.isLoggedIn) {
      return const NormLoginScreen();
    }

    final isWide = MediaQuery.of(context).size.width >= 960;

    final destinations = <({String label, IconData icon, IconData activeIcon})>[
      (label: 'Dashboard', icon: Icons.dashboard_outlined, activeIcon: Icons.dashboard),
      (label: '1. Penetapan Tujuan', icon: Icons.flag_outlined, activeIcon: Icons.flag),
      (label: '2. Identifikasi Risiko', icon: Icons.fact_check_outlined, activeIcon: Icons.fact_check),
      (label: '3. Analisis Risiko', icon: Icons.analytics_outlined, activeIcon: Icons.analytics),
      (label: '4. Evaluasi Risiko', icon: Icons.rule_outlined, activeIcon: Icons.rule),
      (label: '5. Penanganan Risiko', icon: Icons.playlist_add_check_outlined, activeIcon: Icons.playlist_add_check),
      (label: '6. Pemantauan Risiko', icon: Icons.monitor_heart_outlined, activeIcon: Icons.monitor_heart),
      (label: 'Export Laporan', icon: Icons.download_for_offline_outlined, activeIcon: Icons.download_for_offline),
      if (prov.canViewAuditTrail)
        (label: 'Audit Trail', icon: Icons.history_edu_outlined, activeIcon: Icons.history_edu),
      if (prov.canManageUsers)
        (label: 'Manajemen User', icon: Icons.manage_accounts_outlined, activeIcon: Icons.manage_accounts),
      if (prov.canEditMasterPemda)
        (label: 'Backup & Restore', icon: Icons.backup_outlined, activeIcon: Icons.backup),
      if (prov.canEditMasterPemda)
        (label: 'Master Pemda', icon: Icons.account_balance_outlined, activeIcon: Icons.account_balance),
    ];

    final pages = <Widget>[
      NormDashboardScreen(onNavigate: (i) => setState(() => _selectedIndex = i)),
      const NormPohonKinerjaScreen(),
      const NormRisikoScreen(),
      const NormAnalisisEvaluasiScreen(initialTab: 0),
      const NormAnalisisEvaluasiScreen(initialTab: 2),
      const NormAnalisisEvaluasiScreen(initialTab: 3),
      const NormMonevReviuScreen(),
      const NormExportScreen(),
      if (prov.canViewAuditTrail) const NormAuditTrailScreen(),
      if (prov.canManageUsers) const NormUserManagementScreen(),
      if (prov.canEditMasterPemda) const NormBackupRestoreScreen(),
      if (prov.canEditMasterPemda) const NormMasterScreen(),
    ];

    final safeIndex = _selectedIndex >= pages.length ? 0 : _selectedIndex;

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            const Icon(Icons.shield, color: Color(0xFF0F3D6E)),
            const SizedBox(width: 8),
            // Isolasi OPD: Admin/Inspektorat bisa pilih semua OPD; Operator OPD dikunci pada OPD-nya sendiri
            Expanded(
              child: prov.canViewAllOpds
                  ? DropdownButtonHideUnderline(
                      child: DropdownButton<String>(
                        value: prov.activeOpd.id,
                        isExpanded: true,
                        style: const TextStyle(
                          color: Color(0xFF111827),
                          fontWeight: FontWeight.w700,
                          fontSize: 14,
                        ),
                        items: prov.visibleOpdList
                            .map((o) => DropdownMenuItem(
                                  value: o.id,
                                  child: Text(
                                    '${o.kodeOpd} — ${o.namaOpd}',
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ))
                            .toList(),
                        onChanged: (id) {
                          if (id != null) prov.selectOpd(id);
                        },
                      ),
                    )
                  : Row(
                      children: [
                        const Icon(Icons.lock_outline,
                            size: 15, color: Color(0xFF15803D)),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            '${prov.activeOpd.kodeOpd} — ${prov.activeOpd.namaOpd}',
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: Color(0xFF111827),
                              fontWeight: FontWeight.w700,
                              fontSize: 14,
                            ),
                          ),
                        ),
                      ],
                    ),
            ),
            const SizedBox(width: 8),
            // Dropdown Pilih Tahun (2026 / 2027)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              decoration: BoxDecoration(
                color: const Color(0xFFEFF6FF),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: const Color(0xFFBFDBFE)),
              ),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<String>(
                  value: prov.activeTahun.id,
                  style: const TextStyle(
                    color: Color(0xFF0F3D6E),
                    fontWeight: FontWeight.w800,
                    fontSize: 13,
                  ),
                  items: prov.db.tahunList
                      .map((t) => DropdownMenuItem(
                            value: t.id,
                            child: Text('${t.tahun}'),
                          ))
                      .toList(),
                  onChanged: (id) {
                    if (id != null) prov.selectTahun(id);
                  },
                ),
              ),
            ),
          ],
        ),
        actions: [
          // Badge User Login Aktif
          if (isWide && prov.currentUser != null)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              margin: const EdgeInsets.symmetric(vertical: 8),
              decoration: BoxDecoration(
                color: const Color(0xFFF1F5F9),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: const Color(0xFFCBD5E1)),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.account_circle_outlined,
                      size: 16, color: Color(0xFF0F3D6E)),
                  const SizedBox(width: 6),
                  Text(
                    '${prov.currentUser!.username} • ${prov.currentRole.label}',
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF0F3D6E),
                    ),
                  ),
                ],
              ),
            ),
          const SizedBox(width: 8),
          // Status & Sinkronisasi Supabase
          ActionChip(
            avatar: Icon(
              prov.syncState == SupabaseSyncState.ready
                  ? Icons.cloud_done
                  : prov.syncState == SupabaseSyncState.schemaMissing
                      ? Icons.cloud_queue
                      : Icons.cloud_off,
              size: 16,
              color: prov.syncState == SupabaseSyncState.ready
                  ? const Color(0xFF15803D)
                  : prov.syncState == SupabaseSyncState.schemaMissing
                      ? const Color(0xFFD97706)
                      : Colors.grey,
            ),
            label: Text(
              prov.isSyncing
                  ? 'Syncing...'
                  : prov.syncState == SupabaseSyncState.ready
                      ? 'Supabase Online'
                      : prov.syncState == SupabaseSyncState.schemaMissing
                          ? 'Setup SQL'
                          : 'Offline',
              style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700),
            ),
            onPressed: () => _showSupabaseDialog(context, prov),
          ),
          const SizedBox(width: 8),
          FilledButton.icon(
            onPressed: () => _exportExcel(context, prov),
            icon: const Icon(Icons.table_view_outlined, size: 18),
            label: Text(isWide ? 'Output Excel (.xlsx)' : 'Excel'),
          ),
          const SizedBox(width: 4),
          PopupMenuButton<String>(
            onSelected: (v) async {
              if (v == 'backup') _exportJson(context, prov);
              if (v == 'restore') _importJson(context, prov);
              if (v == 'reset') await prov.resetToSimulationSeed();
              if (v == 'logout') await prov.logout();
            },
            itemBuilder: (_) => [
              if (prov.currentUser != null)
                PopupMenuItem(
                  enabled: false,
                  child: Text(
                    'Login: ${prov.currentUser!.username} (${prov.currentRole.label})',
                    style: const TextStyle(
                        fontSize: 11, fontWeight: FontWeight.w700),
                  ),
                ),
              if (prov.canEditMasterPemda) ...[
                const PopupMenuDivider(),
                const PopupMenuItem(value: 'backup', child: Text('Backup Database 3NF (JSON)')),
                const PopupMenuItem(value: 'restore', child: Text('Restore Database 3NF (JSON)')),
                const PopupMenuItem(value: 'reset', child: Text('Reset ke Data Simulasi (BPS 2027 & DINSOS 2026)')),
              ],
              const PopupMenuDivider(),
              const PopupMenuItem(
                value: 'logout',
                child: Row(
                  children: [
                    Icon(Icons.logout, size: 16, color: Color(0xFFDC2626)),
                    SizedBox(width: 8),
                    Text('Keluar (Logout)',
                        style: TextStyle(color: Color(0xFFDC2626))),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(width: 6),
        ],
      ),
      drawer: isWide
          ? null
          : Drawer(
              child: SafeArea(
                child: ListView(
                  children: [
                    const DrawerHeader(
                      decoration: BoxDecoration(color: Color(0xFF0F3D6E)),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          Icon(Icons.shield, color: Colors.white, size: 34),
                          SizedBox(height: 8),
                          Text('MR Pemda Lombok Tengah',
                              style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 17,
                                  fontWeight: FontWeight.w800)),
                          Text('Database 3NF • SNI ISO 31000:2018',
                              style:
                                  TextStyle(color: Colors.white70, fontSize: 12)),
                        ],
                      ),
                    ),
                    for (var i = 0; i < destinations.length; i++)
                      ListTile(
                        selected: safeIndex == i,
                        leading: Icon(safeIndex == i
                            ? destinations[i].activeIcon
                            : destinations[i].icon),
                        title: Text(destinations[i].label),
                        onTap: () {
                          setState(() => _selectedIndex = i);
                          Navigator.pop(context);
                        },
                      ),
                  ],
                ),
              ),
            ),
      body: Row(
        children: [
          if (isWide)
            NavigationRail(
              extended: MediaQuery.of(context).size.width >= 1220,
              selectedIndex: safeIndex,
              onDestinationSelected: (i) => setState(() => _selectedIndex = i),
              destinations: destinations
                  .map((d) => NavigationRailDestination(
                        icon: Icon(d.icon),
                        selectedIcon: Icon(d.activeIcon),
                        label: Text(d.label),
                      ))
                  .toList(),
            ),
          if (isWide) const VerticalDivider(width: 1),
          Expanded(child: pages[safeIndex]),
        ],
      ),
    );
  }

  void _showSupabaseDialog(BuildContext context, NormalizedMrProvider _) {
    showDialog(
      context: context,
      builder: (ctx) => Consumer<NormalizedMrProvider>(
        builder: (ctx, prov, __) => AlertDialog(
          title: const Row(
            children: [
              Icon(Icons.cloud_sync_outlined, color: Color(0xFF0F3D6E)),
              SizedBox(width: 8),
              Text('Sinkronisasi Database Supabase (3NF)'),
            ],
          ),
          content: SizedBox(
            width: 480,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (prov.syncState == SupabaseSyncState.checking || prov.isSyncing)
                  const Padding(
                    padding: EdgeInsets.only(bottom: 10),
                    child: LinearProgressIndicator(),
                  ),
                Text(prov.syncMessage,
                    style: const TextStyle(fontWeight: FontWeight.w600)),
                const SizedBox(height: 10),
                if (prov.syncState == SupabaseSyncState.schemaMissing)
                  const Text(
                    'Buka Supabase Dashboard → SQL Editor → jalankan isi file:\n'
                    'mr_app/supabase/setup_all.sql\n'
                    'Setelah sukses, klik "Cek Koneksi" lalu "Kirim (Push)".',
                    style: TextStyle(fontSize: 12, color: Colors.black87),
                  )
                else if (prov.syncState == SupabaseSyncState.offline)
                  const Text(
                    'Jika muncul "permission denied", jalankan perintah GRANT di SQL Editor Supabase agar API dapat mengakses tabel.',
                    style: TextStyle(fontSize: 12, color: Colors.black87),
                  )
                else
                  const Text(
                    'Setiap perubahan data otomatis tersimpan lokal dan disinkronkan ke PostgreSQL Supabase.',
                    style: TextStyle(fontSize: 12, color: Colors.black54),
                  ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: prov.syncState == SupabaseSyncState.checking
                  ? null
                  : () async {
                      await prov.refreshSupabaseStatus();
                    },
              child: const Text('Cek Koneksi'),
            ),
            OutlinedButton.icon(
              onPressed: prov.syncState == SupabaseSyncState.ready && !prov.isSyncing
                  ? () async {
                      final msg = await prov.pullFromSupabase();
                      if (ctx.mounted) {
                        Navigator.pop(ctx);
                        ScaffoldMessenger.of(context)
                            .showSnackBar(SnackBar(content: Text(msg)));
                      }
                    }
                  : null,
              icon: const Icon(Icons.cloud_download_outlined, size: 16),
              label: const Text('Ambil (Pull)'),
            ),
            FilledButton.icon(
              onPressed: prov.syncState == SupabaseSyncState.ready && !prov.isSyncing
                  ? () async {
                      final msg = await prov.pushToSupabase();
                      if (ctx.mounted) {
                        Navigator.pop(ctx);
                        ScaffoldMessenger.of(context)
                            .showSnackBar(SnackBar(content: Text(msg)));
                      }
                    }
                  : null,
              icon: const Icon(Icons.cloud_upload_outlined, size: 16),
              label: const Text('Kirim (Push)'),
            ),
          ],
        ),
      ),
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
        await prov.logExternalEvent(
          aksi: 'EXPORT',
          modul: 'EXPORT',
          ringkasan: 'Ekspor laporan Excel 16-sheet ($safeName)',
        );
        if (!context.mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Berhasil generate Excel 3NF: $saved')),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('Gagal ekspor Excel: $e')));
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
