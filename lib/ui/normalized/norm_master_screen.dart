import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';
import '../../data/normalized/normalized_models.dart';
import '../../state/normalized_mr_provider.dart';

/// Modul Master Data Pemda (1x Input oleh Admin Pemda untuk seluruh OPD):
/// - Daftar OPD & Pejabat Penandatangan + Unit Kerja/Bidang
/// - Master RPJMD 2025-2029 (Tujuan & Sasaran) + Pemetaan OPD Pengampu (Form 2.a otomatis!)
class NormMasterScreen extends StatelessWidget {
  const NormMasterScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final prov = context.watch<NormalizedMrProvider>();
    return DefaultTabController(
      length: 2,
      child: Column(
        children: [
          Material(
            color: Colors.white,
            child: TabBar(
              isScrollable: true,
              tabs: [
                Tab(text: 'Master OPD & Unit Kerja (${prov.db.opdList.length})'),
                Tab(text: 'Master RPJMD 2025–2029 & Mapping Form 2.a'),
              ],
            ),
          ),
          Expanded(
            child: TabBarView(
              children: [
                _MasterOpdTab(prov: prov),
                _MasterRpjmdTab(prov: prov),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _MasterOpdTab extends StatelessWidget {
  final NormalizedMrProvider prov;
  const _MasterOpdTab({required this.prov});

  @override
  Widget build(BuildContext context) {
    final canEdit = prov.canEditMasterPemda;
    return Scaffold(
      backgroundColor: Colors.transparent,
      floatingActionButton: canEdit
          ? FloatingActionButton.extended(
              onPressed: () => _showOpdDialog(context, prov, null),
              icon: const Icon(Icons.add_business),
              label: const Text('Tambah OPD'),
            )
          : null,
      body: ListView.separated(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 84),
        itemCount: prov.db.opdList.length,
        separatorBuilder: (_, __) => const SizedBox(height: 10),
        itemBuilder: (context, i) {
          final o = prov.db.opdList[i];
          final units = prov.unitsForOpd(o.id);
          return Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          '${o.kodeOpd} — ${o.namaOpd}',
                          style: const TextStyle(
                              fontWeight: FontWeight.w700, fontSize: 15),
                        ),
                      ),
                      if (canEdit)
                        OutlinedButton.icon(
                          onPressed: () => _showOpdDialog(context, prov, o),
                          icon: const Icon(Icons.edit_outlined, size: 16),
                          label: const Text('Edit'),
                        ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Urusan: ${o.urusanPemerintahan} • Kepala: ${o.namaKepala.isEmpty ? "-" : o.namaKepala} ${o.nipKepala.isNotEmpty ? "(NIP. ${o.nipKepala})" : ""}',
                    style: TextStyle(fontSize: 12, color: Colors.grey.shade700),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: [
                      for (final u in units)
                        Chip(
                          visualDensity: VisualDensity.compact,
                          label: Text(u.namaUnit, style: const TextStyle(fontSize: 11)),
                        ),
                      if (canEdit)
                        ActionChip(
                          visualDensity: VisualDensity.compact,
                          avatar: const Icon(Icons.add, size: 14),
                          label: const Text('Tambah Bidang/Unit',
                              style: TextStyle(fontSize: 11)),
                          onPressed: () => _addUnitDialog(context, prov, o),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  void _showOpdDialog(
      BuildContext context, NormalizedMrProvider prov, MasterOpd? existing) {
    final kodeCtrl = TextEditingController(text: existing?.kodeOpd ?? '');
    final namaCtrl = TextEditingController(text: existing?.namaOpd ?? '');
    final urusanCtrl =
        TextEditingController(text: existing?.urusanPemerintahan ?? 'Urusan Wajib');
    final kepalaCtrl = TextEditingController(text: existing?.namaKepala ?? '');
    final pangkatCtrl = TextEditingController(text: existing?.pangkatGol ?? '');
    final nipCtrl = TextEditingController(text: existing?.nipKepala ?? '');
    final jabCtrl = TextEditingController(text: existing?.jabatanTtd ?? '');

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(existing == null ? 'Tambah Master OPD' : 'Edit ${existing.namaOpd}'),
        content: SizedBox(
          width: 460,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(controller: kodeCtrl, decoration: const InputDecoration(labelText: 'Kode OPD (mis. DINSOS)')),
                const SizedBox(height: 10),
                TextField(controller: namaCtrl, decoration: const InputDecoration(labelText: 'Nama OPD')),
                const SizedBox(height: 10),
                TextField(controller: urusanCtrl, decoration: const InputDecoration(labelText: 'Urusan Pemerintahan')),
                const SizedBox(height: 10),
                TextField(controller: kepalaCtrl, decoration: const InputDecoration(labelText: 'Nama Kepala OPD')),
                const SizedBox(height: 10),
                TextField(controller: pangkatCtrl, decoration: const InputDecoration(labelText: 'Pangkat / Golongan')),
                const SizedBox(height: 10),
                TextField(controller: nipCtrl, decoration: const InputDecoration(labelText: 'NIP Kepala OPD')),
                const SizedBox(height: 10),
                TextField(controller: jabCtrl, decoration: const InputDecoration(labelText: 'Jabatan Tanda Tangan')),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Batal')),
          FilledButton(
            onPressed: () {
              if (namaCtrl.text.trim().isEmpty) return;
              prov.upsertOpd(MasterOpd(
                id: existing?.id ?? const Uuid().v4(),
                kodeOpd: kodeCtrl.text.trim(),
                namaOpd: namaCtrl.text.trim(),
                urusanPemerintahan: urusanCtrl.text.trim(),
                namaKepala: kepalaCtrl.text.trim(),
                pangkatGol: pangkatCtrl.text.trim(),
                nipKepala: nipCtrl.text.trim(),
                jabatanTtd: jabCtrl.text.trim(),
              ));
              Navigator.pop(context);
            },
            child: const Text('Simpan'),
          ),
        ],
      ),
    );
  }

  void _addUnitDialog(
      BuildContext context, NormalizedMrProvider prov, MasterOpd opd) {
    final ctrl = TextEditingController();
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text('Tambah Bidang/Unit — ${opd.namaOpd}'),
        content: TextField(
          controller: ctrl,
          decoration: const InputDecoration(labelText: 'Nama Jabatan / Bidang (Pemilik Risiko)'),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Batal')),
          FilledButton(
            onPressed: () {
              if (ctrl.text.trim().isEmpty) return;
              prov.addUnitKerja(opd.id, ctrl.text.trim());
              Navigator.pop(context);
            },
            child: const Text('Tambah'),
          ),
        ],
      ),
    );
  }
}

class _MasterRpjmdTab extends StatelessWidget {
  final NormalizedMrProvider prov;
  const _MasterRpjmdTab({required this.prov});

  @override
  Widget build(BuildContext context) {
    final canEdit = prov.canEditMasterPemda;
    final opd = prov.activeOpd;
    final mappedIds = prov.db.opdRpjmdMappingList
        .where((m) => m.opdId == opd.id)
        .map((m) => m.rpjmdSasaranId)
        .toSet();

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          color: const Color(0xFFEFF6FF),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Text(
              'Master RPJMD 2025–2029 diinput 1× oleh Admin Pemda. Centang Sasaran RPJMD yang diampu oleh ${opd.namaOpd} agar Form 2.a terisi otomatis.',
              style: const TextStyle(fontSize: 12),
            ),
          ),
        ),
        const SizedBox(height: 12),
        for (final t in prov.db.rpjmdTujuanList) ...[
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Tujuan ${t.kode} — ${t.uraianTujuan}',
                    style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
                  ),
                  const SizedBox(height: 8),
                  for (final sas in prov.db.rpjmdSasaranList
                      .where((s) => s.rpjmdTujuanId == t.id))
                    CheckboxListTile(
                      contentPadding: EdgeInsets.zero,
                      value: mappedIds.contains(sas.id),
                      onChanged: canEdit
                          ? (_) => prov.toggleOpdRpjmdMapping(opd.id, sas.id)
                          : null,
                      title: Text('${sas.kode} — ${sas.uraianSasaran}',
                          style: const TextStyle(fontSize: 13)),
                      subtitle: Text('IKU: ${sas.ikuRpjmd}',
                          style: const TextStyle(fontSize: 12)),
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 10),
        ],
      ],
    );
  }
}
