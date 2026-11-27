import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../data/normalized/normalized_models.dart';
import '../../state/normalized_mr_provider.dart';

class NormAuditTrailScreen extends StatefulWidget {
  const NormAuditTrailScreen({super.key});

  @override
  State<NormAuditTrailScreen> createState() => _NormAuditTrailScreenState();
}

class _NormAuditTrailScreenState extends State<NormAuditTrailScreen> {
  String _search = '';
  String _filterAksi = 'SEMUA';
  String _filterOpdId = 'SEMUA';

  static const _aksiOptions = [
    'SEMUA',
    'LOGIN',
    'LOGOUT',
    'CREATE',
    'UPDATE',
    'SOFT_DELETE',
    'RESTORE',
    'USER_MGMT',
    'EXPORT',
    'RESET',
  ];

  @override
  Widget build(BuildContext context) {
    final prov = context.watch<NormalizedMrProvider>();
    if (!prov.canViewAuditTrail) {
      return const Center(
        child: Text(
          'Akses ditolak: Audit Trail & Pemulihan Data hanya dapat diakses oleh Admin Pemda.',
          style: TextStyle(fontWeight: FontWeight.w700, color: Color(0xFFDC2626)),
        ),
      );
    }

    final allLogs = prov.visibleAuditLogs;
    final deletedItems = prov.softDeletedItems;

    final filtered = allLogs.where((log) {
      if (_filterAksi != 'SEMUA' && log.aksi != _filterAksi) return false;
      if (_filterOpdId != 'SEMUA' && log.opdId != _filterOpdId) return false;
      if (_search.trim().isNotEmpty) {
        final q = _search.toLowerCase();
        return log.username.toLowerCase().contains(q) ||
            log.ringkasan.toLowerCase().contains(q) ||
            log.modul.toLowerCase().contains(q) ||
            log.aksi.toLowerCase().contains(q);
      }
      return true;
    }).toList();

    String opdName(String? opdId) {
      if (opdId == null || opdId.isEmpty) return 'Sistem / Semua OPD';
      final f = prov.db.opdList.where((o) => o.id == opdId).firstOrNull;
      return f == null ? opdId : '${f.kodeOpd} — ${f.namaOpd}';
    }

    return DefaultTabController(
      length: 2,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.history_edu, color: Color(0xFF0F3D6E), size: 26),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Audit Trail & Data Soft Delete (Khusus Admin)',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                          color: Color(0xFF0F3D6E),
                        ),
                      ),
                      Text(
                        'Rekam jejak seluruh aktivitas user lintas OPD (${allLogs.length} log) & ${deletedItems.length} data terhapus (soft delete).',
                        style: const TextStyle(fontSize: 12, color: Color(0xFF64748B)),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            TabBar(
              isScrollable: true,
              labelColor: const Color(0xFF0F3D6E),
              indicatorColor: const Color(0xFF0F3D6E),
              tabs: [
                Tab(text: 'Log Aktivitas (${filtered.length})'),
                Tab(text: 'Data Terhapus / Soft Delete (${deletedItems.length})'),
              ],
            ),
            const SizedBox(height: 12),
            Expanded(
              child: TabBarView(
                children: [
                  // TAB 1: LOG AKTIVITAS
                  Column(
                    children: [
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(12),
                          child: Wrap(
                            spacing: 12,
                            runSpacing: 10,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              SizedBox(
                                width: 260,
                                child: TextField(
                                  decoration: const InputDecoration(
                                    hintText: 'Cari user, modul, atau aktivitas...',
                                    prefixIcon: Icon(Icons.search, size: 18),
                                    isDense: true,
                                    border: OutlineInputBorder(),
                                  ),
                                  onChanged: (v) => setState(() => _search = v),
                                ),
                              ),
                              DropdownButton<String>(
                                value: _filterAksi,
                                items: _aksiOptions
                                    .map((a) => DropdownMenuItem(
                                        value: a, child: Text('Aksi: $a')))
                                    .toList(),
                                onChanged: (v) {
                                  if (v != null) setState(() => _filterAksi = v);
                                },
                              ),
                              DropdownButton<String>(
                                value: _filterOpdId,
                                items: [
                                  const DropdownMenuItem(
                                    value: 'SEMUA',
                                    child: Text('OPD: Semua OPD'),
                                  ),
                                  ...prov.db.opdList.map(
                                    (o) => DropdownMenuItem(
                                      value: o.id,
                                      child: Text(o.namaOpd),
                                    ),
                                  ),
                                ],
                                onChanged: (v) {
                                  if (v != null) setState(() => _filterOpdId = v);
                                },
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                      Expanded(
                        child: filtered.isEmpty
                            ? const Center(
                                child: Text(
                                  'Belum ada catatan audit trail yang cocok dengan filter.',
                                  style: TextStyle(color: Color(0xFF64748B)),
                                ),
                              )
                            : Card(
                                child: ListView.separated(
                                  itemCount: filtered.length,
                                  separatorBuilder: (_, __) =>
                                      const Divider(height: 1),
                                  itemBuilder: (context, i) {
                                    final item = filtered[i];
                                    final badgeColor = _aksiColor(item.aksi);
                                    return ListTile(
                                      dense: true,
                                      leading: Container(
                                        padding: const EdgeInsets.symmetric(
                                            horizontal: 8, vertical: 4),
                                        decoration: BoxDecoration(
                                          color: badgeColor.withValues(alpha: 0.14),
                                          borderRadius: BorderRadius.circular(6),
                                          border: Border.all(
                                              color: badgeColor.withValues(alpha: 0.4)),
                                        ),
                                        child: Text(
                                          item.aksi,
                                          style: TextStyle(
                                            fontSize: 10,
                                            fontWeight: FontWeight.w800,
                                            color: badgeColor,
                                          ),
                                        ),
                                      ),
                                      title: Text(
                                        item.ringkasan,
                                        style: const TextStyle(
                                          fontSize: 13,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                      subtitle: Text(
                                        '${_fmtTime(item.createdAt)}  •  User: ${item.username} (${item.userRole})  •  Modul: ${item.modul}  •  ${opdName(item.opdId)}',
                                        style: const TextStyle(
                                          fontSize: 11,
                                          color: Color(0xFF64748B),
                                        ),
                                      ),
                                      trailing: item.detailJson != '{}' &&
                                              item.detailJson.isNotEmpty
                                          ? IconButton(
                                              icon: const Icon(Icons.info_outline,
                                                  size: 18),
                                              tooltip: 'Lihat Detail JSON',
                                              onPressed: () =>
                                                  _showDetail(context, item),
                                            )
                                          : null,
                                    );
                                  },
                                ),
                              ),
                      ),
                    ],
                  ),
                  // TAB 2: DATA TERHAPUS (SOFT DELETE) + RESTORE
                  deletedItems.isEmpty
                      ? const Center(
                          child: Text(
                            'Belum ada data yang dihapus (soft delete).',
                            style: TextStyle(color: Color(0xFF64748B)),
                          ),
                        )
                      : Card(
                          child: ListView.separated(
                            itemCount: deletedItems.length,
                            separatorBuilder: (_, __) => const Divider(height: 1),
                            itemBuilder: (context, i) {
                              final d = deletedItems[i];
                              return ListTile(
                                leading: Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 8, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFFEE2E2),
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: Text(
                                    d.modul,
                                    style: const TextStyle(
                                      fontSize: 10,
                                      fontWeight: FontWeight.w800,
                                      color: Color(0xFF991B1B),
                                    ),
                                  ),
                                ),
                                title: Text(
                                  d.label,
                                  style: const TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                subtitle: Text(
                                  'Dihapus oleh: ${d.deletedBy}  •  Waktu: ${_fmtTime(d.deletedAt)}',
                                  style: const TextStyle(
                                    fontSize: 11,
                                    color: Color(0xFF64748B),
                                  ),
                                ),
                                trailing: OutlinedButton.icon(
                                  onPressed: () async {
                                    await prov.restoreSoftDeleted(d.modul, d.id);
                                    if (context.mounted) {
                                      ScaffoldMessenger.of(context).showSnackBar(
                                        SnackBar(
                                          content: Text(
                                              'Data ${d.modul} berhasil dipulihkan.'),
                                        ),
                                      );
                                    }
                                  },
                                  icon: const Icon(Icons.restore, size: 16),
                                  label: const Text('Pulihkan'),
                                ),
                              );
                            },
                          ),
                        ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _fmtTime(String iso) {
    final dt = DateTime.tryParse(iso)?.toLocal();
    if (dt == null) return iso;
    String two(int n) => n.toString().padLeft(2, '0');
    return '${dt.year}-${two(dt.month)}-${two(dt.day)} ${two(dt.hour)}:${two(dt.minute)}:${two(dt.second)}';
  }

  Color _aksiColor(String aksi) {
    switch (aksi) {
      case 'LOGIN':
        return const Color(0xFF15803D);
      case 'LOGOUT':
        return const Color(0xFF475569);
      case 'CREATE':
        return const Color(0xFF0369A1);
      case 'UPDATE':
        return const Color(0xFFD97706);
      case 'SOFT_DELETE':
      case 'DELETE':
      case 'RESET':
        return const Color(0xFFDC2626);
      case 'RESTORE':
        return const Color(0xFF059669);
      case 'USER_MGMT':
        return const Color(0xFF7C3AED);
      case 'EXPORT':
        return const Color(0xFF0F766E);
      default:
        return const Color(0xFF334155);
    }
  }

  void _showDetail(BuildContext context, AuditTrailRecord item) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Detail Audit (${item.aksi} • ${item.modul})'),
        content: SelectableText(
          'ID: ${item.id}\n'
          'Waktu: ${_fmtTime(item.createdAt)}\n'
          'User: ${item.username} (${item.userRole})\n'
          'Entitas ID: ${item.entitasId ?? "-"}\n\n'
          'Ringkasan:\n${item.ringkasan}\n\n'
          'Detail JSON:\n${item.detailJson}',
          style: const TextStyle(fontSize: 12),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Tutup'),
          ),
        ],
      ),
    );
  }
}
