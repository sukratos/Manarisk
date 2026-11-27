import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';
import '../../data/normalized/normalized_models.dart';
import '../../state/normalized_mr_provider.dart';
import '../widgets/common_widgets.dart';

/// Modul 2: Register Risiko Terpusat (5 Tipe: Form 3.a RSP, Form 3.b RSO, Form 3.c ROO, Fraud, Kemitraan)
/// Perekaman ternormalisasi: OPD memilih dari Pohon Kinerja & Unit Kerja (tanpa mengetik ulang!).
class NormRisikoScreen extends StatelessWidget {
  const NormRisikoScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const DefaultTabController(
      length: 5,
      child: Column(
        children: [
          Material(
            color: Colors.white,
            child: TabBar(
              isScrollable: true,
              tabs: [
                Tab(text: 'Form 3.a • Strategis Pemda'),
                Tab(text: 'Form 3.b • Strategis OPD'),
                Tab(text: 'Form 3.c • Operasional OPD'),
                Tab(text: 'Risiko Fraud'),
                Tab(text: 'Risiko Kemitraan'),
              ],
            ),
          ),
          Expanded(
            child: TabBarView(
              children: [
                _RisikoListTab(tipe: TipeRisiko.rsp),
                _RisikoListTab(tipe: TipeRisiko.rso),
                _RisikoListTab(tipe: TipeRisiko.roo),
                _RisikoListTab(tipe: TipeRisiko.fraud),
                _RisikoListTab(tipe: TipeRisiko.kemitraan),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _RisikoListTab extends StatelessWidget {
  final TipeRisiko tipe;
  const _RisikoListTab({required this.tipe});

  @override
  Widget build(BuildContext context) {
    final prov = context.watch<NormalizedMrProvider>();
    final per = prov.activePeriodeMr;
    final items = prov.risikoForPeriode(per.id, tipe: tipe);
    final canEdit = prov.canEditOpdData;

    return Scaffold(
      backgroundColor: Colors.transparent,
      floatingActionButton: canEdit
          ? FloatingActionButton.extended(
              onPressed: () => _showDialog(context, prov, tipe, null),
              icon: const Icon(Icons.add),
              label: Text('Tambah ${tipe.prefix}'),
            )
          : null,
      body: items.isEmpty
          ? EmptyStateCard(
              icon: Icons.warning_amber_outlined,
              title: 'Belum ada ${tipe.label}',
              subtitle:
                  'Tambahkan risiko baru dengan mengaitkannya langsung ke Pohon Kinerja & Unit Kerja.',
            )
          : ListView.separated(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 84),
              itemCount: items.length,
              separatorBuilder: (_, __) => const SizedBox(height: 10),
              itemBuilder: (context, i) {
                final r = items[i];
                String konteks = r.tahapanProses;
                if (tipe == TipeRisiko.rsp) {
                  konteks = prov.describeRpjmdSasaran(r.rpjmdSasaranId);
                } else if (tipe == TipeRisiko.rso) {
                  konteks = prov.describeIku(r.opdIkuId);
                } else if (tipe == TipeRisiko.roo) {
                  konteks = prov.describeProsesBisnis(r.prosesBisnisId);
                }

                return Card(
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            StatusChip(
                              label: r.kodeRisiko,
                              color: const Color(0xFF0F3D6E),
                            ),
                            const SizedBox(width: 8),
                            RiskScoreBadge(score: r.skorRisiko),
                            if (r.kelompokFraud.isNotEmpty) ...[
                              const SizedBox(width: 8),
                              StatusChip(
                                  label: r.kelompokFraud, color: Colors.purple),
                            ],
                            const Spacer(),
                            if (canEdit) ...[
                              IconButton(
                                icon: const Icon(Icons.edit_outlined, size: 20),
                                onPressed: () =>
                                    _showDialog(context, prov, tipe, r),
                              ),
                              IconButton(
                                icon: const Icon(Icons.delete_outline,
                                    size: 20, color: Colors.red),
                                onPressed: () => prov.deleteRisiko(r.id),
                              ),
                            ],
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(
                          r.pernyataanRisiko,
                          style: const TextStyle(
                              fontWeight: FontWeight.w700, fontSize: 14),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Relasi Konteks: $konteks\n'
                          '${r.skenarioFraud.isNotEmpty ? "Skenario Fraud: ${r.skenarioFraud}\n" : ""}'
                          'Pemilik: ${prov.unitName(r.pemilikUnitId)} • Sumber: ${r.sumberPenyebab} (${r.controllable})\n'
                          'Sebab: ${r.uraianSebab}\n'
                          'Dampak: ${r.uraianDampak} (Pihak Terkena: ${r.pihakTerkena})\n'
                          'Pengendalian Existing: ${r.pengendalianExisting} [${r.efektivitasExisting}]',
                          style: TextStyle(
                              fontSize: 12, color: Colors.grey.shade700),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }

  void _showDialog(
    BuildContext context,
    NormalizedMrProvider prov,
    TipeRisiko tipe,
    RisikoRecord? existing,
  ) {
    final per = prov.activePeriodeMr;
    final units = prov.unitsForOpd(prov.activeOpd.id);
    final rpjmdList = prov.rpjmdSasaranForOpd(prov.activeOpd.id);
    final ikuList = prov.allIkuForPeriode(per.id);
    final prosesList = prov.allProsesForPeriode(per.id);

    final kodeCtrl = TextEditingController(
        text: existing?.kodeRisiko ?? prov.nextKodeRisiko(per.id, tipe));
    final pernyataanCtrl =
        TextEditingController(text: existing?.pernyataanRisiko ?? '');
    final tahapanCtrl =
        TextEditingController(text: existing?.tahapanProses ?? '');
    final skenarioCtrl =
        TextEditingController(text: existing?.skenarioFraud ?? '');
    final kelompokCtrl =
        TextEditingController(text: existing?.kelompokFraud ?? 'Gratifikasi/Suap');
    final sebabCtrl = TextEditingController(text: existing?.uraianSebab ?? '');
    final dampakCtrl =
        TextEditingController(text: existing?.uraianDampak ?? '');
    final pihakCtrl =
        TextEditingController(text: existing?.pihakTerkena ?? '');
    final existingCtrl =
        TextEditingController(text: existing?.pengendalianExisting ?? '');

    String? rpjmdId = existing?.rpjmdSasaranId ??
        (rpjmdList.isNotEmpty ? rpjmdList.first.id : null);
    String? ikuId =
        existing?.opdIkuId ?? (ikuList.isNotEmpty ? ikuList.first.id : null);
    String? prosesId = existing?.prosesBisnisId ??
        (prosesList.isNotEmpty ? prosesList.first.id : null);
    String? unitId =
        existing?.pemilikUnitId ?? (units.isNotEmpty ? units.first.id : null);
    String sumber = existing?.sumberPenyebab ?? 'Internal';
    String cuc = existing?.controllable ?? 'C';
    String efektif = existing?.efektivitasExisting ?? 'Belum';
    int kVal = existing?.skalaKemungkinan ?? 3;
    int dVal = existing?.skalaDampak ?? 3;

    showDialog(
      context: context,
      builder: (_) => StatefulBuilder(
        builder: (ctx, setState) => AlertDialog(
          title: Text(existing == null
              ? 'Rekam ${tipe.label}'
              : 'Edit ${existing.kodeRisiko}'),
          content: SizedBox(
            width: 580,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    children: [
                      SizedBox(
                        width: 110,
                        child: TextField(
                          controller: kodeCtrl,
                          decoration: const InputDecoration(labelText: 'Kode'),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: DropdownButtonFormField<String?>(
                          initialValue: units.any((u) => u.id == unitId)
                              ? unitId
                              : null,
                          isExpanded: true,
                          decoration: const InputDecoration(
                              labelText: 'Pemilik Risiko (Master Unit)'),
                          items: units
                              .map((u) => DropdownMenuItem<String?>(
                                  value: u.id, child: Text(u.namaUnit)))
                              .toList(),
                          onChanged: (v) => setState(() => unitId = v),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  // Relasi Pohon Kinerja Otomatis sesuai Tipe Risiko!
                  if (tipe == TipeRisiko.rsp && rpjmdList.isNotEmpty)
                    DropdownButtonFormField<String?>(
                      initialValue:
                          rpjmdList.any((e) => e.id == rpjmdId) ? rpjmdId : null,
                      isExpanded: true,
                      decoration: const InputDecoration(
                          labelText: 'Pilih Sasaran RPJMD (Master Pemda)'),
                      items: rpjmdList
                          .map((s) => DropdownMenuItem<String?>(
                                value: s.id,
                                child: Text('${s.kode} ${s.uraianSasaran}',
                                    overflow: TextOverflow.ellipsis),
                              ))
                          .toList(),
                      onChanged: (v) => setState(() => rpjmdId = v),
                    ),
                  if (tipe == TipeRisiko.rso && ikuList.isNotEmpty)
                    DropdownButtonFormField<String?>(
                      initialValue:
                          ikuList.any((e) => e.id == ikuId) ? ikuId : null,
                      isExpanded: true,
                      decoration: const InputDecoration(
                          labelText: 'Pilih IKU Strategis OPD (Form 2.b)'),
                      items: ikuList
                          .map((i) => DropdownMenuItem<String?>(
                                value: i.id,
                                child: Text('${i.nomor} ${i.uraianIku}',
                                    overflow: TextOverflow.ellipsis),
                              ))
                          .toList(),
                      onChanged: (v) => setState(() => ikuId = v),
                    ),
                  if (tipe == TipeRisiko.roo && prosesList.isNotEmpty)
                    DropdownButtonFormField<String?>(
                      initialValue: prosesList.any((e) => e.id == prosesId)
                          ? prosesId
                          : null,
                      isExpanded: true,
                      decoration: const InputDecoration(
                          labelText: 'Pilih Proses Bisnis / Sub Kegiatan (Form 2.c)'),
                      items: prosesList
                          .map((p) => DropdownMenuItem<String?>(
                                value: p.id,
                                child: Text(prov.describeProsesBisnis(p.id),
                                    overflow: TextOverflow.ellipsis),
                              ))
                          .toList(),
                      onChanged: (v) => setState(() => prosesId = v),
                    ),
                  if (tipe == TipeRisiko.fraud || tipe == TipeRisiko.kemitraan) ...[
                    TextField(
                      controller: tahapanCtrl,
                      decoration:
                          const InputDecoration(labelText: 'Tahapan Proses'),
                    ),
                  ],
                  if (tipe == TipeRisiko.fraud) ...[
                    const SizedBox(height: 10),
                    TextField(
                      controller: kelompokCtrl,
                      decoration: const InputDecoration(
                          labelText: 'Kelompok Kecurangan (Suap/Pemerasan/Penggelapan)'),
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: skenarioCtrl,
                      maxLines: 2,
                      decoration:
                          const InputDecoration(labelText: 'Skenario Fraud'),
                    ),
                  ],
                  const SizedBox(height: 10),
                  TextField(
                    controller: pernyataanCtrl,
                    maxLines: 2,
                    decoration:
                        const InputDecoration(labelText: 'Pernyataan / Nama Risiko *'),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: sebabCtrl,
                    maxLines: 2,
                    decoration:
                        const InputDecoration(labelText: 'Uraian Sebab'),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: DropdownButtonFormField<String>(
                          initialValue: sumber,
                          decoration: const InputDecoration(labelText: 'Sumber'),
                          items: const [
                            DropdownMenuItem(value: 'Internal', child: Text('Internal')),
                            DropdownMenuItem(value: 'Eksternal', child: Text('Eksternal')),
                            DropdownMenuItem(value: 'Internal & Eksternal', child: Text('Internal & Eksternal')),
                          ],
                          onChanged: (v) => setState(() => sumber = v ?? 'Internal'),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: DropdownButtonFormField<String>(
                          initialValue: cuc,
                          decoration: const InputDecoration(labelText: 'C / UC'),
                          items: const [
                            DropdownMenuItem(value: 'C', child: Text('C (Controllable)')),
                            DropdownMenuItem(value: 'UC', child: Text('UC (Uncontrollable)')),
                          ],
                          onChanged: (v) => setState(() => cuc = v ?? 'C'),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: dampakCtrl,
                    maxLines: 2,
                    decoration:
                        const InputDecoration(labelText: 'Uraian Dampak'),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: pihakCtrl,
                    decoration: const InputDecoration(labelText: 'Pihak Terkena'),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: existingCtrl,
                    maxLines: 2,
                    decoration: const InputDecoration(
                        labelText: 'Pengendalian Terpasang / Existing'),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: DropdownButtonFormField<String>(
                          initialValue: efektif,
                          decoration:
                              const InputDecoration(labelText: 'Efektivitas'),
                          items: const [
                            DropdownMenuItem(value: 'Memadai', child: Text('Memadai')),
                            DropdownMenuItem(value: 'Kurang Memadai', child: Text('Kurang Memadai')),
                            DropdownMenuItem(value: 'Belum', child: Text('Belum')),
                          ],
                          onChanged: (v) => setState(() => efektif = v ?? 'Belum'),
                        ),
                      ),
                      const SizedBox(width: 8),
                      SizedBox(
                        width: 90,
                        child: DropdownButtonFormField<int>(
                          initialValue: kVal,
                          decoration: const InputDecoration(labelText: 'K (1-5)'),
                          items: [1, 2, 3, 4, 5]
                              .map((v) => DropdownMenuItem(value: v, child: Text('$v')))
                              .toList(),
                          onChanged: (v) => setState(() => kVal = v ?? 3),
                        ),
                      ),
                      const SizedBox(width: 8),
                      SizedBox(
                        width: 90,
                        child: DropdownButtonFormField<int>(
                          initialValue: dVal,
                          decoration: const InputDecoration(labelText: 'D (1-5)'),
                          items: [1, 2, 3, 4, 5]
                              .map((v) => DropdownMenuItem(value: v, child: Text('$v')))
                              .toList(),
                          onChanged: (v) => setState(() => dVal = v ?? 3),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('Batal')),
            FilledButton(
              onPressed: () {
                if (pernyataanCtrl.text.trim().isEmpty) return;
                prov.upsertRisiko(RisikoRecord(
                  id: existing?.id ?? const Uuid().v4(),
                  periodeMrId: per.id,
                  tipeRisiko: tipe,
                  kodeRisiko: kodeCtrl.text.trim(),
                  rpjmdSasaranId: tipe == TipeRisiko.rsp ? rpjmdId : null,
                  opdIkuId: tipe == TipeRisiko.rso ? ikuId : null,
                  prosesBisnisId: tipe == TipeRisiko.roo ? prosesId : null,
                  tahapanProses: tahapanCtrl.text.trim(),
                  skenarioFraud: skenarioCtrl.text.trim(),
                  kelompokFraud: tipe == TipeRisiko.fraud ? kelompokCtrl.text.trim() : '',
                  pernyataanRisiko: pernyataanCtrl.text.trim(),
                  pemilikUnitId: unitId,
                  uraianSebab: sebabCtrl.text.trim(),
                  sumberPenyebab: sumber,
                  controllable: cuc,
                  uraianDampak: dampakCtrl.text.trim(),
                  pihakTerkena: pihakCtrl.text.trim(),
                  pengendalianExisting: existingCtrl.text.trim(),
                  efektivitasExisting: efektif,
                  skalaKemungkinan: kVal,
                  skalaDampak: dVal,
                  opsiPerlakuan: existing?.opsiPerlakuan ?? 'Mitigasi',
                ));
                Navigator.pop(ctx);
              },
              child: const Text('Simpan'),
            ),
          ],
        ),
      ),
    );
  }
}
