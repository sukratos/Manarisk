import 'dart:convert';
import 'dart:typed_data';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/utils/file_export_helper.dart';
import '../../services/excel_export_service.dart';
import '../../state/risk_provider.dart';
import '../screens/analysis_screen.dart';
import '../screens/cee_screen.dart';
import '../screens/context_screen.dart';
import '../screens/dashboard_screen.dart';
import '../screens/identification_screen.dart';
import '../screens/monitoring_screen.dart';
import '../screens/priority_rtp_screen.dart';

class AppShell extends StatefulWidget {
  const AppShell({super.key});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int _selectedIndex = 0;

  static const _destinations = [
    (label: 'Dashboard & Peta Risiko', icon: Icons.dashboard_outlined, activeIcon: Icons.dashboard),
    (label: '1A. Lingk. Pengendalian (CEE)', icon: Icons.verified_user_outlined, activeIcon: Icons.verified_user),
    (label: '1B. Lingkup & Konteks', icon: Icons.account_tree_outlined, activeIcon: Icons.account_tree),
    (label: '2A. Identifikasi Risiko', icon: Icons.fact_check_outlined, activeIcon: Icons.fact_check),
    (label: '2B. Analisis Risiko', icon: Icons.grid_on_outlined, activeIcon: Icons.grid_on),
    (label: '2C–3. Evaluasi & Perlakuan', icon: Icons.playlist_add_check_outlined, activeIcon: Icons.playlist_add_check),
    (label: '4–5. Infokom, Monev & Lapor', icon: Icons.monitor_heart_outlined, activeIcon: Icons.monitor_heart),
  ];

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<RiskProvider>();
    if (provider.isLoading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    final isWide = MediaQuery.of(context).size.width >= 900;
    final pages = [
      DashboardScreen(onNavigate: (idx) => setState(() => _selectedIndex = idx)),
      const CeeScreen(),
      const ContextScreen(),
      const IdentificationScreen(),
      const AnalysisScreen(),
      const PriorityRtpScreen(),
      const MonitoringScreen(),
    ];

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            const Icon(Icons.shield, color: Color(0xFF0F3D6E)),
            const SizedBox(width: 10),
            Expanded(
              child: DropdownButtonHideUnderline(
                child: DropdownButton<int>(
                  value: provider.activeIndex,
                  isExpanded: true,
                  style: const TextStyle(
                    color: Color(0xFF111827),
                    fontWeight: FontWeight.w700,
                    fontSize: 15,
                  ),
                  items: [
                    for (var i = 0; i < provider.documents.length; i++)
                      DropdownMenuItem(
                        value: i,
                        child: Text(
                          provider.documents[i].title,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                  ],
                  onChanged: (idx) {
                    if (idx != null) provider.selectDocument(idx);
                  },
                ),
              ),
            ),
          ],
        ),
        actions: [
          FilledButton.icon(
            onPressed: () => _exportExcel(context, provider),
            icon: const Icon(Icons.table_view_outlined, size: 18),
            label: Text(isWide ? 'Ekspor Excel (.xlsx)' : 'Excel'),
          ),
          const SizedBox(width: 8),
          PopupMenuButton<String>(
            tooltip: 'Menu Dokumen & Backup',
            onSelected: (action) {
              switch (action) {
                case 'new':
                  _showNewDocumentDialog(context, provider);
                  break;
                case 'backup':
                  _exportJson(context, provider);
                  break;
                case 'restore':
                  _importJson(context, provider);
                  break;
                case 'delete':
                  if (provider.documents.length > 1) {
                    provider.deleteActiveDocument();
                  }
                  break;
              }
            },
            itemBuilder: (_) => [
              const PopupMenuItem(
                value: 'new',
                child: ListTile(
                  leading: Icon(Icons.note_add_outlined),
                  title: Text('Buat Dokumen OPD/Tahun Baru'),
                  dense: true,
                ),
              ),
              const PopupMenuItem(
                value: 'backup',
                child: ListTile(
                  leading: Icon(Icons.download_outlined),
                  title: Text('Backup Data (JSON)'),
                  dense: true,
                ),
              ),
              const PopupMenuItem(
                value: 'restore',
                child: ListTile(
                  leading: Icon(Icons.upload_file_outlined),
                  title: Text('Restore Data (JSON)'),
                  dense: true,
                ),
              ),
              if (provider.documents.length > 1)
                const PopupMenuItem(
                  value: 'delete',
                  child: ListTile(
                    leading: Icon(Icons.delete_outline, color: Colors.red),
                    title: Text('Hapus Dokumen Aktif'),
                    dense: true,
                  ),
                ),
            ],
          ),
          const SizedBox(width: 8),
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
                          Icon(Icons.shield, color: Colors.white, size: 36),
                          SizedBox(height: 8),
                          Text(
                            'Manajemen Risiko Pemda',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 18,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          Text(
                            'SPIP Terintegrasi • Standar BPKP',
                            style: TextStyle(color: Colors.white70, fontSize: 12),
                          ),
                        ],
                      ),
                    ),
                    for (var i = 0; i < _destinations.length; i++)
                      ListTile(
                        selected: _selectedIndex == i,
                        leading: Icon(_selectedIndex == i
                            ? _destinations[i].activeIcon
                            : _destinations[i].icon),
                        title: Text(_destinations[i].label),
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
              extended: MediaQuery.of(context).size.width >= 1200,
              selectedIndex: _selectedIndex,
              onDestinationSelected: (idx) =>
                  setState(() => _selectedIndex = idx),
              destinations: _destinations
                  .map(
                    (d) => NavigationRailDestination(
                      icon: Icon(d.icon),
                      selectedIcon: Icon(d.activeIcon),
                      label: Text(d.label),
                    ),
                  )
                  .toList(),
            ),
          if (isWide) const VerticalDivider(width: 1),
          Expanded(child: pages[_selectedIndex]),
        ],
      ),
    );
  }

  Future<void> _exportExcel(BuildContext context, RiskProvider provider) async {
    try {
      final doc = provider.activeDoc;
      final bytes = ExcelExportService.generateWorkbookBytes(doc);
      final safeName =
          'MR_${doc.profile.namaOpd}_${doc.profile.tahunPenilaian}.xlsx'
              .replaceAll(RegExp(r'[^\w\.\-]'), '_');
      final saved = await saveExportedFile(
        bytes: bytes,
        fileName: safeName,
        mimeType:
            'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet',
      );
      if (context.mounted && saved != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Berhasil ekspor Excel: $saved')),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gagal ekspor Excel: $e')),
        );
      }
    }
  }

  Future<void> _exportJson(BuildContext context, RiskProvider provider) async {
    try {
      final doc = provider.activeDoc;
      final jsonStr = provider.exportActiveDocJson();
      final bytes = Uint8List.fromList(utf8.encode(jsonStr));
      final safeName =
          'Backup_MR_${doc.profile.namaOpd}_${doc.profile.tahunPenilaian}.json'
              .replaceAll(RegExp(r'[^\w\.\-]'), '_');
      final saved = await saveExportedFile(
        bytes: bytes,
        fileName: safeName,
        mimeType: 'application/json',
      );
      if (context.mounted && saved != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Backup JSON tersimpan: $saved')),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gagal backup JSON: $e')),
        );
      }
    }
  }

  Future<void> _importJson(BuildContext context, RiskProvider provider) async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['json'],
        withData: true,
      );
      if (result == null || result.files.isEmpty) return;
      final bytes = result.files.first.bytes;
      if (bytes == null) return;
      final jsonStr = utf8.decode(bytes);
      await provider.importDocumentFromJson(jsonStr);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Dokumen berhasil di-restore dari JSON')),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gagal restore JSON: $e')),
        );
      }
    }
  }

  void _showNewDocumentDialog(BuildContext context, RiskProvider provider) {
    final titleCtrl = TextEditingController();
    final pemdaCtrl =
        TextEditingController(text: provider.activeDoc.profile.namaPemda);
    final opdCtrl = TextEditingController();
    final tahunCtrl = TextEditingController(text: '${DateTime.now().year}');

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Buat Dokumen Penilaian Baru'),
        content: SizedBox(
          width: 440,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: titleCtrl,
                decoration: const InputDecoration(
                    labelText: 'Nama Dokumen (mis. Dinas Kesehatan 2025)'),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: pemdaCtrl,
                decoration: const InputDecoration(labelText: 'Nama Pemda'),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: opdCtrl,
                decoration: const InputDecoration(labelText: 'Nama OPD'),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: tahunCtrl,
                decoration: const InputDecoration(labelText: 'Tahun Penilaian'),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Batal')),
          FilledButton(
            onPressed: () {
              final opd = opdCtrl.text.trim();
              final tahun = tahunCtrl.text.trim();
              final title = titleCtrl.text.trim().isNotEmpty
                  ? titleCtrl.text.trim()
                  : '$opd ($tahun)';
              if (title.trim().isEmpty) return;
              provider.createNewDocument(
                title: title,
                namaPemda: pemdaCtrl.text.trim(),
                namaOpd: opd,
                tahun: tahun,
              );
              Navigator.pop(context);
            },
            child: const Text('Buat'),
          ),
        ],
      ),
    );
  }
}
