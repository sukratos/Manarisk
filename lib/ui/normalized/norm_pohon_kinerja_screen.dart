import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../data/normalized/normalized_models.dart';
import '../../state/normalized_mr_provider.dart';

/// Tahap 1: Penetapan Tujuan (Mengadopsi alur Tree E-Office BPHN):
/// - Tab 1: Program/Strategi/Kegiatan + PIC + Sub Kegiatan/Aktivitas (Form 2.c)
/// - Tab 2: Sasaran, Indikator Kinerja & Data Permasalahan (Form 2.b)
/// - Tab 3: Konteks RPJMD Pemda Otomatis (Form 2.a)
class NormPohonKinerjaScreen extends StatelessWidget {
  const NormPohonKinerjaScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final prov = context.watch<NormalizedMrProvider>();
    final per = prov.activePeriodeMr;

    return DefaultTabController(
      length: 3,
      child: Column(
        children: [
          const Material(
            color: Colors.white,
            child: TabBar(
              isScrollable: true,
              tabs: [
                Tab(text: 'Program/Strategi/Kegiatan & PIC (Form 2.c)'),
                Tab(text: 'Sasaran, Indikator & Permasalahan (Form 2.b)'),
                Tab(text: 'Konteks RPJMD Pemda (Form 2.a)'),
              ],
            ),
          ),
          Expanded(
            child: TabBarView(
              children: [
                _ProgramPicTreeTab(prov: prov, periodeId: per.id),
                _SasaranIndikatorMasalahTab(prov: prov, periodeId: per.id),
                _Form2aView(prov: prov),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ProgramPicTreeTab extends StatelessWidget {
  final NormalizedMrProvider prov;
  final String periodeId;
  const _ProgramPicTreeTab({required this.prov, required this.periodeId});

  @override
  Widget build(BuildContext context) {
    final canEdit = prov.canEditOpdData;
    final programs = prov.allProgramForPeriode(periodeId);
    final sasaranList = prov.allSasaranForPeriode(periodeId);
    final units = prov.unitsForOpd(prov.activeOpd.id);

    return Scaffold(
      backgroundColor: Colors.transparent,
      floatingActionButton: (canEdit && sasaranList.isNotEmpty)
          ? FloatingActionButton.extended(
              onPressed: () => _addProgram(context, prov, sasaranList.first.id),
              icon: const Icon(Icons.add),
              label: const Text('+ Program / Strategi / Kegiatan'),
            )
          : null,
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 84),
        children: [
          for (final pr in programs) ...[
            Card(
              child: ExpansionTile(
                initiallyExpanded: true,
                title: Text(
                  '${pr.kode} — ${pr.namaProgram}',
                  style: const TextStyle(
                      fontWeight: FontWeight.w800, fontSize: 14),
                ),
                subtitle: Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Wrap(
                    spacing: 6,
                    runSpacing: 4,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      const Text('PIC:',
                          style: TextStyle(
                              fontSize: 11, fontWeight: FontWeight.w700)),
                      if (pr.picUnitIds.isEmpty)
                        const Text('Belum ditentukan',
                            style: TextStyle(fontSize: 11, color: Colors.grey))
                      else
                        for (final uid in pr.picUnitIds)
                          InputChip(
                            visualDensity: VisualDensity.compact,
                            label: Text(prov.unitName(uid),
                                style: const TextStyle(fontSize: 11)),
                            onDeleted: canEdit
                                ? () => prov.toggleProgramPic(pr.id, uid)
                                : null,
                          ),
                      if (canEdit && units.isNotEmpty)
                        ActionChip(
                          visualDensity: VisualDensity.compact,
                          avatar: const Icon(Icons.person_add_alt_1, size: 14),
                          label: const Text('+ PIC',
                              style: TextStyle(fontSize: 11)),
                          onPressed: () =>
                              _pickPicDialog(context, prov, pr, units),
                        ),
                    ],
                  ),
                ),
                trailing: canEdit
                    ? TextButton.icon(
                        onPressed: () => _addKegiatan(context, prov, pr.id),
                        icon: const Icon(Icons.add, size: 16),
                        label: const Text('Kegiatan'),
                      )
                    : null,
                children: prov.kegiatanForProgram(pr.id).map((kg) {
                  return Padding(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                'Kegiatan ${kg.kode}: ${kg.namaKegiatan} (${kg.target})',
                                style: const TextStyle(
                                    fontWeight: FontWeight.w700,
                                    fontSize: 13,
                                    color: Color(0xFF0F3D6E)),
                              ),
                            ),
                            if (canEdit)
                              TextButton.icon(
                                onPressed: () =>
                                    _addSubKegiatan(context, prov, kg.id),
                                icon: const Icon(Icons.add, size: 15),
                                label: const Text('Sub Keg'),
                              ),
                          ],
                        ),
                        for (final sk in prov.subKegiatanForKegiatan(kg.id))
                          Padding(
                            padding: const EdgeInsets.only(left: 14, top: 6),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Expanded(
                                      child: Text(
                                        'Sub Keg ${sk.kode}: ${sk.namaSubKegiatan} (${sk.target})',
                                        style: const TextStyle(
                                            fontWeight: FontWeight.w600,
                                            fontSize: 12),
                                      ),
                                    ),
                                    if (canEdit)
                                      TextButton(
                                        onPressed: () =>
                                            _addProses(context, prov, sk.id),
                                        child: const Text('+ Aktivitas',
                                            style: TextStyle(fontSize: 11)),
                                      ),
                                  ],
                                ),
                                for (final pb in prov.prosesForSubKegiatan(sk.id))
                                  Padding(
                                    padding: const EdgeInsets.only(
                                        left: 14, bottom: 3),
                                    child: Text(
                                      '↳ Aktivitas ${pb.urutan}: ${pb.namaAktivitas}',
                                      style: TextStyle(
                                          fontSize: 12,
                                          color: Colors.grey.shade700),
                                    ),
                                  ),
                              ],
                            ),
                          ),
                      ],
                    ),
                  );
                }).toList(),
              ),
            ),
            const SizedBox(height: 10),
          ],
        ],
      ),
    );
  }

  void _pickPicDialog(BuildContext context, NormalizedMrProvider prov,
      OpdProgram pr, List<OpdUnitKerja> units) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text('Pilih PIC — ${pr.namaProgram}'),
        content: SizedBox(
          width: 400,
          child: ListView(
            shrinkWrap: true,
            children: units
                .map((u) => CheckboxListTile(
                      value: pr.picUnitIds.contains(u.id),
                      title: Text(u.namaUnit),
                      onChanged: (_) {
                        prov.toggleProgramPic(pr.id, u.id);
                        Navigator.pop(context);
                      },
                    ))
                .toList(),
          ),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Tutup')),
        ],
      ),
    );
  }

  void _addProgram(
      BuildContext context, NormalizedMrProvider prov, String sasaranId) {
    final kCtrl = TextEditingController();
    final nCtrl = TextEditingController();
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Tambah Program / Strategi / Kegiatan'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: kCtrl, decoration: const InputDecoration(labelText: 'Kode')),
            const SizedBox(height: 10),
            TextField(controller: nCtrl, decoration: const InputDecoration(labelText: 'Judul Program / Strategi / Kegiatan')),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Batal')),
          FilledButton(
            onPressed: () {
              if (nCtrl.text.trim().isEmpty) return;
              prov.addOpdProgram(sasaranId, kCtrl.text.trim(), nCtrl.text.trim());
              Navigator.pop(context);
            },
            child: const Text('Simpan'),
          ),
        ],
      ),
    );
  }

  void _addKegiatan(
      BuildContext context, NormalizedMrProvider prov, String progId) {
    final kCtrl = TextEditingController();
    final nCtrl = TextEditingController();
    final iCtrl = TextEditingController();
    final tCtrl = TextEditingController();
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Tambah Kegiatan'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: kCtrl, decoration: const InputDecoration(labelText: 'Kode')),
            const SizedBox(height: 8),
            TextField(controller: nCtrl, decoration: const InputDecoration(labelText: 'Nama Kegiatan')),
            const SizedBox(height: 8),
            TextField(controller: iCtrl, decoration: const InputDecoration(labelText: 'Indikator')),
            const SizedBox(height: 8),
            TextField(controller: tCtrl, decoration: const InputDecoration(labelText: 'Target')),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Batal')),
          FilledButton(
            onPressed: () {
              if (nCtrl.text.trim().isEmpty) return;
              prov.addOpdKegiatan(progId, kCtrl.text.trim(), nCtrl.text.trim(), iCtrl.text.trim(), tCtrl.text.trim());
              Navigator.pop(context);
            },
            child: const Text('Simpan'),
          ),
        ],
      ),
    );
  }

  void _addSubKegiatan(
      BuildContext context, NormalizedMrProvider prov, String kegId) {
    final kCtrl = TextEditingController();
    final nCtrl = TextEditingController();
    final iCtrl = TextEditingController();
    final tCtrl = TextEditingController();
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Tambah Sub Kegiatan'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: kCtrl, decoration: const InputDecoration(labelText: 'Kode')),
            const SizedBox(height: 8),
            TextField(controller: nCtrl, decoration: const InputDecoration(labelText: 'Nama Sub Kegiatan')),
            const SizedBox(height: 8),
            TextField(controller: iCtrl, decoration: const InputDecoration(labelText: 'Indikator')),
            const SizedBox(height: 8),
            TextField(controller: tCtrl, decoration: const InputDecoration(labelText: 'Target')),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Batal')),
          FilledButton(
            onPressed: () {
              if (nCtrl.text.trim().isEmpty) return;
              prov.addOpdSubKegiatan(kegId, kCtrl.text.trim(), nCtrl.text.trim(), iCtrl.text.trim(), tCtrl.text.trim());
              Navigator.pop(context);
            },
            child: const Text('Simpan'),
          ),
        ],
      ),
    );
  }

  void _addProses(
      BuildContext context, NormalizedMrProvider prov, String subId) {
    final ctrl = TextEditingController();
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Tambah Proses Bisnis / Aktivitas'),
        content: TextField(
          controller: ctrl,
          maxLines: 2,
          decoration: const InputDecoration(labelText: 'Uraian Aktivitas'),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Batal')),
          FilledButton(
            onPressed: () {
              if (ctrl.text.trim().isEmpty) return;
              prov.addProsesBisnis(subId, ctrl.text.trim());
              Navigator.pop(context);
            },
            child: const Text('Simpan'),
          ),
        ],
      ),
    );
  }
}

