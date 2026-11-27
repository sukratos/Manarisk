import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';
import '../../core/constants/bpkp_constants.dart';
import '../../core/utils/risk_calculator.dart';
import '../../data/models/risk_models.dart';
import '../../state/risk_provider.dart';
import '../widgets/common_widgets.dart';

/// Modul Form 1: Penilaian Lingkungan Pengendalian (CEE)
/// Tab 1: Form 1.a Kuesioner Persepsi (37 soal, 6 responden, Modus otomatis)
/// Tab 2: Form 1.b Reviu Dokumen
/// Tab 3: Form 1.c Simpulan Gabungan CEE
class CeeScreen extends StatelessWidget {
  const CeeScreen({super.key});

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
                Tab(text: 'Form 1.a • Kuesioner Persepsi (37 Soal)'),
                Tab(text: 'Form 1.b • Reviu Dokumen'),
                Tab(text: 'Form 1.c • Simpulan CEE'),
              ],
            ),
          ),
          Expanded(
            child: TabBarView(
              children: [
                _Form1aTab(),
                _Form1bTab(),
                _Form1cTab(),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Form1aTab extends StatelessWidget {
  const _Form1aTab();

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<RiskProvider>();
    final doc = provider.activeDoc;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          color: const Color(0xFFEFF6FF),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Wrap(
              spacing: 12,
              runSpacing: 6,
              children: BpkpConstants.ceeLikertLabels.entries
                  .map((e) => Text(
                        '${e.key} = ${e.value}',
                        style: const TextStyle(fontSize: 12),
                      ))
                  .toList(),
            ),
          ),
        ),
        const SizedBox(height: 12),
        for (final su in BpkpConstants.ceeSubUnsur) ...[
          _buildSubUnsurCard(context, provider, doc, su['code']!, su['name']!),
          const SizedBox(height: 12),
        ],
      ],
    );
  }

  Widget _buildSubUnsurCard(
    BuildContext context,
    RiskProvider provider,
    AssessmentDocument doc,
    String code,
    String name,
  ) {
    final questions =
        BpkpConstants.ceeQuestions.where((q) => q['sub'] == code).toList();
    final subConclusion = provider.getCeeSubUnsurPersepsiConclusion(code);

    return Card(
      child: ExpansionTile(
        initiallyExpanded: code == 'A',
        tilePadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        title: Text(
          '$code. $name',
          style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
        ),
        trailing: StatusChip.fromConclusion(subConclusion),
        children: questions.map((q) {
          final qId = q['id']!;
          final answers = doc.ceeAnswers[qId] ?? [0, 0, 0, 0, 0, 0];
          final mode = RiskCalculator.calculateMode(answers);
          final conclusion = RiskCalculator.ceeQuestionConclusion(mode);

          return Container(
            decoration: BoxDecoration(
              border: Border(top: BorderSide(color: Colors.grey.shade200)),
            ),
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Text(
                        '${q['no']}. ${q['text']}',
                        style: const TextStyle(fontSize: 13),
                      ),
                    ),
                    const SizedBox(width: 10),
                    StatusChip.fromConclusion('Modus: ${mode == 0 ? "-" : mode} • $conclusion'),
                  ],
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: List.generate(6, (rIdx) {
                    final val = rIdx < answers.length ? answers[rIdx] : 0;
                    return SizedBox(
                      width: 96,
                      child: DropdownButtonFormField<int>(
                        initialValue: val,
                        decoration: InputDecoration(
                          labelText: 'R${rIdx + 1}',
                          contentPadding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 8),
                        ),
                        items: const [
                          DropdownMenuItem(value: 0, child: Text('-')),
                          DropdownMenuItem(value: 1, child: Text('1')),
                          DropdownMenuItem(value: 2, child: Text('2')),
                          DropdownMenuItem(value: 3, child: Text('3')),
                          DropdownMenuItem(value: 4, child: Text('4')),
                        ],
                        onChanged: (v) {
                          if (v != null) {
                            provider.setCeeAnswer(qId, rIdx, v);
                          }
                        },
                      ),
                    );
                  }),
                ),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }
}

class _Form1bTab extends StatelessWidget {
  const _Form1bTab();

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<RiskProvider>();
    final items = provider.activeDoc.ceeDocFindings;

