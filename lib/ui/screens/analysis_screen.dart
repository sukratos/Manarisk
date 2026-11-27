import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/bpkp_constants.dart';
import '../../state/risk_provider.dart';
import '../widgets/common_widgets.dart';
import '../widgets/risk_heatmap_widget.dart';

/// Modul Analisis Risiko:
/// Tab 1: KKKA (Penilaian Skala FGD Multi-Responden + Modus otomatis)
/// Tab 2: Form 4 (Hasil Analisis Risiko — Skala Dampak, Kemungkinan, Skor 5x5 BPKP)
/// Tab 3: Peta Risiko (Heatmap 5x5 Interaktif)
class AnalysisScreen extends StatelessWidget {
  const AnalysisScreen({super.key});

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
                Tab(text: 'KKKA • Penilaian FGD (Modus)'),
                Tab(text: 'Form 4 • Hasil Analisis Risiko'),
                Tab(text: 'Peta Risiko (Heatmap 5×5)'),
              ],
            ),
          ),
          Expanded(
            child: TabBarView(
              children: [
                _KkkaTab(),
                _Form4Tab(),
                _HeatmapTab(),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _KkkaTab extends StatelessWidget {
  const _KkkaTab();

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<RiskProvider>();
    final doc = provider.activeDoc;
    final risks = doc.risks;
    final respondents = doc.kkkaRespondents;

    if (risks.isEmpty) {
      return const EmptyStateCard(
        icon: Icons.groups_outlined,
        title: 'Belum ada risiko untuk dinilai FGD',
        subtitle: 'Tambahkan risiko terlebih dahulu pada menu Identifikasi (Form 3).',
      );
    }

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          color: const Color(0xFFEFF6FF),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                const Expanded(
                  child: Text(
                    'Input pendapat setiap peserta FGD (skala 1–5). Nilai Modus otomatis masuk ke Form 4 dan Peta Risiko 5×5.',
                    style: TextStyle(fontSize: 12),
                  ),
                ),
                OutlinedButton.icon(
                  onPressed: () => _editRespondentsDialog(context, provider),
                  icon: const Icon(Icons.people_outline, size: 16),
                  label: Text('Responden (${respondents.length})'),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        for (final r in risks) ...[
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
                          '${r.kodeRisiko} — ${r.pernyataanRisiko}',
                          style: const TextStyle(
                              fontWeight: FontWeight.w700, fontSize: 14),
                        ),
                      ),
                      const SizedBox(width: 8),
                      RiskScoreBadge(score: r.skorRisiko),
                    ],
                  ),
                  const SizedBox(height: 10),
                  _buildRespondentRow(
                    label:
                        'Skala Kemungkinan (Modus: ${r.effectiveKemungkinan} - ${BpkpConstants.likelihoodLabels[r.effectiveKemungkinan]})',
                    values: r.kkkaKemungkinan,
                    respondents: respondents,
                    onChanged: (idx, val) => provider.updateKkkaValue(
                      riskId: r.id,
                      isKemungkinan: true,
                      respondentIdx: idx,
                      value: val,
                    ),
                  ),
                  const SizedBox(height: 10),
                  _buildRespondentRow(
                    label:
                        'Skala Dampak (Modus: ${r.effectiveDampak} - ${BpkpConstants.impactLabels[r.effectiveDampak]})',
                    values: r.kkkaDampak,
                    respondents: respondents,
                    onChanged: (idx, val) => provider.updateKkkaValue(
                      riskId: r.id,
                      isKemungkinan: false,
                      respondentIdx: idx,
                      value: val,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
        ],
      ],
    );
  }

  Widget _buildRespondentRow({
    required String label,
    required List<int> values,
    required List<String> respondents,
    required void Function(int idx, int val) onChanged,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 6),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: List.generate(respondents.length, (idx) {
              final cur = idx < values.length ? values[idx] : 0;
              return Container(
                width: 98,
                margin: const EdgeInsets.only(right: 8),
                child: DropdownButtonFormField<int>(
                  initialValue: cur,
                  decoration: InputDecoration(
                    labelText: 'R${idx + 1}: ${respondents[idx]}',
                    labelStyle: const TextStyle(fontSize: 10),
                    contentPadding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                  ),
                  items: const [
                    DropdownMenuItem(value: 0, child: Text('-')),
                    DropdownMenuItem(value: 1, child: Text('1')),
                    DropdownMenuItem(value: 2, child: Text('2')),
                    DropdownMenuItem(value: 3, child: Text('3')),
                    DropdownMenuItem(value: 4, child: Text('4')),
                    DropdownMenuItem(value: 5, child: Text('5')),
                  ],
                  onChanged: (v) {
                    if (v != null) onChanged(idx, v);
                  },
                ),
              );
            }),
          ),
        ),
      ],
    );
  }

  void _editRespondentsDialog(BuildContext context, RiskProvider provider) {
    final ctrl = TextEditingController(
      text: provider.activeDoc.kkkaRespondents.join('\n'),
    );
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Daftar Nama Peserta FGD (KKKA)'),
        content: SizedBox(
          width: 400,
          child: TextField(
            controller: ctrl,
            maxLines: 10,
            decoration: const InputDecoration(
              labelText: 'Satu nama responden per baris',
            ),
          ),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Batal')),
          FilledButton(
            onPressed: () {
              final list = ctrl.text
                  .split('\n')
                  .map((e) => e.trim())
                  .where((e) => e.isNotEmpty)
                  .toList();
              if (list.isNotEmpty) {
                provider.updateKkkaRespondents(list);
              }
              Navigator.pop(context);
            },
            child: const Text('Simpan'),
          ),
        ],
      ),
    );
  }
}

