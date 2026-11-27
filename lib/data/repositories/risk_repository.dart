import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/risk_models.dart';

/// Abstraksi Repository agar ke depan mudah dihubungkan ke Backend (Supabase/Firebase/REST API)
/// cukup dengan membuat implementasi baru dari [RiskRepository].
abstract class RiskRepository {
  Future<List<AssessmentDocument>> loadDocuments();
  Future<void> saveDocuments(List<AssessmentDocument> documents);
}

/// Implementasi penyimpanan lokal lintas platform (Android, Web, Windows) via SharedPreferences.
class LocalRiskRepository implements RiskRepository {
  static const String _storageKey = 'mr_bpkp_documents_v1';

  @override
  Future<List<AssessmentDocument>> loadDocuments() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_storageKey);
    if (raw == null || raw.isEmpty) return [];
    final decoded = jsonDecode(raw) as List<dynamic>;
    return decoded
        .map((e) => AssessmentDocument.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  @override
  Future<void> saveDocuments(List<AssessmentDocument> documents) async {
    final prefs = await SharedPreferences.getInstance();
    final encoded = jsonEncode(documents.map((d) => d.toJson()).toList());
    await prefs.setString(_storageKey, encoded);
  }
}
