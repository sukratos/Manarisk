import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';
import '../../data/models/risk_models.dart';
import '../../state/risk_provider.dart';

/// Modul Form 2: Penetapan Konteks (Form 2.a, Form 2.b, Form 2.c)
class ContextScreen extends StatelessWidget {
  const ContextScreen({super.key});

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
                Tab(text: 'Form 2.a • Strategis Pemda'),
                Tab(text: 'Form 2.b • Strategis OPD'),
                Tab(text: 'Form 2.c • Operasional OPD'),
              ],
            ),
          ),
          Expanded(
            child: TabBarView(
              children: [
                _Form2aTab(),
                _Form2bTab(),
                _Form2cTab(),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Form2aTab extends StatefulWidget {
  const _Form2aTab();

  @override
  State<_Form2aTab> createState() => _Form2aTabState();
}

class _Form2aTabState extends State<_Form2aTab> {
  late TextEditingController _sumberCtrl;
  late TextEditingController _tujuanCtrl;
  late TextEditingController _sasaranCtrl;
  late TextEditingController _ikuCtrl;
  late TextEditingController _prioritasCtrl;
  late TextEditingController _dinasCtrl;
  String? _loadedDocId;

  @override
  void dispose() {
    _sumberCtrl.dispose();
    _tujuanCtrl.dispose();
    _sasaranCtrl.dispose();
    _ikuCtrl.dispose();
    _prioritasCtrl.dispose();
    _dinasCtrl.dispose();
    super.dispose();
  }

  void _syncControllers(AssessmentDocument doc) {
    if (_loadedDocId == doc.id) return;
    _loadedDocId = doc.id;
    final c = doc.context;
    _sumberCtrl = TextEditingController(text: c.sumberDataPemda);
    _tujuanCtrl = TextEditingController(text: c.tujuanStrategisPemda);
    _sasaranCtrl = TextEditingController(text: c.sasaranRpjmd);
    _ikuCtrl = TextEditingController(text: c.ikuRpjmd);
    _prioritasCtrl = TextEditingController(text: c.prioritasPembangunan);
    _dinasCtrl = TextEditingController(text: c.dinasTerkait);
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<RiskProvider>();
    final doc = provider.activeDoc;
    _syncControllers(doc);

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Penetapan Konteks Risiko Strategis Pemerintah Daerah',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 14),
                TextField(
                  controller: _sumberCtrl,
                  decoration: const InputDecoration(
                      labelText: 'Sumber Data (mis. RPJMD)'),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _tujuanCtrl,
                  maxLines: 2,
                  decoration: const InputDecoration(
                      labelText: 'Tujuan Strategis RPJMD'),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _sasaranCtrl,
                  maxLines: 2,
                  decoration: const InputDecoration(labelText: 'Sasaran RPJMD'),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _ikuCtrl,
                  maxLines: 2,
                  decoration:
                      const InputDecoration(labelText: 'IKU Sasaran RPJMD'),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _prioritasCtrl,
                  maxLines: 2,
                  decoration: const InputDecoration(
                      labelText: 'Prioritas Pembangunan & Program Unggulan'),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _dinasCtrl,
                  decoration:
                      const InputDecoration(labelText: 'Nama Dinas/OPD Terkait'),
                ),
                const SizedBox(height: 16),
                Align(
                  alignment: Alignment.centerRight,
                  child: FilledButton.icon(
                    onPressed: () {
                      final c = doc.context;
                      c.sumberDataPemda = _sumberCtrl.text.trim();
                      c.tujuanStrategisPemda = _tujuanCtrl.text.trim();
                      c.sasaranRpjmd = _sasaranCtrl.text.trim();
                      c.ikuRpjmd = _ikuCtrl.text.trim();
                      c.prioritasPembangunan = _prioritasCtrl.text.trim();
                      c.dinasTerkait = _dinasCtrl.text.trim();
                      provider.updateContext(c);
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                            content: Text('Konteks Strategis Pemda disimpan')),
                      );
                    },
                    icon: const Icon(Icons.save_outlined),
                    label: const Text('Simpan Form 2.a'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _Form2bTab extends StatelessWidget {
  const _Form2bTab();

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<RiskProvider>();
    final c = provider.activeDoc.context;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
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
                        'Tujuan & Sasaran Strategis OPD (Renstra)',
                        style: TextStyle(
                            fontSize: 16, fontWeight: FontWeight.w700),
                      ),
                    ),
                    OutlinedButton.icon(
                      onPressed: () => _editTujuanDialog(context, provider),
                      icon: const Icon(Icons.edit_outlined, size: 16),
                      label: const Text('Edit'),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text('Sumber Data: ${c.sumberDataOpd}',
                    style: const TextStyle(fontSize: 13)),
                const SizedBox(height: 6),
                Text(
                  'Tujuan Strategis: ${c.tujuanStrategisOpd.isEmpty ? "-" : c.tujuanStrategisOpd}',
                  style: const TextStyle(
                      fontWeight: FontWeight.w600, fontSize: 13),
                ),
                const SizedBox(height: 10),
                const Text('Sasaran Strategis:',
                    style:
                        TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                const SizedBox(height: 4),
                if (c.sasaranStrategisOpd.isEmpty)
                  const Text('-', style: TextStyle(color: Colors.grey))
                else
                  ...c.sasaranStrategisOpd.map(
                    (s) => Padding(
                      padding: const EdgeInsets.only(bottom: 4),
                      child: Text('• $s', style: const TextStyle(fontSize: 13)),
                    ),
                  ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 14),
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
                        'IKU Renstra OPD (Centang IKU yang Dipilih)',
                        style: TextStyle(
                            fontSize: 15, fontWeight: FontWeight.w700),
                      ),
                    ),
                    FilledButton.tonalIcon(
                      onPressed: () => _addIkuDialog(context, provider),
                      icon: const Icon(Icons.add, size: 18),
                      label: const Text('Tambah IKU'),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                if (c.ikuOpdList.isEmpty)
                  const Text('Belum ada IKU ditambahkan.')
                else
                  ...c.ikuOpdList.map(
                    (iku) => CheckboxListTile(
                      contentPadding: EdgeInsets.zero,
                      value: iku.terpilih,
                      onChanged: (v) {
                        iku.terpilih = v ?? false;
                        provider.updateContext(c);
                      },
                      title: Text(
                        '${iku.nomor} — ${iku.uraian}',
                        style: TextStyle(
                          fontWeight:
                              iku.terpilih ? FontWeight.w700 : FontWeight.w400,
                          fontSize: 13,
                        ),
                      ),
                      subtitle: Text('Target: ${iku.target}'),
                      secondary: IconButton(
                        icon: const Icon(Icons.delete_outline,
                            size: 20, color: Colors.red),
                        onPressed: () {
                          c.ikuOpdList.removeWhere((e) => e.id == iku.id);
                          provider.updateContext(c);
                        },
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  void _editTujuanDialog(BuildContext context, RiskProvider provider) {
    final c = provider.activeDoc.context;
    final sumberCtrl = TextEditingController(text: c.sumberDataOpd);
    final tujuanCtrl = TextEditingController(text: c.tujuanStrategisOpd);
    final sasaranCtrl =
        TextEditingController(text: c.sasaranStrategisOpd.join('\n'));

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Edit Konteks Strategis OPD'),
        content: SizedBox(
          width: 480,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: sumberCtrl,
                decoration:
                    const InputDecoration(labelText: 'Sumber Data (Renstra)'),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: tujuanCtrl,
                maxLines: 2,
                decoration:
                    const InputDecoration(labelText: 'Tujuan Strategis OPD'),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: sasaranCtrl,
                maxLines: 4,
                decoration: const InputDecoration(
                  labelText: 'Sasaran Strategis (satu per baris)',
                ),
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
              c.sumberDataOpd = sumberCtrl.text.trim();
              c.tujuanStrategisOpd = tujuanCtrl.text.trim();
              c.sasaranStrategisOpd = sasaranCtrl.text
                  .split('\n')
                  .map((e) => e.trim())
                  .where((e) => e.isNotEmpty)
                  .toList();
              provider.updateContext(c);
              Navigator.pop(context);
            },
            child: const Text('Simpan'),
          ),
        ],
      ),
    );
  }

  void _addIkuDialog(BuildContext context, RiskProvider provider) {
    final noCtrl = TextEditingController();
    final uraianCtrl = TextEditingController();
    final targetCtrl = TextEditingController(text: '100%');

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Tambah IKU Renstra OPD'),
        content: SizedBox(
          width: 440,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: noCtrl,
                decoration: const InputDecoration(labelText: 'Nomor (mis. 2.1)'),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: uraianCtrl,
                maxLines: 2,
                decoration: const InputDecoration(labelText: 'Uraian IKU'),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: targetCtrl,
                decoration: const InputDecoration(labelText: 'Target'),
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
              if (uraianCtrl.text.trim().isEmpty) return;
              final c = provider.activeDoc.context;
              c.ikuOpdList.add(
                IkuItem(
                  id: const Uuid().v4(),
                  nomor: noCtrl.text.trim(),
                  uraian: uraianCtrl.text.trim(),
                  target: targetCtrl.text.trim(),
                ),
              );
              provider.updateContext(c);
              Navigator.pop(context);
            },
            child: const Text('Tambah'),
          ),
        ],
      ),
    );
  }
}

