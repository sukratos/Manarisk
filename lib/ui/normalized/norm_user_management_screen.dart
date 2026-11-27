import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../data/normalized/normalized_models.dart';
import '../../state/normalized_mr_provider.dart';

class NormUserManagementScreen extends StatefulWidget {
  const NormUserManagementScreen({super.key});

  @override
  State<NormUserManagementScreen> createState() =>
      _NormUserManagementScreenState();
}

class _NormUserManagementScreenState extends State<NormUserManagementScreen> {
  String _search = '';
  String _filterRole = 'SEMUA';
  String _filterOpdId = 'SEMUA';

  @override
  Widget build(BuildContext context) {
    final prov = context.watch<NormalizedMrProvider>();
    if (!prov.canManageUsers) {
      return const Center(
        child: Text(
          'Akses ditolak: Hanya Admin Pemda yang berhak mengelola akun user.',
          style: TextStyle(fontWeight: FontWeight.w700, color: Color(0xFFDC2626)),
        ),
      );
    }

    String opdLabel(String? opdId) {
      if (opdId == null || opdId.isEmpty) return 'Semua OPD (Lintas OPD)';
      final f = prov.db.opdList.where((o) => o.id == opdId).firstOrNull;
      return f == null ? opdId : '${f.kodeOpd} — ${f.namaOpd}';
    }

    final activeList = prov.activeUsers;
    final filtered = activeList.where((u) {
      if (_filterRole != 'SEMUA' && AppUserRecord.roleToCode(u.role) != _filterRole) {
        return false;
      }
      if (_filterOpdId != 'SEMUA') {
        if (_filterOpdId == 'LINTAS_OPD' && u.opdId != null) return false;
        if (_filterOpdId != 'LINTAS_OPD' && u.opdId != _filterOpdId) return false;
      }
      if (_search.trim().isNotEmpty) {
        final q = _search.toLowerCase();
        return u.username.toLowerCase().contains(q) ||
            u.namaLengkap.toLowerCase().contains(q) ||
            opdLabel(u.opdId).toLowerCase().contains(q);
      }
      return true;
    }).toList();

    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.manage_accounts, color: Color(0xFF0F3D6E), size: 26),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Manajemen User & Hak Akses OPD (CRUD)',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        color: Color(0xFF0F3D6E),
                      ),
                    ),
                    Text(
                      'Total ${activeList.length} user aktif. Operator OPD & Viewer OPD dikunci agar tidak saling melihat data OPD lain.',
                      style: const TextStyle(fontSize: 12, color: Color(0xFF64748B)),
                    ),
                  ],
                ),
              ),
              FilledButton.icon(
                onPressed: () => _showUserDialog(context, prov),
                icon: const Icon(Icons.person_add, size: 18),
                label: const Text('Tambah User'),
              ),
            ],
          ),
          const SizedBox(height: 12),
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
                        hintText: 'Cari username, nama, atau OPD...',
                        prefixIcon: Icon(Icons.search, size: 18),
                        isDense: true,
                        border: OutlineInputBorder(),
                      ),
                      onChanged: (v) => setState(() => _search = v),
                    ),
                  ),
                  DropdownButton<String>(
                    value: _filterRole,
                    items: const [
                      DropdownMenuItem(value: 'SEMUA', child: Text('Role: Semua')),
                      DropdownMenuItem(value: 'ADMIN_PEMDA', child: Text('Admin Pemda')),
                      DropdownMenuItem(value: 'OPERATOR_OPD', child: Text('Operator OPD')),
                      DropdownMenuItem(value: 'VIEWER_DATA', child: Text('Viewer Data')),
                      DropdownMenuItem(
                          value: 'REVIEWER_INSPEKTORAT', child: Text('Inspektorat')),
                    ],
                    onChanged: (v) {
                      if (v != null) setState(() => _filterRole = v);
                    },
                  ),
                  DropdownButton<String>(
                    value: _filterOpdId,
                    items: [
                      const DropdownMenuItem(value: 'SEMUA', child: Text('OPD: Semua')),
                      const DropdownMenuItem(
                          value: 'LINTAS_OPD', child: Text('Lintas OPD (Admin/APIP)')),
                      ...prov.db.opdList.map(
                        (o) => DropdownMenuItem(value: o.id, child: Text(o.namaOpd)),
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
          const SizedBox(height: 12),
          Expanded(
            child: filtered.isEmpty
                ? const Center(
                    child: Text(
                      'Tidak ada user yang cocok dengan filter.',
                      style: TextStyle(color: Color(0xFF64748B)),
                    ),
                  )
                : Card(
                    child: ListView.separated(
                      itemCount: filtered.length,
                      separatorBuilder: (_, __) => const Divider(height: 1),
                      itemBuilder: (context, i) {
                        final u = filtered[i];
                        final isSelf = prov.currentUser?.id == u.id;
                        return ListTile(
                          leading: CircleAvatar(
                            backgroundColor: u.isAktif
                                ? const Color(0xFF0F3D6E)
                                : const Color(0xFF94A3B8),
                            child: Icon(
                              u.role == AppUserRole.adminPemda
                                  ? Icons.admin_panel_settings
                                  : u.role == AppUserRole.reviewerInspektorat
                                      ? Icons.verified_user
                                      : u.role == AppUserRole.viewerData
                                          ? Icons.visibility
                                          : Icons.business,
                              color: Colors.white,
                              size: 20,
                            ),
                          ),
                          title: Row(
                            children: [
                              Text(
                                u.namaLengkap,
                                style: const TextStyle(fontWeight: FontWeight.w700),
                              ),
                              const SizedBox(width: 8),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 6, vertical: 2),
                                decoration: BoxDecoration(
                                  color: u.isAktif
                                      ? const Color(0xFFDCFCE7)
                                      : const Color(0xFFFEE2E2),
                                  borderRadius: BorderRadius.circular(4),
                                ),
                                child: Text(
                                  u.isAktif ? 'Aktif' : 'Nonaktif',
                                  style: TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.w700,
                                    color: u.isAktif
                                        ? const Color(0xFF166534)
                                        : const Color(0xFF991B1B),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          subtitle: Text(
                            'Username: ${u.username}  •  Role: ${u.role.label}  •  Cakupan: ${opdLabel(u.opdId)}',
                            style: const TextStyle(fontSize: 12),
                          ),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                icon: const Icon(Icons.edit_outlined, size: 18),
                                tooltip: 'Edit / Ganti Password',
                                onPressed: () =>
                                    _showUserDialog(context, prov, existing: u),
                              ),
                              if (!isSelf) ...[
                                IconButton(
                                  icon: Icon(
                                    u.isAktif
                                        ? Icons.block
                                        : Icons.check_circle_outline,
                                    size: 18,
                                    color: u.isAktif
                                        ? const Color(0xFFD97706)
                                        : const Color(0xFF15803D),
                                  ),
                                  tooltip: u.isAktif ? 'Nonaktifkan' : 'Aktifkan',
                                  onPressed: () => prov.toggleUserActive(u.id),
                                ),
                                IconButton(
                                  icon: const Icon(Icons.delete_outline,
                                      size: 18, color: Color(0xFFDC2626)),
                                  tooltip: 'Hapus User (Soft Delete)',
                                  onPressed: () =>
                                      _confirmDelete(context, prov, u),
                                ),
                              ],
                            ],
                          ),
                        );
                      },
                    ),
                  ),
          ),
        ],
      ),
    );
  }

  void _confirmDelete(
      BuildContext context, NormalizedMrProvider prov, AppUserRecord u) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus User (Soft Delete)?'),
        content: Text(
          'Akun "${u.username}" (${u.namaLengkap}) akan dihapus secara soft delete dan tidak bisa login lagi. Admin tetap dapat memulihkannya dari menu Audit Trail → Data Terhapus.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Batal'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: const Color(0xFFDC2626)),
            onPressed: () async {
              await prov.deleteUser(u.id);
              if (ctx.mounted) Navigator.pop(ctx);
            },
            child: const Text('Ya, Soft Delete'),
          ),
        ],
      ),
    );
  }

  void _showUserDialog(
    BuildContext context,
    NormalizedMrProvider prov, {
    AppUserRecord? existing,
  }) {
    final userCtrl = TextEditingController(text: existing?.username ?? '');
    final namaCtrl = TextEditingController(text: existing?.namaLengkap ?? '');
    final passCtrl = TextEditingController();
    AppUserRole role = existing?.role ?? AppUserRole.operatorOpd;
    String? opdId = existing?.opdId ??
        (prov.db.opdList.isNotEmpty ? prov.db.opdList.first.id : null);
    bool isAktif = existing?.isAktif ?? true;
    String? errorMsg;

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setState) => AlertDialog(
          title: Text(existing == null ? 'Tambah User Baru' : 'Edit User'),
          content: SizedBox(
            width: 420,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (errorMsg != null) ...[
                    Text(
                      errorMsg!,
                      style: const TextStyle(
                          color: Color(0xFFDC2626), fontSize: 12),
                    ),
                    const SizedBox(height: 8),
                  ],
                  TextField(
                    controller: userCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Username (tanpa spasi)',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: namaCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Nama Lengkap / Jabatan',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: passCtrl,
                    obscureText: true,
                    decoration: InputDecoration(
                      labelText: existing == null
                          ? 'Password'
                          : 'Password Baru (kosongkan jika tidak diubah)',
                      border: const OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 10),
                  DropdownButtonFormField<AppUserRole>(
                    initialValue: role,
                    decoration: const InputDecoration(
                      labelText: 'Role / Hak Akses',
                      border: OutlineInputBorder(),
                    ),
                    items: AppUserRole.values
                        .map((r) =>
                            DropdownMenuItem(value: r, child: Text(r.label)))
                        .toList(),
                    onChanged: (v) {
                      if (v != null) setState(() => role = v);
                    },
                  ),
                  if (role == AppUserRole.operatorOpd ||
                      role == AppUserRole.viewerData) ...[
                    const SizedBox(height: 10),
                    DropdownButtonFormField<String?>(
                      initialValue: opdId,
                      decoration: InputDecoration(
                        labelText: role == AppUserRole.operatorOpd
                            ? 'Kunci Akses pada OPD (Wajib)'
                            : 'Batasi OPD (Kosongkan untuk Semua OPD Read-Only)',
                        border: const OutlineInputBorder(),
                      ),
                      items: [
                        if (role == AppUserRole.viewerData)
                          const DropdownMenuItem<String?>(
                            value: null,
                            child: Text('Semua OPD (Read-Only)'),
                          ),
                        ...prov.db.opdList.map((o) => DropdownMenuItem<String?>(
                              value: o.id,
                              child: Text('${o.kodeOpd} — ${o.namaOpd}'),
                            )),
                      ],
                      onChanged: (v) => setState(() => opdId = v),
                    ),
                  ],
                  const SizedBox(height: 8),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Status Akun Aktif'),
                    value: isAktif,
                    onChanged: (v) => setState(() => isAktif = v),
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Batal'),
            ),
            FilledButton(
              onPressed: () async {
                final err = await prov.upsertUser(
                  id: existing?.id,
                  username: userCtrl.text,
                  namaLengkap: namaCtrl.text,
                  plainPassword: passCtrl.text,
                  role: role,
                  opdId: opdId,
                  isAktif: isAktif,
                );
                if (err != null) {
                  setState(() => errorMsg = err);
                  return;
                }
                if (ctx.mounted) Navigator.pop(ctx);
              },
              child: const Text('Simpan'),
            ),
          ],
        ),
      ),
    );
  }
}
