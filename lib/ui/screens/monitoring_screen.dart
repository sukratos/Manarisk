import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';
import '../../data/models/risk_models.dart';
import '../../state/risk_provider.dart';
import '../widgets/common_widgets.dart';

/// Modul Infokom & Pemantauan:
/// Tab 1: Form 8 (Pengkomunikasian Pengendalian yang Dibangun)
/// Tab 2: Form 9 (Rancangan Pemantauan atas Pengendalian Intern)
/// Tab 3: Form 10 (Pencatatan Kejadian Risiko / Risk Event & Realisasi RTP)
class MonitoringScreen extends StatelessWidget {
  const MonitoringScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const DefaultTabController(
      length: 3,
      child: Column(
        children: [
          Material(
            color: Colors.white,
            child: TabBar(
              isScrollable: true,
              tabs: [
                Tab(text: 'Form 8 • Infokom'),
                Tab(text: 'Form 9 • Rencana Monitoring PI'),
                Tab(text: 'Form 10 • Risk Event & RTP'),
              ],
            ),
          ),
          Expanded(
            child: TabBarView(
              children: [
                _Form8Tab(),
                _Form9Tab(),
                _Form10Tab(),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Form8Tab extends StatelessWidget {
  const _Form8Tab();

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<RiskProvider>();
    final items = provider.activeDoc.infokomList;

    return Scaffold(
      backgroundColor: Colors.transparent,
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showDialog(context, provider, null),
        icon: const Icon(Icons.add),
        label: const Text('Tambah Infokom'),
      ),
      body: items.isEmpty
          ? const EmptyStateCard(
              icon: Icons.campaign_outlined,
              title: 'Belum ada data Pengkomunikasian (Form 8)',
              subtitle:
                  'Catat sarana komunikasi, penyedia, penerima, dan waktu pelaksanaan sosialisasi pengendalian.',
            )
          : ListView.separated(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 84),
              itemCount: items.length,
              separatorBuilder: (_, __) => const SizedBox(height: 10),
              itemBuilder: (_, i) {
                final item = items[i];
                return Card(
                  child: ListTile(
                    title: Text(item.kegiatanPengendalian,
                        style: const TextStyle(fontWeight: FontWeight.w700)),
                    subtitle: Text(
                      'Media: ${item.mediaSarana}\nPenyedia: ${item.penyediaInformasi} → Penerima: ${item.penerimaInformasi}\nRencana: ${item.rencanaWaktu} • Realisasi: ${item.realisasiWaktu.isEmpty ? "-" : item.realisasiWaktu}',
                      style: const TextStyle(fontSize: 12),
                    ),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          icon: const Icon(Icons.edit_outlined, size: 20),
                          onPressed: () => _showDialog(context, provider, item),
                        ),
                        IconButton(
                          icon: const Icon(Icons.delete_outline,
                              size: 20, color: Colors.red),
                          onPressed: () => provider.deleteInfokom(item.id),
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
      BuildContext context, RiskProvider provider, InfokomItem? existing) {
    final kegCtrl =
        TextEditingController(text: existing?.kegiatanPengendalian ?? '');
    final mediaCtrl = TextEditingController(text: existing?.mediaSarana ?? '');
    final penyediaCtrl =
        TextEditingController(text: existing?.penyediaInformasi ?? '');
    final penerimaCtrl =
        TextEditingController(text: existing?.penerimaInformasi ?? '');
    final rencanaCtrl =
        TextEditingController(text: existing?.rencanaWaktu ?? '');
    final realCtrl =
        TextEditingController(text: existing?.realisasiWaktu ?? '');
    final ketCtrl = TextEditingController(text: existing?.keterangan ?? '');

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(existing == null ? 'Tambah Infokom (Form 8)' : 'Edit Form 8'),
        content: SizedBox(
          width: 480,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                    controller: kegCtrl,
                    decoration: const InputDecoration(
                        labelText: 'Kegiatan Pengendalian yang Dibutuhkan')),
                const SizedBox(height: 10),
                TextField(
                    controller: mediaCtrl,
                    decoration: const InputDecoration(
                        labelText: 'Media / Sarana Pengkomunikasian')),
                const SizedBox(height: 10),
                TextField(
                    controller: penyediaCtrl,
                    decoration:
                        const InputDecoration(labelText: 'Penyedia Informasi')),
                const SizedBox(height: 10),
                TextField(
                    controller: penerimaCtrl,
                    decoration:
                        const InputDecoration(labelText: 'Penerima Informasi')),
                const SizedBox(height: 10),
                TextField(
                    controller: rencanaCtrl,
                    decoration: const InputDecoration(
                        labelText: 'Rencana Waktu Pelaksanaan')),
                const SizedBox(height: 10),
                TextField(
                    controller: realCtrl,
                    decoration: const InputDecoration(
                        labelText: 'Realisasi Waktu Pelaksanaan')),
                const SizedBox(height: 10),
                TextField(
                    controller: ketCtrl,
                    decoration: const InputDecoration(labelText: 'Keterangan')),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Batal')),
          FilledButton(
            onPressed: () {
              if (kegCtrl.text.trim().isEmpty) return;
              provider.upsertInfokom(
                InfokomItem(
                  id: existing?.id ?? const Uuid().v4(),
                  kegiatanPengendalian: kegCtrl.text.trim(),
                  mediaSarana: mediaCtrl.text.trim(),
                  penyediaInformasi: penyediaCtrl.text.trim(),
                  penerimaInformasi: penerimaCtrl.text.trim(),
                  rencanaWaktu: rencanaCtrl.text.trim(),
                  realisasiWaktu: realCtrl.text.trim(),
                  keterangan: ketCtrl.text.trim(),
                ),
              );
              Navigator.pop(context);
            },
            child: const Text('Simpan'),
          ),
        ],
      ),
    );
  }
}

class _Form9Tab extends StatelessWidget {
  const _Form9Tab();

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<RiskProvider>();
    final items = provider.activeDoc.monitoringPiList;

    return Scaffold(
      backgroundColor: Colors.transparent,
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showDialog(context, provider, null),
        icon: const Icon(Icons.add),
        label: const Text('Tambah Monitoring'),
      ),
      body: items.isEmpty
          ? const EmptyStateCard(
              icon: Icons.visibility_outlined,
              title: 'Belum ada Rencana Monitoring PI (Form 9)',
              subtitle:
                  'Tambahkan rancangan pemantauan berkala atas kegiatan pengendalian intern.',
            )
          : ListView.separated(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 84),
              itemCount: items.length,
              separatorBuilder: (_, __) => const SizedBox(height: 10),
              itemBuilder: (_, i) {
                final item = items[i];
                return Card(
                  child: ListTile(
                    title: Text(item.kegiatanPengendalian,
                        style: const TextStyle(fontWeight: FontWeight.w700)),
                    subtitle: Text(
                      'Metode: ${item.metodePemantauan}\nPJ Pemantauan: ${item.penanggungJawab}\nRencana: ${item.rencanaWaktu} • Realisasi: ${item.realisasiWaktu.isEmpty ? "-" : item.realisasiWaktu}',
                      style: const TextStyle(fontSize: 12),
                    ),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          icon: const Icon(Icons.edit_outlined, size: 20),
                          onPressed: () => _showDialog(context, provider, item),
                        ),
                        IconButton(
                          icon: const Icon(Icons.delete_outline,
                              size: 20, color: Colors.red),
                          onPressed: () => provider.deleteMonitoringPi(item.id),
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
      BuildContext context, RiskProvider provider, MonitoringPiItem? existing) {
    final kegCtrl =
        TextEditingController(text: existing?.kegiatanPengendalian ?? '');
    final metodeCtrl =
        TextEditingController(text: existing?.metodePemantauan ?? '');
    final pjCtrl = TextEditingController(text: existing?.penanggungJawab ?? '');
    final rencanaCtrl =
        TextEditingController(text: existing?.rencanaWaktu ?? '');
    final realCtrl =
        TextEditingController(text: existing?.realisasiWaktu ?? '');
    final ketCtrl = TextEditingController(text: existing?.keterangan ?? '');

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(existing == null
            ? 'Tambah Monitoring PI (Form 9)'
            : 'Edit Form 9'),
        content: SizedBox(
          width: 480,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                    controller: kegCtrl,
                    decoration: const InputDecoration(
                        labelText: 'Kegiatan Pengendalian yang Dibutuhkan')),
                const SizedBox(height: 10),
                TextField(
                    controller: metodeCtrl,
                    decoration: const InputDecoration(
                        labelText: 'Bentuk / Metode Pemantauan')),
                const SizedBox(height: 10),
                TextField(
                    controller: pjCtrl,
                    decoration: const InputDecoration(
                        labelText: 'Penanggung Jawab Pemantauan')),
                const SizedBox(height: 10),
                TextField(
                    controller: rencanaCtrl,
                    decoration: const InputDecoration(
                        labelText: 'Rencana Waktu Pemantauan')),
                const SizedBox(height: 10),
                TextField(
                    controller: realCtrl,
                    decoration: const InputDecoration(
                        labelText: 'Realisasi Waktu Pemantauan')),
                const SizedBox(height: 10),
                TextField(
                    controller: ketCtrl,
                    decoration: const InputDecoration(labelText: 'Keterangan')),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Batal')),
          FilledButton(
            onPressed: () {
              if (kegCtrl.text.trim().isEmpty) return;
              provider.upsertMonitoringPi(
                MonitoringPiItem(
                  id: existing?.id ?? const Uuid().v4(),
                  kegiatanPengendalian: kegCtrl.text.trim(),
                  metodePemantauan: metodeCtrl.text.trim(),
                  penanggungJawab: pjCtrl.text.trim(),
                  rencanaWaktu: rencanaCtrl.text.trim(),
                  realisasiWaktu: realCtrl.text.trim(),
                  keterangan: ketCtrl.text.trim(),
                ),
              );
              Navigator.pop(context);
            },
            child: const Text('Simpan'),
          ),
        ],
      ),
    );
  }
}

class _Form10Tab extends StatelessWidget {
  const _Form10Tab();

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<RiskProvider>();
    final items = provider.activeDoc.riskEventList;

    return Scaffold(
      backgroundColor: Colors.transparent,
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showDialog(context, provider, null),
        icon: const Icon(Icons.add),
        label: const Text('Catat Risk Event'),
      ),
      body: items.isEmpty
          ? const EmptyStateCard(
              icon: Icons.event_note_outlined,
              title: 'Belum ada Kejadian Risiko (Form 10)',
              subtitle:
                  'Catat setiap kejadian risiko (Risk Event) beserta realisasi pelaksanaan RTP-nya.',
            )
          : ListView.separated(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 84),
              itemCount: items.length,
              separatorBuilder: (_, __) => const SizedBox(height: 10),
              itemBuilder: (_, i) {
                final e = items[i];
                return Card(
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            StatusChip(
                              label: '${e.kodeRisiko} • ${e.tanggalTerjadi}',
                              color: const Color(0xFF0F3D6E),
                            ),
                            const Spacer(),
                            IconButton(
                              icon: const Icon(Icons.edit_outlined, size: 20),
                              onPressed: () => _showDialog(context, provider, e),
                            ),
                            IconButton(
                              icon: const Icon(Icons.delete_outline,
                                  size: 20, color: Colors.red),
                              onPressed: () => provider.deleteRiskEvent(e.id),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text(e.pernyataanRisiko,
                            style:
                                const TextStyle(fontWeight: FontWeight.w700)),
                        const SizedBox(height: 4),
                        Text(
                          'Sebab Kejadian: ${e.sebabKejadian}\nDampak: ${e.dampakKejadian}\nRTP: ${e.rtpTerkait}\nRealisasi RTP: ${e.realisasiPelaksanaanRtp}',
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
      BuildContext context, RiskProvider provider, RiskEventItem? existing) {
    final risks = provider.activeDoc.risks;
    String? selectedRiskId = existing?.riskId.isNotEmpty == true
        ? existing!.riskId
        : (risks.isNotEmpty ? risks.first.id : null);

    final kodeCtrl = TextEditingController(
      text: existing?.kodeRisiko ??
          (risks.isNotEmpty ? risks.first.kodeRisiko : ''),
    );
    final riskCtrl = TextEditingController(
      text: existing?.pernyataanRisiko ??
          (risks.isNotEmpty ? risks.first.pernyataanRisiko : ''),
    );
    final tglCtrl = TextEditingController(
      text: existing?.tanggalTerjadi ??
          DateTime.now().toIso8601String().substring(0, 10),
    );
    final sebabCtrl = TextEditingController(text: existing?.sebabKejadian ?? '');
    final dampakCtrl =
        TextEditingController(text: existing?.dampakKejadian ?? '');
    final rtpCtrl = TextEditingController(
      text: existing?.rtpTerkait ??
          (risks.isNotEmpty ? risks.first.rencanaTindakPengendalian : ''),
    );
    final rencanaCtrl =
        TextEditingController(text: existing?.rencanaPelaksanaanRtp ?? '');
    final realCtrl =
        TextEditingController(text: existing?.realisasiPelaksanaanRtp ?? '');
    final ketCtrl = TextEditingController(text: existing?.keteranganRtp ?? '');

    showDialog(
      context: context,
      builder: (_) => StatefulBuilder(
        builder: (ctx, setState) => AlertDialog(
          title: Text(existing == null
              ? 'Catat Kejadian Risiko (Form 10)'
              : 'Edit Kejadian Risiko'),
          content: SizedBox(
            width: 520,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (risks.isNotEmpty) ...[
                    DropdownButtonFormField<String>(
                      initialValue: risks.any((r) => r.id == selectedRiskId)
                          ? selectedRiskId
                          : null,
                      isExpanded: true,
                      decoration: const InputDecoration(
                          labelText: 'Pilih dari Register Risiko'),
                      items: risks
                          .map((r) => DropdownMenuItem(
                                value: r.id,
                                child: Text(
                                  '${r.kodeRisiko} — ${r.pernyataanRisiko}',
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ))
                          .toList(),
                      onChanged: (v) {
                        if (v == null) return;
                        final picked = risks.firstWhere((r) => r.id == v);
                        setState(() {
                          selectedRiskId = v;
                          kodeCtrl.text = picked.kodeRisiko;
                          riskCtrl.text = picked.pernyataanRisiko;
                          rtpCtrl.text = picked.rencanaTindakPengendalian;
                        });
                      },
                    ),
                    const SizedBox(height: 10),
                  ],
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                            controller: kodeCtrl,
                            decoration:
                                const InputDecoration(labelText: 'Kode Risiko')),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: TextField(
                            controller: tglCtrl,
                            decoration: const InputDecoration(
                                labelText: 'Tanggal Terjadi (YYYY-MM-DD)')),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  TextField(
                      controller: riskCtrl,
                      maxLines: 2,
                      decoration:
                          const InputDecoration(labelText: 'Pernyataan Risiko')),
                  const SizedBox(height: 10),
                  TextField(
                      controller: sebabCtrl,
                      maxLines: 2,
                      decoration:
                          const InputDecoration(labelText: 'Sebab Kejadian')),
                  const SizedBox(height: 10),
                  TextField(
                      controller: dampakCtrl,
                      maxLines: 2,
                      decoration:
                          const InputDecoration(labelText: 'Dampak Kejadian')),
                  const SizedBox(height: 10),
                  TextField(
                      controller: rtpCtrl,
                      decoration:
                          const InputDecoration(labelText: 'RTP Terkait')),
                  const SizedBox(height: 10),
                  TextField(
                      controller: rencanaCtrl,
                      decoration: const InputDecoration(
                          labelText: 'Rencana Pelaksanaan RTP')),
                  const SizedBox(height: 10),
                  TextField(
                      controller: realCtrl,
                      decoration: const InputDecoration(
                          labelText: 'Realisasi Pelaksanaan RTP')),
                  const SizedBox(height: 10),
                  TextField(
                      controller: ketCtrl,
                      decoration: const InputDecoration(labelText: 'Keterangan')),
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
                if (riskCtrl.text.trim().isEmpty) return;
                provider.upsertRiskEvent(
                  RiskEventItem(
                    id: existing?.id ?? const Uuid().v4(),
                    riskId: selectedRiskId ?? '',
                    kodeRisiko: kodeCtrl.text.trim(),
                    pernyataanRisiko: riskCtrl.text.trim(),
                    tanggalTerjadi: tglCtrl.text.trim(),
                    sebabKejadian: sebabCtrl.text.trim(),
                    dampakKejadian: dampakCtrl.text.trim(),
                    rtpTerkait: rtpCtrl.text.trim(),
                    rencanaPelaksanaanRtp: rencanaCtrl.text.trim(),
                    realisasiPelaksanaanRtp: realCtrl.text.trim(),
                    keteranganRtp: ketCtrl.text.trim(),
                  ),
                );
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
