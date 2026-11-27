import 'package:flutter/material.dart';
import '../../core/constants/bpkp_constants.dart';
import '../../core/utils/risk_calculator.dart';
import '../../data/normalized/normalized_models.dart';
import '../../state/normalized_mr_provider.dart';
import '../widgets/common_widgets.dart';

/// Peta Risiko 5x5 dalam format TABEL resmi BPKP / Perbup 8a/2026
/// dengan filter 3 Tipe (RSP/RSO/ROO/Fraud/Kemitraan/Semua) & toggle Saat Ini vs Target Residual.
class NormalizedHeatmapWidget extends StatefulWidget {
  final NormalizedMrProvider provider;
  final String periodeMrId;

  const NormalizedHeatmapWidget({
    super.key,
    required this.provider,
    required this.periodeMrId,
  });

  @override
  State<NormalizedHeatmapWidget> createState() =>
      _NormalizedHeatmapWidgetState();
}

class _NormalizedHeatmapWidgetState extends State<NormalizedHeatmapWidget> {
  TipeRisiko? _filterTipe;
  bool _showResidual = false;

  @override
  Widget build(BuildContext context) {
    final prov = widget.provider;
    final appetite = prov.activeTahun.seleraRisiko;
    final risks = prov.risikoForPeriode(widget.periodeMrId, tipe: _filterTipe);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Wrap(
              spacing: 12,
              runSpacing: 8,
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _showResidual
                          ? 'Matriks Peta Risiko Target Residual (5×5)'
                          : 'Matriks Peta Risiko Saat Ini (5×5 BPKP / SNI ISO 31000)',
                      style: const TextStyle(
                          fontSize: 16, fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 2),
                    const Text(
                      'Klik sel pada tabel untuk melihat daftar risiko di posisi tersebut',
                      style: TextStyle(fontSize: 12, color: Colors.black54),
                    ),
                  ],
                ),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    SizedBox(
                      width: 210,
                      child: DropdownButtonFormField<TipeRisiko?>(
                        initialValue: _filterTipe,
                        isExpanded: true,
                        decoration: const InputDecoration(
                          labelText: 'Filter Jenis Peta',
                          contentPadding:
                              EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                        ),
                        items: const [
                          DropdownMenuItem(
                              value: null, child: Text('Semua Risiko')),
                          DropdownMenuItem(
                              value: TipeRisiko.rsp,
                              child: Text('Strategis Pemda (RSP)')),
                          DropdownMenuItem(
                              value: TipeRisiko.rso,
                              child: Text('Strategis OPD (RSO)')),
                          DropdownMenuItem(
                              value: TipeRisiko.roo,
                              child: Text('Operasional OPD (ROO)')),
                          DropdownMenuItem(
                              value: TipeRisiko.fraud,
                              child: Text('Risiko Fraud (FRD)')),
                          DropdownMenuItem(
                              value: TipeRisiko.kemitraan,
                              child: Text('Risiko Kemitraan (KMT)')),
                        ],
                        onChanged: (v) => setState(() => _filterTipe = v),
                      ),
                    ),
                    SegmentedButton<bool>(
                      segments: const [
                        ButtonSegment(value: false, label: Text('Saat Ini')),
                        ButtonSegment(value: true, label: Text('Residual')),
                      ],
                      selected: {_showResidual},
                      onSelectionChanged: (s) =>
                          setState(() => _showResidual = s.first),
                      style: const ButtonStyle(
                          visualDensity: VisualDensity.compact),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 16),

