import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';
import '../../data/models/risk_models.dart';
import '../../state/risk_provider.dart';
import '../widgets/common_widgets.dart';

/// Modul Form 3: Identifikasi Risiko (Form 3.a Pemda, Form 3.b Strategis OPD, Form 3.c Operasional OPD)
class IdentificationScreen extends StatelessWidget {
  const IdentificationScreen({super.key});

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
                Tab(text: 'Form 3.a • Strategis Pemda'),
                Tab(text: 'Form 3.b • Strategis OPD'),
                Tab(text: 'Form 3.c • Operasional OPD'),
              ],
            ),
          ),
          Expanded(
            child: TabBarView(
              children: [
                _RiskCategoryList(category: RiskCategory.strategisPemda),
                _RiskCategoryList(category: RiskCategory.strategisOpd),
                _RiskCategoryList(category: RiskCategory.operasionalOpd),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _RiskCategoryList extends StatelessWidget {
  final RiskCategory category;

  const _RiskCategoryList({required this.category});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<RiskProvider>();
    final items =
        provider.activeDoc.risks.where((r) => r.category == category).toList();

    return Scaffold(
      backgroundColor: Colors.transparent,
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showRiskDialog(context, provider, category, null),
        icon: const Icon(Icons.add),
        label: Text('Tambah ${category.prefix}'),
      ),
      body: items.isEmpty
          ? EmptyStateCard(
              icon: Icons.fact_check_outlined,
              title: 'Belum ada Risiko ${category.label}',
              subtitle:
                  'Tambahkan pernyataan risiko, sebab, dampak, dan pengendalian yang sudah ada.',
              action: FilledButton.icon(
                onPressed: () =>
                    _showRiskDialog(context, provider, category, null),
                icon: const Icon(Icons.add),
                label: const Text('Tambah Risiko Pertama'),
              ),
            )
          : ListView.separated(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 84),
              itemCount: items.length,
              separatorBuilder: (_, __) => const SizedBox(height: 10),
              itemBuilder: (context, i) {
                final r = items[i];
                return Card(
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 8, vertical: 3),
                              decoration: BoxDecoration(
                                color: const Color(0xFF0F3D6E)
                                    .withValues(alpha: 0.1),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                r.kodeRisiko,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w800,
                                  color: Color(0xFF0F3D6E),
                                  fontSize: 12,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            RiskScoreBadge(score: r.skorRisiko),
                            const Spacer(),
                            IconButton(
                              tooltip: 'Edit Risiko',
                              icon: const Icon(Icons.edit_outlined, size: 20),
                              onPressed: () =>
                                  _showRiskDialog(context, provider, category, r),
                            ),
                            IconButton(
                              tooltip: 'Hapus Risiko',
                              icon: const Icon(Icons.delete_outline,
                                  size: 20, color: Colors.red),
                              onPressed: () => provider.deleteRisk(r.id),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(
                          r.pernyataanRisiko,
                          style: const TextStyle(
                              fontWeight: FontWeight.w700, fontSize: 14),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          '${category == RiskCategory.operasionalOpd ? "Kegiatan" : "Sasaran"}: ${r.sasaranAtauKegiatan}'
                          '${r.subKegiatan.isNotEmpty ? "\nSub Kegiatan: ${r.subKegiatan}" : ""}'
                          '\nPemilik: ${r.pemilikRisiko} • Sumber: ${r.sumberPenyebab} (${r.controllable})'
                          '\nSebab: ${r.penyebab}'
                          '\nDampak: ${r.dampak} (Pihak Terkena: ${r.pihakTerkena})'
                          '\nPengendalian Existing: ${r.pengendalianExisting} [${r.efektivitasExisting}]',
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

  void _showRiskDialog(
    BuildContext context,
    RiskProvider provider,
    RiskCategory category,
    RiskItem? existing,
  ) {
    final kodeCtrl = TextEditingController(
      text: existing?.kodeRisiko ?? provider.nextRiskCode(category),
    );
    final sasaranCtrl =
        TextEditingController(text: existing?.sasaranAtauKegiatan ?? '');
    final subKegCtrl = TextEditingController(text: existing?.subKegiatan ?? '');
    final indikatorCtrl =
        TextEditingController(text: existing?.indikatorKinerja ?? '');
    final pernyataanCtrl =
        TextEditingController(text: existing?.pernyataanRisiko ?? '');
    final pemilikCtrl =
        TextEditingController(text: existing?.pemilikRisiko ?? '');
    final sebabCtrl = TextEditingController(text: existing?.penyebab ?? '');
    final dampakCtrl = TextEditingController(text: existing?.dampak ?? '');
    final pihakCtrl = TextEditingController(text: existing?.pihakTerkena ?? '');
    final existingCtrl =
        TextEditingController(text: existing?.pengendalianExisting ?? '');
    final tersisaCtrl =
        TextEditingController(text: existing?.risikoTersisa ?? '');

    String sumber = existing?.sumberPenyebab ?? 'Internal';
    String cuc = existing?.controllable ?? 'C';
    String efektivitas = existing?.efektivitasExisting ?? 'Kurang Memadai';

    showDialog(
      context: context,
      builder: (_) => StatefulBuilder(
        builder: (ctx, setState) => AlertDialog(
          title: Text(existing == null
              ? 'Tambah Risiko (${category.label})'
              : 'Edit Risiko ${existing.kodeRisiko}'),
          content: SizedBox(
            width: 560,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    children: [
                      SizedBox(
                        width: 120,
                        child: TextField(
                          controller: kodeCtrl,
                          decoration:
                              const InputDecoration(labelText: 'Kode Risiko'),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: TextField(
                          controller: pemilikCtrl,
                          decoration:
                              const InputDecoration(labelText: 'Pemilik Risiko'),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: sasaranCtrl,
                    decoration: InputDecoration(
                      labelText: category == RiskCategory.operasionalOpd
                          ? 'Kegiatan'
                          : 'Tujuan / Sasaran Strategis',
                    ),
                  ),
                  if (category == RiskCategory.operasionalOpd) ...[
                    const SizedBox(height: 10),
                    TextField(
                      controller: subKegCtrl,
                      decoration:
                          const InputDecoration(labelText: 'Sub Kegiatan'),
                    ),
                  ],
                  const SizedBox(height: 10),
                  TextField(
                    controller: indikatorCtrl,
                    decoration:
                        const InputDecoration(labelText: 'Indikator Kinerja'),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: pernyataanCtrl,
                    maxLines: 2,
                    decoration:
                        const InputDecoration(labelText: 'Pernyataan Risiko *'),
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
                          decoration:
                              const InputDecoration(labelText: 'Sumber'),
                          items: const [
                            DropdownMenuItem(
                                value: 'Internal', child: Text('Internal')),
                            DropdownMenuItem(
                                value: 'Eksternal', child: Text('Eksternal')),
                            DropdownMenuItem(
                                value: 'Internal/Eksternal',
                                child: Text('Internal/Eksternal')),
                          ],
                          onChanged: (v) =>
                              setState(() => sumber = v ?? 'Internal'),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: DropdownButtonFormField<String>(
                          initialValue: cuc,
                          decoration: const InputDecoration(labelText: 'C / UC'),
                          items: const [
                            DropdownMenuItem(
                                value: 'C', child: Text('C (Controllable)')),
                            DropdownMenuItem(
                                value: 'UC',
                                child: Text('UC (Uncontrollable)')),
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
                    decoration: const InputDecoration(
                        labelText: 'Pihak yang Terkena Dampak'),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: existingCtrl,
                    maxLines: 2,
                    decoration: const InputDecoration(
                        labelText: 'Pengendalian yang Sudah Ada'),
                  ),
                  const SizedBox(height: 10),
                  DropdownButtonFormField<String>(
                    initialValue: efektivitas,
                    decoration: const InputDecoration(
                        labelText: 'Efektivitas Pengendalian Existing'),
                    items: const [
                      DropdownMenuItem(
                          value: 'Memadai', child: Text('Memadai')),
                      DropdownMenuItem(
                          value: 'Kurang Memadai',
                          child: Text('Kurang Memadai')),
                      DropdownMenuItem(
                          value: 'Belum Ada', child: Text('Belum Ada')),
                    ],
                    onChanged: (v) =>
                        setState(() => efektivitas = v ?? 'Kurang Memadai'),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: tersisaCtrl,
                    decoration:
                        const InputDecoration(labelText: 'Risiko yang Tersisa'),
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
              onPressed: () {
                if (pernyataanCtrl.text.trim().isEmpty) return;
                final item = RiskItem(
                  id: existing?.id ?? const Uuid().v4(),
                  category: category,
                  kodeRisiko: kodeCtrl.text.trim(),
                  sasaranAtauKegiatan: sasaranCtrl.text.trim(),
                  subKegiatan: subKegCtrl.text.trim(),
                  indikatorKinerja: indikatorCtrl.text.trim(),
                  pernyataanRisiko: pernyataanCtrl.text.trim(),
                  pemilikRisiko: pemilikCtrl.text.trim(),
                  penyebab: sebabCtrl.text.trim(),
                  sumberPenyebab: sumber,
                  controllable: cuc,
                  dampak: dampakCtrl.text.trim(),
                  pihakTerkena: pihakCtrl.text.trim(),
                  pengendalianExisting: existingCtrl.text.trim(),
                  efektivitasExisting: efektivitas,
                  risikoTersisa: tersisaCtrl.text.trim(),
                  kkkaKemungkinan: existing?.kkkaKemungkinan,
                  kkkaDampak: existing?.kkkaDampak,
                  skalaKemungkinan: existing?.skalaKemungkinan ?? 3,
                  skalaDampak: existing?.skalaDampak ?? 3,
                  celahPengendalian: existing?.celahPengendalian ?? '',
                  rencanaTindakPengendalian:
                      existing?.rencanaTindakPengendalian ?? '',
                  penanggungJawabRtp: existing?.penanggungJawabRtp ?? '',
                  targetWaktuRtp: existing?.targetWaktuRtp ?? '12 Bulan',
                );
                provider.upsertRisk(item);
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