class _Form2cTab extends StatelessWidget {
  const _Form2cTab();

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<RiskProvider>();
    final c = provider.activeDoc.context;

    return Scaffold(
      backgroundColor: Colors.transparent,
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _addKegiatanDialog(context, provider),
        icon: const Icon(Icons.add),
        label: const Text('Tambah Kegiatan'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Text(
                'Sumber Data: ${c.sumberDataOperasional} • Tujuan Strategis terhubung otomatis dari Form 2.b:\n${c.tujuanStrategisOpd}',
                style: const TextStyle(fontSize: 13),
              ),
            ),
          ),
          const SizedBox(height: 12),
          for (final k in c.kegiatanList)
            Card(
              margin: const EdgeInsets.only(bottom: 10),
              child: CheckboxListTile(
                value: k.terpilih,
                onChanged: (v) {
                  k.terpilih = v ?? false;
                  provider.updateContext(c);
                },
                title: Text(
                  '${k.nomor} — ${k.namaKegiatan}',
                  style: const TextStyle(
                      fontWeight: FontWeight.w700, fontSize: 14),
                ),
                subtitle: Text(
                  'Program: ${k.program}\nIndikator: ${k.indikator}\nTarget: ${k.target}',
                  style: const TextStyle(fontSize: 12),
                ),
                secondary: IconButton(
                  icon: const Icon(Icons.delete_outline, color: Colors.red),
                  onPressed: () {
                    c.kegiatanList.removeWhere((e) => e.id == k.id);
                    provider.updateContext(c);
                  },
                ),
              ),
            ),
        ],
      ),
    );
  }

  void _addKegiatanDialog(BuildContext context, RiskProvider provider) {
    final noCtrl = TextEditingController();
    final progCtrl = TextEditingController();
    final kegCtrl = TextEditingController();
    final indCtrl = TextEditingController();
    final targetCtrl = TextEditingController();

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Tambah Kegiatan Operasional (Form 2.c)'),
        content: SizedBox(
          width: 480,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                    controller: noCtrl,
                    decoration:
                        const InputDecoration(labelText: 'Nomor (mis. 2.1)')),
                const SizedBox(height: 10),
                TextField(
                    controller: progCtrl,
                    decoration: const InputDecoration(labelText: 'Nama Program')),
                const SizedBox(height: 10),
                TextField(
                    controller: kegCtrl,
                    decoration:
                        const InputDecoration(labelText: 'Nama Kegiatan')),
                const SizedBox(height: 10),
                TextField(
                    controller: indCtrl,
                    maxLines: 2,
                    decoration: const InputDecoration(
                        labelText: 'Indikator Keluaran')),
                const SizedBox(height: 10),
                TextField(
                    controller: targetCtrl,
                    decoration:
                        const InputDecoration(labelText: 'Target (mis. 8 Dok)')),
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
              final c = provider.activeDoc.context;
              c.kegiatanList.add(
                KegiatanItem(
                  id: const Uuid().v4(),
                  nomor: noCtrl.text.trim(),
                  program: progCtrl.text.trim(),
                  namaKegiatan: kegCtrl.text.trim(),
                  indikator: indCtrl.text.trim(),
                  target: targetCtrl.text.trim(),
                ),
              );
              provider.updateContext(c);
              Navigator.pop(context);
            },
            child: const Text('Tambah'),
          ),
        ],
      ),
    );
  }
}