            // TABEL MATRIKS 5x5 RESMI BPKP
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: SizedBox(
                width: 760,
                child: Column(
                  children: [
                    // Baris Banner Header "Level Dampak"
                    Table(
                      border: TableBorder.all(
                          color: Colors.grey.shade400, width: 1),
                      columnWidths: const {
                        0: FixedColumnWidth(185),
                        1: FlexColumnWidth(5),
                      },
                      children: [
                        TableRow(
                          decoration:
                              const BoxDecoration(color: Color(0xFF0F3D6E)),
                          children: [
                            const Padding(
                              padding: EdgeInsets.all(10),
                              child: Text(
                                'MATRIKS ANALISIS RISIKO\n5 × 5',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w800,
                                  fontSize: 12,
                                ),
                              ),
                            ),
                            const Padding(
                              padding: EdgeInsets.all(10),
                              child: Text(
                                'LEVEL DAMPAK / KONSEKUENSI',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w800,
                                  fontSize: 12,
                                  letterSpacing: 0.6,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),

                    // Tabel Utama (Kolom Kemungkinan + 5 Kolom Dampak)
                    Table(
                      border: TableBorder(
                        left: BorderSide(color: Colors.grey.shade400),
                        right: BorderSide(color: Colors.grey.shade400),
                        bottom: BorderSide(color: Colors.grey.shade400),
                        horizontalInside:
                            BorderSide(color: Colors.grey.shade400),
                        verticalInside: BorderSide(color: Colors.grey.shade400),
                      ),
                      columnWidths: const {
                        0: FixedColumnWidth(145),
                        1: FixedColumnWidth(40),
                        2: FlexColumnWidth(1),
                        3: FlexColumnWidth(1),
                        4: FlexColumnWidth(1),
                        5: FlexColumnWidth(1),
                        6: FlexColumnWidth(1),
                      },
                      defaultVerticalAlignment:
                          TableCellVerticalAlignment.middle,
                      children: [
                        // Sub-Header Angka & Label Dampak 1..5
                        TableRow(
                          decoration:
                              const BoxDecoration(color: Color(0xFFE2E8F0)),
                          children: [
                            const Padding(
                              padding: EdgeInsets.all(8),
                              child: Text(
                                'Level Kemungkinan',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                    fontWeight: FontWeight.w700, fontSize: 11),
                              ),
                            ),
                            const Padding(
                              padding: EdgeInsets.all(8),
                              child: Text(
                                'Skala',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                    fontWeight: FontWeight.w700, fontSize: 10),
                              ),
                            ),
                            for (int d = 1; d <= 5; d++)
                              Padding(
                                padding: const EdgeInsets.symmetric(
                                    vertical: 8, horizontal: 4),
                                child: Column(
                                  children: [
                                    Text(
                                      '$d',
                                      style: const TextStyle(
                                          fontWeight: FontWeight.w800,
                                          fontSize: 13),
                                    ),
                                    Text(
                                      BpkpConstants.impactLabels[d]!,
                                      textAlign: TextAlign.center,
                                      style: const TextStyle(
                                          fontSize: 10,
                                          fontWeight: FontWeight.w600),
                                    ),
                                  ],
                                ),
                              ),
                          ],
                        ),

                        // 5 Baris Kemungkinan (5 turun ke 1)
                        for (int k = 5; k >= 1; k--)
                          TableRow(
                            children: [
                              Container(
                                color: const Color(0xFFF8FAFC),
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 10, vertical: 14),
                                child: Text(
                                  BpkpConstants.likelihoodLabels[k]!,
                                  style: const TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w700),
                                ),
                              ),
                              Container(
                                color: const Color(0xFFF1F5F9),
                                alignment: Alignment.center,
                                padding:
                                    const EdgeInsets.symmetric(vertical: 14),
                                child: Text(
                                  '$k',
                                  style: const TextStyle(
                                      fontWeight: FontWeight.w800,
                                      fontSize: 13),
                                ),
                              ),
                              for (int d = 1; d <= 5; d++)
                                _buildTableCell(
                                    context, prov, risks, k, d, appetite),
                            ],
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 14),

            // Tabel Legenda Ringkas
            Wrap(
              spacing: 12,
              runSpacing: 6,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                _legendBox('Sangat Tinggi (20–25)', const Color(0xFFD32F2F)),
                _legendBox('Tinggi (16–19)', const Color(0xFFF57C00)),
                _legendBox('Sedang (12–15)', const Color(0xFFFBC02D)),
                _legendBox('Rendah (6–11)', const Color(0xFF388E3C)),
                _legendBox('Sangat Rendah (1–5)', const Color(0xFF1976D2)),
                Chip(
                  visualDensity: VisualDensity.compact,
                  avatar:
                      const Icon(Icons.flag, size: 14, color: Colors.purple),
                  label: Text(
                    'Batas Selera Risiko: ≥ $appetite (Dimitigasi)',
                    style: const TextStyle(
                        fontSize: 11, fontWeight: FontWeight.w700),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTableCell(
    BuildContext context,
    NormalizedMrProvider prov,
    List<RisikoRecord> risks,
    int k,
    int d,
    int appetite,
  ) {
    final score = RiskCalculator.calculateScore(k, d);
    final bg = BpkpConstants.colorForScore(score);
    final fg = BpkpConstants.textColorForScore(score);
    final cellRisks = risks.where((r) {
      if (_showResidual) {
        final rtp = prov.rtpForRisiko(r.id).firstOrNull;
        final rk = rtp?.targetKResidual ?? r.skalaKemungkinan;
        final rd = rtp?.targetDResidual ?? r.skalaDampak;
        return rk == k && rd == d;
      }
      return r.skalaKemungkinan == k && r.skalaDampak == d;
    }).toList();

    return InkWell(
      onTap: cellRisks.isEmpty
          ? null
          : () => showDialog(
                context: context,
                builder: (_) => AlertDialog(
                  title: Row(
                    children: [
                      Expanded(child: Text('Detail Sel Peta (K=$k, D=$d)')),
                      RiskScoreBadge(score: score),
                    ],
                  ),
                  content: SizedBox(
                    width: 480,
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
                            style: const TextStyle(
                                fontWeight: FontWeight.w700, fontSize: 13),
                          ),
                          subtitle: Text(
                            '${r.tipeRisiko.label}\nPemilik: ${prov.unitName(r.pemilikUnitId)}',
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
              ),
      child: Container(
        constraints: const BoxConstraints(minHeight: 64),
        color: bg,
        padding: const EdgeInsets.all(6),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              '$score',
              style: TextStyle(
                color: fg,
                fontWeight: FontWeight.w800,
                fontSize: 14,
              ),
            ),
            if (cellRisks.isNotEmpty) ...[
              const SizedBox(height: 4),
              Wrap(
                spacing: 3,
                runSpacing: 3,
                alignment: WrapAlignment.center,
                children: [
                  for (final r in cellRisks.take(4))
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 5, vertical: 1),
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.72),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        r.kodeRisiko,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 9.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  if (cellRisks.length > 4)
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 4, vertical: 1),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.85),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        '+${cellRisks.length - 4}',
                        style: const TextStyle(
                          color: Colors.black87,
                          fontSize: 9,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _legendBox(String label, Color color) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 14,
          height: 14,
          decoration: BoxDecoration(
            color: color,
            border: Border.all(color: Colors.black26),
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(width: 5),
        Text(label, style: const TextStyle(fontSize: 11)),
      ],
    );
  }
}
