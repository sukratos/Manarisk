import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';
import '../../core/constants/bpkp_constants.dart';
import '../../core/utils/risk_calculator.dart';
import '../../data/normalized/normalized_models.dart';
import '../../state/normalized_mr_provider.dart';
import '../widgets/common_widgets.dart';
import 'normalized_heatmap.dart';

/// Modul 3–5: Analisis Risiko, Evaluasi Risiko (Form 5 Auto-Filter >= 12), & Penanganan Risiko (Form 7 RTP + Residual)
class NormAnalisisEvaluasiScreen extends StatelessWidget {
  final int initialTab;

  const NormAnalisisEvaluasiScreen({super.key, this.initialTab = 0});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      key: ValueKey(initialTab),
      length: 4,
      initialIndex: initialTab.clamp(0, 3),
      child: const Column(
        children: [
          Material(
            color: Colors.white,
            child: TabBar(
              isScrollable: true,
              tabs: [
                Tab(text: 'Analisis Risiko (KKKA & Form 4)'),
                Tab(text: 'Peta Risiko (5×5)'),
                Tab(text: 'Evaluasi Risiko (Form 5 Prioritas)'),
                Tab(text: 'Penanganan Risiko (Form 7 RTP)'),
              ],
            ),
          ),
          Expanded(
            child: TabBarView(
              children: [
                _KkkaForm4Tab(),
                _PetaTab(),
                _Form5EvaluasiTab(),
                _Form7PerlakuanTab(),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _KkkaForm4Tab extends StatelessWidget {
  const _KkkaForm4Tab();

  @override
  Widget build(BuildContext context) {
    final prov = context.watch<NormalizedMrProvider>();
    final per = prov.activePeriodeMr;
    final risks = prov.risikoForPeriode(per.id);
    final resp = prov.fgdRespondenForPeriode(per.id);
    final canEdit = prov.canEditOpdData;

    if (risks.isEmpty) {
      return const EmptyStateCard(
        icon: Icons.analytics_outlined,
        title: 'Belum ada risiko untuk dianalisis',
        subtitle: 'Tambahkan risiko pada menu Register Risiko terlebih dahulu.',
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: risks.length,
      separatorBuilder: (_, __) => const SizedBox(height: 12),
      itemBuilder: (_, i) => _KkkaMatrixRiskCard(
        risiko: risks[i],
        responden: resp,
        canEdit: canEdit,
        initiallyExpanded: i == 0,
      ),
    );
  }
}

class _KkkaMatrixRiskCard extends StatefulWidget {
  final RisikoRecord risiko;
  final List<FgdResponden> responden;
  final bool canEdit;
  final bool initiallyExpanded;

  const _KkkaMatrixRiskCard({
    required this.risiko,
    required this.responden,
    required this.canEdit,
    required this.initiallyExpanded,
  });

  @override
  State<_KkkaMatrixRiskCard> createState() => _KkkaMatrixRiskCardState();
}

class _KkkaMatrixRiskCardState extends State<_KkkaMatrixRiskCard> {
  late bool _expanded;
  int _activeRespIdx = 0;
  bool _autoAdvance = true;

  @override
  void initState() {
    super.initState();
    _expanded = widget.initiallyExpanded;
  }

  Color _scoreBg(int score) {
    if (score >= 20) return const Color(0xFFD32F2F);
    if (score >= 16) return const Color(0xFFF57C00);
    if (score >= 12) return const Color(0xFFFBC02D);
    if (score >= 6) return const Color(0xFF388E3C);
    return const Color(0xFF1976D2);
  }

  Color _scoreFg(int score) =>
      score >= 12 && score < 16 ? const Color(0xFF1E293B) : Colors.white;

  @override
  Widget build(BuildContext context) {
    final prov = context.watch<NormalizedMrProvider>();
    final r = widget.risiko;
    final resp = widget.responden;
    if (resp.isEmpty) return const SizedBox.shrink();
    final safeIdx = _activeRespIdx.clamp(0, resp.length - 1);
    final activeResp = resp[safeIdx];

    // Map setiap sel (k, d) -> daftar label responden ['R1', 'R3', ...]
    final cellVotes = <(int, int), List<String>>{};
    for (final p in resp) {
      final n = prov.getFgdNilai(r.id, p.id);
      final k = n?.nilaiKemungkinan ?? r.skalaKemungkinan;
      final d = n?.nilaiDampak ?? r.skalaDampak;
      cellVotes.putIfAbsent((k, d), () => []).add('R${p.urutan}');
    }

    final activeVal = prov.getFgdNilai(r.id, activeResp.id);
    final activeK = activeVal?.nilaiKemungkinan ?? r.skalaKemungkinan;
    final activeD = activeVal?.nilaiDampak ?? r.skalaDampak;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header Risiko
            Row(
              children: [
                StatusChip(label: r.kodeRisiko, color: const Color(0xFF0F3D6E)),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    r.pernyataanRisiko,
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
                const SizedBox(width: 8),
                RiskScoreBadge(score: r.skorRisiko),
                const SizedBox(width: 6),
                TextButton.icon(
                  onPressed: () => setState(() => _expanded = !_expanded),
                  icon: Icon(
                    _expanded ? Icons.expand_less : Icons.grid_on_outlined,
                    size: 18,
                  ),
                  label: Text(
                    _expanded ? 'Tutup Matriks' : 'Matriks 5×5',
                    style: const TextStyle(fontSize: 12),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              'Modus Kemungkinan: ${r.skalaKemungkinan} (${BpkpConstants.likelihoodLabels[r.skalaKemungkinan]}) • '
              'Modus Dampak: ${r.skalaDampak} (${BpkpConstants.impactLabels[r.skalaDampak]})',
              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 10),

            // Baris Responden R1 s.d. R6 (klik untuk pilih & buka matriks 5x5)
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: List.generate(resp.length, (idx) {
                final p = resp[idx];
                final n = prov.getFgdNilai(r.id, p.id);
                final k = n?.nilaiKemungkinan ?? r.skalaKemungkinan;
                final d = n?.nilaiDampak ?? r.skalaDampak;
                final s = RiskCalculator.calculateScore(k, d);
                final isSelected = _expanded && idx == safeIdx;
                final bg = _scoreBg(s);
                final fg = _scoreFg(s);

                return InkWell(
                  borderRadius: BorderRadius.circular(8),
                  onTap: () => setState(() {
                    _activeRespIdx = idx;
                    _expanded = true;
                  }),
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? const Color(0xFF0F3D6E)
                          : const Color(0xFFF8FAFC),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: isSelected
                            ? const Color(0xFF0F3D6E)
                            : Colors.grey.shade300,
                        width: isSelected ? 2 : 1,
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'R${p.urutan}',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w800,
                            color: isSelected
                                ? Colors.white
                                : const Color(0xFF0F3D6E),
                          ),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          'K$k·D$d',
                          style: TextStyle(
                            fontSize: 11,
                            color: isSelected ? Colors.white70 : Colors.black54,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: bg,
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            '$s',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w800,
                              color: fg,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }),
            ),

            // Matriks 5x5 Interaktif untuk Input R1..R6
            if (_expanded) ...[
              const SizedBox(height: 12),
              const Divider(height: 1),
              const SizedBox(height: 10),
              Wrap(
                spacing: 12,
                runSpacing: 6,
                crossAxisAlignment: WrapCrossAlignment.center,
                alignment: WrapAlignment.spaceBetween,
                children: [
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.touch_app_outlined,
                          size: 16, color: Color(0xFF0F3D6E)),
                      const SizedBox(width: 6),
                      Text(
                        widget.canEdit
                            ? 'Klik sel pada Matriks 5×5 untuk mengisi nilai R${activeResp.urutan} (saat ini K$activeK · D$activeD)'
                            : 'Tampilan Matriks 5×5 FGD R1–R${resp.length} (Mode Baca)',
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF0F3D6E),
                        ),
                      ),
                    ],
                  ),
                  if (widget.canEdit)
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Checkbox(
                          value: _autoAdvance,
                          visualDensity: VisualDensity.compact,
                          onChanged: (v) =>
                              setState(() => _autoAdvance = v ?? true),
                        ),
                        const Text(
                          'Otomatis lanjut ke R berikutnya',
                          style: TextStyle(fontSize: 11),
                        ),
                      ],
                    ),
                ],
              ),
              const SizedBox(height: 8),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(minWidth: 580, maxWidth: 780),
                  child: Table(
                    border: TableBorder.all(
                      color: const Color(0xFF94A3B8),
                      width: 1,
                    ),
                    defaultVerticalAlignment: TableCellVerticalAlignment.middle,
                    columnWidths: const {
                      0: FixedColumnWidth(138),
                      1: FlexColumnWidth(),
                      2: FlexColumnWidth(),
                      3: FlexColumnWidth(),
                      4: FlexColumnWidth(),
                      5: FlexColumnWidth(),
                    },
                    children: [
                      // Header Dampak (D1..D5)
                      TableRow(
                        decoration:
                            const BoxDecoration(color: Color(0xFF0F3D6E)),
                        children: [
                          const Padding(
                            padding: EdgeInsets.all(6),
                            child: Text(
                              'Kemungkinan \\ Dampak',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 10,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                          for (var d = 1; d <= 5; d++)
                            Padding(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 4, vertical: 6),
                              child: Column(
                                children: [
                                  Text(
                                    'D$d',
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 11,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                  Text(
                                    BpkpConstants.impactLabels[d] ?? '',
                                    textAlign: TextAlign.center,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      color: Colors.white70,
                                      fontSize: 9,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                        ],
                      ),
                      // Baris Kemungkinan K5 (atas) s.d. K1 (bawah)
                      for (var k = 5; k >= 1; k--)
                        TableRow(
                          children: [
                            Container(
                              color: const Color(0xFFF1F5F9),
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 6, vertical: 8),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'K$k',
                                    style: const TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w800,
                                      color: Color(0xFF0F3D6E),
                                    ),
                                  ),
                                  Text(
                                    BpkpConstants.likelihoodLabels[k] ?? '',
                                    style: const TextStyle(
                                      fontSize: 9.5,
                                      color: Color(0xFF475569),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            for (var d = 1; d <= 5; d++)
                              _buildMatrixCell(
                                prov: prov,
                                risiko: r,
                                k: k,
                                d: d,
                                activeResp: activeResp,
                                respCount: resp.length,
                                isActiveSelection: k == activeK && d == activeD,
                                isModus: k == r.skalaKemungkinan &&
                                    d == r.skalaDampak,
                                voters: cellVotes[(k, d)] ?? const [],
                              ),
                          ],
                        ),
                    ],
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildMatrixCell({
    required NormalizedMrProvider prov,
    required RisikoRecord risiko,
    required int k,
    required int d,
    required FgdResponden activeResp,
    required int respCount,
    required bool isActiveSelection,
    required bool isModus,
    required List<String> voters,
  }) {
    final score = RiskCalculator.calculateScore(k, d);
    final bg = _scoreBg(score);
    final fg = _scoreFg(score);

    return InkWell(
      onTap: widget.canEdit
          ? () async {
              await prov.setFgdNilai(
                risikoId: risiko.id,
                respondenId: activeResp.id,
                kemungkinan: k,
                dampak: d,
              );
              if (_autoAdvance && mounted) {
                setState(() {
                  _activeRespIdx = (_activeRespIdx + 1) % respCount;
                });
              }
            }
          : null,
      child: Container(
        constraints: const BoxConstraints(minHeight: 52),
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(
          color: bg.withValues(alpha: isActiveSelection ? 1.0 : 0.88),
          border: isActiveSelection
              ? Border.all(color: const Color(0xFF0F172A), width: 2.5)
              : null,
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  '$score',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w900,
                    color: fg,
                  ),
                ),
                if (isModus) ...[
                  const SizedBox(width: 3),
                  Icon(Icons.star, size: 12, color: fg),
                ],
              ],
            ),
            if (voters.isNotEmpty) ...[
              const SizedBox(height: 3),
              Wrap(
                spacing: 2,
                runSpacing: 2,
                alignment: WrapAlignment.center,
                children: voters.map((v) {
                  final isCurrent = v == 'R${activeResp.urutan}';
                  return Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
                    decoration: BoxDecoration(
                      color: isCurrent
                          ? const Color(0xFF0F172A)
                          : Colors.white.withValues(alpha: 0.9),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(
                      v,
                      style: TextStyle(
                        fontSize: 9,
                        fontWeight: FontWeight.w800,
                        color: isCurrent
                            ? Colors.white
                            : const Color(0xFF0F172A),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _PetaTab extends StatelessWidget {
  const _PetaTab();

  @override
  Widget build(BuildContext context) {
    final prov = context.watch<NormalizedMrProvider>();
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        NormalizedHeatmapWidget(
          provider: prov,
          periodeMrId: prov.activePeriodeMr.id,
        ),
      ],
    );
  }
}

class _Form5EvaluasiTab extends StatelessWidget {
  const _Form5EvaluasiTab();

  @override
  Widget build(BuildContext context) {
    final prov = context.watch<NormalizedMrProvider>();
    final per = prov.activePeriodeMr;
    final appetite = prov.activeTahun.seleraRisiko;
    final priority = prov.priorityRisksForPeriode(per.id, includeFraudKemitraan: true);
    final accepted = prov.acceptedRisksForPeriode(per.id);
    final canEdit = prov.canEditOpdData;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          color: const Color(0xFFECFDF5),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                const Icon(Icons.verified_user, color: Color(0xFF047857)),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Validasi Otomatis Anti-Temuan Inspektorat: Form 5 HANYA memuat risiko dengan skor ≥ $appetite (${priority.length} risiko). Sebanyak ${accepted.length} risiko skor 1–${appetite - 1} otomatis disaring keluar (Diterima).',
                    style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        for (var i = 0; i < priority.length; i++) ...[
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      CircleAvatar(
                        radius: 15,
                        backgroundColor: const Color(0xFFD32F2F),
                        foregroundColor: Colors.white,
                        child: Text('#${i + 1}',
                            style: const TextStyle(
                                fontSize: 11, fontWeight: FontWeight.w800)),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          '${priority[i].kodeRisiko} — ${priority[i].pernyataanRisiko}',
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                      ),
                      RiskScoreBadge(score: priority[i].skorRisiko),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Pemilik: ${prov.unitName(priority[i].pemilikUnitId)} • Sebab: ${priority[i].uraianSebab}',
                    style: TextStyle(fontSize: 12, color: Colors.grey.shade700),
                  ),
                  const SizedBox(height: 8),
                  Align(
                    alignment: Alignment.centerRight,
                    child: SizedBox(
                      width: 220,
                      child: DropdownButtonFormField<String>(
                        initialValue: priority[i].opsiPerlakuan,
                        decoration: const InputDecoration(
                          labelText: 'Opsi Perlakuan (ISO 31000)',
                          contentPadding:
                              EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                        ),
                        items: const [
                          DropdownMenuItem(value: 'Mitigasi', child: Text('Mitigasi (Kurangi)')),
                          DropdownMenuItem(value: 'Hindari', child: Text('Hindari (Avoid)')),
                          DropdownMenuItem(value: 'Bagi', child: Text('Bagi (Transfer)')),
                          DropdownMenuItem(value: 'Terima', child: Text('Terima (Accept)')),
                        ],
                        onChanged: canEdit
                            ? (v) {
                                if (v == null) return;
                                priority[i].opsiPerlakuan = v;
                                prov.upsertRisiko(priority[i]);
                              }
                            : null,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 10),
        ],
      ],
    );
  }
}

class _Form7PerlakuanTab extends StatelessWidget {
  const _Form7PerlakuanTab();

  @override
  Widget build(BuildContext context) {
    final prov = context.watch<NormalizedMrProvider>();
    final per = prov.activePeriodeMr;
    final priority = prov.priorityRisksForPeriode(per.id, includeFraudKemitraan: true);
    final canEdit = prov.canEditOpdData;

    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: priority.length,
      separatorBuilder: (_, __) => const SizedBox(height: 10),
      itemBuilder: (context, i) {
        final r = priority[i];
        final rtps = prov.rtpForRisiko(r.id);
        return Card(
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    StatusChip(label: r.kodeRisiko, color: const Color(0xFF0F3D6E)),
                    const SizedBox(width: 8),
                    RiskScoreBadge(score: r.skorRisiko),
                    const Spacer(),
                    if (canEdit)
                      FilledButton.tonalIcon(
                        onPressed: () => _showRtpDialog(context, prov, r, null),
                        icon: const Icon(Icons.add, size: 16),
                        label: const Text('Tambah RTP'),
                      ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(r.pernyataanRisiko,
                    style: const TextStyle(fontWeight: FontWeight.w700)),
                const Divider(),
                if (rtps.isEmpty)
                  const Text('Belum ada RTP untuk risiko prioritas ini.',
                      style: TextStyle(color: Colors.red, fontSize: 12))
                else
                  ...rtps.map((rtp) => ListTile(
                        contentPadding: EdgeInsets.zero,
                        title: Text(rtp.rencanaTindak,
                            style: const TextStyle(
                                fontWeight: FontWeight.w600, fontSize: 13)),
                        subtitle: Text(
                          'Celah: ${rtp.celahPengendalian}\nPJ: ${prov.unitName(rtp.pjUnitId)} • Target: ${rtp.targetWaktu} • Status: ${rtp.statusPelaksanaan}\nTarget Residual: K=${rtp.targetKResidual}, D=${rtp.targetDResidual} (Skor ${rtp.skorResidual})',
                          style: const TextStyle(fontSize: 12),
                        ),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            RiskScoreBadge(score: rtp.skorResidual, showLevel: false),
                            if (canEdit) ...[
                              IconButton(
                                icon: const Icon(Icons.edit_outlined, size: 18),
                                onPressed: () =>
                                    _showRtpDialog(context, prov, r, rtp),
                              ),
                              IconButton(
                                icon: const Icon(Icons.delete_outline,
                                    size: 18, color: Colors.red),
                                onPressed: () => prov.deleteRtp(rtp.id),
                              ),
                            ],
                          ],
                        ),
                      )),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showRtpDialog(
    BuildContext context,
    NormalizedMrProvider prov,
    RisikoRecord risiko,
    RtpRecord? existing,
  ) {
    final units = prov.unitsForOpd(prov.activeOpd.id);
    final celahCtrl = TextEditingController(text: existing?.celahPengendalian ?? '');
    final rtpCtrl = TextEditingController(text: existing?.rencanaTindak ?? '');
    final waktuCtrl = TextEditingController(text: existing?.targetWaktu ?? '12 Bulan');
    String? pjId = existing?.pjUnitId ?? risiko.pemilikUnitId;
    String status = existing?.statusPelaksanaan ?? 'Berjalan';
    int resK = existing?.targetKResidual ?? 2;
    int resD = existing?.targetDResidual ?? 2;

    showDialog(
      context: context,
      builder: (_) => StatefulBuilder(
        builder: (ctx, setState) => AlertDialog(
          title: Text('RTP untuk ${risiko.kodeRisiko}'),
          content: SizedBox(
            width: 500,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                      controller: celahCtrl,
                      maxLines: 2,
                      decoration: const InputDecoration(labelText: 'Celah Pengendalian')),
                  const SizedBox(height: 10),
                  TextField(
                      controller: rtpCtrl,
                      maxLines: 3,
                      decoration: const InputDecoration(
                          labelText: 'Rencana Tindak Pengendalian (RTP) *')),
                  const SizedBox(height: 10),
                  DropdownButtonFormField<String?>(
                    initialValue: units.any((u) => u.id == pjId) ? pjId : null,
                    decoration: const InputDecoration(labelText: 'Penanggung Jawab'),
                    items: units
                        .map((u) => DropdownMenuItem<String?>(
                            value: u.id, child: Text(u.namaUnit)))
                        .toList(),
                    onChanged: (v) => setState(() => pjId = v),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                            controller: waktuCtrl,
                            decoration: const InputDecoration(labelText: 'Target Waktu')),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: DropdownButtonFormField<String>(
                          initialValue: status,
                          decoration: const InputDecoration(labelText: 'Status'),
                          items: const [
                            DropdownMenuItem(value: 'Belum Mulai', child: Text('Belum Mulai')),
                            DropdownMenuItem(value: 'Berjalan', child: Text('Berjalan')),
                            DropdownMenuItem(value: 'Selesai', child: Text('Selesai')),
                          ],
                          onChanged: (v) => setState(() => status = v ?? 'Berjalan'),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: DropdownButtonFormField<int>(
                          initialValue: resK,
                          decoration: const InputDecoration(labelText: 'Target K Residual'),
                          items: [1, 2, 3, 4, 5]
                              .map((v) => DropdownMenuItem(value: v, child: Text('$v')))
                              .toList(),
                          onChanged: (v) => setState(() => resK = v ?? 2),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: DropdownButtonFormField<int>(
                          initialValue: resD,
                          decoration: const InputDecoration(labelText: 'Target D Residual'),
                          items: [1, 2, 3, 4, 5]
                              .map((v) => DropdownMenuItem(value: v, child: Text('$v')))
                              .toList(),
                          onChanged: (v) => setState(() => resD = v ?? 2),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Batal')),
            FilledButton(
              onPressed: () {
                if (rtpCtrl.text.trim().isEmpty) return;
                prov.upsertRtp(RtpRecord(
                  id: existing?.id ?? const Uuid().v4(),
                  risikoId: risiko.id,
                  celahPengendalian: celahCtrl.text.trim(),
                  rencanaTindak: rtpCtrl.text.trim(),
                  pjUnitId: pjId,
                  targetWaktu: waktuCtrl.text.trim(),
                  statusPelaksanaan: status,
                  targetKResidual: resK,
                  targetDResidual: resD,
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