class _SasaranIndikatorMasalahTab extends StatelessWidget {
  final NormalizedMrProvider prov;
  final String periodeId;
  const _SasaranIndikatorMasalahTab(
      {required this.prov, required this.periodeId});

  @override
  Widget build(BuildContext context) {
    final canEdit = prov.canEditOpdData;
    final tujuanList = prov.tujuanForPeriode(periodeId);

    return Scaffold(
      backgroundColor: Colors.transparent,
      floatingActionButton: canEdit
          ? FloatingActionButton.extended(
              onPressed: () => _addTujuan(context, prov),
              icon: const Icon(Icons.add),
              label: const Text('+ Tujuan OPD'),
            )
          : null,
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 84),
        children: [
          for (final t in tujuanList) ...[
            Card(
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            'Tujuan ${t.nomor}: ${t.uraianTujuan}',
                            style: const TextStyle(
                                fontWeight: FontWeight.w800,
                                fontSize: 14,
                                color: Color(0xFF0F3D6E)),
                          ),
                        ),
                        if (canEdit)
                          TextButton.icon(
                            onPressed: () => _addSasaran(context, prov, t.id),
                            icon: const Icon(Icons.add, size: 16),
                            label: const Text('+ Sasaran'),
                          ),
                      ],
                    ),
                    const Divider(),
                    for (final s in prov.sasaranForTujuan(t.id)) ...[
                      Padding(
                        padding: const EdgeInsets.only(left: 10, top: 6),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    'Sasaran ${s.nomor}: ${s.uraianSasaran}',
                                    style: const TextStyle(
                                        fontWeight: FontWeight.w700,
                                        fontSize: 13),
                                  ),
                                ),
                                if (canEdit)
                                  TextButton.icon(
                                    onPressed: () =>
                                        _addIku(context, prov, s.id),
                                    icon: const Icon(Icons.add, size: 15),
                                    label: const Text('+ Indikator Kinerja'),
                                  ),
                              ],
                            ),
                            for (final iku in prov.db.opdIkuList
                                .where((i) => i.opdSasaranId == s.id))
                              Container(
                                margin: const EdgeInsets.only(
                                    left: 12, top: 6, bottom: 6),
                                padding: const EdgeInsets.all(10),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFF8FAFC),
                                  borderRadius: BorderRadius.circular(8),
                                  border: Border.all(color: Colors.grey.shade200),
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Expanded(
                                          child: Text(
                                            'Indikator ${iku.nomor}: ${iku.uraianIku} (Target: ${iku.target})',
                                            style: const TextStyle(
                                                fontSize: 12,
                                                fontWeight: FontWeight.w600),
                                          ),
                                        ),
                                        if (canEdit)
                                          TextButton.icon(
                                            onPressed: () => _addPermasalahan(
                                                context, prov, iku.id),
                                            icon: const Icon(Icons.add, size: 14),
                                            label: const Text('+ Permasalahan',
                                                style: TextStyle(fontSize: 11)),
                                          ),
                                      ],
                                    ),
                                    for (final m
                                        in prov.permasalahanForIku(iku.id))
                                      Padding(
                                        padding: const EdgeInsets.only(
                                            left: 12, top: 4),
                                        child: Row(
                                          children: [
                                            const Icon(Icons.report_problem_outlined,
                                                size: 14, color: Colors.orange),
                                            const SizedBox(width: 6),
                                            Expanded(
                                              child: Text(m.uraianPermasalahan,
                                                  style: const TextStyle(
                                                      fontSize: 12)),
                                            ),
                                            if (canEdit)
                                              IconButton(
                                                icon: const Icon(
                                                    Icons.close,
                                                    size: 15,
                                                    color: Colors.red),
                                                onPressed: () => prov
                                                    .deletePermasalahan(m.id),
                                              ),
                                          ],
                                        ),
                                      ),
                                  ],
                                ),
                              ),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
            const SizedBox(height: 10),
          ],
        ],
      ),
    );
  }

  void _addTujuan(BuildContext context, NormalizedMrProvider prov) {
    final noCtrl = TextEditingController(text: '1');
    final uCtrl = TextEditingController();
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Tambah Tujuan Strategis OPD'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: noCtrl, decoration: const InputDecoration(labelText: 'Nomor')),
            const SizedBox(height: 10),
            TextField(controller: uCtrl, maxLines: 2, decoration: const InputDecoration(labelText: 'Uraian Tujuan')),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Batal')),
          FilledButton(
            onPressed: () {
              if (uCtrl.text.trim().isEmpty) return;
              prov.addOpdTujuan(noCtrl.text.trim(), uCtrl.text.trim());
              Navigator.pop(context);
            },
            child: const Text('Simpan'),
          ),
        ],
      ),
    );
  }

  void _addSasaran(
      BuildContext context, NormalizedMrProvider prov, String tujuanId) {
    final noCtrl = TextEditingController(text: '1.1');
    final uCtrl = TextEditingController();
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Tambah Sasaran'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: noCtrl, decoration: const InputDecoration(labelText: 'Nomor')),
            const SizedBox(height: 10),
            TextField(controller: uCtrl, maxLines: 2, decoration: const InputDecoration(labelText: 'Uraian Sasaran')),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Batal')),
          FilledButton(
            onPressed: () {
              if (uCtrl.text.trim().isEmpty) return;
              prov.addOpdSasaran(tujuanId, noCtrl.text.trim(), uCtrl.text.trim());
              Navigator.pop(context);
            },
            child: const Text('Simpan'),
          ),
        ],
      ),
    );
  }

  void _addIku(
      BuildContext context, NormalizedMrProvider prov, String sasaranId) {
    final noCtrl = TextEditingController(text: '1.1.1');
    final uCtrl = TextEditingController();
    final tCtrl = TextEditingController();
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Tambah Indikator Kinerja'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: noCtrl, decoration: const InputDecoration(labelText: 'Nomor Indikator')),
            const SizedBox(height: 10),
            TextField(controller: uCtrl, maxLines: 2, decoration: const InputDecoration(labelText: 'Uraian Indikator Kinerja')),
            const SizedBox(height: 10),
            TextField(controller: tCtrl, decoration: const InputDecoration(labelText: 'Target')),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Batal')),
          FilledButton(
            onPressed: () {
              if (uCtrl.text.trim().isEmpty) return;
              prov.addOpdIku(sasaranId, noCtrl.text.trim(), uCtrl.text.trim(), tCtrl.text.trim());
              Navigator.pop(context);
            },
            child: const Text('Simpan'),
          ),
        ],
      ),
    );
  }

  void _addPermasalahan(
      BuildContext context, NormalizedMrProvider prov, String ikuId) {
    final ctrl = TextEditingController();
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Tambah Data Permasalahan'),
        content: TextField(
          controller: ctrl,
          maxLines: 3,
          decoration: const InputDecoration(
              labelText: 'Uraian Permasalahan pada Indikator Kinerja'),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Batal')),
          FilledButton(
            onPressed: () {
              if (ctrl.text.trim().isEmpty) return;
              prov.addPermasalahan(ikuId, ctrl.text.trim());
              Navigator.pop(context);
            },
            child: const Text('Simpan'),
          ),
        ],
      ),
    );
  }
}

