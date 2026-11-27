import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../data/normalized/normalized_models.dart';
import '../../state/normalized_mr_provider.dart';
import '../widgets/common_widgets.dart';
import 'normalized_heatmap.dart';

/// Dashboard Multi-OPD (Agregasi Pemda untuk Admin/Inspektorat + Ringkasan OPD Aktif).
class NormDashboardScreen extends StatelessWidget {
  final ValueChanged<int> onNavigate;

  const NormDashboardScreen({super.key, required this.onNavigate});

  @override
  Widget build(BuildContext context) {
    final prov = context.watch<NormalizedMrProvider>();
    final opd = prov.activeOpd;
    final thn = prov.activeTahun;
    final per = prov.activePeriodeMr;

    final allRisks = prov.risikoForPeriode(per.id);
    final priorityRisks = prov.priorityRisksForPeriode(per.id, includeFraudKemitraan: true);
    final acceptedRisks = prov.acceptedRisksForPeriode(per.id);
    final rtps = prov.priorityRtpsForPeriode(per.id);
    final reviuList = prov.reviuForPeriode(per.id);
    final pendingReviu = reviuList
        .where((r) =>
            r.statusTindakLanjut == 'Dalam Proses' ||
            r.statusTindakLanjut == 'Belum')
        .length;

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        // Banner OPD & Status
        Card(
          color: const Color(0xFF0F3D6E),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Wrap(
              spacing: 16,
              runSpacing: 12,
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${opd.namaOpd} — Tahun ${thn.tahun}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Kabupaten Lombok Tengah • ${opd.urusanPemerintahan} • Selera Risiko ≥ ${thn.seleraRisiko}',
                      style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.85),
                          fontSize: 13),
                    ),
                    if (opd.namaKepala.isNotEmpty)
                      Text(
                        '${opd.jabatanTtd}: ${opd.namaKepala} (NIP. ${opd.nipKepala})',
                        style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.78),
                            fontSize: 12),
                      ),
                  ],
                ),
                Chip(
                  backgroundColor: Colors.white,
                  label: Text(
                    'Role: ${prov.currentRole.label}',
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF0F3D6E),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),

        // KPI Cards
        LayoutBuilder(
          builder: (context, c) {
            final cols = c.maxWidth > 950
                ? 4
                : c.maxWidth > 560
                    ? 2
                    : 1;
            return GridView.count(
              crossAxisCount: cols,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
              childAspectRatio: cols == 1 ? 3.2 : 2.3,
              children: [
                KpiStatCard(
                  title: 'Total Register Risiko',
                  value: '${allRisks.length}',
                  subtitle: 'RSP, RSO, ROO, Fraud, Kemitraan',
                  icon: Icons.fact_check_outlined,
                  color: const Color(0xFF0F3D6E),
                ),
                KpiStatCard(
                  title: 'Risiko Prioritas (≥ ${thn.seleraRisiko})',
                  value: '${priorityRisks.length}',
                  subtitle: '${acceptedRisks.length} risiko skor 1–11 otomatis disaring',
                  icon: Icons.priority_high_rounded,
                  color: const Color(0xFFD32F2F),
                ),
                KpiStatCard(
                  title: 'Rencana Perlakuan (RTP)',
                  value: '${rtps.length}',
                  subtitle: 'Terhubung ke Form 8 & Form 9',
                  icon: Icons.playlist_add_check,
                  color: const Color(0xFF00796B),
                ),
                KpiStatCard(
                  title: 'Catatan Reviu Inspektorat',
                  value: '$pendingReviu / ${reviuList.length}',
                  subtitle: 'Pos perlu tindak lanjut OPD',
                  icon: Icons.gavel_outlined,
                  color: const Color(0xFFD97706),
                ),
              ],
            );
          },
        ),
        const SizedBox(height: 16),

        // Tabel Agregasi Seluruh OPD (Tampil bagi Admin Pemda & Reviewer Inspektorat)
        if (prov.currentRole != AppUserRole.operatorOpd) ...[
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Monitoring Agregasi Multi-OPD Kabupaten Lombok Tengah',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'Klik OPD untuk memeriksa detail pohon kinerja, register risiko, dan mengisi reviu Inspektorat.',
                    style: TextStyle(fontSize: 12, color: Colors.black54),
                  ),
                  const SizedBox(height: 12),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: DataTable(
                      columns: const [
                        DataColumn(label: Text('OPD')),
                        DataColumn(label: Text('Urusan')),
                        DataColumn(label: Text('Total Risiko')),
                        DataColumn(label: Text('Prioritas (≥12)')),
                        DataColumn(label: Text('RTP')),
                        DataColumn(label: Text('Aksi')),
                      ],
                      rows: prov.db.opdList.map((o) {
                        final p = prov.db.periodeMrList
                            .where((e) => e.opdId == o.id && e.tahunId == thn.id)
                            .firstOrNull;
                        final rCount =
                            p == null ? 0 : prov.risikoForPeriode(p.id).length;
                        final prCount = p == null
                            ? 0
                            : prov
                                .priorityRisksForPeriode(p.id,
                                    includeFraudKemitraan: true)
                                .length;
                        final rtpCount = p == null
                            ? 0
                            : prov.priorityRtpsForPeriode(p.id).length;
                        final isSelected = o.id == opd.id;
                        return DataRow(
                          selected: isSelected,
                          cells: [
                            DataCell(Text(o.namaOpd,
                                style: const TextStyle(
                                    fontWeight: FontWeight.w600))),
                            DataCell(Text(o.urusanPemerintahan)),
                            DataCell(Text('$rCount')),
                            DataCell(Text('$prCount')),
                            DataCell(Text('$rtpCount')),
                            DataCell(
                              FilledButton.tonal(
                                onPressed: () => prov.selectOpd(o.id),
                                child: Text(isSelected ? 'Aktif' : 'Buka OPD'),
                              ),
                            ),
                          ],
                        );
                      }).toList(),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
        ],

        // Peta Risiko 5x5 Interaktif
        NormalizedHeatmapWidget(provider: prov, periodeMrId: per.id),
      ],
    );
  }
}