class _Form4Tab extends StatelessWidget {
  const _Form4Tab();

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<RiskProvider>();
    final risks = provider.activeDoc.risks;

    if (risks.isEmpty) {
      return const EmptyStateCard(
        icon: Icons.analytics_outlined,
        title: 'Belum ada data analisis risiko (Form 4)',
        subtitle: 'Tambahkan risiko pada Form 3 terlebih dahulu.',
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: risks.length,
      separatorBuilder: (_, __) => const SizedBox(height: 10),
      itemBuilder: (context, i) {
        final r = risks[i];
        return Card(
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      '${r.kodeRisiko} • ${r.category.label}',
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF0F3D6E),
                        fontSize: 12,
                      ),
                    ),
                    const Spacer(),
                    RiskScoreBadge(score: r.skorRisiko),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  r.pernyataanRisiko,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: DropdownButtonFormField<int>(
                        initialValue: r.effectiveKemungkinan,
                        isExpanded: true,
                        decoration: const InputDecoration(
                            labelText: 'Skala Kemungkinan'),
                        items: [1, 2, 3, 4, 5]
                            .map((v) => DropdownMenuItem(
                                  value: v,
                                  child: Text(
                                    '$v - ${BpkpConstants.likelihoodLabels[v]}',
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ))
                            .toList(),
                        onChanged: (v) {
                          if (v == null) return;
                          r.kkkaKemungkinan = [];
                          r.skalaKemungkinan = v;
                          provider.upsertRisk(r);
                        },
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: DropdownButtonFormField<int>(
                        initialValue: r.effectiveDampak,
                        isExpanded: true,
                        decoration:
                            const InputDecoration(labelText: 'Skala Dampak'),
                        items: [1, 2, 3, 4, 5]
                            .map((v) => DropdownMenuItem(
                                  value: v,
                                  child: Text(
                                    '$v - ${BpkpConstants.impactLabels[v]}',
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ))
                            .toList(),
                        onChanged: (v) {
                          if (v == null) return;
                          r.kkkaDampak = [];
                          r.skalaDampak = v;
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

class _HeatmapTab extends StatelessWidget {
  const _HeatmapTab();

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<RiskProvider>();
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        RiskHeatmapWidget(
          risks: provider.activeDoc.risks,
          riskAppetite: provider.activeDoc.profile.seleraRisiko,
        ),
      ],
    );
  }
}
