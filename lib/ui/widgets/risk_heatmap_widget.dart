import 'package:flutter/material.dart';
import '../../core/constants/bpkp_constants.dart';
import '../../core/utils/risk_calculator.dart';
import '../../data/models/risk_models.dart';
import 'common_widgets.dart';

/// Peta Risiko (Heatmap 5x5) standar BPKP & SNI ISO 31000:2018 dengan toggle Saat Ini vs Target Residual.
class RiskHeatmapWidget extends StatefulWidget {
  final List<RiskItem> risks;
  final int riskAppetite;

  const RiskHeatmapWidget({
    super.key,
    required this.risks,
    this.riskAppetite = BpkpConstants.defaultRiskAppetite,
  });

  @override
  State<RiskHeatmapWidget> createState() => _RiskHeatmapWidgetState();
}

class _RiskHeatmapWidgetState extends State<RiskHeatmapWidget> {
  bool _showResidual = false;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Wrap(
              spacing: 12,
              runSpacing: 8,
              crossAxisAlignment: WrapCrossAlignment.center,
              alignment: WrapAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _showResidual
                          ? 'Peta Risiko Target Residual (Pasca Perlakuan)'
                          : 'Peta Risiko Saat Ini (Matriks 5×5 SNI ISO 31000)',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 2),
                    const Text(
                      'Ketuk sel matriks untuk melihat daftar risiko pada posisi tersebut',
                      style: TextStyle(fontSize: 12, color: Colors.black54),
                    ),
                  ],
                ),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SegmentedButton<bool>(
                      segments: const [
                        ButtonSegment(value: false, label: Text('Saat Ini')),
                        ButtonSegment(value: true, label: Text('Target Residual')),
                      ],
                      selected: {_showResidual},
                      onSelectionChanged: (s) =>
                          setState(() => _showResidual = s.first),
                      style: const ButtonStyle(
                        visualDensity: VisualDensity.compact,
                      ),
                    ),
                    const SizedBox(width: 8),
                    OutlinedButton.icon(
                      onPressed: () => _showCriteriaDialog(context),
                      icon: const Icon(Icons.menu_book_outlined, size: 16),
                      label: const Text('Kriteria'),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 14),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: ConstrainedBox(
                constraints: const BoxConstraints(minWidth: 520),
                child: Column(
                  children: [
                    // Header Dampak
                    Row(
                      children: [
                        const SizedBox(
                          width: 112,
                          child: Text(
                            'Kemungkinan ↓\nDampak →',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: Colors.black54,
                            ),
                          ),
                        ),
                        for (int d = 1; d <= 5; d++)
                          Expanded(
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                  vertical: 6, horizontal: 4),
                              alignment: Alignment.center,
                              child: Column(
                                children: [
                                  Text(
                                    '$d',
                                    style: const TextStyle(
                                        fontWeight: FontWeight.w800),
                                  ),
                                  Text(
                                    BpkpConstants.impactLabels[d]!,
                                    style: const TextStyle(fontSize: 10),
                                    textAlign: TextAlign.center,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ],
                              ),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    // Baris Kemungkinan 5 turun ke 1
                    for (int k = 5; k >= 1; k--)
                      Row(
                        children: [
                          SizedBox(
                            width: 112,
                            child: Padding(
                              padding: const EdgeInsets.only(right: 8),
                              child: Text(
                                '$k. ${BpkpConstants.likelihoodLabels[k]}',
                                style: const TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                ),
                                textAlign: TextAlign.right,
                              ),
                            ),
                          ),
                          for (int d = 1; d <= 5; d++)
                            _buildCell(context, k, d),
                        ],
                      ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            // Legenda
            Wrap(
              spacing: 10,
              runSpacing: 6,
              children: [
                _legendItem('Sangat Tinggi (20-25)', const Color(0xFFD32F2F)),
                _legendItem('Tinggi (16-19)', const Color(0xFFF57C00)),
                _legendItem('Sedang (12-15)', const Color(0xFFFBC02D)),
                _legendItem('Rendah (6-11)', const Color(0xFF388E3C)),
                _legendItem('Sangat Rendah (1-5)', const Color(0xFF1976D2)),
                Chip(
                  visualDensity: VisualDensity.compact,
                  avatar: const Icon(Icons.flag, size: 14, color: Colors.purple),
                  label: Text(
                    'Selera Risiko: ≥ ${widget.riskAppetite}',
                    style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCell(BuildContext context, int k, int d) {
    final score = RiskCalculator.calculateScore(k, d);
    final bg = BpkpConstants.colorForScore(score);
    final fg = BpkpConstants.textColorForScore(score);
    final cellRisks = widget.risks.where((r) {
      final rk = _showResidual ? r.targetKemungkinanResidual : r.effectiveKemungkinan;
      final rd = _showResidual ? r.targetDampakResidual : r.effectiveDampak;
      return rk == k && rd == d;
    }).toList();
    final isPriorityZone = score >= widget.riskAppetite;

    return Expanded(
      child: InkWell(
        onTap: cellRisks.isEmpty
            ? null
            : () => _showCellRisksDialog(context, k, d, score, cellRisks),
        child: Container(
          height: 62,
          margin: const EdgeInsets.all(2),
          padding: const EdgeInsets.all(4),
          decoration: BoxDecoration(
            color: bg,
            borderRadius: BorderRadius.circular(8),
            border: isPriorityZone
                ? Border.all(color: Colors.purple.shade900, width: 1.4)
                : null,
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Align(
                alignment: Alignment.topRight,
                child: Text(
                  '$score',
                  style: TextStyle(
                    color: fg.withValues(alpha: 0.9),
                    fontWeight: FontWeight.w800,
                    fontSize: 12,
                  ),
                ),
              ),
              if (cellRisks.isNotEmpty)
                Wrap(
                  spacing: 2,
                  runSpacing: 2,
                  alignment: WrapAlignment.center,
                  children: [
                    for (final r in cellRisks.take(3))
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 4, vertical: 1),
                        decoration: BoxDecoration(
                          color: Colors.black.withValues(alpha: 0.65),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          r.kodeRisiko,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 9,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    if (cellRisks.length > 3)
                      Text(
                        '+${cellRisks.length - 3}',
                        style: TextStyle(
                          color: fg,
                          fontSize: 9,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                  ],
                )
              else
                const SizedBox(height: 12),
            ],
          ),
        ),
      ),
    );
  }

  Widget _legendItem(String label, Color color) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(3),
          ),
        ),
        const SizedBox(width: 5),
        Text(label, style: const TextStyle(fontSize: 11)),
      ],
    );
  }

  void _showCellRisksDialog(
    BuildContext context,
    int k,
    int d,
    int score,
    List<RiskItem> cellRisks,
  ) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Row(
          children: [
            Expanded(child: Text('Risiko (K=$k, D=$d)')),
            RiskScoreBadge(score: score),
          ],
        ),
        content: SizedBox(
          width: 460,
          child: ListView.separated(
            shrinkWrap: true,
            itemCount: cellRisks.length,
            separatorBuilder: (_, __) => const Divider(),
            itemBuilder: (_, i) {
              final r = cellRisks[i];
              return ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(
                  '${r.kodeRisiko} — ${r.pernyataanRisiko}',
                  style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
                ),
                subtitle: Text(
                  '${r.category.label} • Pemilik: ${r.pemilikRisiko}\nRTP: ${r.rencanaTindakPengendalian.isEmpty ? "-" : r.rencanaTindakPengendalian}',
                  style: const TextStyle(fontSize: 12),
                ),
              );
            },
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Tutup'),
          ),
        ],
      ),
    );
  }

  void _showCriteriaDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Pedoman Kriteria Kemungkinan & Dampak (BPKP)'),
        content: SizedBox(
          width: 680,
          height: 460,
          child: DefaultTabController(
            length: 2,
            child: Column(
              children: [
                const TabBar(
                  tabs: [
                    Tab(text: 'Kriteria Kemungkinan (1–5)'),
                    Tab(text: 'Kriteria Dampak (1–5)'),
                  ],
                ),
                Expanded(
                  child: TabBarView(
                    children: [
                      ListView(
                        padding: const EdgeInsets.only(top: 12),
                        children: BpkpConstants.likelihoodCriteria.map((c) {
                          return Card(
                            margin: const EdgeInsets.only(bottom: 8),
                            child: ListTile(
                              leading: CircleAvatar(child: Text(c['level']!)),
                              title: Text(
                                c['label']!,
                                style: const TextStyle(fontWeight: FontWeight.w700),
                              ),
                              subtitle: Text(
                                'Persentase: ${c['persentase']}\nFrekuensi: ${c['frekuensi']}\nToleransi Rendah: ${c['toleransi']}',
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                      ListView(
                        padding: const EdgeInsets.only(top: 12),
                        children: BpkpConstants.impactCriteria.map((area) {
                          final levels = area['levels'] as List<String>;
                          return Card(
                            margin: const EdgeInsets.only(bottom: 10),
                            child: Padding(
                              padding: const EdgeInsets.all(12),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    area['area'] as String,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w700,
                                      fontSize: 14,
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  for (var i = 0; i < levels.length; i++)
                                    Padding(
                                      padding: const EdgeInsets.only(bottom: 4),
                                      child: Text(
                                        '${i + 1}. ${BpkpConstants.impactLabels[i + 1]}: ${levels[i]}',
                                        style: const TextStyle(fontSize: 12),
                                      ),
                                    ),
                                ],
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Tutup'),
          ),
        ],
      ),
    );
  }
}