    return Scaffold(
      backgroundColor: Colors.transparent,
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showAddDialog(context, provider),
        icon: const Icon(Icons.add),
        label: const Text('Tambah Temuan'),
      ),
      body: items.isEmpty
          ? const EmptyStateCard(
              icon: Icons.description_outlined,
              title: 'Belum ada temuan reviu dokumen (Form 1.b)',
              subtitle:
                  'Tambahkan kelemahan lingkungan pengendalian berdasarkan dokumen/laporan.',
            )
          : ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: items.length,
              separatorBuilder: (_, __) => const SizedBox(height: 10),
              itemBuilder: (_, i) {
                final f = items[i];
                final suName = BpkpConstants.ceeSubUnsur
                    .firstWhere((e) => e['code'] == f.subUnsurCode)['name']!;
                return Card(
                  child: ListTile(
                    leading: CircleAvatar(child: Text(f.subUnsurCode)),
                    title: Text(
                      f.uraianKelemahan,
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                    subtitle: Text(
                      'Sumber Data: ${f.sumberData}\nKlasifikasi: ${f.subUnsurCode}. $suName',
                    ),
                    trailing: IconButton(
                      icon: const Icon(Icons.delete_outline, color: Colors.red),
                      onPressed: () => provider.deleteCeeDocFinding(f.id),
                    ),
                  ),
                );
              },
            ),
    );
  }

  void _showAddDialog(BuildContext context, RiskProvider provider) {
    final sumberCtrl = TextEditingController();
    final uraianCtrl = TextEditingController();
    String subCode = 'A';

    showDialog(
      context: context,
      builder: (_) => StatefulBuilder(
        builder: (ctx, setState) => AlertDialog(
          title: const Text('Tambah Temuan Reviu Dokumen (Form 1.b)'),
          content: SizedBox(
            width: 460,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: sumberCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Sumber Data (mis. Renstra, LHP, SOP)',
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: uraianCtrl,
                  maxLines: 3,
                  decoration: const InputDecoration(
                    labelText: 'Uraian Kelemahan',
                  ),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  initialValue: subCode,
                  isExpanded: true,
                  decoration: const InputDecoration(
                      labelText: 'Klasifikasi Sub-Unsur CEE'),
                  items: BpkpConstants.ceeSubUnsur
                      .map((su) => DropdownMenuItem(
                            value: su['code']!,
                            child: Text(
                              '${su['code']}. ${su['name']}',
                              overflow: TextOverflow.ellipsis,
                            ),
                          ))
                      .toList(),
                  onChanged: (v) => setState(() => subCode = v ?? 'A'),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Batal'),
            ),
            FilledButton(
              onPressed: () {
                if (uraianCtrl.text.trim().isEmpty) return;
                provider.addCeeDocFinding(
                  CeeDocFinding(
                    id: const Uuid().v4(),
                    sumberData: sumberCtrl.text.trim(),
                    uraianKelemahan: uraianCtrl.text.trim(),
                    subUnsurCode: subCode,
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

class _Form1cTab extends StatelessWidget {
  const _Form1cTab();

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<RiskProvider>();
    final doc = provider.activeDoc;

    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: BpkpConstants.ceeSubUnsur.length,
      separatorBuilder: (_, __) => const SizedBox(height: 10),
      itemBuilder: (context, i) {
        final su = BpkpConstants.ceeSubUnsur[i];
        final code = su['code']!;
        final persepsi = provider.getCeeSubUnsurPersepsiConclusion(code);
        final sum = doc.ceeSummaries.firstWhere(
          (e) => e.subUnsurCode == code,
          orElse: () => CeeSummaryItem(subUnsurCode: code),
        );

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
                        '$code. ${su['name']}',
                        style: const TextStyle(
                            fontWeight: FontWeight.w700, fontSize: 14),
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.edit_outlined),
                      onPressed: () =>
                          _showEditSummaryDialog(context, provider, sum, su['name']!),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  children: [
                    StatusChip.fromConclusion('Dokumen: ${sum.hasilDokumen}'),
                    StatusChip.fromConclusion('Persepsi (1.a): $persepsi'),
                    StatusChip.fromConclusion('Simpulan Akhir: ${sum.simpulanAkhir}'),
                  ],
                ),
                if (sum.uraianDokumen.isNotEmpty || sum.penjelasan.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Text(
                    'Uraian Dokumen: ${sum.uraianDokumen.isEmpty ? "-" : sum.uraianDokumen}\nPenjelasan: ${sum.penjelasan.isEmpty ? "-" : sum.penjelasan}',
                    style: TextStyle(fontSize: 12, color: Colors.grey.shade700),
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }

  void _showEditSummaryDialog(
    BuildContext context,
    RiskProvider provider,
    CeeSummaryItem current,
    String suName,
  ) {
    String hasilDok = current.hasilDokumen;
    String simpulan = current.simpulanAkhir;
    final uraianCtrl = TextEditingController(text: current.uraianDokumen);
    final penjelasanCtrl = TextEditingController(text: current.penjelasan);

    showDialog(
      context: context,
      builder: (_) => StatefulBuilder(
        builder: (ctx, setState) => AlertDialog(
          title: Text('Simpulan ${current.subUnsurCode}. $suName'),
          content: SizedBox(
            width: 460,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                DropdownButtonFormField<String>(
                  initialValue: hasilDok,
                  decoration:
                      const InputDecoration(labelText: 'Hasil Reviu Dokumen'),
                  items: const [
                    DropdownMenuItem(value: 'Memadai', child: Text('Memadai')),
                    DropdownMenuItem(
                        value: 'Kurang Memadai', child: Text('Kurang Memadai')),
                  ],
                  onChanged: (v) => setState(() => hasilDok = v ?? 'Memadai'),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: uraianCtrl,
                  maxLines: 2,
                  decoration: const InputDecoration(
                      labelText: 'Uraian Reviu Dokumen'),
                ),
                const SizedBox(height: 10),
                DropdownButtonFormField<String>(
                  initialValue: simpulan,
                  decoration:
                      const InputDecoration(labelText: 'Simpulan Gabungan'),
                  items: const [
                    DropdownMenuItem(value: 'Memadai', child: Text('Memadai')),
                    DropdownMenuItem(
                        value: 'Kurang Memadai', child: Text('Kurang Memadai')),
                  ],
                  onChanged: (v) => setState(() => simpulan = v ?? 'Memadai'),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: penjelasanCtrl,
                  maxLines: 2,
                  decoration: const InputDecoration(labelText: 'Penjelasan'),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Batal'),
            ),
            FilledButton(
              onPressed: () {
                provider.updateCeeSummary(
                  CeeSummaryItem(
                    subUnsurCode: current.subUnsurCode,
                    hasilDokumen: hasilDok,
                    uraianDokumen: uraianCtrl.text.trim(),
                    simpulanAkhir: simpulan,
                    penjelasan: penjelasanCtrl.text.trim(),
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
