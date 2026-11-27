import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';
import '../core/utils/risk_calculator.dart';
import '../data/normalized/lombok_tengah_seed.dart';
import '../data/normalized/normalized_models.dart';
import '../data/repositories/supabase_mr_service.dart';

/// State Manager Relasional 3NF Multi-OPD & Multi-Role (Admin Pemda, Operator OPD, Reviewer Inspektorat).
class NormalizedMrProvider extends ChangeNotifier {
  static const _storageKey = 'mr_lombok_tengah_3nf_v6';
  static const _sessionUserKey = 'mr_lombok_tengah_session_user_id';
  final _uuid = const Uuid();
  final _supabase = SupabaseMrService();

  NormalizedDatabase _db = NormalizedDatabase();
  bool _isLoading = true;
  bool _isSyncing = false;
  SupabaseSyncState _syncState = SupabaseSyncState.checking;
  String _syncMessage = 'Memeriksa koneksi Supabase...';

  // Session Login Aktif (wajib login agar OPD tidak saling melihat data)
  AppUserRecord? _currentUser;
  String _selectedOpdId = 'opd-bps-loteng';
  String _selectedTahunId = 'thn-2027';

  bool get isLoading => _isLoading;
  bool get isSyncing => _isSyncing;
  SupabaseSyncState get syncState => _syncState;
  String get syncMessage => _syncMessage;
  NormalizedDatabase get db => _db;

  AppUserRecord? get currentUser => _currentUser;
  bool get isLoggedIn => _currentUser != null;
  AppUserRole get currentRole => _currentUser?.role ?? AppUserRole.operatorOpd;
  String get selectedOpdId => _selectedOpdId;
  String get selectedTahunId => _selectedTahunId;

  /// Hanya Admin Pemda, Reviewer Inspektorat, dan Viewer Data tanpa kunci OPD yang boleh melihat semua OPD.
  /// Operator OPD & Viewer Data yang terikat OPD terkunci ketat pada OPD miliknya sendiri.
  bool get canViewAllOpds {
    if (currentRole == AppUserRole.adminPemda ||
        currentRole == AppUserRole.reviewerInspektorat) {
      return true;
    }
    if (currentRole == AppUserRole.viewerData) {
      return _currentUser?.opdId == null || _currentUser!.opdId!.isEmpty;
    }
    return false;
  }

  bool get canManageUsers => currentRole == AppUserRole.adminPemda;
  bool get canViewAuditTrail => currentRole == AppUserRole.adminPemda;
  bool get canEditMasterPemda => currentRole == AppUserRole.adminPemda;
  bool get canEditOpdData =>
      currentRole == AppUserRole.adminPemda ||
      currentRole == AppUserRole.operatorOpd;
  bool get canWriteInspektoratReview =>
      currentRole == AppUserRole.reviewerInspektorat ||
      currentRole == AppUserRole.adminPemda;

  List<AppUserRecord> get activeUsers =>
      _db.userList.where((u) => !u.isDeleted).toList();

  /// Daftar OPD yang boleh dilihat user yang sedang login (isolasi tenant per OPD).
  List<MasterOpd> get visibleOpdList {
    if (canViewAllOpds) return _db.opdList;
    final lockedOpdId = _currentUser?.opdId;
    if (lockedOpdId == null || lockedOpdId.isEmpty) return const [];
    return _db.opdList.where((o) => o.id == lockedOpdId).toList();
  }

  /// Daftar Audit Trail sesuai hak akses (Admin/Inspektorat lihat semua; Operator/Viewer OPD hanya OPD-nya).
  List<AuditTrailRecord> get visibleAuditLogs {
    final list = canViewAllOpds
        ? List<AuditTrailRecord>.from(_db.auditTrailList)
        : _db.auditTrailList
            .where((a) =>
                a.opdId == _currentUser?.opdId || a.userId == _currentUser?.id)
            .toList();
    list.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return list;
  }

  void _enforceOpdIsolation() {
    if (_currentUser != null &&
        (_currentUser!.role == AppUserRole.operatorOpd ||
            _currentUser!.role == AppUserRole.viewerData) &&
        _currentUser!.opdId != null &&
        _currentUser!.opdId!.isNotEmpty) {
      _selectedOpdId = _currentUser!.opdId!;
      final hasCurrent = _db.periodeMrList.any(
        (p) => p.opdId == _selectedOpdId && p.tahunId == _selectedTahunId,
      );
      if (!hasCurrent) {
        final anyPeriod = _db.periodeMrList
            .where((p) => p.opdId == _selectedOpdId)
            .firstOrNull;
        if (anyPeriod != null) {
          _selectedTahunId = anyPeriod.tahunId;
        }
      }
    }
  }

