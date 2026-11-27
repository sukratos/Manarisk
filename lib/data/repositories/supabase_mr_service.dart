import 'package:supabase_flutter/supabase_flutter.dart';
import '../normalized/normalized_models.dart';

enum SupabaseSyncState {
  checking,
  ready,
  schemaMissing,
  offline,
}

/// Layanan Sinkronisasi 2-Arah (Pull & Push) antara aplikasi Flutter dan Database 3NF Supabase.
class SupabaseMrService {
  SupabaseClient get _client => Supabase.instance.client;

  User? get currentUser => _client.auth.currentUser;

  /// Mengecek apakah koneksi aktif dan tabel 3NF (`master_opd`) sudah dibuat di Supabase.
  Future<(SupabaseSyncState, String)> checkStatus() async {
    try {
      await _client.from('master_opd').select('id').limit(1);
      return (SupabaseSyncState.ready, 'Terhubung ke Supabase (Tabel 3NF Siap)');
    } on PostgrestException catch (e) {
      if (e.code == 'PGRST205' || e.message.contains('Could not find the table')) {
        return (
          SupabaseSyncState.schemaMissing,
          'Terhubung ke Supabase, tetapi tabel 3NF belum dibuat (jalankan supabase/setup_all.sql di SQL Editor).'
        );
      }
      return (SupabaseSyncState.offline, 'Supabase: ${e.message}');
    } catch (e) {
      return (SupabaseSyncState.offline, 'Mode Lokal / Offline ($e)');
    }
  }

  Future<void> signInWithEmail(String email, String password) async {
    await _client.auth.signInWithPassword(email: email, password: password);
  }

  Future<void> signOut() async {
    await _client.auth.signOut();
  }

