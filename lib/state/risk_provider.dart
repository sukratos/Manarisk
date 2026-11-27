import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart';
import '../data/models/risk_models.dart';
import '../data/repositories/risk_repository.dart';
import '../data/seed/bapperida_seed.dart';
import '../core/constants/bpkp_constants.dart';
import '../core/utils/risk_calculator.dart';

class RiskProvider extends ChangeNotifier {
  final RiskRepository _repository;
  final _uuid = const Uuid();

  List<AssessmentDocument> _documents = [];
  int _activeIndex = 0;
  bool _isLoading = true;

  RiskProvider(this._repository);

  bool get isLoading => _isLoading;
  List<AssessmentDocument> get documents => _documents;
  int get activeIndex => _activeIndex;

  AssessmentDocument get activeDoc {
    if (_documents.isEmpty) {
      _documents = [BapperidaSeed.createDefaultDocument()];
      _activeIndex = 0;
    }
    if (_activeIndex >= _documents.length) _activeIndex = 0;
    return _documents[_activeIndex];
  }

  Future<void> init() async {
    _isLoading = true;
    notifyListeners();
    try {
      final loaded = await _repository.loadDocuments();
      if (loaded.isEmpty) {
        _documents = [BapperidaSeed.createDefaultDocument()];
        await _repository.saveDocuments(_documents);
      } else {
        _documents = loaded;
      }
    } catch (_) {
      _documents = [BapperidaSeed.createDefaultDocument()];
    }
    _activeIndex = 0;
    _isLoading = false;
    notifyListeners();
  }

  Future<void> _persist() async {
    activeDoc.updatedAt = DateTime.now();
    notifyListeners();
    await _repository.saveDocuments(_documents);
  }

  // --- Manajemen Dokumen (Multi-OPD / Multi-Tahun) ---
  void selectDocument(int index) {
    if (index >= 0 && index < _documents.length) {
      _activeIndex = index;
      notifyListeners();
    }
  }

  Future<void> createNewDocument({
    required String title,
    required String namaPemda,
    required String namaOpd,
    required String tahun,
  }) async {
    final ceeAnswers = <String, List<int>>{};
    for (final q in BpkpConstants.ceeQuestions) {
      ceeAnswers[q['id']!] = [0, 0, 0, 0, 0, 0];
    }
    final summaries = BpkpConstants.ceeSubUnsur
        .map((su) => CeeSummaryItem(subUnsurCode: su['code']!))
        .toList();

    final doc = AssessmentDocument(
      id: _uuid.v4(),
      title: title,
      profile: AssessmentProfile(
        namaPemda: namaPemda,
        namaOpd: namaOpd,
        tahunPenilaian: tahun,
        periode: 'Tahun Anggaran $tahun',
      ),
      ceeAnswers: ceeAnswers,
      ceeSummaries: summaries,
    );
    _documents.add(doc);
    _activeIndex = _documents.length - 1;
    await _persist();
  }

  Future<void> deleteActiveDocument() async {
    if (_documents.length <= 1) return;
    _documents.removeAt(_activeIndex);
    _activeIndex = 0;
    await _persist();
  }

  Future<void> updateProfile(AssessmentProfile profile, {String? title}) async {
    activeDoc.profile = profile;
    if (title != null && title.trim().isNotEmpty) {
      activeDoc.title = title.trim();
    }
    await _persist();
  }

  // --- Form 1: CEE ---
  Future<void> setCeeAnswer(String questionId, int respondentIdx, int value) async {
    final list = List<int>.from(activeDoc.ceeAnswers[questionId] ?? [0, 0, 0, 0, 0, 0]);
    while (list.length <= respondentIdx) {
      list.add(0);
    }
    list[respondentIdx] = value;
    activeDoc.ceeAnswers[questionId] = list;
    await _persist();
  }

  Future<void> addCeeDocFinding(CeeDocFinding item) async {
    activeDoc.ceeDocFindings.add(item);
    await _persist();
  }

  Future<void> deleteCeeDocFinding(String id) async {
    activeDoc.ceeDocFindings.removeWhere((e) => e.id == id);
    await _persist();
  }

  Future<void> updateCeeSummary(CeeSummaryItem item) async {
    final idx = activeDoc.ceeSummaries
        .indexWhere((e) => e.subUnsurCode == item.subUnsurCode);
    if (idx >= 0) {
      activeDoc.ceeSummaries[idx] = item;
    } else {
      activeDoc.ceeSummaries.add(item);
    }
    await _persist();
  }

  int getCeeQuestionMode(String questionId) {
    return RiskCalculator.calculateMode(activeDoc.ceeAnswers[questionId] ?? []);
  }

  String getCeeSubUnsurPersepsiConclusion(String subCode) {
    final qs = BpkpConstants.ceeQuestions.where((q) => q['sub'] == subCode);
    final modes = qs.map((q) => getCeeQuestionMode(q['id']!)).toList();
    return RiskCalculator.ceeSubUnsurConclusion(modes);
  }

  // --- Form 2: Konteks ---
  Future<void> updateContext(ContextData ctx) async {
    activeDoc.context = ctx;
    await _persist();
  }

  // --- Form 3, KKKA, 4, 5, 7: Risiko ---
  String nextRiskCode(RiskCategory category) {
    final count = activeDoc.risks.where((r) => r.category == category).length;
    return '${category.prefix}${count + 1}';
  }

