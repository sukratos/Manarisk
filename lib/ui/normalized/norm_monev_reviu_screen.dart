import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';
import '../../data/normalized/normalized_models.dart';
import '../../state/normalized_mr_provider.dart';
import '../widgets/common_widgets.dart';

/// Modul 4 & 5: Infokom (Form 8), Monitoring PI (Form 9), Kejadian Risiko (Form 10), & Reviu Inspektorat (14 Pos)
class NormMonevReviuScreen extends StatelessWidget {
  const NormMonevReviuScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const DefaultTabController(
      length: 4,
      child: Column(
        children: [
          Material(
            color: Colors.white,
            child: TabBar(
              isScrollable: true,
              tabs: [
                Tab(text: 'Form 8 • Infokom (dari RTP)'),
                Tab(text: 'Form 9 • Monitoring PI (dari RTP)'),
                Tab(text: 'Form 10 • Kejadian Risiko'),
                Tab(text: 'Reviu Inspektorat (14 Pos)'),
              ],
            ),
          ),
          Expanded(
            child: TabBarView(
              children: [
                _InfokomTab(),
                _MonitoringTab(),
                _KejadianTab(),
                _ReviuInspektoratTab(),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _InfokomTab extends StatelessWidget {
  const _InfokomTab();

  @override
  Widget build(BuildContext context) {
    final prov = context.watch<NormalizedMrProvider>();
    final per = prov.activePeriodeMr;
    final items = prov.infokomForPeriode(per.id);
    final rtps = prov.priorityRtpsForPeriode(per.id);
    final canEdit = prov.canEditOpdData;

    return Scaffold(
      backgroundColor: Colors.transparent,
      floatingActionButton: (canEdit && rtps.isNotEmpty)
          ? FloatingActionButton.extended(
              onPressed: () => _showDialog(context, prov, rtps, null),
              icon: const Icon(Icons.add),
              label: const Text('Tambah Infokom'),
            )
          : null,
      body: items.isEmpty
          ? const EmptyStateCard(
              icon: Icons.campaign_outlined,
              title: 'Belum ada data Infokom (Form 8)',
              subtitle:
                  'Pilih RTP dari risiko prioritas untuk mencatat pengkomunikasiannya (tanpa ketik ulang).',
            )
          : ListView.separated(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 84),
              itemCount: items.length,
              separatorBuilder: (_, __) => const SizedBox(height: 10),
              itemBuilder: (_, i) {
                final item = items[i];
                final rtp = prov.rtpById(item.rtpId);
                final r = rtp != null ? prov.risikoById(rtp.risikoId) : null;
                return Card(
                  child: ListTile(
                    title: Text(
                      '${r?.kodeRisiko ?? "-"} • ${rtp?.rencanaTindak ?? "-"}',
                      style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
                    ),
                    subtitle: Text(
                      'Media: ${item.mediaSarana}\nPenyedia: ${item.penyediaInformasi} → Penerima: ${item.penerimaInformasi}\nRencana: ${item.rencanaWaktu} • Realisasi: ${item.realisasiWaktu}',
                      style: const TextStyle(fontSize: 12),
                    ),
                    trailing: canEdit
                        ? IconButton(
                            icon: const Icon(Icons.delete_outline, color: Colors.red),
                            onPressed: () => prov.deleteInfokom(item.id),
                          )
                        : null,
                  ),
                );
              },
            ),
    );
  }

  void _showDialog(BuildContext context, NormalizedMrProvider prov,
      List<RtpRecord> rtps, RtpInfokomRecord? existing) {
    String selectedRtpId = existing?.rtpId ?? rtps.first.id;
    final mediaCtrl = TextEditingController(text: existing?.mediaSarana ?? 'Surat, Rapat / Pertemuan');
    final penyediaCtrl = TextEditingController(text: existing?.penyediaInformasi ?? prov.activeOpd.namaOpd);
    final penerimaCtrl = TextEditingController(text: existing?.penerimaInformasi ?? '');
    final rencanaCtrl = TextEditingController(text: existing?.rencanaWaktu ?? prov.activeTahun.periodeLabel);
    final realCtrl = TextEditingController(text: existing?.realisasiWaktu ?? '');

    showDialog(
      context: context,
      builder: (_) => StatefulBuilder(
        builder: (ctx, setState) => AlertDialog(
          title: const Text('Tambah Infokom (Form 8 — Relasi RTP)'),
          content: SizedBox(
            width: 500,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                DropdownButtonFormField<String>(
                  initialValue: selectedRtpId,
                  isExpanded: true,
                  decoration: const InputDecoration(
                      labelText: 'Pilih RTP Risiko Prioritas *'),
                  items: rtps.map((rtp) {
                    final r = prov.risikoById(rtp.risikoId);
                    return DropdownMenuItem(
                      value: rtp.id,
                      child: Text('${r?.kodeRisiko ?? ""} — ${rtp.rencanaTindak}',
                          overflow: TextOverflow.ellipsis),
                    );
                  }).toList(),
                  onChanged: (v) => setState(() => selectedRtpId = v ?? selectedRtpId),
                ),
                const SizedBox(height: 10),
                TextField(controller: mediaCtrl, decoration: const InputDecoration(labelText: 'Media / Sarana')),
                const SizedBox(height: 10),
                TextField(controller: penyediaCtrl, decoration: const InputDecoration(labelText: 'Penyedia Informasi')),
                const SizedBox(height: 10),
                TextField(controller: penerimaCtrl, decoration: const InputDecoration(labelText: 'Penerima Informasi')),
                const SizedBox(height: 10),
                TextField(controller: rencanaCtrl, decoration: const InputDecoration(labelText: 'Rencana Waktu')),
                const SizedBox(height: 10),
                TextField(controller: realCtrl, decoration: const InputDecoration(labelText: 'Realisasi Waktu')),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Batal')),
            FilledButton(
              onPressed: () {
                prov.upsertInfokom(RtpInfokomRecord(
                  id: existing?.id ?? const Uuid().v4(),
                  rtpId: selectedRtpId,
                  mediaSarana: mediaCtrl.text.trim(),
                  penyediaInformasi: penyediaCtrl.text.trim(),
                  penerimaInformasi: penerimaCtrl.text.trim(),
                  rencanaWaktu: rencanaCtrl.text.trim(),
                  realisasiWaktu: realCtrl.text.trim(),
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

class _MonitoringTab extends StatelessWidget {
  const _MonitoringTab();

  @override
  Widget build(BuildContext context) {
    final prov = context.watch<NormalizedMrProvider>();
    final per = prov.activePeriodeMr;
    final items = prov.monitoringForPeriode(per.id);
    final rtps = prov.priorityRtpsForPeriode(per.id);
    final canEdit = prov.canEditOpdData;

    return Scaffold(
      backgroundColor: Colors.transparent,
      floatingActionButton: (canEdit && rtps.isNotEmpty)
          ? FloatingActionButton.extended(
              onPressed: () => _showDialog(context, prov, rtps, null),
              icon: const Icon(Icons.add),
              label: const Text('Tambah Monitoring'),
            )
          : null,
      body: items.isEmpty
          ? const EmptyStateCard(
              icon: Icons.visibility_outlined,
              title: 'Belum ada Rencana Monitoring PI (Form 9)',
              subtitle: 'Pilih RTP prioritas untuk menyusun rancangan pemantauan.',
            )
          : ListView.separated(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 84),
              itemCount: items.length,
              separatorBuilder: (_, __) => const SizedBox(height: 10),
              itemBuilder: (_, i) {
                final item = items[i];
                final rtp = prov.rtpById(item.rtpId);
                final r = rtp != null ? prov.risikoById(rtp.risikoId) : null;
                return Card(
                  child: ListTile(
                    title: Text(
                      '${r?.kodeRisiko ?? "-"} • ${rtp?.rencanaTindak ?? "-"}',
                      style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
                    ),
                    subtitle: Text(
                      'Metode: ${item.metodePemantauan}\nPJ: ${item.pjPemantauan}\nRencana: ${item.rencanaWaktu} • Realisasi: ${item.realisasiWaktu}',
                      style: const TextStyle(fontSize: 12),
                    ),
                    trailing: canEdit
                        ? IconButton(
                            icon: const Icon(Icons.delete_outline, color: Colors.red),
                            onPressed: () => prov.deleteMonitoring(item.id),
                          )
                        : null,
                  ),
                );
              },
            ),
    );
  }

  void _showDialog(BuildContext context, NormalizedMrProvider prov,
      List<RtpRecord> rtps, RtpMonitoringRecord? existing) {
    String selectedRtpId = existing?.rtpId ?? rtps.first.id;
    final metodeCtrl = TextEditingController(text: existing?.metodePemantauan ?? '');
    final pjCtrl = TextEditingController(text: existing?.pjPemantauan ?? '');
    final rencanaCtrl = TextEditingController(text: existing?.rencanaWaktu ?? prov.activeTahun.periodeLabel);
    final realCtrl = TextEditingController(text: existing?.realisasiWaktu ?? '');

    showDialog(
      context: context,
      builder: (_) => StatefulBuilder(
        builder: (ctx, setState) => AlertDialog(
          title: const Text('Tambah Monitoring PI (Form 9 — Relasi RTP)'),
          content: SizedBox(
            width: 500,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                DropdownButtonFormField<String>(
                  initialValue: selectedRtpId,
                  isExpanded: true,
                  decoration: const InputDecoration(labelText: 'Pilih RTP Risiko Prioritas *'),
                  items: rtps.map((rtp) {
                    final r = prov.risikoById(rtp.risikoId);
                    return DropdownMenuItem(
                      value: rtp.id,
                      child: Text('${r?.kodeRisiko ?? ""} — ${rtp.rencanaTindak}',
                          overflow: TextOverflow.ellipsis),
                    );
                  }).toList(),
                  onChanged: (v) => setState(() => selectedRtpId = v ?? selectedRtpId),
                ),
                const SizedBox(height: 10),
                TextField(controller: metodeCtrl, decoration: const InputDecoration(labelText: 'Bentuk / Metode Pemantauan')),
                const SizedBox(height: 10),
                TextField(controller: pjCtrl, decoration: const InputDecoration(labelText: 'Penanggung Jawab')),
                const SizedBox(height: 10),
                TextField(controller: rencanaCtrl, decoration: const InputDecoration(labelText: 'Rencana Waktu')),
                const SizedBox(height: 10),
                TextField(controller: realCtrl, decoration: const InputDecoration(labelText: 'Realisasi Waktu')),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Batal')),
            FilledButton(
              onPressed: () {
                prov.upsertMonitoring(RtpMonitoringRecord(
                  id: existing?.id ?? const Uuid().v4(),
                  rtpId: selectedRtpId,
                  metodePemantauan: metodeCtrl.text.trim(),
                  pjPemantauan: pjCtrl.text.trim(),
                  rencanaWaktu: rencanaCtrl.text.trim(),
                  realisasiWaktu: realCtrl.text.trim(),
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

class _KejadianTab extends StatelessWidget {
  const _KejadianTab();

  @override
  Widget build(BuildContext context) {
    final prov = context.watch<NormalizedMrProvider>();
    final per = prov.activePeriodeMr;
    final items = prov.kejadianForPeriode(per.id);
    final risks = prov.risikoForPeriode(per.id);
    final canEdit = prov.canEditOpdData;

    return Scaffold(
      backgroundColor: Colors.transparent,
      floatingActionButton: (canEdit && risks.isNotEmpty)
          ? FloatingActionButton.extended(
              onPressed: () => _showDialog(context, prov, risks),
              icon: const Icon(Icons.add),
              label: const Text('Catat Risk Event'),
            )
          : null,
      body: items.isEmpty
          ? const EmptyStateCard(
              icon: Icons.event_note_outlined,
              title: 'Belum ada Kejadian Risiko (Form 10)',
              subtitle: 'Catat kejadian risiko beserta realisasi RTP terkait.',
            )
          : ListView.separated(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 84),
              itemCount: items.length,
              separatorBuilder: (_, __) => const SizedBox(height: 10),
              itemBuilder: (_, i) {
                final k = items[i];
                final r = prov.risikoById(k.risikoId);
                final rtp = k.rtpId != null ? prov.rtpById(k.rtpId!) : null;
                return Card(
                  child: ListTile(
                    title: Text(
                      '${r?.kodeRisiko ?? "-"} (${k.periodeTerjadi}) — ${r?.pernyataanRisiko ?? "-"}',
                      style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
                    ),
                    subtitle: Text(
                      'Sebab: ${k.sebabKejadian}\nDampak: ${k.dampakKejadian}\nRTP: ${rtp?.rencanaTindak ?? "-"}\nRealisasi RTP: ${k.realisasiPelaksanaanRtp}',
                      style: const TextStyle(fontSize: 12),
                    ),
                    trailing: canEdit
                        ? IconButton(
                            icon: const Icon(Icons.delete_outline, color: Colors.red),
                            onPressed: () => prov.deleteKejadian(k.id),
                          )
                        : null,
                  ),
                );
              },
            ),
    );
  }

  void _showDialog(BuildContext context, NormalizedMrProvider prov,
      List<RisikoRecord> risks) {
    String risikoId = risks.first.id;
    final perCtrl = TextEditingController(text: 'Triwulan I 2026');
    final sebabCtrl = TextEditingController();
    final dampakCtrl = TextEditingController();
    final realCtrl = TextEditingController();

    showDialog(
      context: context,
      builder: (_) => StatefulBuilder(
        builder: (ctx, setState) => AlertDialog(
          title: const Text('Catat Kejadian Risiko (Form 10)'),
          content: SizedBox(
            width: 500,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                DropdownButtonFormField<String>(
                  initialValue: risikoId,
                  isExpanded: true,
                  decoration: const InputDecoration(labelText: 'Pilih Risiko *'),
                  items: risks
                      .map((r) => DropdownMenuItem(
                            value: r.id,
                            child: Text('${r.kodeRisiko} — ${r.pernyataanRisiko}',
                                overflow: TextOverflow.ellipsis),
                          ))
                      .toList(),
                  onChanged: (v) => setState(() => risikoId = v ?? risikoId),
                ),
                const SizedBox(height: 10),
                TextField(controller: perCtrl, decoration: const InputDecoration(labelText: 'Tanggal / Periode Terjadi')),
                const SizedBox(height: 10),
                TextField(controller: sebabCtrl, decoration: const InputDecoration(labelText: 'Sebab Kejadian')),
                const SizedBox(height: 10),
                TextField(controller: dampakCtrl, decoration: const InputDecoration(labelText: 'Dampak Kejadian')),
                const SizedBox(height: 10),
                TextField(controller: realCtrl, decoration: const InputDecoration(labelText: 'Realisasi Pelaksanaan RTP')),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Batal')),
            FilledButton(
              onPressed: () {
                final linkedRtp = prov.rtpForRisiko(risikoId).firstOrNull;
                prov.upsertKejadian(KejadianRisikoRecord(
                  id: const Uuid().v4(),
                  risikoId: risikoId,
                  rtpId: linkedRtp?.id,
                  periodeTerjadi: perCtrl.text.trim(),
                  sebabKejadian: sebabCtrl.text.trim(),
                  dampakKejadian: dampakCtrl.text.trim(),
                  rencanaPelaksanaanRtp: linkedRtp?.targetWaktu ?? '',
                  realisasiPelaksanaanRtp: realCtrl.text.trim(),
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

class _ReviuInspektoratTab extends StatelessWidget {
  const _ReviuInspektoratTab();

  @override
  Widget build(BuildContext context) {
    final prov = context.watch<NormalizedMrProvider>();
    final items = prov.reviuForPeriode(prov.activePeriodeMr.id);
    final isReviewer = prov.canWriteInspektoratReview;
    final isOpd = prov.canEditOpdData;

    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: items.length,
      separatorBuilder: (_, __) => const SizedBox(height: 10),
      itemBuilder: (context, i) {
        final rev = items[i];
        return Card(
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(rev.namaFormulir,
                          style: const TextStyle(
                              fontWeight: FontWeight.w700, fontSize: 14)),
                    ),
                    StatusChip.fromConclusion(rev.statusTindakLanjut),
                    const SizedBox(width: 8),
                    OutlinedButton.icon(
                      onPressed: () => _showReviuDialog(
                          context, prov, rev, isReviewer, isOpd),
                      icon: const Icon(Icons.edit_outlined, size: 16),
                      label: Text(isReviewer ? 'Reviu' : 'Tindak Lanjut'),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  'Catatan Inspektorat: ${rev.catatanInspektorat}\n'
                  'Rekomendasi: ${rev.rekomendasiInspektorat}\n'
                  'Tindak Lanjut OPD: ${rev.uraianTindakLanjut}',
                  style: TextStyle(fontSize: 12, color: Colors.grey.shade700),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showReviuDialog(
    BuildContext context,
    NormalizedMrProvider prov,
    ReviuInspektoratRecord rev,
    bool isReviewer,
    bool isOpd,
  ) {
    final catCtrl = TextEditingController(text: rev.catatanInspektorat);
    final rekCtrl = TextEditingController(text: rev.rekomendasiInspektorat);
    final tlCtrl = TextEditingController(text: rev.uraianTindakLanjut);
    String status = rev.statusTindakLanjut;

    showDialog(
      context: context,
      builder: (_) => StatefulBuilder(
        builder: (ctx, setState) => AlertDialog(
          title: Text(rev.namaFormulir),
          content: SizedBox(
            width: 500,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: catCtrl,
                  enabled: isReviewer,
                  maxLines: 2,
                  decoration: const InputDecoration(
                      labelText: 'Catatan Inspektorat (Role Inspektorat)'),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: rekCtrl,
                  enabled: isReviewer,
                  maxLines: 2,
                  decoration: const InputDecoration(
                      labelText: 'Rekomendasi Inspektorat (Role Inspektorat)'),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: tlCtrl,
                  enabled: isOpd,
                  maxLines: 2,
                  decoration: const InputDecoration(
                      labelText: 'Uraian Tindak Lanjut (Role OPD)'),
                ),
                const SizedBox(height: 10),
                DropdownButtonFormField<String>(
                  initialValue: status,
                  decoration:
                      const InputDecoration(labelText: 'Status Tindak Lanjut'),
                  items: const [
                    DropdownMenuItem(value: 'Sesuai', child: Text('Sesuai')),
                    DropdownMenuItem(value: 'Belum', child: Text('Belum')),
                    DropdownMenuItem(value: 'Dalam Proses', child: Text('Dalam Proses')),
                    DropdownMenuItem(
                        value: 'Telah Ditindaklanjuti',
                        child: Text('Telah Ditindaklanjuti')),
                  ],
                  onChanged: (v) => setState(() => status = v ?? status),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Batal')),
            FilledButton(
              onPressed: () {
                rev.catatanInspektorat = catCtrl.text.trim();
                rev.rekomendasiInspektorat = rekCtrl.text.trim();
                rev.uraianTindakLanjut = tlCtrl.text.trim();
                rev.statusTindakLanjut = status;
                prov.updateReviu(rev);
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