class _Form2aView extends StatelessWidget {
  final NormalizedMrProvider prov;
  const _Form2aView({required this.prov});

  @override
  Widget build(BuildContext context) {
    final opd = prov.activeOpd;
    final mapped = prov.rpjmdSasaranForOpd(opd.id);

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          color: const Color(0xFFECFDF5),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                const Icon(Icons.auto_awesome, color: Color(0xFF047857)),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Form 2.a terisi OTOMATIS dari Master RPJMD 2025–2029 Pemda Lombok Tengah untuk ${opd.namaOpd}.',
                    style: const TextStyle(fontSize: 12),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Sasaran RPJMD yang Diampu ${opd.namaOpd}',
                    style: const TextStyle(
                        fontWeight: FontWeight.w700, fontSize: 15)),
                const SizedBox(height: 8),
                if (mapped.isEmpty)
                  const Text('Belum ada pemetaan RPJMD untuk OPD ini.')
                else
                  ...mapped.map((sas) {
                    final tuj = prov.rpjmdTujuanById(sas.rpjmdTujuanId);
                    return ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: CircleAvatar(child: Text(sas.kode)),
                      title: Text(sas.uraianSasaran,
                          style: const TextStyle(fontWeight: FontWeight.w700)),
                      subtitle: Text(
                          'Tujuan RPJMD: ${tuj?.uraianTujuan ?? "-"}\nIKU: ${sas.ikuRpjmd} (Target: ${sas.targetIku})'),
                    );
                  }),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
