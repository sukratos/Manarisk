import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/bpkp_constants.dart';
import '../../data/models/risk_models.dart';
import '../../state/risk_provider.dart';
import '../widgets/common_widgets.dart';
import '../widgets/risk_heatmap_widget.dart';

class DashboardScreen extends StatelessWidget {
  final ValueChanged<int> onNavigate;

  const DashboardScreen({super.key, required this.onNavigate});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<RiskProvider>();
    final doc = provider.activeDoc;
    final p = doc.profile;
    final risks = provider.priorityRisks;
    final aboveAppetite = provider.aboveAppetiteRisks;
    final highestScore = risks.isEmpty ? 0 : risks.first.skorRisiko;

    int memadaiCount = 0;
    for (final su in BpkpConstants.ceeSubUnsur) {
      if (provider.getCeeSubUnsurPersepsiConclusion(su['code']!) == 'Memadai') {
        memadaiCount++;
      }
    }

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        // Banner Profil OPD
        Card(
          color: const Color(0xFF0F3D6E),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${p.namaOpd} • ${p.namaPemda}',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Tahun Penilaian ${p.tahunPenilaian} (${p.periode}) • Urusan: ${p.urusanPemerintahan}',
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.85),
                          fontSize: 13,
                        ),
                      ),
                      if (p.namaPimpinan.isNotEmpty) ...[
                        const SizedBox(height: 6),
                        Text(
                          'Pimpinan: ${p.namaPimpinan} (NIP. ${p.nipPimpinan})',
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.78),
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                FilledButton.tonalIcon(
                  onPressed: () => _showEditProfileDialog(context, provider),
                  icon: const Icon(Icons.edit_outlined, size: 18),
                  label: const Text('Edit Profil'),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),

        // KPI Cards responsif
        LayoutBuilder(
          builder: (context, constraints) {
            final crossCount = constraints.maxWidth > 950
                ? 4
                : constraints.maxWidth > 560
                    ? 2
                    : 1;
            return GridView.count(
              crossAxisCount: crossCount,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
              childAspectRatio: crossCount == 1 ? 3.2 : 2.3,
              children: [
                KpiStatCard(
                  title: 'Total Risiko Teridentifikasi',
                  value: '${risks.length}',
                  subtitle: 'Form 3.a / 3.b / 3.c',
                  icon: Icons.warning_amber_rounded,
                  color: const Color(0xFF0F3D6E),
                ),
                KpiStatCard(
                  title: 'Melampaui Selera Risiko',
                  value: '${aboveAppetite.length}',
                  subtitle: 'Skor ≥ ${p.seleraRisiko} (Prioritas RTP)',
                  icon: Icons.priority_high_rounded,
                  color: const Color(0xFFD32F2F),
                ),
                KpiStatCard(
                  title: 'Skor Risiko Tertinggi',
                  value: highestScore == 0 ? '-' : '$highestScore / 25',
                  subtitle: highestScore == 0
                      ? 'Belum ada risiko'
                      : BpkpConstants.levelNameForScore(highestScore),
                  icon: Icons.analytics_outlined,
                  color: highestScore == 0
                      ? Colors.grey
                      : BpkpConstants.colorForScore(highestScore),
                ),
                KpiStatCard(
                  title: 'Lingkungan Pengendalian (CEE)',
                  value: '$memadaiCount / 8',
                  subtitle: 'Sub-unsur Persepsi Memadai',
                  icon: Icons.verified_user_outlined,
                  color: const Color(0xFF00796B),
                ),
              ],
            );
          },
        ),
        const SizedBox(height: 16),

        // Alur Proses Manajemen Risiko SNI ISO 31000:2018
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Siklus Proses Manajemen Risiko (SNI ISO 31000:2018)',
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 10),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      _stageChip(
                        step: '1',
                        title: 'Lingkup, Konteks & Kriteria',
                        subtitle: 'Form 1 & 2',
                        onTap: () => onNavigate(2),
                      ),
                      const Icon(Icons.arrow_forward, size: 16, color: Colors.grey),
                      _stageChip(
                        step: '2A',
                        title: 'Identifikasi Risiko',
                        subtitle: '${risks.length} Risiko (Form 3)',
                        onTap: () => onNavigate(3),
                      ),
                      const Icon(Icons.arrow_forward, size: 16, color: Colors.grey),
                      _stageChip(
                        step: '2B',
                        title: 'Analisis Risiko',
                        subtitle: 'KKKA & Form 4',
                        onTap: () => onNavigate(4),
                      ),
                      const Icon(Icons.arrow_forward, size: 16, color: Colors.grey),
                      _stageChip(
                        step: '2C',
                        title: 'Evaluasi Risiko',
                        subtitle: '${aboveAppetite.length} Prioritas (Form 5)',
                        onTap: () => onNavigate(5),
                      ),
                      const Icon(Icons.arrow_forward, size: 16, color: Colors.grey),
                      _stageChip(
                        step: '3',
                        title: 'Perlakuan Risiko',
                        subtitle: 'RTP & Residual (Form 6–7)',
                        onTap: () => onNavigate(5),
                      ),
                      const Icon(Icons.arrow_forward, size: 16, color: Colors.grey),
                      _stageChip(
                        step: '4',
                        title: 'Komunikasi, Monev & Pelaporan',
                        subtitle: 'Form 8–10',
                        onTap: () => onNavigate(6),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),

        // Heatmap 5x5 Interaktif
        RiskHeatmapWidget(
          risks: risks,
          riskAppetite: p.seleraRisiko,
        ),
        const SizedBox(height: 16),

        // Daftar Risiko Prioritas Teratas
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Expanded(
                      child: Text(
                        'Risiko Prioritas Teratas (Form 5 & Form 7)',
                        style: TextStyle(
                            fontSize: 16, fontWeight: FontWeight.w700),
                      ),
                    ),
                    TextButton(
                      onPressed: () => onNavigate(5),
                      child: const Text('Kelola Prioritas & RTP →'),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                if (risks.isEmpty)
                  const EmptyStateCard(
                    icon: Icons.shield_outlined,
                    title: 'Belum ada risiko teridentifikasi',
                    subtitle: 'Mulai tambahkan risiko pada menu Identifikasi (Form 3).',
                  )
                else
                  ListView.separated(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: risks.take(6).length,
                    separatorBuilder: (_, __) => const Divider(height: 16),
                    itemBuilder: (_, i) {
                      final r = risks[i];
                      return ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: CircleAvatar(
                          backgroundColor:
                              BpkpConstants.colorForScore(r.skorRisiko),
                          foregroundColor:
                              BpkpConstants.textColorForScore(r.skorRisiko),
                          child: Text(
                            '${r.skorRisiko}',
                            style: const TextStyle(fontWeight: FontWeight.w800),
                          ),
                        ),
                        title: Text(
                          '${r.kodeRisiko} — ${r.pernyataanRisiko}',
                          style: const TextStyle(
                              fontWeight: FontWeight.w600, fontSize: 14),
                        ),
                        subtitle: Text(
                          '${r.category.label} • Pemilik: ${r.pemilikRisiko}\nRTP: ${r.rencanaTindakPengendalian.isEmpty ? "Belum diisi" : r.rencanaTindakPengendalian}',
                          style: const TextStyle(fontSize: 12),
                        ),
                        trailing: RiskScoreBadge(score: r.skorRisiko),
                      );
                    },
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _stageChip({
    required String step,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(
            color: const Color(0xFFF1F5F9),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: const Color(0xFFCBD5E1)),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              CircleAvatar(
                radius: 13,
                backgroundColor: const Color(0xFF0F3D6E),
                foregroundColor: Colors.white,
                child: Text(
                  step,
                  style: const TextStyle(
                      fontSize: 10, fontWeight: FontWeight.w800),
                ),
              ),
              const SizedBox(width: 8),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title,
                      style: const TextStyle(
                          fontSize: 12, fontWeight: FontWeight.w700)),
                  Text(subtitle,
                      style: const TextStyle(
                          fontSize: 10, color: Colors.black54)),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showEditProfileDialog(BuildContext context, RiskProvider provider) {
    final p = provider.activeDoc.profile;
    final titleCtrl = TextEditingController(text: provider.activeDoc.title);
    final pemdaCtrl = TextEditingController(text: p.namaPemda);
    final opdCtrl = TextEditingController(text: p.namaOpd);
    final tahunCtrl = TextEditingController(text: p.tahunPenilaian);
    final periodeCtrl = TextEditingController(text: p.periode);
    final urusanCtrl = TextEditingController(text: p.urusanPemerintahan);
    final pimpinanCtrl = TextEditingController(text: p.namaPimpinan);
    final jabatanCtrl = TextEditingController(text: p.jabatanPimpinan);
    final nipCtrl = TextEditingController(text: p.nipPimpinan);
    final seleraCtrl = TextEditingController(text: '${p.seleraRisiko}');

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Edit Profil Penilaian OPD'),
        content: SizedBox(
          width: 480,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: titleCtrl,
                  decoration: const InputDecoration(labelText: 'Nama Dokumen'),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: pemdaCtrl,
                  decoration: const InputDecoration(labelText: 'Nama Pemda'),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: opdCtrl,
                  decoration: const InputDecoration(labelText: 'Nama OPD'),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: tahunCtrl,
                        decoration:
                            const InputDecoration(labelText: 'Tahun Penilaian'),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: TextField(
                        controller: seleraCtrl,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                            labelText: 'Selera Risiko (1-25)'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: periodeCtrl,
                  decoration: const InputDecoration(labelText: 'Periode'),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: urusanCtrl,
                  decoration:
                      const InputDecoration(labelText: 'Urusan Pemerintahan'),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: pimpinanCtrl,
                  decoration: const InputDecoration(labelText: 'Nama Pimpinan'),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: jabatanCtrl,
                  decoration:
                      const InputDecoration(labelText: 'Jabatan Pimpinan'),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: nipCtrl,
                  decoration: const InputDecoration(labelText: 'NIP Pimpinan'),
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () {
              provider.updateProfile(
                AssessmentProfile(
                  namaPemda: pemdaCtrl.text.trim(),
                  namaOpd: opdCtrl.text.trim(),
                  tahunPenilaian: tahunCtrl.text.trim(),
                  periode: periodeCtrl.text.trim(),
                  urusanPemerintahan: urusanCtrl.text.trim(),
                  namaPimpinan: pimpinanCtrl.text.trim(),
                  jabatanPimpinan: jabatanCtrl.text.trim(),
                  nipPimpinan: nipCtrl.text.trim(),
                  seleraRisiko: int.tryParse(seleraCtrl.text) ?? 12,
                ),
                title: titleCtrl.text.trim(),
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