  Future<void> upsertRisk(RiskItem item) async {
    final idx = activeDoc.risks.indexWhere((e) => e.id == item.id);
    if (idx >= 0) {
      activeDoc.risks[idx] = item;
    } else {
      activeDoc.risks.add(item);
    }
    await _persist();
  }

  Future<void> deleteRisk(String id) async {
    activeDoc.risks.removeWhere((e) => e.id == id);
    await _persist();
  }

  Future<void> updateKkkaValue({
    required String riskId,
    required bool isKemungkinan,
    required int respondentIdx,
    required int value,
  }) async {
    final idx = activeDoc.risks.indexWhere((e) => e.id == riskId);
    if (idx < 0) return;
    final risk = activeDoc.risks[idx];
    final target = isKemungkinan
        ? List<int>.from(risk.kkkaKemungkinan)
        : List<int>.from(risk.kkkaDampak);
    while (target.length <= respondentIdx) {
      target.add(0);
    }
    target[respondentIdx] = value;
    if (isKemungkinan) {
      risk.kkkaKemungkinan = target;
      final m = RiskCalculator.calculateMode(target);
      if (m > 0) risk.skalaKemungkinan = m;
    } else {
      risk.kkkaDampak = target;
      final m = RiskCalculator.calculateMode(target);
      if (m > 0) risk.skalaDampak = m;
    }
    await _persist();
  }

  Future<void> updateKkkaRespondents(List<String> names) async {
    activeDoc.kkkaRespondents = names;
    await _persist();
  }

  /// Daftar Risiko Prioritas (Form 5) diurutkan dari skor tertinggi ke terendah
  List<RiskItem> get priorityRisks {
    final sorted = List<RiskItem>.from(activeDoc.risks);
    sorted.sort((a, b) => b.skorRisiko.compareTo(a.skorRisiko));
    return sorted;
  }

  List<RiskItem> get aboveAppetiteRisks => priorityRisks
      .where((r) => r.skorRisiko >= activeDoc.profile.seleraRisiko)
      .toList();

  // --- Form 6: RTP CE ---
  Future<void> upsertRtpCe(RtpCeItem item) async {
    final idx = activeDoc.rtpCeList.indexWhere((e) => e.id == item.id);
    if (idx >= 0) {
      activeDoc.rtpCeList[idx] = item;
    } else {
      activeDoc.rtpCeList.add(item);
    }
    await _persist();
  }

  Future<void> deleteRtpCe(String id) async {
    activeDoc.rtpCeList.removeWhere((e) => e.id == id);
    await _persist();
  }

  // --- Evaluasi RTP ---
  Future<void> upsertRtpEvaluation(RtpEvaluationItem item) async {
    final idx = activeDoc.rtpEvaluations.indexWhere((e) => e.id == item.id);
    if (idx >= 0) {
      activeDoc.rtpEvaluations[idx] = item;
    } else {
      activeDoc.rtpEvaluations.add(item);
    }
    await _persist();
  }

  Future<void> deleteRtpEvaluation(String id) async {
    activeDoc.rtpEvaluations.removeWhere((e) => e.id == id);
    await _persist();
  }

  // --- Form 8: Infokom ---
  Future<void> upsertInfokom(InfokomItem item) async {
    final idx = activeDoc.infokomList.indexWhere((e) => e.id == item.id);
    if (idx >= 0) {
      activeDoc.infokomList[idx] = item;
    } else {
      activeDoc.infokomList.add(item);
    }
    await _persist();
  }

  Future<void> deleteInfokom(String id) async {
    activeDoc.infokomList.removeWhere((e) => e.id == id);
    await _persist();
  }

  // --- Form 9: Monitoring PI ---
  Future<void> upsertMonitoringPi(MonitoringPiItem item) async {
    final idx = activeDoc.monitoringPiList.indexWhere((e) => e.id == item.id);
    if (idx >= 0) {
      activeDoc.monitoringPiList[idx] = item;
    } else {
      activeDoc.monitoringPiList.add(item);
    }
    await _persist();
  }

  Future<void> deleteMonitoringPi(String id) async {
    activeDoc.monitoringPiList.removeWhere((e) => e.id == id);
    await _persist();
  }

  // --- Form 10: Risk Event & Realisasi RTP ---
  Future<void> upsertRiskEvent(RiskEventItem item) async {
    final idx = activeDoc.riskEventList.indexWhere((e) => e.id == item.id);
    if (idx >= 0) {
      activeDoc.riskEventList[idx] = item;
    } else {
      activeDoc.riskEventList.add(item);
    }
    await _persist();
  }

  Future<void> deleteRiskEvent(String id) async {
    activeDoc.riskEventList.removeWhere((e) => e.id == id);
    await _persist();
  }

  // --- Backup & Restore JSON ---
  String exportActiveDocJson() {
    return const JsonEncoder.withIndent('  ').convert(activeDoc.toJson());
  }

  Future<void> importDocumentFromJson(String jsonString) async {
    final decoded = jsonDecode(jsonString) as Map<String, dynamic>;
    final doc = AssessmentDocument.fromJson(decoded);
    doc.id = _uuid.v4();
    _documents.add(doc);
    _activeIndex = _documents.length - 1;
    await _persist();
  }
}