  /// Mengambil seluruh data 19 tabel 3NF dari Supabase PostgreSQL.
  Future<NormalizedDatabase?> pullDatabase() async {
    final tahunRows = await _client.from('master_tahun').select();
    final opdRows = await _client.from('master_opd').select();
    if ((tahunRows as List).isEmpty && (opdRows as List).isEmpty) {
      return null;
    }

    final unitRows = await _client.from('opd_unit_kerja').select();
    final rpjmdTujRows = await _client.from('master_rpjmd_tujuan').select();
    final rpjmdSasRows = await _client.from('master_rpjmd_sasaran').select();
    final mapRows = await _client.from('opd_rpjmd_mapping').select();

    final perRows = await _client.from('opd_periode_mr').select();
    final opdTujRows = await _client.from('opd_tujuan').select();
    final opdSasRows = await _client.from('opd_sasaran').select();
    final ikuRows = await _client.from('opd_iku').select();
    final progRows = await _client.from('opd_program').select();
    final kegRows = await _client.from('opd_kegiatan').select();
    final subRows = await _client.from('opd_sub_kegiatan').select();
    final pbRows = await _client.from('opd_proses_bisnis').select();

    final risikoRows = await _client.from('risiko').select();
    final fgdRespRows = await _client.from('fgd_responden').select();
    final fgdNilaiRows = await _client.from('risiko_fgd_nilai').select();

    final rtpRows = await _client.from('rtp').select();
    final infRows = await _client.from('rtp_infokom').select();
    final monRows = await _client.from('rtp_monitoring').select();
    final kjRows = await _client.from('kejadian_risiko').select();
    final revRows = await _client.from('reviu_inspektorat').select();

    // Tabel opsional (app_users & audit_trail) — agar tetap kompatibel sebelum migrasi SQL dijalankan
    List<dynamic> userRows = const [];
    List<dynamic> auditRows = const [];
    try {
      userRows = await _client.from('app_users').select();
    } catch (_) {}
    try {
      auditRows = await _client
          .from('audit_trail')
          .select()
          .order('created_at', ascending: false)
          .limit(500);
    } catch (_) {}

    return NormalizedDatabase(
      tahunList: tahunRows
          .map((e) => MasterTahun(
                id: e['id'],
                tahun: e['tahun'],
                periodeLabel: e['periode_label'] ?? '',
                seleraRisiko: e['selera_risiko'] ?? 12,
                isAktif: e['is_aktif'] ?? true,
              ))
          .toList(),
      opdList: (opdRows as List)
          .map((e) => MasterOpd(
                id: e['id'],
                kodeOpd: e['kode_opd'] ?? '',
                namaOpd: e['nama_opd'] ?? '',
                urusanPemerintahan: e['urusan_pemerintahan'] ?? 'Urusan Wajib',
                namaKepala: e['nama_kepala'] ?? '',
                pangkatGol: e['pangkat_gol'] ?? '',
                nipKepala: e['nip_kepala'] ?? '',
                jabatanTtd: e['jabatan_ttd'] ?? '',
              ))
          .toList(),
      unitKerjaList: (unitRows as List)
          .map((e) => OpdUnitKerja(
                id: e['id'],
                opdId: e['opd_id'],
                namaUnit: e['nama_unit'] ?? '',
              ))
          .toList(),
      rpjmdTujuanList: (rpjmdTujRows as List)
          .map((e) => RpjmdTujuan(
                id: e['id'],
                periodeRpjmd: e['periode_rpjmd'] ?? '2025-2029',
                kode: e['kode'] ?? '',
                uraianTujuan: e['uraian_tujuan'] ?? '',
              ))
          .toList(),
      rpjmdSasaranList: (rpjmdSasRows as List)
          .map((e) => RpjmdSasaran(
                id: e['id'],
                rpjmdTujuanId: e['rpjmd_tujuan_id'],
                kode: e['kode'] ?? '',
                uraianSasaran: e['uraian_sasaran'] ?? '',
                ikuRpjmd: e['iku_rpjmd'] ?? '',
                targetIku: e['target_iku'] ?? '',
              ))
          .toList(),
      opdRpjmdMappingList: (mapRows as List)
          .map((e) => OpdRpjmdMapping(
                id: e['id'],
                opdId: e['opd_id'],
                rpjmdSasaranId: e['rpjmd_sasaran_id'],
              ))
          .toList(),
      periodeMrList: (perRows as List)
          .map((e) => OpdPeriodeMr(
                id: e['id'],
                tahunId: e['tahun_id'],
                opdId: e['opd_id'],
                sumberRenstra: e['sumber_renstra'] ?? '',
                sumberRenja: e['sumber_renja'] ?? '',
                statusDokumen: e['status_dokumen'] ?? 'DRAFT',
                tanggalTtd: e['tanggal_ttd'] ?? '',
              ))
          .toList(),
      opdTujuanList: (opdTujRows as List)
          .map((e) => OpdTujuan(
                id: e['id'],
                periodeMrId: e['periode_mr_id'],
                nomor: e['nomor'] ?? '',
                uraianTujuan: e['uraian_tujuan'] ?? '',
                dipilihMr: e['dipilih_mr'] ?? true,
              ))
          .toList(),
      opdSasaranList: (opdSasRows as List)
          .map((e) => OpdSasaran(
                id: e['id'],
                opdTujuanId: e['opd_tujuan_id'],
                nomor: e['nomor'] ?? '',
                uraianSasaran: e['uraian_sasaran'] ?? '',
                dipilihMr: e['dipilih_mr'] ?? true,
              ))
          .toList(),
      opdIkuList: (ikuRows as List)
          .map((e) => OpdIku(
                id: e['id'],
                opdSasaranId: e['opd_sasaran_id'],
                nomor: e['nomor'] ?? '',
                uraianIku: e['uraian_iku'] ?? '',
                target: e['target'] ?? '',
                dipilihMr: e['dipilih_mr'] ?? true,
              ))
          .toList(),
      opdProgramList: (progRows as List)
          .map((e) => OpdProgram(
                id: e['id'],
                opdSasaranId: e['opd_sasaran_id'],
                kode: e['kode'] ?? '',
                namaProgram: e['nama_program'] ?? '',
                dipilihMr: e['dipilih_mr'] ?? true,
              ))
          .toList(),
      opdKegiatanList: (kegRows as List)
          .map((e) => OpdKegiatan(
                id: e['id'],
                opdProgramId: e['opd_program_id'],
                kode: e['kode'] ?? '',
                namaKegiatan: e['nama_kegiatan'] ?? '',
                sasaranKegiatan: e['sasaran_kegiatan'] ?? '',
                indikatorKegiatan: e['indikator_kegiatan'] ?? '',
                target: e['target'] ?? '',
                dipilihMr: e['dipilih_mr'] ?? true,
              ))
          .toList(),
      opdSubKegiatanList: (subRows as List)
          .map((e) => OpdSubKegiatan(
                id: e['id'],
                opdKegiatanId: e['opd_kegiatan_id'],
                kode: e['kode'] ?? '',
                namaSubKegiatan: e['nama_sub_kegiatan'] ?? '',
                indikatorSubKegiatan: e['indikator_sub_kegiatan'] ?? '',
                target: e['target'] ?? '',
                dipilihMr: e['dipilih_mr'] ?? true,
              ))
          .toList(),
      opdProsesBisnisList: (pbRows as List)
          .map((e) => OpdProsesBisnis(
                id: e['id'],
                opdSubKegiatanId: e['opd_sub_kegiatan_id'],
                urutan: e['urutan'] ?? 1,
                namaAktivitas: e['nama_aktivitas'] ?? '',
              ))
          .toList(),
      risikoList: (risikoRows as List)
          .map((e) => RisikoRecord(
                id: e['id'],
                periodeMrId: e['periode_mr_id'],
                tipeRisiko: _fromDbTipe(e['tipe_risiko']),
                kodeRisiko: e['kode_risiko'] ?? '',
                rpjmdSasaranId: e['rpjmd_sasaran_id'],
                opdIkuId: e['opd_iku_id'],
                prosesBisnisId: e['proses_bisnis_id'],
                tahapanProses: e['tahapan_proses'] ?? '',
                skenarioFraud: e['skenario_fraud'] ?? '',
                kelompokFraud: e['kelompok_fraud'] ?? '',
                pernyataanRisiko: e['pernyataan_risiko'] ?? '',
                pemilikUnitId: e['pemilik_unit_id'],
                uraianSebab: e['uraian_sebab'] ?? '',
                sumberPenyebab: e['sumber_penyebab'] ?? 'Internal',
                controllable: e['controllable'] ?? 'C',
                uraianDampak: e['uraian_dampak'] ?? '',
                pihakTerkena: e['pihak_terkena'] ?? '',
                pengendalianExisting: e['pengendalian_existing'] ?? '',
                efektivitasExisting: e['efektivitas_existing'] ?? 'Belum',
                risikoTersisa: e['risiko_tersisa'] ?? '',
                skalaKemungkinan: e['skala_kemungkinan'] ?? 3,
                skalaDampak: e['skala_dampak'] ?? 3,
                opsiPerlakuan: e['opsi_perlakuan'] ?? 'Mitigasi',
                deletedAt: e['deleted_at']?.toString(),
                deletedBy: e['deleted_by']?.toString(),
              ))
          .toList(),
      fgdRespondenList: (fgdRespRows as List)
          .map((e) => FgdResponden(
                id: e['id'],
                periodeMrId: e['periode_mr_id'],
                urutan: e['urutan'] ?? 1,
                namaResponden: e['nama_responden'] ?? '',
                jabatan: e['jabatan'] ?? '',
              ))
          .toList(),
      fgdNilaiList: (fgdNilaiRows as List)
          .map((e) => RisikoFgdNilai(
                risikoId: e['risiko_id'],
                respondenId: e['responden_id'],
                nilaiKemungkinan: e['nilai_kemungkinan'] ?? 3,
                nilaiDampak: e['nilai_dampak'] ?? 3,
              ))
          .toList(),
      rtpList: (rtpRows as List)
          .map((e) => RtpRecord(
                id: e['id'],
                risikoId: e['risiko_id'],
                celahPengendalian: e['celah_pengendalian'] ?? '',
                rencanaTindak: e['rencana_tindak'] ?? '',
                pjUnitId: e['pj_unit_id'],
                targetWaktu: e['target_waktu'] ?? '12 Bulan',
                statusPelaksanaan: e['status_pelaksanaan'] ?? 'Berjalan',
                targetKResidual: e['target_k_residual'] ?? 2,
                targetDResidual: e['target_d_residual'] ?? 2,
                deletedAt: e['deleted_at']?.toString(),
                deletedBy: e['deleted_by']?.toString(),
              ))
          .toList(),
      infokomList: (infRows as List)
          .map((e) => RtpInfokomRecord(
                id: e['id'],
                rtpId: e['rtp_id'],
                mediaSarana: e['media_sarana'] ?? '',
                penyediaInformasi: e['penyedia_informasi'] ?? '',
                penerimaInformasi: e['penerima_informasi'] ?? '',
                rencanaWaktu: e['rencana_waktu'] ?? '',
                realisasiWaktu: e['realisasi_waktu'] ?? '',
                keterangan: e['keterangan'] ?? '',
                deletedAt: e['deleted_at']?.toString(),
                deletedBy: e['deleted_by']?.toString(),
              ))
          .toList(),
      monitoringList: (monRows as List)
          .map((e) => RtpMonitoringRecord(
                id: e['id'],
                rtpId: e['rtp_id'],
                metodePemantauan: e['metode_pemantauan'] ?? '',
                pjPemantauan: e['pj_pemantauan'] ?? '',
                rencanaWaktu: e['rencana_waktu'] ?? '',
                realisasiWaktu: e['realisasi_waktu'] ?? '',
                keterangan: e['keterangan'] ?? '',
                deletedAt: e['deleted_at']?.toString(),
                deletedBy: e['deleted_by']?.toString(),
              ))
          .toList(),
      kejadianList: (kjRows as List)
          .map((e) => KejadianRisikoRecord(
                id: e['id'],
                risikoId: e['risiko_id'],
                rtpId: e['rtp_id'],
                periodeTerjadi: e['periode_terjadi'] ?? '',
                sebabKejadian: e['sebab_kejadian'] ?? '',
                dampakKejadian: e['dampak_kejadian'] ?? '',
                keteranganKejadian: e['keterangan_kejadian'] ?? '',
                rencanaPelaksanaanRtp: e['rencana_pelaksanaan_rtp'] ?? '',
                realisasiPelaksanaanRtp: e['realisasi_pelaksanaan_rtp'] ?? '',
                rtpTambahan: e['rtp_tambahan'] ?? '',
                keteranganRtp: e['keterangan_rtp'] ?? '',
                deletedAt: e['deleted_at']?.toString(),
                deletedBy: e['deleted_by']?.toString(),
              ))
          .toList(),
      reviuList: (revRows as List)
          .map((e) => ReviuInspektoratRecord(
                id: e['id'],
                periodeMrId: e['periode_mr_id'],
                urutan: e['urutan'] ?? 1,
                kodeFormulir: e['kode_formulir'] ?? '',
                namaFormulir: e['nama_formulir'] ?? '',
                catatanInspektorat: e['catatan_inspektorat'] ?? '',
                rekomendasiInspektorat: e['rekomendasi_inspektorat'] ?? '-',
                uraianTindakLanjut: e['uraian_tindak_lanjut'] ?? '-',
                statusTindakLanjut: e['status_tindak_lanjut'] ?? 'Sesuai',
              ))
          .toList(),
      userList: userRows
          .map((e) => AppUserRecord(
                id: e['id'],
                username: e['username'] ?? '',
                namaLengkap: e['nama_lengkap'] ?? '',
                passwordHash: e['password_hash'] ?? '',
                role: AppUserRecord.roleFromCode(e['role']),
                opdId: e['opd_id'],
                isAktif: e['is_aktif'] ?? true,
                createdAt: e['created_at']?.toString(),
                deletedAt: e['deleted_at']?.toString(),
                deletedBy: e['deleted_by']?.toString(),
              ))
          .toList(),
      auditTrailList: auditRows
          .map((e) => AuditTrailRecord(
                id: e['id'],
                createdAt: e['created_at']?.toString(),
                userId: e['user_id'] ?? 'system',
                username: e['username'] ?? 'system',
                userRole: e['user_role'] ?? 'SYSTEM',
                opdId: e['opd_id'],
                aksi: e['aksi'] ?? 'UPDATE',
                modul: e['modul'] ?? 'SYSTEM',
                entitasId: e['entitas_id'],
                ringkasan: e['ringkasan'] ?? '',
                detailJson: e['detail_json']?.toString() ?? '{}',
              ))
          .toList(),
    );
  }