  Future<void> init() async {
    _isLoading = true;
    notifyListeners();
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_storageKey);
      if (raw != null && raw.isNotEmpty) {
        _db = NormalizedDatabase.fromJson(jsonDecode(raw));
      } else {
        _db = LombokTengahSeed.create();
        await _save();
      }
      if (_db.userList.isEmpty) {
        _db.userList = LombokTengahSeed.defaultUsers();
      }
      // Pulihkan sesi login terakhir jika masih aktif & tidak terhapus
      final savedUserId = prefs.getString(_sessionUserKey);
      if (savedUserId != null && savedUserId.isNotEmpty) {
        final matched = _db.userList
            .where((u) => u.id == savedUserId && u.isAktif && !u.isDeleted)
            .firstOrNull;
        if (matched != null) {
          _currentUser = matched;
        }
      }
    } catch (_) {
      _db = LombokTengahSeed.create();
    }
    _enforceOpdIsolation();
    if (_db.opdList.isNotEmpty &&
        !_db.opdList.any((o) => o.id == _selectedOpdId)) {
      _selectedOpdId = _db.opdList.first.id;
    }
    if (_db.tahunList.isNotEmpty &&
        !_db.tahunList.any((t) => t.id == _selectedTahunId)) {
      _selectedTahunId = _db.tahunList.first.id;
    }
    _isLoading = false;
    notifyListeners();
    await refreshSupabaseStatus(autoPullIfReady: true);
  }

  /// Login dengan username & password -> mengunci OPD untuk role Operator OPD dan mencatat Audit Trail.
  Future<String?> login(String username, String password) async {
    final uname = username.trim().toLowerCase();
    final pass = password.trim();
    if (uname.isEmpty || pass.isEmpty) {
      return 'Username dan password wajib diisi.';
    }
    if (_db.userList.isEmpty) {
      _db.userList = LombokTengahSeed.defaultUsers();
    }
    final user = _db.userList
        .where((u) => !u.isDeleted && u.username.toLowerCase() == uname)
        .firstOrNull;
    if (user == null) {
      return 'Username "$uname" tidak ditemukan.';
    }
    if (!user.isAktif) {
      return 'Akun "$uname" sedang dinonaktifkan oleh Admin.';
    }
    if (!PasswordUtil.verify(pass, user.passwordHash)) {
      return 'Password salah. Silakan coba lagi.';
    }

    _currentUser = user;
    _enforceOpdIsolation();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_sessionUserKey, user.id);

    _recordAudit(
      aksi: 'LOGIN',
      modul: 'AUTH',
      entitasId: user.id,
      opdIdOverride: user.opdId,
      ringkasan:
          'User ${user.username} (${user.role.label}) berhasil masuk ke sistem',
    );
    await _save();
    return null;
  }

  Future<void> logout() async {
    if (_currentUser != null) {
      _recordAudit(
        aksi: 'LOGOUT',
        modul: 'AUTH',
        entitasId: _currentUser!.id,
        opdIdOverride: _currentUser!.opdId,
        ringkasan: 'User ${_currentUser!.username} keluar dari sistem',
      );
      await _save();
    }
    _currentUser = null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_sessionUserKey);
    notifyListeners();
  }

  void _recordAudit({
    required String aksi,
    required String modul,
    String? entitasId,
    required String ringkasan,
    Map<String, dynamic>? detail,
    String? opdIdOverride,
  }) {
    final u = _currentUser;
    _db.auditTrailList.insert(
      0,
      AuditTrailRecord(
        id: 'aud-${_uuid.v4()}',
        createdAt: DateTime.now().toIso8601String(),
        userId: u?.id ?? 'system',
        username: u?.username ?? 'system',
        userRole: u != null ? AppUserRecord.roleToCode(u.role) : 'SYSTEM',
        opdId: opdIdOverride ??
            (u?.role == AppUserRole.operatorOpd ? u?.opdId : _selectedOpdId),
        aksi: aksi,
        modul: modul,
        entitasId: entitasId,
        ringkasan: ringkasan,
        detailJson: detail == null ? '{}' : jsonEncode(detail),
      ),
    );
    // Batasi maksimal 500 log lokal terbaru agar performa tetap ringan
    if (_db.auditTrailList.length > 500) {
      _db.auditTrailList = _db.auditTrailList.take(500).toList();
    }
  }

  Future<void> logExternalEvent({
    required String aksi,
    required String modul,
    String? entitasId,
    required String ringkasan,
  }) async {
    _recordAudit(
      aksi: aksi,
      modul: modul,
      entitasId: entitasId,
      ringkasan: ringkasan,
    );
    await _save();
  }

  Future<void> refreshSupabaseStatus({bool autoPullIfReady = false}) async {
    _syncState = SupabaseSyncState.checking;
    _syncMessage = 'Memeriksa koneksi Supabase...';
    notifyListeners();

    final (state, msg) = await _supabase.checkStatus();
    _syncState = state;
    _syncMessage = msg;
    notifyListeners();

    if (autoPullIfReady && state == SupabaseSyncState.ready) {
      await pullFromSupabase(isAutoInit: true);
    }
  }

  Future<String> pushToSupabase() async {
    _isSyncing = true;
    notifyListeners();
    try {
      await _supabase.pushDatabase(_db);
      _syncState = SupabaseSyncState.ready;
      _syncMessage = 'Tersinkron ke Supabase (${DateTime.now().toString().substring(11, 16)})';
      _isSyncing = false;
      notifyListeners();
      return 'Berhasil mengirim seluruh data 19 tabel 3NF ke Supabase.';
    } catch (e) {
      _isSyncing = false;
      notifyListeners();
      return 'Gagal kirim ke Supabase: $e';
    }
  }

  Future<String> pullFromSupabase({bool isAutoInit = false}) async {
    _isSyncing = true;
    notifyListeners();
    try {
      final remote = await _supabase.pullDatabase();
      final remoteHasBps2027 = remote != null &&
          remote.opdList.any((o) => o.id == 'opd-bps-loteng') &&
          remote.opdSubKegiatanList.any((s) => s.id == 'sk-bps-spkrt') &&
          remote.risikoList.any((r) => r.id == 'rk-bps-roo6');

      // Saat auto-init, jika Supabase belum punya data RKKS BPS 2027 terbaru,
      // jangan timpa data lokal dengan data lama; justru sinkronkan data BPS 2027 ke Supabase.
      if (isAutoInit && !remoteHasBps2027) {
        try {
          await _supabase.pushDatabase(_db);
          _syncMessage = 'Data BPS 2027 (RKKS) otomatis disinkronkan ke Supabase';
        } catch (_) {
          _syncMessage = 'Data BPS 2027 aktif (lokal) — klik Kirim (Push) untuk update Supabase';
        }
        _isSyncing = false;
        notifyListeners();
        return _syncMessage;
      }

      if (remote != null && remote.opdList.isNotEmpty) {
        final localUsers = _db.userList.isNotEmpty
            ? _db.userList
            : LombokTengahSeed.defaultUsers();
        final localLogs = _db.auditTrailList;
        _db = remote;
        if (_db.userList.isEmpty) {
          _db.userList = localUsers;
        }
        if (_db.auditTrailList.isEmpty && localLogs.isNotEmpty) {
          _db.auditTrailList = localLogs;
        }
        _enforceOpdIsolation();
        if (!_db.opdList.any((o) => o.id == _selectedOpdId)) {
          _selectedOpdId = _db.opdList.first.id;
        }
        if (_db.tahunList.isNotEmpty &&
            !_db.tahunList.any((t) => t.id == _selectedTahunId)) {
          _selectedTahunId = _db.tahunList.first.id;
        }
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString(_storageKey, jsonEncode(_db.toJson()));
        _syncMessage = 'Data terbaru dimuat dari Supabase';
        _isSyncing = false;
        notifyListeners();
        return 'Berhasil memuat data dari Supabase.';
      }
      _syncMessage = 'Tabel Supabase masih kosong — klik Kirim (Push) untuk mengisi data awal';
      _isSyncing = false;
      notifyListeners();
      return 'Tabel Supabase masih kosong. Klik "Kirim ke Supabase" untuk upload data simulasi.';
    } catch (e) {
      _isSyncing = false;
      notifyListeners();
      return 'Gagal mengambil data dari Supabase: $e';
    }
  }

  Future<void> _save() async {
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_storageKey, jsonEncode(_db.toJson()));
    if (_syncState == SupabaseSyncState.ready) {
      try {
        await _supabase.pushDatabase(_db);
        _syncMessage = 'Auto-sync Supabase OK (${DateTime.now().toString().substring(11, 16)})';
        notifyListeners();
      } catch (_) {}
    }
  }

  Future<void> resetToSimulationSeed() async {
    if (!canEditMasterPemda) return;
    _db = LombokTengahSeed.create();
    _selectedOpdId = 'opd-bps-loteng';
    _selectedTahunId = 'thn-2027';
    _recordAudit(
      aksi: 'RESET',
      modul: 'SYSTEM',
      ringkasan: 'Reset database ke data simulasi awal (BPS 2027, DINSOS 2026, BAPPERIDA 2026)',
    );
    await _save();
  }

  // --- Role & Context Switcher ---
  void selectOpd(String opdId) {
    // Isolasi Ketat: Operator OPD TIDAK BOLEH berpindah ke OPD lain!
    if (!canViewAllOpds) {
      _enforceOpdIsolation();
      notifyListeners();
      return;
    }
    _selectedOpdId = opdId;
    // Jika OPD ini belum punya data pada tahun aktif tapi punya di tahun lain, otomatis pindah ke tahun tersebut
    final hasCurrent = _db.periodeMrList
        .any((p) => p.opdId == opdId && p.tahunId == _selectedTahunId);
    if (!hasCurrent) {
      final anyPeriod =
          _db.periodeMrList.where((p) => p.opdId == opdId).firstOrNull;
      if (anyPeriod != null) {
        _selectedTahunId = anyPeriod.tahunId;
      }
    }
    notifyListeners();
  }

  // --- Manajemen User (Khusus Admin Pemda) ---
  Future<String?> upsertUser({
    String? id,
    required String username,
    required String namaLengkap,
    String? plainPassword,
    required AppUserRole role,
    String? opdId,
    bool isAktif = true,
  }) async {
    if (!canManageUsers) return 'Hanya Admin Pemda yang berhak mengelola user.';
    final uname = username.trim().toLowerCase();
    if (uname.isEmpty || namaLengkap.trim().isEmpty) {
      return 'Username dan nama lengkap wajib diisi.';
    }
    if (role == AppUserRole.operatorOpd && (opdId == null || opdId.isEmpty)) {
      return 'Operator OPD wajib dipasangkan dengan satu OPD.';
    }
    final duplicate = _db.userList.any(
      (u) => u.username.toLowerCase() == uname && u.id != id,
    );
    if (duplicate) return 'Username "$uname" sudah digunakan.';

    final resolvedOpdId = (role == AppUserRole.operatorOpd ||
            (role == AppUserRole.viewerData &&
                opdId != null &&
                opdId.isNotEmpty))
        ? opdId
        : null;
    if (id != null) {
      final idx = _db.userList.indexWhere((u) => u.id == id);
      if (idx >= 0) {
        final existing = _db.userList[idx];
        existing.username = uname;
        existing.namaLengkap = namaLengkap.trim();
        existing.role = role;
        existing.opdId = resolvedOpdId;
        existing.isAktif = isAktif;
        if (plainPassword != null && plainPassword.trim().isNotEmpty) {
          existing.passwordHash = PasswordUtil.hash(plainPassword.trim());
        }
        _recordAudit(
          aksi: 'USER_MGMT',
          modul: 'USER',
          entitasId: existing.id,
          opdIdOverride: resolvedOpdId,
          ringkasan: 'Memperbarui akun user "$uname" (${role.label})',
        );
        await _save();
        return null;
      }
    }

    if (plainPassword == null || plainPassword.trim().isEmpty) {
      return 'Password wajib diisi untuk user baru.';
    }
    final created = AppUserRecord(
      id: 'usr-${_uuid.v4().substring(0, 8)}',
      username: uname,
      namaLengkap: namaLengkap.trim(),
      passwordHash: PasswordUtil.hash(plainPassword.trim()),
      role: role,
      opdId: resolvedOpdId,
      isAktif: isAktif,
    );
    _db.userList.add(created);
    _recordAudit(
      aksi: 'USER_MGMT',
      modul: 'USER',
      entitasId: created.id,
      opdIdOverride: resolvedOpdId,
      ringkasan: 'Menambahkan akun user baru "$uname" (${role.label})',
    );
    await _save();
    return null;
  }

  Future<void> toggleUserActive(String userId) async {
    if (!canManageUsers) return;
    if (_currentUser?.id == userId) return; // Tidak boleh menonaktifkan diri sendiri
    final u = _db.userList.where((e) => e.id == userId).firstOrNull;
    if (u == null) return;
    u.isAktif = !u.isAktif;
    _recordAudit(
      aksi: 'USER_MGMT',
      modul: 'USER',
      entitasId: u.id,
      opdIdOverride: u.opdId,
      ringkasan:
          '${u.isAktif ? "Mengaktifkan" : "Menonaktifkan"} akun user "${u.username}"',
    );
    await _save();
  }

  Future<void> deleteUser(String userId) async {
    if (!canManageUsers) return;
    if (_currentUser?.id == userId) return;
    final u = _db.userList.where((e) => e.id == userId && !e.isDeleted).firstOrNull;
    if (u == null) return;
    u.isAktif = false;
    u.deletedAt = DateTime.now().toIso8601String();
    u.deletedBy = _currentUser?.username ?? 'system';
    _recordAudit(
      aksi: 'SOFT_DELETE',
      modul: 'USER',
      entitasId: u.id,
      opdIdOverride: u.opdId,
      ringkasan: 'Menghapus (soft delete) akun user "${u.username}"',
    );
    await _save();
  }

  /// Daftar seluruh record yang di-soft-delete (khusus Admin Pemda untuk audit & pemulihan)
  List<({String modul, String id, String label, String deletedAt, String deletedBy})>
      get softDeletedItems {
    if (!canViewAuditTrail) return const [];
    final items = <({String modul, String id, String label, String deletedAt, String deletedBy})>[];
    for (final r in _db.risikoList.where((e) => e.isDeleted)) {
      items.add((
        modul: 'RISIKO',
        id: r.id,
        label: '${r.kodeRisiko} — ${r.pernyataanRisiko}',
        deletedAt: r.deletedAt!,
        deletedBy: r.deletedBy ?? '-',
      ));
    }
    for (final rtp in _db.rtpList.where((e) => e.isDeleted)) {
      items.add((
        modul: 'RTP',
        id: rtp.id,
        label: 'RTP: ${rtp.rencanaTindak}',
        deletedAt: rtp.deletedAt!,
        deletedBy: rtp.deletedBy ?? '-',
      ));
    }
    for (final inf in _db.infokomList.where((e) => e.isDeleted)) {
      items.add((
        modul: 'INFOKOM',
        id: inf.id,
        label: 'Infokom: ${inf.mediaSarana}',
        deletedAt: inf.deletedAt!,
        deletedBy: inf.deletedBy ?? '-',
      ));
    }
    for (final mon in _db.monitoringList.where((e) => e.isDeleted)) {
      items.add((
        modul: 'MONITORING',
        id: mon.id,
        label: 'Monitoring: ${mon.metodePemantauan}',
        deletedAt: mon.deletedAt!,
        deletedBy: mon.deletedBy ?? '-',
      ));
    }
    for (final kj in _db.kejadianList.where((e) => e.isDeleted)) {
      items.add((
        modul: 'KEJADIAN',
        id: kj.id,
        label: 'Kejadian (${kj.periodeTerjadi}): ${kj.sebabKejadian}',
        deletedAt: kj.deletedAt!,
        deletedBy: kj.deletedBy ?? '-',
      ));
    }
    for (final m in _db.opdPermasalahanList.where((e) => e.isDeleted)) {
      items.add((
        modul: 'PERMASALAHAN',
        id: m.id,
        label: 'Permasalahan: ${m.uraianPermasalahan}',
        deletedAt: m.deletedAt!,
        deletedBy: m.deletedBy ?? '-',
      ));
    }
    for (final u in _db.userList.where((e) => e.isDeleted)) {
      items.add((
        modul: 'USER',
        id: u.id,
        label: 'User: ${u.username} (${u.namaLengkap})',
        deletedAt: u.deletedAt!,
        deletedBy: u.deletedBy ?? '-',
      ));
    }
    items.sort((a, b) => b.deletedAt.compareTo(a.deletedAt));
    return items;
  }

  /// Pulihkan data yang pernah di-soft-delete (Khusus Admin Pemda)
  Future<void> restoreSoftDeleted(String modul, String id) async {
    if (!canViewAuditTrail) return;
    switch (modul) {
      case 'RISIKO':
        final r = _db.risikoList.where((e) => e.id == id).firstOrNull;
        if (r != null) {
          r.deletedAt = null;
          r.deletedBy = null;
        }
        break;
      case 'RTP':
        final rtp = _db.rtpList.where((e) => e.id == id).firstOrNull;
        if (rtp != null) {
          rtp.deletedAt = null;
          rtp.deletedBy = null;
        }
        break;
      case 'INFOKOM':
        final inf = _db.infokomList.where((e) => e.id == id).firstOrNull;
        if (inf != null) {
          inf.deletedAt = null;
          inf.deletedBy = null;
        }
        break;
      case 'MONITORING':
        final mon = _db.monitoringList.where((e) => e.id == id).firstOrNull;
        if (mon != null) {
          mon.deletedAt = null;
          mon.deletedBy = null;
        }
        break;
      case 'KEJADIAN':
        final kj = _db.kejadianList.where((e) => e.id == id).firstOrNull;
        if (kj != null) {
          kj.deletedAt = null;
          kj.deletedBy = null;
        }
        break;
      case 'PERMASALAHAN':
        final m = _db.opdPermasalahanList.where((e) => e.id == id).firstOrNull;
        if (m != null) {
          m.deletedAt = null;
          m.deletedBy = null;
        }
        break;
      case 'USER':
        final u = _db.userList.where((e) => e.id == id).firstOrNull;
        if (u != null) {
          u.deletedAt = null;
          u.deletedBy = null;
          u.isAktif = true;
        }
        break;
    }
    _recordAudit(
      aksi: 'RESTORE',
      modul: modul,
      entitasId: id,
      ringkasan: 'Memulihkan data $modul ($id) dari soft delete',
    );
    await _save();
  }

  void selectTahun(String tahunId) {
    _selectedTahunId = tahunId;
    notifyListeners();
  }

  // --- Helper Lookups (3NF Joins!) ---
  MasterTahun get activeTahun => _db.tahunList.firstWhere(
        (t) => t.id == _selectedTahunId,
        orElse: () => _db.tahunList.first,
      );

  MasterOpd get activeOpd => _db.opdList.firstWhere(
        (o) => o.id == _selectedOpdId,
        orElse: () => _db.opdList.first,
      );

  OpdPeriodeMr get activePeriodeMr {
    final found = _db.periodeMrList.where(
      (p) => p.opdId == activeOpd.id && p.tahunId == activeTahun.id,
    );
    if (found.isNotEmpty) return found.first;
    final created = OpdPeriodeMr(
      id: _uuid.v4(),
      tahunId: activeTahun.id,
      opdId: activeOpd.id,
    );
    _db.periodeMrList.add(created);
    return created;
  }

  String unitName(String? unitId) {
    if (unitId == null) return '-';
    final f = _db.unitKerjaList.where((u) => u.id == unitId);
    return f.isEmpty ? '-' : f.first.namaUnit;
  }

  List<OpdUnitKerja> unitsForOpd(String opdId) =>
      _db.unitKerjaList.where((u) => u.opdId == opdId).toList();

  List<RpjmdSasaran> rpjmdSasaranForOpd(String opdId) {
    final ids = _db.opdRpjmdMappingList
        .where((m) => m.opdId == opdId)
        .map((m) => m.rpjmdSasaranId)
        .toSet();
    return _db.rpjmdSasaranList.where((s) => ids.contains(s.id)).toList();
  }

  RpjmdTujuan? rpjmdTujuanById(String id) {
    final f = _db.rpjmdTujuanList.where((t) => t.id == id);
    return f.isEmpty ? null : f.first;
  }

  // --- Pohon Kinerja Joins ---
  List<OpdTujuan> tujuanForPeriode(String periodeId) =>
      _db.opdTujuanList.where((t) => t.periodeMrId == periodeId).toList();

  List<OpdSasaran> sasaranForTujuan(String tujuanId) =>
      _db.opdSasaranList.where((s) => s.opdTujuanId == tujuanId).toList();

  List<OpdSasaran> allSasaranForPeriode(String periodeId) {
    final tIds = tujuanForPeriode(periodeId).map((t) => t.id).toSet();
    return _db.opdSasaranList.where((s) => tIds.contains(s.opdTujuanId)).toList();
  }

  List<OpdIku> allIkuForPeriode(String periodeId) {
    final sIds = allSasaranForPeriode(periodeId).map((s) => s.id).toSet();
    return _db.opdIkuList.where((i) => sIds.contains(i.opdSasaranId)).toList();
  }

  List<OpdProgram> allProgramForPeriode(String periodeId) {
    final sIds = allSasaranForPeriode(periodeId).map((s) => s.id).toSet();
    return _db.opdProgramList.where((p) => sIds.contains(p.opdSasaranId)).toList();
  }

  List<OpdPermasalahan> permasalahanForIku(String ikuId) =>
      _db.opdPermasalahanList
          .where((p) => !p.isDeleted && p.opdIkuId == ikuId)
          .toList();

  Future<void> addPermasalahan(String ikuId, String uraian) async {
    final id = _uuid.v4();
    _db.opdPermasalahanList.add(OpdPermasalahan(
      id: id,
      opdIkuId: ikuId,
      uraianPermasalahan: uraian,
    ));
    _recordAudit(
      aksi: 'CREATE',
      modul: 'POHON_KINERJA',
      entitasId: id,
      ringkasan: 'Menambah permasalahan: $uraian',
    );
    await _save();
  }

  Future<void> deletePermasalahan(String id) async {
    final target = _db.opdPermasalahanList
        .where((e) => e.id == id && !e.isDeleted)
        .firstOrNull;
    if (target == null) return;
    target.deletedAt = DateTime.now().toIso8601String();
    target.deletedBy = _currentUser?.username ?? 'system';
    _recordAudit(
      aksi: 'SOFT_DELETE',
      modul: 'POHON_KINERJA',
      entitasId: id,
      ringkasan: 'Menghapus (soft delete) permasalahan: ${target.uraianPermasalahan}',
    );
    await _save();
  }

  Future<void> toggleProgramPic(String programId, String unitId) async {
    final pr = _db.opdProgramList.where((p) => p.id == programId).firstOrNull;
    if (pr == null) return;
    if (pr.picUnitIds.contains(unitId)) {
      pr.picUnitIds.remove(unitId);
    } else {
      pr.picUnitIds.add(unitId);
    }
    _recordAudit(
      aksi: 'UPDATE',
      modul: 'POHON_KINERJA',
      entitasId: programId,
      ringkasan: 'Memperbarui PIC (${unitName(unitId)}) pada program ${pr.namaProgram}',
    );
    await _save();
  }

  List<OpdKegiatan> kegiatanForProgram(String programId) =>
      _db.opdKegiatanList.where((k) => k.opdProgramId == programId).toList();

  List<OpdSubKegiatan> subKegiatanForKegiatan(String kegiatanId) =>
      _db.opdSubKegiatanList.where((sk) => sk.opdKegiatanId == kegiatanId).toList();

  List<OpdProsesBisnis> prosesForSubKegiatan(String subId) =>
      _db.opdProsesBisnisList.where((p) => p.opdSubKegiatanId == subId).toList();

  List<OpdProsesBisnis> allProsesForPeriode(String periodeId) {
    final pIds = allProgramForPeriode(periodeId).map((p) => p.id).toSet();
    final kIds = _db.opdKegiatanList
        .where((k) => pIds.contains(k.opdProgramId))
        .map((k) => k.id)
        .toSet();
    final skIds = _db.opdSubKegiatanList
        .where((sk) => kIds.contains(sk.opdKegiatanId))
        .map((sk) => sk.id)
        .toSet();
    return _db.opdProsesBisnisList
        .where((pb) => skIds.contains(pb.opdSubKegiatanId))
        .toList();
  }

  /// Resolusi hirarki lengkap Program > Kegiatan > Sub Kegiatan > Aktivitas dari prosesBisnisId
  String describeProsesBisnis(String? pbId) {
    if (pbId == null) return '-';
    final pb = _db.opdProsesBisnisList.where((e) => e.id == pbId).firstOrNull;
    if (pb == null) return '-';
    final sk = _db.opdSubKegiatanList
        .where((e) => e.id == pb.opdSubKegiatanId)
        .firstOrNull;
    final kg = sk == null
        ? null
        : _db.opdKegiatanList.where((e) => e.id == sk.opdKegiatanId).firstOrNull;
    return '${kg?.namaKegiatan ?? ""} › ${sk?.namaSubKegiatan ?? ""} › ${pb.namaAktivitas}';
  }

  String describeIku(String? ikuId) {
    if (ikuId == null) return '-';
    final iku = _db.opdIkuList.where((e) => e.id == ikuId).firstOrNull;
    if (iku == null) return '-';
    return '${iku.nomor} ${iku.uraianIku} (Target: ${iku.target})';
  }

  String describeRpjmdSasaran(String? sasaranId) {
    if (sasaranId == null) return '-';
    final s = _db.rpjmdSasaranList.where((e) => e.id == sasaranId).firstOrNull;
    return s == null ? '-' : '${s.kode} ${s.uraianSasaran}';
  }

  // --- Register Risiko & Views Otomatis (ANTI-TEMUAN INSPEKTORAT!) ---
  List<RisikoRecord> risikoForPeriode(String periodeId, {TipeRisiko? tipe}) {
    return _db.risikoList.where((r) {
      if (r.isDeleted) return false;
      if (r.periodeMrId != periodeId) return false;
      if (tipe != null && r.tipeRisiko != tipe) return false;
      return true;
    }).toList();
  }

  /// VIEW FORM 5: HANYA Risiko aktif dengan skor >= seleraRisiko (12), terurut skor tertinggi!
  List<RisikoRecord> priorityRisksForPeriode(String periodeId, {bool includeFraudKemitraan = false}) {
    final appetite = activeTahun.seleraRisiko;
    final list = _db.risikoList.where((r) {
      if (r.isDeleted) return false;
      if (r.periodeMrId != periodeId) return false;
      if (!includeFraudKemitraan &&
          (r.tipeRisiko == TipeRisiko.fraud || r.tipeRisiko == TipeRisiko.kemitraan)) {
        return false;
      }
      return r.skorRisiko >= appetite;
    }).toList();
    list.sort((a, b) => b.skorRisiko.compareTo(a.skorRisiko));
    return list;
  }

  List<RisikoRecord> acceptedRisksForPeriode(String periodeId) {
    final appetite = activeTahun.seleraRisiko;
    return _db.risikoList.where((r) {
      if (r.isDeleted) return false;
      if (r.periodeMrId != periodeId) return false;
      if (r.tipeRisiko == TipeRisiko.fraud || r.tipeRisiko == TipeRisiko.kemitraan) {
        return false;
      }
      return r.skorRisiko < appetite;
    }).toList();
  }

  List<RtpRecord> rtpForRisiko(String risikoId) =>
      _db.rtpList.where((e) => !e.isDeleted && e.risikoId == risikoId).toList();

  /// Semua RTP aktif milik periode ini yang berasal dari RISIKO PRIORITAS (skor >= seleraRisiko)
  List<RtpRecord> priorityRtpsForPeriode(String periodeId) {
    final pIds = priorityRisksForPeriode(periodeId, includeFraudKemitraan: true)
        .map((r) => r.id)
        .toSet();
    return _db.rtpList
        .where((rtp) => !rtp.isDeleted && pIds.contains(rtp.risikoId))
        .toList();
  }

  List<RtpInfokomRecord> infokomForPeriode(String periodeId) {
    final rtpIds = priorityRtpsForPeriode(periodeId).map((e) => e.id).toSet();
    return _db.infokomList
        .where((i) => !i.isDeleted && rtpIds.contains(i.rtpId))
        .toList();
  }

  List<RtpMonitoringRecord> monitoringForPeriode(String periodeId) {
    final rtpIds = priorityRtpsForPeriode(periodeId).map((e) => e.id).toSet();
    return _db.monitoringList
        .where((m) => !m.isDeleted && rtpIds.contains(m.rtpId))
        .toList();
  }

  List<KejadianRisikoRecord> kejadianForPeriode(String periodeId) {
    final rIds = risikoForPeriode(periodeId).map((e) => e.id).toSet();
    return _db.kejadianList
        .where((k) => !k.isDeleted && rIds.contains(k.risikoId))
        .toList();
  }

  List<ReviuInspektoratRecord> reviuForPeriode(String periodeId) {
    final list = _db.reviuList.where((r) => r.periodeMrId == periodeId).toList();
    list.sort((a, b) => a.urutan.compareTo(b.urutan));
    return list;
  }

  RisikoRecord? risikoById(String id) =>
      _db.risikoList.where((r) => !r.isDeleted && r.id == id).firstOrNull;

  RtpRecord? rtpById(String id) =>
      _db.rtpList.where((r) => !r.isDeleted && r.id == id).firstOrNull;

  String nextKodeRisiko(String periodeId, TipeRisiko tipe) {
    final count = risikoForPeriode(periodeId, tipe: tipe).length;
    return '${tipe.prefix}${count + 1}';
  }

  // ============================================================================
  // CRUD OPERATIONS
  // ============================================================================

  // --- Master Pemda ---
  Future<void> upsertOpd(MasterOpd opd) async {
    final i = _db.opdList.indexWhere((e) => e.id == opd.id);
    final isUpdate = i >= 0;
    if (isUpdate) {
      _db.opdList[i] = opd;
    } else {
      _db.opdList.add(opd);
    }
    _recordAudit(
      aksi: isUpdate ? 'UPDATE' : 'CREATE',
      modul: 'MASTER_OPD',
      entitasId: opd.id,
      opdIdOverride: opd.id,
      ringkasan: '${isUpdate ? "Memperbarui" : "Menambah"} OPD: ${opd.kodeOpd} — ${opd.namaOpd}',
    );
    await _save();
  }

  Future<void> addUnitKerja(String opdId, String namaUnit) async {
    final id = _uuid.v4();
    _db.unitKerjaList.add(OpdUnitKerja(
      id: id,
      opdId: opdId,
      namaUnit: namaUnit,
    ));
    _recordAudit(
      aksi: 'CREATE',
      modul: 'MASTER_OPD',
      entitasId: id,
      opdIdOverride: opdId,
      ringkasan: 'Menambah Unit Kerja / Tim: $namaUnit',
    );
    await _save();
  }

  Future<void> addRpjmdTujuan(String kode, String uraian) async {
    _db.rpjmdTujuanList.add(RpjmdTujuan(
      id: _uuid.v4(),
      kode: kode,
      uraianTujuan: uraian,
    ));
    await _save();
  }

  Future<void> addRpjmdSasaran(
      String tujuanId, String kode, String uraian, String iku) async {
    _db.rpjmdSasaranList.add(RpjmdSasaran(
      id: _uuid.v4(),
      rpjmdTujuanId: tujuanId,
      kode: kode,
      uraianSasaran: uraian,
      ikuRpjmd: iku,
    ));
    await _save();
  }

  Future<void> toggleOpdRpjmdMapping(String opdId, String sasaranId) async {
    final existing = _db.opdRpjmdMappingList
        .where((m) => m.opdId == opdId && m.rpjmdSasaranId == sasaranId)
        .toList();
    if (existing.isNotEmpty) {
      _db.opdRpjmdMappingList
          .removeWhere((m) => m.opdId == opdId && m.rpjmdSasaranId == sasaranId);
    } else {
      _db.opdRpjmdMappingList.add(OpdRpjmdMapping(
        id: _uuid.v4(),
        opdId: opdId,
        rpjmdSasaranId: sasaranId,
      ));
    }
    await _save();
  }

  // --- Pohon Kinerja OPD ---
  Future<void> addOpdTujuan(String nomor, String uraian) async {
    final id = _uuid.v4();
    _db.opdTujuanList.add(OpdTujuan(
      id: id,
      periodeMrId: activePeriodeMr.id,
      nomor: nomor,
      uraianTujuan: uraian,
    ));
    _recordAudit(
      aksi: 'CREATE',
      modul: 'POHON_KINERJA',
      entitasId: id,
      ringkasan: 'Menambah Tujuan OPD ($nomor): $uraian',
    );
    await _save();
  }

  Future<void> addOpdSasaran(String tujuanId, String nomor, String uraian) async {
    final id = _uuid.v4();
    _db.opdSasaranList.add(OpdSasaran(
      id: id,
      opdTujuanId: tujuanId,
      nomor: nomor,
      uraianSasaran: uraian,
    ));
    _recordAudit(
      aksi: 'CREATE',
      modul: 'POHON_KINERJA',
      entitasId: id,
      ringkasan: 'Menambah Sasaran OPD ($nomor): $uraian',
    );
    await _save();
  }

  Future<void> addOpdIku(String sasaranId, String nomor, String uraian, String target) async {
    final id = _uuid.v4();
    _db.opdIkuList.add(OpdIku(
      id: id,
      opdSasaranId: sasaranId,
      nomor: nomor,
      uraianIku: uraian,
      target: target,
    ));
    _recordAudit(
      aksi: 'CREATE',
      modul: 'POHON_KINERJA',
      entitasId: id,
      ringkasan: 'Menambah Indikator Kinerja ($nomor): $uraian (Target: $target)',
    );
    await _save();
  }

  Future<void> addOpdProgram(String sasaranId, String kode, String nama) async {
    final id = _uuid.v4();
    _db.opdProgramList.add(OpdProgram(
      id: id,
      opdSasaranId: sasaranId,
      kode: kode,
      namaProgram: nama,
    ));
    _recordAudit(
      aksi: 'CREATE',
      modul: 'POHON_KINERJA',
      entitasId: id,
      ringkasan: 'Menambah Program ($kode): $nama',
    );
    await _save();
  }

  Future<void> addOpdKegiatan(String programId, String kode, String nama, String indikator, String target) async {
    final id = _uuid.v4();
    _db.opdKegiatanList.add(OpdKegiatan(
      id: id,
      opdProgramId: programId,
      kode: kode,
      namaKegiatan: nama,
      indikatorKegiatan: indikator,
      target: target,
    ));
    _recordAudit(
      aksi: 'CREATE',
      modul: 'POHON_KINERJA',
      entitasId: id,
      ringkasan: 'Menambah Kegiatan ($kode): $nama',
    );
    await _save();
  }

  Future<void> addOpdSubKegiatan(String kegiatanId, String kode, String nama, String indikator, String target) async {
    final id = _uuid.v4();
    _db.opdSubKegiatanList.add(OpdSubKegiatan(
      id: id,
      opdKegiatanId: kegiatanId,
      kode: kode,
      namaSubKegiatan: nama,
      indikatorSubKegiatan: indikator,
      target: target,
    ));
    _recordAudit(
      aksi: 'CREATE',
      modul: 'POHON_KINERJA',
      entitasId: id,
      ringkasan: 'Menambah Sub Kegiatan/RO ($kode): $nama',
    );
    await _save();
  }

  Future<void> addProsesBisnis(String subId, String aktivitas) async {
    final count = prosesForSubKegiatan(subId).length;
    final id = _uuid.v4();
    _db.opdProsesBisnisList.add(OpdProsesBisnis(
      id: id,
      opdSubKegiatanId: subId,
      urutan: count + 1,
      namaAktivitas: aktivitas,
    ));
    _recordAudit(
      aksi: 'CREATE',
      modul: 'POHON_KINERJA',
      entitasId: id,
      ringkasan: 'Menambah Proses Bisnis: $aktivitas',
    );
    await _save();
  }

  // --- Register Risiko & FGD ---
  Future<void> upsertRisiko(RisikoRecord r) async {
    final i = _db.risikoList.indexWhere((e) => e.id == r.id);
    final isUpdate = i >= 0;
    if (isUpdate) {
      _db.risikoList[i] = r;
    } else {
      _db.risikoList.add(r);
    }
    _recordAudit(
      aksi: isUpdate ? 'UPDATE' : 'CREATE',
      modul: 'RISIKO',
      entitasId: r.id,
      ringkasan:
          '${isUpdate ? "Memperbarui" : "Menambah"} Risiko ${r.kodeRisiko} (K=${r.skalaKemungkinan}, D=${r.skalaDampak}, Skor=${r.skorRisiko}): ${r.pernyataanRisiko}',
      detail: {
        'kode': r.kodeRisiko,
        'tipe': r.tipeRisiko.name,
        'k': r.skalaKemungkinan,
        'd': r.skalaDampak,
        'skor': r.skorRisiko,
      },
    );
    await _save();
  }

  Future<void> deleteRisiko(String id) async {
    final old = risikoById(id);
    if (old == null) return;
    final now = DateTime.now().toIso8601String();
    final actor = _currentUser?.username ?? 'system';
    old.deletedAt = now;
    old.deletedBy = actor;
    final rtpIds = <String>{};
    for (final rtp in _db.rtpList.where((e) => e.risikoId == id && !e.isDeleted)) {
      rtp.deletedAt = now;
      rtp.deletedBy = actor;
      rtpIds.add(rtp.id);
    }
    for (final inf in _db.infokomList.where((e) => rtpIds.contains(e.rtpId) && !e.isDeleted)) {
      inf.deletedAt = now;
      inf.deletedBy = actor;
    }
    for (final mon in _db.monitoringList.where((e) => rtpIds.contains(e.rtpId) && !e.isDeleted)) {
      mon.deletedAt = now;
      mon.deletedBy = actor;
    }
    for (final kj in _db.kejadianList.where((e) => e.risikoId == id && !e.isDeleted)) {
      kj.deletedAt = now;
      kj.deletedBy = actor;
    }
    _recordAudit(
      aksi: 'SOFT_DELETE',
      modul: 'RISIKO',
      entitasId: id,
      ringkasan:
          'Menghapus (soft delete) Risiko ${old.kodeRisiko}: ${old.pernyataanRisiko}',
    );
    await _save();
  }

  List<FgdResponden> fgdRespondenForPeriode(String periodeId) {
    final list = _db.fgdRespondenList.where((e) => e.periodeMrId == periodeId).toList();
    if (list.isEmpty) {
      for (var i = 0; i < 6; i++) {
        final item = FgdResponden(
          id: _uuid.v4(),
          periodeMrId: periodeId,
          urutan: i + 1,
          namaResponden: 'Peserta FGD ${i + 1}',
        );
        _db.fgdRespondenList.add(item);
        list.add(item);
      }
    }
    list.sort((a, b) => a.urutan.compareTo(b.urutan));
    return list;
  }

  RisikoFgdNilai? getFgdNilai(String risikoId, String respondenId) {
    return _db.fgdNilaiList
        .where((e) => e.risikoId == risikoId && e.respondenId == respondenId)
        .firstOrNull;
  }

  Future<void> setFgdNilai({
    required String risikoId,
    required String respondenId,
    int? kemungkinan,
    int? dampak,
  }) async {
    final existing = getFgdNilai(risikoId, respondenId);
    if (existing != null) {
      if (kemungkinan != null) existing.nilaiKemungkinan = kemungkinan;
      if (dampak != null) existing.nilaiDampak = dampak;
    } else {
      _db.fgdNilaiList.add(RisikoFgdNilai(
        risikoId: risikoId,
        respondenId: respondenId,
        nilaiKemungkinan: kemungkinan ?? 3,
        nilaiDampak: dampak ?? 3,
      ));
    }

    // Trigger otomatis hitung Modus -> sinkron ke tabel risiko
    final allVals = _db.fgdNilaiList.where((e) => e.risikoId == risikoId).toList();
    final modeK = RiskCalculator.calculateMode(allVals.map((e) => e.nilaiKemungkinan).toList());
    final modeD = RiskCalculator.calculateMode(allVals.map((e) => e.nilaiDampak).toList());
    final r = risikoById(risikoId);
    if (r != null && modeK > 0 && modeD > 0) {
      r.skalaKemungkinan = modeK;
      r.skalaDampak = modeD;
    }
    await _save();
  }

  // --- RTP, Infokom, Monitoring, Kejadian Risiko, Reviu ---
  Future<void> upsertRtp(RtpRecord rtp) async {
    final i = _db.rtpList.indexWhere((e) => e.id == rtp.id);
    final isUpdate = i >= 0;
    if (isUpdate) {
      _db.rtpList[i] = rtp;
    } else {
      _db.rtpList.add(rtp);
    }
    final rk = risikoById(rtp.risikoId);
    _recordAudit(
      aksi: isUpdate ? 'UPDATE' : 'CREATE',
      modul: 'RTP',
      entitasId: rtp.id,
      ringkasan:
          '${isUpdate ? "Memperbarui" : "Menambah"} RTP untuk ${rk?.kodeRisiko ?? rtp.risikoId}: ${rtp.rencanaTindak}',
    );
    await _save();
  }

  Future<void> deleteRtp(String id) async {
    final rtp = rtpById(id);
    if (rtp == null) return;
    final now = DateTime.now().toIso8601String();
    final actor = _currentUser?.username ?? 'system';
    rtp.deletedAt = now;
    rtp.deletedBy = actor;
    for (final inf in _db.infokomList.where((e) => e.rtpId == id && !e.isDeleted)) {
      inf.deletedAt = now;
      inf.deletedBy = actor;
    }
    for (final mon in _db.monitoringList.where((e) => e.rtpId == id && !e.isDeleted)) {
      mon.deletedAt = now;
      mon.deletedBy = actor;
    }
    _recordAudit(
      aksi: 'SOFT_DELETE',
      modul: 'RTP',
      entitasId: id,
      ringkasan: 'Menghapus (soft delete) RTP: ${rtp.rencanaTindak}',
    );
    await _save();
  }

  Future<void> upsertInfokom(RtpInfokomRecord item) async {
    final i = _db.infokomList.indexWhere((e) => e.id == item.id);
    final isUpdate = i >= 0;
    if (isUpdate) {
      _db.infokomList[i] = item;
    } else {
      _db.infokomList.add(item);
    }
    _recordAudit(
      aksi: isUpdate ? 'UPDATE' : 'CREATE',
      modul: 'INFOKOM',
      entitasId: item.id,
      ringkasan: '${isUpdate ? "Memperbarui" : "Menambah"} Infokom: ${item.mediaSarana}',
    );
    await _save();
  }

  Future<void> deleteInfokom(String id) async {
    final target = _db.infokomList
        .where((e) => e.id == id && !e.isDeleted)
        .firstOrNull;
    if (target == null) return;
    target.deletedAt = DateTime.now().toIso8601String();
    target.deletedBy = _currentUser?.username ?? 'system';
    _recordAudit(
      aksi: 'SOFT_DELETE',
      modul: 'INFOKOM',
      entitasId: id,
      ringkasan: 'Menghapus (soft delete) Infokom: ${target.mediaSarana}',
    );
    await _save();
  }

  Future<void> upsertMonitoring(RtpMonitoringRecord item) async {
    final i = _db.monitoringList.indexWhere((e) => e.id == item.id);
    final isUpdate = i >= 0;
    if (isUpdate) {
      _db.monitoringList[i] = item;
    } else {
      _db.monitoringList.add(item);
    }
    _recordAudit(
      aksi: isUpdate ? 'UPDATE' : 'CREATE',
      modul: 'MONITORING',
      entitasId: item.id,
      ringkasan:
          '${isUpdate ? "Memperbarui" : "Menambah"} Monitoring PI: ${item.metodePemantauan}',
    );
    await _save();
  }

  Future<void> deleteMonitoring(String id) async {
    final target = _db.monitoringList
        .where((e) => e.id == id && !e.isDeleted)
        .firstOrNull;
    if (target == null) return;
    target.deletedAt = DateTime.now().toIso8601String();
    target.deletedBy = _currentUser?.username ?? 'system';
    _recordAudit(
      aksi: 'SOFT_DELETE',
      modul: 'MONITORING',
      entitasId: id,
      ringkasan: 'Menghapus (soft delete) Monitoring PI: ${target.metodePemantauan}',
    );
    await _save();
  }

  Future<void> upsertKejadian(KejadianRisikoRecord item) async {
    final i = _db.kejadianList.indexWhere((e) => e.id == item.id);
    final isUpdate = i >= 0;
    if (isUpdate) {
      _db.kejadianList[i] = item;
    } else {
      _db.kejadianList.add(item);
    }
    _recordAudit(
      aksi: isUpdate ? 'UPDATE' : 'CREATE',
      modul: 'KEJADIAN',
      entitasId: item.id,
      ringkasan:
          '${isUpdate ? "Memperbarui" : "Mencatat"} Kejadian Risiko (${item.periodeTerjadi}): ${item.sebabKejadian}',
    );
    await _save();
  }

  Future<void> deleteKejadian(String id) async {
    final target = _db.kejadianList
        .where((e) => e.id == id && !e.isDeleted)
        .firstOrNull;
    if (target == null) return;
    target.deletedAt = DateTime.now().toIso8601String();
    target.deletedBy = _currentUser?.username ?? 'system';
    _recordAudit(
      aksi: 'SOFT_DELETE',
      modul: 'KEJADIAN',
      entitasId: id,
      ringkasan: 'Menghapus (soft delete) Kejadian Risiko (${target.periodeTerjadi})',
    );
    await _save();
  }

  Future<void> updateReviu(ReviuInspektoratRecord item) async {
    final i = _db.reviuList.indexWhere((e) => e.id == item.id);
    if (i >= 0) {
      _db.reviuList[i] = item;
    } else {
      _db.reviuList.add(item);
    }
    _recordAudit(
      aksi: 'UPDATE',
      modul: 'REVIU',
      entitasId: item.id,
      ringkasan:
          'Memperbarui Reviu Inspektorat ${item.namaFormulir} (Status: ${item.statusTindakLanjut})',
    );
    await _save();
  }

  // --- Backup & Restore JSON (Full Database atau Per OPD) ---
  ({
    int unitCount,
    int periodeCount,
    int programCount,
    int kegiatanCount,
    int risikoCount,
    int rtpCount,
    int userCount,
  }) opdStatsSummary(String opdId) {
    final unitCount = _db.unitKerjaList.where((u) => u.opdId == opdId).length;
    final perIds = _db.periodeMrList
        .where((p) => p.opdId == opdId)
        .map((p) => p.id)
        .toSet();
    final tujIds = _db.opdTujuanList
        .where((t) => perIds.contains(t.periodeMrId))
        .map((t) => t.id)
        .toSet();
    final sasIds = _db.opdSasaranList
        .where((s) => tujIds.contains(s.opdTujuanId))
        .map((s) => s.id)
        .toSet();
    final progIds = _db.opdProgramList
        .where((p) => sasIds.contains(p.opdSasaranId))
        .map((p) => p.id)
        .toSet();
    final kegCount =
        _db.opdKegiatanList.where((k) => progIds.contains(k.opdProgramId)).length;
    final rkIds = _db.risikoList
        .where((r) => !r.isDeleted && perIds.contains(r.periodeMrId))
        .map((r) => r.id)
        .toSet();
    final rtpCount = _db.rtpList
        .where((rtp) => !rtp.isDeleted && rkIds.contains(rtp.risikoId))
        .length;
    final userCount = _db.userList
        .where((u) => !u.isDeleted && u.opdId == opdId)
        .length;
    return (
      unitCount: unitCount,
      periodeCount: perIds.length,
      programCount: progIds.length,
      kegiatanCount: kegCount,
      risikoCount: rkIds.length,
      rtpCount: rtpCount,
      userCount: userCount,
    );
  }

  String exportJson() => exportFullBackupJson();

  String exportFullBackupJson() {
    final payload = {
      'backupType': 'FULL',
      'exportedAt': DateTime.now().toIso8601String(),
      'exportedBy': _currentUser?.username ?? 'admin',
      'data': _db.toJson(),
    };
    return const JsonEncoder.withIndent('  ').convert(payload);
  }

  String exportOpdBackupJson(String opdId) {
    final opd = _db.opdList.where((o) => o.id == opdId).firstOrNull;
    final perList = _db.periodeMrList.where((p) => p.opdId == opdId).toList();
    final perIds = perList.map((p) => p.id).toSet();
    final thnIds = perList.map((p) => p.tahunId).toSet();

    final mapList =
        _db.opdRpjmdMappingList.where((m) => m.opdId == opdId).toList();
    final rpjmdSasIds = mapList.map((m) => m.rpjmdSasaranId).toSet();
    final rpjmdSasList = _db.rpjmdSasaranList
        .where((s) => rpjmdSasIds.contains(s.id))
        .toList();
    final rpjmdTujIds = rpjmdSasList.map((s) => s.rpjmdTujuanId).toSet();
    final rpjmdTujList = _db.rpjmdTujuanList
        .where((t) => rpjmdTujIds.contains(t.id))
        .toList();

    final tujList = _db.opdTujuanList
        .where((t) => perIds.contains(t.periodeMrId))
        .toList();
    final tujIds = tujList.map((t) => t.id).toSet();
    final sasList = _db.opdSasaranList
        .where((s) => tujIds.contains(s.opdTujuanId))
        .toList();
    final sasIds = sasList.map((s) => s.id).toSet();
    final ikuList = _db.opdIkuList
        .where((i) => sasIds.contains(i.opdSasaranId))
        .toList();
    final ikuIds = ikuList.map((i) => i.id).toSet();
    final mslList = _db.opdPermasalahanList
        .where((m) => ikuIds.contains(m.opdIkuId))
        .toList();
    final progList = _db.opdProgramList
        .where((p) => sasIds.contains(p.opdSasaranId))
        .toList();
    final progIds = progList.map((p) => p.id).toSet();
    final kegList = _db.opdKegiatanList
        .where((k) => progIds.contains(k.opdProgramId))
        .toList();
    final kegIds = kegList.map((k) => k.id).toSet();
    final subList = _db.opdSubKegiatanList
        .where((sk) => kegIds.contains(sk.opdKegiatanId))
        .toList();
    final subIds = subList.map((sk) => sk.id).toSet();
    final pbList = _db.opdProsesBisnisList
        .where((pb) => subIds.contains(pb.opdSubKegiatanId))
        .toList();

    final rkList = _db.risikoList
        .where((r) => perIds.contains(r.periodeMrId))
        .toList();
    final rkIds = rkList.map((r) => r.id).toSet();
    final fgdRespList = _db.fgdRespondenList
        .where((f) => perIds.contains(f.periodeMrId))
        .toList();
    final fgdNilaiList = _db.fgdNilaiList
        .where((n) => rkIds.contains(n.risikoId))
        .toList();
    final rtpList = _db.rtpList
        .where((rtp) => rkIds.contains(rtp.risikoId))
        .toList();
    final rtpIds = rtpList.map((rtp) => rtp.id).toSet();
    final infList = _db.infokomList
        .where((i) => rtpIds.contains(i.rtpId))
        .toList();
    final monList = _db.monitoringList
        .where((m) => rtpIds.contains(m.rtpId))
        .toList();
    final kjList = _db.kejadianList
        .where((k) => rkIds.contains(k.risikoId))
        .toList();
    final revList = _db.reviuList
        .where((r) => perIds.contains(r.periodeMrId))
        .toList();
    final usrList = _db.userList.where((u) => u.opdId == opdId).toList();

    final slice = NormalizedDatabase(
      tahunList: _db.tahunList.where((t) => thnIds.contains(t.id)).toList(),
      opdList: opd != null ? [opd] : [],
      unitKerjaList: _db.unitKerjaList.where((u) => u.opdId == opdId).toList(),
      rpjmdTujuanList: rpjmdTujList,
      rpjmdSasaranList: rpjmdSasList,
      opdRpjmdMappingList: mapList,
      periodeMrList: perList,
      opdTujuanList: tujList,
      opdSasaranList: sasList,
      opdIkuList: ikuList,
      opdProgramList: progList,
      opdPermasalahanList: mslList,
      opdKegiatanList: kegList,
      opdSubKegiatanList: subList,
      opdProsesBisnisList: pbList,
      risikoList: rkList,
      fgdRespondenList: fgdRespList,
      fgdNilaiList: fgdNilaiList,
      rtpList: rtpList,
      infokomList: infList,
      monitoringList: monList,
      kejadianList: kjList,
      reviuList: revList,
      userList: usrList,
      auditTrailList: _db.auditTrailList.where((a) => a.opdId == opdId).toList(),
    );

    final payload = {
      'backupType': 'PER_OPD',
      'opdId': opdId,
      'opdKode': opd?.kodeOpd ?? '',
      'opdNama': opd?.namaOpd ?? opdId,
      'exportedAt': DateTime.now().toIso8601String(),
      'exportedBy': _currentUser?.username ?? 'admin',
      'data': slice.toJson(),
    };
    return const JsonEncoder.withIndent('  ').convert(payload);
  }

  ({
    String backupType,
    String? opdId,
    String? opdNama,
    String? exportedAt,
    int opdCount,
    int risikoCount,
    int rtpCount,
    int userCount,
  }) inspectBackupJson(String raw) {
    final decoded = jsonDecode(raw) as Map<String, dynamic>;
    final hasEnvelope = decoded.containsKey('backupType') && decoded['data'] is Map;
    final backupType = hasEnvelope ? (decoded['backupType'] as String) : 'FULL';
    final dataMap = hasEnvelope
        ? Map<String, dynamic>.from(decoded['data'] as Map)
        : decoded;
    final parsed = NormalizedDatabase.fromJson(dataMap);
    return (
      backupType: backupType,
      opdId: decoded['opdId']?.toString(),
      opdNama: decoded['opdNama']?.toString() ??
          (parsed.opdList.isNotEmpty ? parsed.opdList.first.namaOpd : null),
      exportedAt: decoded['exportedAt']?.toString(),
      opdCount: parsed.opdList.length,
      risikoCount: parsed.risikoList.where((r) => !r.isDeleted).length,
      rtpCount: parsed.rtpList.where((r) => !r.isDeleted).length,
      userCount: parsed.userList.where((u) => !u.isDeleted).length,
    );
  }

  Future<String> importJson(String raw) => restoreBackupJson(raw);

  Future<String> restoreBackupJson(String raw) async {
    if (!canEditMasterPemda) {
      throw Exception('Hanya Admin Pemda yang berhak melakukan restore data.');
    }
    final decoded = jsonDecode(raw) as Map<String, dynamic>;
    final hasEnvelope = decoded.containsKey('backupType') && decoded['data'] is Map;
    final backupType = hasEnvelope ? (decoded['backupType'] as String) : 'FULL';
    final dataMap = hasEnvelope
        ? Map<String, dynamic>.from(decoded['data'] as Map)
        : decoded;
    final incoming = NormalizedDatabase.fromJson(dataMap);

    if (backupType == 'PER_OPD') {
      final targetOpdId = decoded['opdId']?.toString() ??
          (incoming.opdList.isNotEmpty ? incoming.opdList.first.id : null);
      if (targetOpdId == null || targetOpdId.isEmpty) {
        throw Exception('File backup per-OPD tidak memiliki ID OPD yang valid.');
      }

      // 1. Kumpulkan ID lama milik targetOpdId untuk diganti secara bersih tanpa menyentuh OPD lain
      final oldPerIds = _db.periodeMrList
          .where((p) => p.opdId == targetOpdId)
          .map((p) => p.id)
          .toSet();
      final oldTujIds = _db.opdTujuanList
          .where((t) => oldPerIds.contains(t.periodeMrId))
          .map((t) => t.id)
          .toSet();
      final oldSasIds = _db.opdSasaranList
          .where((s) => oldTujIds.contains(s.opdTujuanId))
          .map((s) => s.id)
          .toSet();
      final oldIkuIds = _db.opdIkuList
          .where((i) => oldSasIds.contains(i.opdSasaranId))
          .map((i) => i.id)
          .toSet();
      final oldProgIds = _db.opdProgramList
          .where((p) => oldSasIds.contains(p.opdSasaranId))
          .map((p) => p.id)
          .toSet();
      final oldKegIds = _db.opdKegiatanList
          .where((k) => oldProgIds.contains(k.opdProgramId))
          .map((k) => k.id)
          .toSet();
      final oldSubIds = _db.opdSubKegiatanList
          .where((sk) => oldKegIds.contains(sk.opdKegiatanId))
          .map((sk) => sk.id)
          .toSet();
      final oldRkIds = _db.risikoList
          .where((r) => oldPerIds.contains(r.periodeMrId))
          .map((r) => r.id)
          .toSet();
      final oldRtpIds = _db.rtpList
          .where((r) => oldRkIds.contains(r.risikoId))
          .map((r) => r.id)
          .toSet();

      // 2. Hapus slice lama khusus targetOpdId
      _db.opdList.removeWhere((o) => o.id == targetOpdId);
      _db.unitKerjaList.removeWhere((u) => u.opdId == targetOpdId);
      _db.opdRpjmdMappingList.removeWhere((m) => m.opdId == targetOpdId);
      _db.periodeMrList.removeWhere((p) => p.opdId == targetOpdId);
      _db.opdTujuanList.removeWhere((t) => oldPerIds.contains(t.periodeMrId));
      _db.opdSasaranList.removeWhere((s) => oldTujIds.contains(s.opdTujuanId));
      _db.opdIkuList.removeWhere((i) => oldSasIds.contains(i.opdSasaranId));
      _db.opdPermasalahanList.removeWhere((m) => oldIkuIds.contains(m.opdIkuId));
      _db.opdProgramList.removeWhere((p) => oldSasIds.contains(p.opdSasaranId));
      _db.opdKegiatanList.removeWhere((k) => oldProgIds.contains(k.opdProgramId));
      _db.opdSubKegiatanList.removeWhere((sk) => oldKegIds.contains(sk.opdKegiatanId));
      _db.opdProsesBisnisList.removeWhere((pb) => oldSubIds.contains(pb.opdSubKegiatanId));
      _db.risikoList.removeWhere((r) => oldPerIds.contains(r.periodeMrId));
      _db.fgdRespondenList.removeWhere((f) => oldPerIds.contains(f.periodeMrId));
      _db.fgdNilaiList.removeWhere((n) => oldRkIds.contains(n.risikoId));
      _db.rtpList.removeWhere((r) => oldRkIds.contains(r.risikoId));
      _db.infokomList.removeWhere((i) => oldRtpIds.contains(i.rtpId));
      _db.monitoringList.removeWhere((m) => oldRtpIds.contains(m.rtpId));
      _db.kejadianList.removeWhere((k) => oldRkIds.contains(k.risikoId));
      _db.reviuList.removeWhere((r) => oldPerIds.contains(r.periodeMrId));
      _db.userList.removeWhere((u) => u.opdId == targetOpdId);

      // 3. Pastikan master referensi tahun & RPJMD yang dipakai tetap ada
      for (final t in incoming.tahunList) {
        if (!_db.tahunList.any((e) => e.id == t.id)) _db.tahunList.add(t);
      }
      for (final rt in incoming.rpjmdTujuanList) {
        if (!_db.rpjmdTujuanList.any((e) => e.id == rt.id)) {
          _db.rpjmdTujuanList.add(rt);
        }
      }
      for (final rs in incoming.rpjmdSasaranList) {
        if (!_db.rpjmdSasaranList.any((e) => e.id == rs.id)) {
          _db.rpjmdSasaranList.add(rs);
        }
      }

      // 4. Masukkan data baru dari backup OPD
      _db.opdList.addAll(incoming.opdList);
      _db.unitKerjaList.addAll(incoming.unitKerjaList);
      _db.opdRpjmdMappingList.addAll(incoming.opdRpjmdMappingList);
      _db.periodeMrList.addAll(incoming.periodeMrList);
      _db.opdTujuanList.addAll(incoming.opdTujuanList);
      _db.opdSasaranList.addAll(incoming.opdSasaranList);
      _db.opdIkuList.addAll(incoming.opdIkuList);
      _db.opdPermasalahanList.addAll(incoming.opdPermasalahanList);
      _db.opdProgramList.addAll(incoming.opdProgramList);
      _db.opdKegiatanList.addAll(incoming.opdKegiatanList);
      _db.opdSubKegiatanList.addAll(incoming.opdSubKegiatanList);
      _db.opdProsesBisnisList.addAll(incoming.opdProsesBisnisList);
      _db.risikoList.addAll(incoming.risikoList);
      _db.fgdRespondenList.addAll(incoming.fgdRespondenList);
      _db.fgdNilaiList.addAll(incoming.fgdNilaiList);
      _db.rtpList.addAll(incoming.rtpList);
      _db.infokomList.addAll(incoming.infokomList);
      _db.monitoringList.addAll(incoming.monitoringList);
      _db.kejadianList.addAll(incoming.kejadianList);
      _db.reviuList.addAll(incoming.reviuList);
      _db.userList.addAll(incoming.userList);

      final opdNama = decoded['opdNama']?.toString() ??
          (incoming.opdList.isNotEmpty ? incoming.opdList.first.namaOpd : targetOpdId);
      _recordAudit(
        aksi: 'RESTORE',
        modul: 'BACKUP',
        entitasId: targetOpdId,
        opdIdOverride: targetOpdId,
        ringkasan: 'Restore data per-OPD ($opdNama) dari file backup JSON (OPD lain tidak terpengaruh)',
      );
      await _save();
      return 'Berhasil me-restore data OPD "$opdNama" tanpa mengubah OPD lain.';
    }

    // Mode FULL Restore
    final currentAdmin = _currentUser;
    _db = incoming;
    if (_db.userList.isEmpty) {
      _db.userList = LombokTengahSeed.defaultUsers();
    } else if (currentAdmin != null &&
        !_db.userList.any((u) => u.id == currentAdmin.id)) {
      _db.userList.insert(0, currentAdmin);
    }
    if (_db.opdList.isNotEmpty &&
        !_db.opdList.any((o) => o.id == _selectedOpdId)) {
      _selectedOpdId = _db.opdList.first.id;
    }
    _recordAudit(
      aksi: 'RESTORE',
      modul: 'BACKUP',
      ringkasan:
          'Restore FULL Database (${_db.opdList.length} OPD, ${_db.risikoList.length} Risiko) dari file backup JSON',
    );
    await _save();
    return 'Berhasil me-restore FULL Database (${_db.opdList.length} OPD).';
  }
}
