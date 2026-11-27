import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';
import '../../data/models/risk_models.dart';
import '../../state/risk_provider.dart';
import '../widgets/common_widgets.dart';

/// Modul Prioritas & RTP:
/// Tab 1: Form 5 (Daftar Risiko Prioritas terurut otomatis dari skor tertinggi)
/// Tab 2: Form 6 (RTP Lingkungan Pengendalian / CE)
/// Tab 3: Form 7 (RTP Risiko)
/// Tab 4: Evaluasi RTP (Tahun Sebelumnya)
class PriorityRtpScreen extends StatelessWidget {
  const PriorityRtpScreen({super.key});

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
                Tab(text: '2C. Evaluasi Risiko & Prioritas (Form 5)'),
                Tab(text: '3A. Perlakuan Risiko & Residual (Form 7)'),
                Tab(text: '3B. Perbaikan CEE (Form 6)'),
                Tab(text: '3C. Evaluasi Efektivitas RTP'),
              ],
            ),
          ),
          Expanded(
            child: TabBarView(
              children: [
                _Form5Tab(),
                _Form7Tab(),
                _Form6Tab(),
                _EvaluasiRtpTab(),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Form5Tab extends StatelessWidget {
  const _Form5Tab();

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<RiskProvider>();
    final sorted = provider.priorityRisks;
    final appetite = provider.activeDoc.profile.seleraRisiko;

    if (sorted.isEmpty) {
      return const EmptyStateCard(
        icon: Icons.format_list_numbered,
        title: 'Belum ada Risiko Prioritas (Form 5)',
        subtitle: 'Risiko akan muncul otomatis dan terurut dari skor tertinggi.',
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: sorted.length,
      separatorBuilder: (_, __) => const SizedBox(height: 10),
      itemBuilder: (_, i) {
        final r = sorted[i];
        final isPriority = r.skorRisiko >= appetite;
        return Card(
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    CircleAvatar(
                      radius: 16,
                      backgroundColor: isPriority
                          ? const Color(0xFFD32F2F)
                          : Colors.grey.shade300,
                      foregroundColor:
                          isPriority ? Colors.white : Colors.black87,
                      child: Text('#${i + 1}',
                          style: const TextStyle(
                              fontWeight: FontWeight.w800, fontSize: 12)),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        '${r.kodeRisiko} — ${r.pernyataanRisiko}',
                        style: const TextStyle(
                            fontWeight: FontWeight.w700, fontSize: 14),
                      ),
                    ),
                    const SizedBox(width: 8),
                    RiskScoreBadge(score: r.skorRisiko),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  '${r.category.label} • Pemilik: ${r.pemilikRisiko}\nSebab: ${r.penyebab}\nDampak: ${r.dampak}',
                  style: TextStyle(fontSize: 12, color: Colors.grey.shade700),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    StatusChip(
                      label: isPriority
                          ? 'Di Atas Selera Risiko (≥ $appetite) • Wajib Perlakuan'
                          : 'Dalam Selera Risiko (< $appetite) • Dapat Diterima',
                      color: isPriority
                          ? const Color(0xFFD32F2F)
                          : const Color(0xFF15803D),
                    ),
                    const Spacer(),
                    SizedBox(
                      width: 210,
                      child: DropdownButtonFormField<String>(
                        initialValue: r.opsiPerlakuan,
                        isExpanded: true,
                        decoration: const InputDecoration(
                          labelText: 'Opsi Perlakuan (ISO 31000)',
                          contentPadding:
                              EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                        ),
                        items: const [
                          DropdownMenuItem(
                              value: 'Mitigasi (Kurangi)',
                              child: Text('Mitigasi (Kurangi)')),
                          DropdownMenuItem(
                              value: 'Hindari', child: Text('Hindari (Avoid)')),
                          DropdownMenuItem(
                              value: 'Bagi (Transfer)',
                              child: Text('Bagi (Transfer)')),
                          DropdownMenuItem(
                              value: 'Terima', child: Text('Terima (Accept)')),
                        ],
                        onChanged: (v) {
                          if (v == null) return;
                          r.opsiPerlakuan = v;
                          provider.upsertRisk(r);
                        },
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _Form6Tab extends StatelessWidget {
  const _Form6Tab();

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<RiskProvider>();
    final items = provider.activeDoc.rtpCeList;

    return Scaffold(
      backgroundColor: Colors.transparent,
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showDialog(context, provider, null),
        icon: const Icon(Icons.add),
        label: const Text('Tambah RTP CE'),
      ),
      body: items.isEmpty
          ? const EmptyStateCard(
              icon: Icons.build_circle_outlined,
              title: 'Belum ada RTP Lingkungan Pengendalian (Form 6)',
              subtitle:
                  'Susun rencana perbaikan dari kondisi lingkungan pengendalian yang kurang memadai pada Form 1.c.',
            )
          : ListView.separated(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 84),
              itemCount: items.length,
              separatorBuilder: (_, __) => const SizedBox(height: 10),
              itemBuilder: (_, i) {
                final item = items[i];
                return Card(
                  child: ListTile(
                    title: Text(
                      item.rencanaTindakPerbaikan,
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                    subtitle: Text(
                      'Kondisi Kurang Memadai: ${item.kondisiKurangMemadai}\nPJ: ${item.penanggungJawab} • Target: ${item.targetWaktu}',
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
                          onPressed: () => provider.deleteRtpCe(item.id),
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
      BuildContext context, RiskProvider provider, RtpCeItem? existing) {
    final kondisiCtrl =
        TextEditingController(text: existing?.kondisiKurangMemadai ?? '');
    final rencanaCtrl =
        TextEditingController(text: existing?.rencanaTindakPerbaikan ?? '');
    final pjCtrl = TextEditingController(text: existing?.penanggungJawab ?? '');
    final waktuCtrl = TextEditingController(text: existing?.targetWaktu ?? '');

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(existing == null ? 'Tambah RTP CE (Form 6)' : 'Edit RTP CE'),
        content: SizedBox(
          width: 480,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: kondisiCtrl,
                maxLines: 2,
                decoration: const InputDecoration(
                    labelText: 'Kondisi Lingkungan Pengendalian Kurang Memadai'),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: rencanaCtrl,
                maxLines: 2,
                decoration: const InputDecoration(
                    labelText: 'Rencana Tindak Perbaikan'),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: pjCtrl,
                decoration:
                    const InputDecoration(labelText: 'Penanggung Jawab'),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: waktuCtrl,
                decoration: const InputDecoration(
                    labelText: 'Target Waktu Penyelesaian'),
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
              if (rencanaCtrl.text.trim().isEmpty) return;
              provider.upsertRtpCe(
                RtpCeItem(
                  id: existing?.id ?? const Uuid().v4(),
                  kondisiKurangMemadai: kondisiCtrl.text.trim(),
                  rencanaTindakPerbaikan: rencanaCtrl.text.trim(),
                  penanggungJawab: pjCtrl.text.trim(),
                  targetWaktu: waktuCtrl.text.trim(),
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

class _Form7Tab extends StatelessWidget {
  const _Form7Tab();

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<RiskProvider>();
    final sorted = provider.priorityRisks;

    if (sorted.isEmpty) {
      return const EmptyStateCard(
        icon: Icons.task_alt_outlined,
        title: 'Belum ada Risiko untuk disusun RTP (Form 7)',
        subtitle: 'Tambahkan risiko terlebih dahulu pada Form 3.',
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: sorted.length,
      separatorBuilder: (_, __) => const SizedBox(height: 10),
      itemBuilder: (context, i) {
        final r = sorted[i];
        return Card(
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      '${r.kodeRisiko} • ${r.opsiPerlakuan}',
                      style: const TextStyle(
                        fontWeight: FontWeight.w800,
                        color: Color(0xFF0F3D6E),
                        fontSize: 12,
                      ),
                    ),
                    const SizedBox(width: 8),
                    RiskScoreBadge(score: r.skorRisiko, showLevel: false),
                    const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 4),
                      child: Icon(Icons.arrow_forward, size: 14),
                    ),
                    RiskScoreBadge(score: r.skorResidual, showLevel: false),
                    const SizedBox(width: 8),
                    StatusChip(
                      label: r.statusPelaksanaanRtp,
                      color: r.statusPelaksanaanRtp == 'Selesai'
                          ? const Color(0xFF15803D)
                          : const Color(0xFF0F3D6E),
                    ),
                    const Spacer(),
                    OutlinedButton.icon(
                      onPressed: () => _editRtpDialog(context, provider, r),
                      icon: const Icon(Icons.edit_outlined, size: 16),
                      label: const Text('Edit Perlakuan'),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  r.pernyataanRisiko,
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 6),
                Text(
                  'Pengendalian Existing: ${r.pengendalianExisting.isEmpty ? "-" : r.pengendalianExisting}\n'
                  'Celah Pengendalian: ${r.celahPengendalian.isEmpty ? "-" : r.celahPengendalian}\n'
                  'Rencana Perlakuan (RTP): ${r.rencanaTindakPengendalian.isEmpty ? "Belum diisi" : r.rencanaTindakPengendalian}\n'
                  'PJ: ${r.penanggungJawabRtp.isEmpty ? r.pemilikRisiko : r.penanggungJawabRtp} • Target: ${r.targetWaktuRtp} • Target Residual: K=${r.targetKemungkinanResidual}, D=${r.targetDampakResidual} (Skor ${r.skorResidual})',
                  style: TextStyle(fontSize: 12, color: Colors.grey.shade700),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _editRtpDialog(
      BuildContext context, RiskProvider provider, RiskItem r) {
    final celahCtrl = TextEditingController(text: r.celahPengendalian);
    final rtpCtrl = TextEditingController(text: r.rencanaTindakPengendalian);
    final pjCtrl = TextEditingController(
        text: r.penanggungJawabRtp.isEmpty
            ? r.pemilikRisiko
            : r.penanggungJawabRtp);
    final waktuCtrl = TextEditingController(text: r.targetWaktuRtp);
    String status = r.statusPelaksanaanRtp;
    int resK = r.targetKemungkinanResidual;
    int resD = r.targetDampakResidual;

    showDialog(
      context: context,
      builder: (_) => StatefulBuilder(
        builder: (ctx, setState) => AlertDialog(
          title: Text('Perlakuan Risiko & Target Residual — ${r.kodeRisiko}'),
          content: SizedBox(
            width: 500,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: celahCtrl,
                    maxLines: 2,
                    decoration: const InputDecoration(
                        labelText: 'Celah Pengendalian (Alasan Tidak Efektif)'),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: rtpCtrl,
                    maxLines: 3,
                    decoration: const InputDecoration(
                        labelText: 'Rencana Perlakuan Risiko / RTP'),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: pjCtrl,
                    decoration: const InputDecoration(
                        labelText: 'Pemilik / Penanggung Jawab Perlakuan'),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: waktuCtrl,
                          decoration: const InputDecoration(
                              labelText: 'Target Waktu Penyelesaian'),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: DropdownButtonFormField<String>(
                          initialValue: status,
                          decoration: const InputDecoration(
                              labelText: 'Status Pelaksanaan'),
                          items: const [
                            DropdownMenuItem(
                                value: 'Belum Mulai',
                                child: Text('Belum Mulai')),
                            DropdownMenuItem(
                                value: 'Berjalan', child: Text('Berjalan')),
                            DropdownMenuItem(
                                value: 'Selesai', child: Text('Selesai')),
                          ],
                          onChanged: (v) =>
                              setState(() => status = v ?? 'Berjalan'),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: DropdownButtonFormField<int>(
                          initialValue: resK,
                          decoration: const InputDecoration(
                              labelText: 'Target Kemungkinan Residual'),
                          items: [1, 2, 3, 4, 5]
                              .map((v) => DropdownMenuItem(
                                  value: v, child: Text('Skala $v')))
                              .toList(),
                          onChanged: (v) => setState(() => resK = v ?? resK),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: DropdownButtonFormField<int>(
                          initialValue: resD,
                          decoration: const InputDecoration(
                              labelText: 'Target Dampak Residual'),
                          items: [1, 2, 3, 4, 5]
                              .map((v) => DropdownMenuItem(
                                  value: v, child: Text('Skala $v')))
                              .toList(),
                          onChanged: (v) => setState(() => resD = v ?? resD),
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
                r.celahPengendalian = celahCtrl.text.trim();
                r.rencanaTindakPengendalian = rtpCtrl.text.trim();
                r.penanggungJawabRtp = pjCtrl.text.trim();
                r.targetWaktuRtp = waktuCtrl.text.trim();
                r.statusPelaksanaanRtp = status;
                r.targetKemungkinanResidual = resK;
                r.targetDampakResidual = resD;
                provider.upsertRisk(r);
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

class _EvaluasiRtpTab extends StatelessWidget {
  const _EvaluasiRtpTab();

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<RiskProvider>();
    final items = provider.activeDoc.rtpEvaluations;

    return Scaffold(
      backgroundColor: Colors.transparent,
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showEvalDialog(context, provider, null),
        icon: const Icon(Icons.add),
        label: const Text('Tambah Evaluasi'),
      ),
      body: items.isEmpty
          ? const EmptyStateCard(
              icon: Icons.rate_review_outlined,
              title: 'Belum ada Evaluasi RTP Tahun Sebelumnya',
              subtitle:
                  'Catat efektivitas pengendalian (Preventif/Detektif/Korektif) & hasil evaluasi RTP.',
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
                            Text(
                              '${e.kodeRisiko} • Jenis: ${e.jenisPengendalian}',
                              style: const TextStyle(
                                fontWeight: FontWeight.w800,
                                color: Color(0xFF0F3D6E),
                                fontSize: 12,
                              ),
                            ),
                            const SizedBox(width: 8),
                            StatusChip.fromConclusion(e.efektivitasRtp),
                            const Spacer(),
                            IconButton(
                              icon: const Icon(Icons.edit_outlined, size: 20),
                              onPressed: () =>
                                  _showEvalDialog(context, provider, e),
                            ),
                            IconButton(
                              icon: const Icon(Icons.delete_outline,
                                  size: 20, color: Colors.red),
                              onPressed: () =>
                                  provider.deleteRtpEvaluation(e.id),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text(e.pernyataanRisiko,
                            style:
                                const TextStyle(fontWeight: FontWeight.w700)),
                        const SizedBox(height: 4),
                        Text(
                          'Kegiatan: ${e.kegiatan}\nRTP Dibutuhkan: ${e.pengendalianDibutuhkan}\nHasil Evaluasi: ${e.hasilEvaluasiRtp}',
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

  void _showEvalDialog(BuildContext context, RiskProvider provider,
      RtpEvaluationItem? existing) {
    final kegCtrl = TextEditingController(text: existing?.kegiatan ?? '');
    final kodeCtrl = TextEditingController(text: existing?.kodeRisiko ?? '');
    final riskCtrl =
        TextEditingController(text: existing?.pernyataanRisiko ?? '');
    final pemilikCtrl =
        TextEditingController(text: existing?.pemilikRisiko ?? '');
    final rtpCtrl =
        TextEditingController(text: existing?.pengendalianDibutuhkan ?? '');
    final hasilCtrl =
        TextEditingController(text: existing?.hasilEvaluasiRtp ?? '');
    String jenis = existing?.jenisPengendalian ?? 'P';
    String efektifRtp = existing?.efektivitasRtp ?? 'Efektif';

    showDialog(
      context: context,
      builder: (_) => StatefulBuilder(
        builder: (ctx, setState) => AlertDialog(
          title: Text(existing == null
              ? 'Tambah Evaluasi RTP'
              : 'Edit Evaluasi RTP ${existing.kodeRisiko}'),
          content: SizedBox(
            width: 500,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                      controller: kegCtrl,
                      decoration: const InputDecoration(labelText: 'Kegiatan')),
                  const SizedBox(height: 10),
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
                        child: DropdownButtonFormField<String>(
                          initialValue: jenis,
                          decoration:
                              const InputDecoration(labelText: 'Jenis (P/D/C)'),
                          items: const [
                            DropdownMenuItem(
                                value: 'P', child: Text('Preventif (P)')),
                            DropdownMenuItem(
                                value: 'D', child: Text('Detektif (D)')),
                            DropdownMenuItem(
                                value: 'C', child: Text('Korektif (C)')),
                          ],
                          onChanged: (v) => setState(() => jenis = v ?? 'P'),
                        ),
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
                      controller: pemilikCtrl,
                      decoration:
                          const InputDecoration(labelText: 'Pemilik Risiko')),
                  const SizedBox(height: 10),
                  TextField(
                      controller: rtpCtrl,
                      maxLines: 2,
                      decoration: const InputDecoration(
                          labelText: 'Pengendalian yang Dibutuhkan (RTP)')),
                  const SizedBox(height: 10),
                  TextField(
                      controller: hasilCtrl,
                      maxLines: 2,
                      decoration: const InputDecoration(
                          labelText: 'Hasil Evaluasi atas RTP')),
                  const SizedBox(height: 10),
                  DropdownButtonFormField<String>(
                    initialValue: efektifRtp,
                    decoration:
                        const InputDecoration(labelText: 'Efektivitas RTP'),
                    items: const [
                      DropdownMenuItem(value: 'Efektif', child: Text('Efektif')),
                      DropdownMenuItem(
                          value: 'Kurang Efektif',
                          child: Text('Kurang Efektif')),
                      DropdownMenuItem(
                          value: 'Belum Dilaksanakan',
                          child: Text('Belum Dilaksanakan')),
                    ],
                    onChanged: (v) =>
                        setState(() => efektifRtp = v ?? 'Efektif'),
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
                if (riskCtrl.text.trim().isEmpty) return;
                provider.upsertRtpEvaluation(
                  RtpEvaluationItem(
                    id: existing?.id ?? const Uuid().v4(),
                    kegiatan: kegCtrl.text.trim(),
                    kodeRisiko: kodeCtrl.text.trim(),
                    pernyataanRisiko: riskCtrl.text.trim(),
                    pemilikRisiko: pemilikCtrl.text.trim(),
                    jenisPengendalian: jenis,
                    pengendalianDibutuhkan: rtpCtrl.text.trim(),
                    hasilEvaluasiRtp: hasilCtrl.text.trim(),
                    efektivitasRtp: efektifRtp,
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