  /// Menyimpan (upsert) seluruh data 19 tabel 3NF ke Supabase sesuai urutan Foreign Key induk -> anak.
  Future<void> pushDatabase(NormalizedDatabase db) async {
    Future<void> upsertList(String table, List<Map<String, dynamic>> rows) async {
      if (rows.isEmpty) return;
      try {
        await _client.from(table).upsert(rows);
      } on PostgrestException catch (e) {
        // Fallback aman jika kolom soft-delete belum ditambahkan di Supabase
        if (e.code == 'PGRST204' &&
            (e.message.contains('deleted_at') ||
                e.message.contains('deleted_by'))) {
          final stripped = rows
              .map((r) => Map<String, dynamic>.from(r)
                ..remove('deleted_at')
                ..remove('deleted_by'))
              .toList();
          await _client.from(table).upsert(stripped);
          return;
        }
        rethrow;
      }
    }

    // 0. Pastikan tabel referensi Matriks 5x5 BPKP selalu terisi (induk FK risiko)
    const matrix5x5 = [
      [1, 3, 5, 8, 20],
      [2, 7, 11, 13, 21],
      [4, 10, 14, 17, 22],
      [6, 12, 16, 19, 24],
      [9, 15, 18, 23, 25],
    ];
    final matrixRows = <Map<String, dynamic>>[];
    for (var k = 1; k <= 5; k++) {
      for (var d = 1; d <= 5; d++) {
        final s = matrix5x5[k - 1][d - 1];
        final lvl = s >= 20
            ? 'Sangat Tinggi'
            : s >= 16
                ? 'Tinggi'
                : s >= 12
                    ? 'Sedang'
                    : s >= 6
                        ? 'Rendah'
                        : 'Sangat Rendah';
        final hex = s >= 20
            ? '#D32F2F'
            : s >= 16
                ? '#F57C00'
                : s >= 12
                    ? '#FBC02D'
                    : s >= 6
                        ? '#388E3C'
                        : '#1976D2';
        matrixRows.add({
          'kemungkinan': k,
          'dampak': d,
          'skor': s,
          'tingkat_risiko': lvl,
          'warna_hex': hex,
          'keputusan_default': s >= 12 ? 'Dimitigasi' : 'Diterima',
        });
      }
    }
    await upsertList('ref_matriks_risiko', matrixRows);

    await upsertList(
      'master_tahun',
      db.tahunList
          .map((e) => {
                'id': e.id,
                'tahun': e.tahun,
                'periode_label': e.periodeLabel,
                'selera_risiko': e.seleraRisiko,
                'is_aktif': e.isAktif,
              })
          .toList(),
    );
    await upsertList(
      'master_opd',
      db.opdList
          .map((e) => {
                'id': e.id,
                'kode_opd': e.kodeOpd,
                'nama_opd': e.namaOpd,
                'urusan_pemerintahan': e.urusanPemerintahan,
                'nama_kepala': e.namaKepala,
                'pangkat_gol': e.pangkatGol,
                'nip_kepala': e.nipKepala,
                'jabatan_ttd': e.jabatanTtd,
              })
          .toList(),
    );
    await upsertList(
      'opd_unit_kerja',
      db.unitKerjaList
          .map((e) => {'id': e.id, 'opd_id': e.opdId, 'nama_unit': e.namaUnit})
          .toList(),
    );
    await upsertList(
      'master_rpjmd_tujuan',
      db.rpjmdTujuanList
          .map((e) => {
                'id': e.id,
                'periode_rpjmd': e.periodeRpjmd,
                'kode': e.kode,
                'uraian_tujuan': e.uraianTujuan,
              })
          .toList(),
    );
    await upsertList(
      'master_rpjmd_sasaran',
      db.rpjmdSasaranList
          .map((e) => {
                'id': e.id,
                'rpjmd_tujuan_id': e.rpjmdTujuanId,
                'kode': e.kode,
                'uraian_sasaran': e.uraianSasaran,
                'iku_rpjmd': e.ikuRpjmd,
                'target_iku': e.targetIku,
              })
          .toList(),
    );
    await upsertList(
      'opd_rpjmd_mapping',
      db.opdRpjmdMappingList
          .map((e) => {
                'id': e.id,
                'opd_id': e.opdId,
                'rpjmd_sasaran_id': e.rpjmdSasaranId,
              })
          .toList(),
    );
    await upsertList(
      'opd_periode_mr',
      db.periodeMrList
          .map((e) => {
                'id': e.id,
                'tahun_id': e.tahunId,
                'opd_id': e.opdId,
                'sumber_renstra': e.sumberRenstra,
                'sumber_renja': e.sumberRenja,
                'status_dokumen': e.statusDokumen,
                'tanggal_ttd': e.tanggalTtd,
              })
          .toList(),
    );
    await upsertList(
      'opd_tujuan',
      db.opdTujuanList
          .map((e) => {
                'id': e.id,
                'periode_mr_id': e.periodeMrId,
                'nomor': e.nomor,
                'uraian_tujuan': e.uraianTujuan,
                'dipilih_mr': e.dipilihMr,
              })
          .toList(),
    );
    await upsertList(
      'opd_sasaran',
      db.opdSasaranList
          .map((e) => {
                'id': e.id,
                'opd_tujuan_id': e.opdTujuanId,
                'nomor': e.nomor,
                'uraian_sasaran': e.uraianSasaran,
                'dipilih_mr': e.dipilihMr,
              })
          .toList(),
    );
    await upsertList(
      'opd_iku',
      db.opdIkuList
          .map((e) => {
                'id': e.id,
                'opd_sasaran_id': e.opdSasaranId,
                'nomor': e.nomor,
                'uraian_iku': e.uraianIku,
                'target': e.target,
                'dipilih_mr': e.dipilihMr,
              })
          .toList(),
    );
    await upsertList(
      'opd_program',
      db.opdProgramList
          .map((e) => {
                'id': e.id,
                'opd_sasaran_id': e.opdSasaranId,
                'kode': e.kode,
                'nama_program': e.namaProgram,
                'dipilih_mr': e.dipilihMr,
              })
          .toList(),
    );
    await upsertList(
      'opd_kegiatan',
      db.opdKegiatanList
          .map((e) => {
                'id': e.id,
                'opd_program_id': e.opdProgramId,
                'kode': e.kode,
                'nama_kegiatan': e.namaKegiatan,
                'sasaran_kegiatan': e.sasaranKegiatan,
                'indikator_kegiatan': e.indikatorKegiatan,
                'target': e.target,
                'dipilih_mr': e.dipilihMr,
              })
          .toList(),
    );
    await upsertList(
      'opd_sub_kegiatan',
      db.opdSubKegiatanList
          .map((e) => {
                'id': e.id,
                'opd_kegiatan_id': e.opdKegiatanId,
                'kode': e.kode,
                'nama_sub_kegiatan': e.namaSubKegiatan,
                'indikator_sub_kegiatan': e.indikatorSubKegiatan,
                'target': e.target,
                'dipilih_mr': e.dipilihMr,
              })
          .toList(),
    );
    await upsertList(
      'opd_proses_bisnis',
      db.opdProsesBisnisList
          .map((e) => {
                'id': e.id,
                'opd_sub_kegiatan_id': e.opdSubKegiatanId,
                'urutan': e.urutan,
                'nama_aktivitas': e.namaAktivitas,
              })
          .toList(),
    );
    await upsertList(
      'risiko',
      db.risikoList
          .map((e) => {
                'id': e.id,
                'periode_mr_id': e.periodeMrId,
                'tipe_risiko': _toDbTipe(e.tipeRisiko),
                'kode_risiko': e.kodeRisiko,
                'rpjmd_sasaran_id': e.rpjmdSasaranId,
                'opd_iku_id': e.opdIkuId,
                'proses_bisnis_id': e.prosesBisnisId,
                'tahapan_proses': e.tahapanProses,
                'skenario_fraud': e.skenarioFraud,
                'kelompok_fraud': e.kelompokFraud,
                'pernyataan_risiko': e.pernyataanRisiko,
                'pemilik_unit_id': e.pemilikUnitId,
                'uraian_sebab': e.uraianSebab,
                'sumber_penyebab': e.sumberPenyebab,
                'controllable': e.controllable,
                'uraian_dampak': e.uraianDampak,
                'pihak_terkena': e.pihakTerkena,
                'pengendalian_existing': e.pengendalianExisting,
                'efektivitas_existing': e.efektivitasExisting,
                'risiko_tersisa': e.risikoTersisa,
                'skala_kemungkinan': e.skalaKemungkinan,
                'skala_dampak': e.skalaDampak,
                'opsi_perlakuan': e.opsiPerlakuan,
                'deleted_at': e.deletedAt,
                'deleted_by': e.deletedBy,
              })
          .toList(),
    );
    await upsertList(
      'fgd_responden',
      db.fgdRespondenList
          .map((e) => {
                'id': e.id,
                'periode_mr_id': e.periodeMrId,
                'urutan': e.urutan,
                'nama_responden': e.namaResponden,
                'jabatan': e.jabatan,
              })
          .toList(),
    );
    await upsertList(
      'risiko_fgd_nilai',
      db.fgdNilaiList
          .map((e) => {
                'risiko_id': e.risikoId,
                'responden_id': e.respondenId,
                'nilai_kemungkinan': e.nilaiKemungkinan,
                'nilai_dampak': e.nilaiDampak,
              })
          .toList(),
    );
    await upsertList(
      'rtp',
      db.rtpList
          .map((e) => {
                'id': e.id,
                'risiko_id': e.risikoId,
                'celah_pengendalian': e.celahPengendalian,
                'rencana_tindak': e.rencanaTindak,
                'pj_unit_id': e.pjUnitId,
                'target_waktu': e.targetWaktu,
                'status_pelaksanaan': e.statusPelaksanaan,
                'target_k_residual': e.targetKResidual,
                'target_d_residual': e.targetDResidual,
                'deleted_at': e.deletedAt,
                'deleted_by': e.deletedBy,
              })
          .toList(),
    );
    await upsertList(
      'rtp_infokom',
      db.infokomList
          .map((e) => {
                'id': e.id,
                'rtp_id': e.rtpId,
                'media_sarana': e.mediaSarana,
                'penyedia_informasi': e.penyediaInformasi,
                'penerima_informasi': e.penerimaInformasi,
                'rencana_waktu': e.rencanaWaktu,
                'realisasi_waktu': e.realisasiWaktu,
                'keterangan': e.keterangan,
                'deleted_at': e.deletedAt,
                'deleted_by': e.deletedBy,
              })
          .toList(),
    );
    await upsertList(
      'rtp_monitoring',
      db.monitoringList
          .map((e) => {
                'id': e.id,
                'rtp_id': e.rtpId,
                'metode_pemantauan': e.metodePemantauan,
                'pj_pemantauan': e.pjPemantauan,
                'rencana_waktu': e.rencanaWaktu,
                'realisasi_waktu': e.realisasiWaktu,
                'keterangan': e.keterangan,
                'deleted_at': e.deletedAt,
                'deleted_by': e.deletedBy,
              })
          .toList(),
    );
    await upsertList(
      'kejadian_risiko',
      db.kejadianList
          .map((e) => {
                'id': e.id,
                'risiko_id': e.risikoId,
                'rtp_id': e.rtpId,
                'periode_terjadi': e.periodeTerjadi,
                'sebab_kejadian': e.sebabKejadian,
                'dampak_kejadian': e.dampakKejadian,
                'keterangan_kejadian': e.keteranganKejadian,
                'rencana_pelaksanaan_rtp': e.rencanaPelaksanaanRtp,
                'realisasi_pelaksanaan_rtp': e.realisasiPelaksanaanRtp,
                'rtp_tambahan': e.rtpTambahan,
                'keterangan_rtp': e.keteranganRtp,
                'deleted_at': e.deletedAt,
                'deleted_by': e.deletedBy,
              })
          .toList(),
    );
    await upsertList(
      'reviu_inspektorat',
      db.reviuList
          .map((e) => {
                'id': e.id,
                'periode_mr_id': e.periodeMrId,
                'urutan': e.urutan,
                'kode_formulir': e.kodeFormulir,
                'nama_formulir': e.namaFormulir,
                'catatan_inspektorat': e.catatanInspektorat,
                'rekomendasi_inspektorat': e.rekomendasiInspektorat,
                'uraian_tindak_lanjut': e.uraianTindakLanjut,
                'status_tindak_lanjut': e.statusTindakLanjut,
              })
          .toList(),
    );
    // Sinkronkan app_users & audit_trail secara graceful (tidak menggagalkan 19 tabel utama jika migrasi belum dijalankan)
    try {
      await upsertList(
        'app_users',
        db.userList
            .map((e) => {
                  'id': e.id,
                  'username': e.username,
                  'nama_lengkap': e.namaLengkap,
                  'password_hash': e.passwordHash,
                  'role': AppUserRecord.roleToCode(e.role),
                  'opd_id': e.opdId,
                  'is_aktif': e.isAktif,
                  'created_at': e.createdAt,
                  'deleted_at': e.deletedAt,
                  'deleted_by': e.deletedBy,
                })
            .toList(),
      );
    } catch (_) {}
    try {
      await upsertList(
        'audit_trail',
        db.auditTrailList
            .take(200)
            .map((e) => {
                  'id': e.id,
                  'created_at': e.createdAt,
                  'user_id': e.userId,
                  'username': e.username,
                  'user_role': e.userRole,
                  'opd_id': e.opdId,
                  'aksi': e.aksi,
                  'modul': e.modul,
                  'entitas_id': e.entitasId,
                  'ringkasan': e.ringkasan,
                  'detail_json': e.detailJson,
                })
            .toList(),
      );
    } catch (_) {}
  }

  static String _toDbTipe(TipeRisiko t) {
    switch (t) {
      case TipeRisiko.rsp:
        return 'RSP';
      case TipeRisiko.rso:
        return 'RSO';
      case TipeRisiko.roo:
        return 'ROO';
      case TipeRisiko.fraud:
        return 'FRAUD';
      case TipeRisiko.kemitraan:
        return 'KEMITRAAN';
    }
  }

  static TipeRisiko _fromDbTipe(String? v) {
    switch (v) {
      case 'RSP':
        return TipeRisiko.rsp;
      case 'RSO':
        return TipeRisiko.rso;
      case 'FRAUD':
        return TipeRisiko.fraud;
      case 'KEMITRAAN':
        return TipeRisiko.kemitraan;
      default:
        return TipeRisiko.roo;
    }
  }
}
