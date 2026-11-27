-- ============================================================================
-- SETUP LENGKAP SUPABASE (1-KLIK DI SQL EDITOR SUPABASE)
-- Menggunakan TEXT ID agar kompatibel penuh dengan UUID maupun ID simulasi
-- ============================================================================

-- 1. Matriks Referensi 5x5 BPKP / Perbup 8a/2026
CREATE TABLE IF NOT EXISTS ref_matriks_risiko (
  kemungkinan SMALLINT NOT NULL CHECK (kemungkinan BETWEEN 1 AND 5),
  dampak SMALLINT NOT NULL CHECK (dampak BETWEEN 1 AND 5),
  skor SMALLINT NOT NULL CHECK (skor BETWEEN 1 AND 25),
  tingkat_risiko TEXT NOT NULL,
  warna_hex VARCHAR(7) NOT NULL,
  keputusan_default TEXT NOT NULL,
  PRIMARY KEY (kemungkinan, dampak)
);

CREATE TABLE IF NOT EXISTS master_tahun (
  id TEXT PRIMARY KEY,
  tahun SMALLINT NOT NULL UNIQUE,
  periode_label TEXT NOT NULL,
  selera_risiko SMALLINT NOT NULL DEFAULT 12,
  is_aktif BOOLEAN NOT NULL DEFAULT TRUE
);

CREATE TABLE IF NOT EXISTS master_opd (
  id TEXT PRIMARY KEY,
  kode_opd VARCHAR(30) NOT NULL UNIQUE,
  nama_opd TEXT NOT NULL,
  urusan_pemerintahan TEXT NOT NULL DEFAULT 'Urusan Wajib',
  nama_kepala TEXT NOT NULL DEFAULT '',
  pangkat_gol TEXT NOT NULL DEFAULT '',
  nip_kepala VARCHAR(40) NOT NULL DEFAULT '',
  jabatan_ttd TEXT NOT NULL DEFAULT ''
);

CREATE TABLE IF NOT EXISTS opd_unit_kerja (
  id TEXT PRIMARY KEY,
  opd_id TEXT NOT NULL REFERENCES master_opd(id) ON DELETE CASCADE,
  nama_unit TEXT NOT NULL
);

CREATE TABLE IF NOT EXISTS master_rpjmd_tujuan (
  id TEXT PRIMARY KEY,
  periode_rpjmd VARCHAR(30) NOT NULL DEFAULT '2025-2029',
  kode VARCHAR(20) NOT NULL,
  uraian_tujuan TEXT NOT NULL
);

CREATE TABLE IF NOT EXISTS master_rpjmd_sasaran (
  id TEXT PRIMARY KEY,
  rpjmd_tujuan_id TEXT NOT NULL REFERENCES master_rpjmd_tujuan(id) ON DELETE CASCADE,
  kode VARCHAR(20) NOT NULL,
  uraian_sasaran TEXT NOT NULL,
  iku_rpjmd TEXT NOT NULL DEFAULT '',
  target_iku TEXT NOT NULL DEFAULT ''
);

CREATE TABLE IF NOT EXISTS opd_rpjmd_mapping (
  id TEXT PRIMARY KEY,
  opd_id TEXT NOT NULL REFERENCES master_opd(id) ON DELETE CASCADE,
  rpjmd_sasaran_id TEXT NOT NULL REFERENCES master_rpjmd_sasaran(id) ON DELETE CASCADE
);

CREATE TABLE IF NOT EXISTS opd_periode_mr (
  id TEXT PRIMARY KEY,
  tahun_id TEXT NOT NULL REFERENCES master_tahun(id) ON DELETE RESTRICT,
  opd_id TEXT NOT NULL REFERENCES master_opd(id) ON DELETE CASCADE,
  sumber_renstra TEXT NOT NULL DEFAULT '',
  sumber_renja TEXT NOT NULL DEFAULT '',
  status_dokumen TEXT NOT NULL DEFAULT 'DRAFT',
  tanggal_ttd TEXT NOT NULL DEFAULT ''
);

CREATE TABLE IF NOT EXISTS opd_tujuan (
  id TEXT PRIMARY KEY,
  periode_mr_id TEXT NOT NULL REFERENCES opd_periode_mr(id) ON DELETE CASCADE,
  nomor VARCHAR(20) NOT NULL,
  uraian_tujuan TEXT NOT NULL,
  dipilih_mr BOOLEAN NOT NULL DEFAULT TRUE
);

CREATE TABLE IF NOT EXISTS opd_sasaran (
  id TEXT PRIMARY KEY,
  opd_tujuan_id TEXT NOT NULL REFERENCES opd_tujuan(id) ON DELETE CASCADE,
  nomor VARCHAR(20) NOT NULL,
  uraian_sasaran TEXT NOT NULL,
  dipilih_mr BOOLEAN NOT NULL DEFAULT TRUE
);

CREATE TABLE IF NOT EXISTS opd_iku (
  id TEXT PRIMARY KEY,
  opd_sasaran_id TEXT NOT NULL REFERENCES opd_sasaran(id) ON DELETE CASCADE,
  nomor VARCHAR(20) NOT NULL,
  uraian_iku TEXT NOT NULL,
  target TEXT NOT NULL DEFAULT '',
  dipilih_mr BOOLEAN NOT NULL DEFAULT TRUE
);

CREATE TABLE IF NOT EXISTS opd_program (
  id TEXT PRIMARY KEY,
  opd_sasaran_id TEXT NOT NULL REFERENCES opd_sasaran(id) ON DELETE CASCADE,
  kode VARCHAR(30) NOT NULL,
  nama_program TEXT NOT NULL,
  dipilih_mr BOOLEAN NOT NULL DEFAULT TRUE
);

CREATE TABLE IF NOT EXISTS opd_kegiatan (
  id TEXT PRIMARY KEY,
  opd_program_id TEXT NOT NULL REFERENCES opd_program(id) ON DELETE CASCADE,
  kode VARCHAR(30) NOT NULL,
  nama_kegiatan TEXT NOT NULL,
  sasaran_kegiatan TEXT NOT NULL DEFAULT '',
  indikator_kegiatan TEXT NOT NULL DEFAULT '',
  target TEXT NOT NULL DEFAULT '',
  dipilih_mr BOOLEAN NOT NULL DEFAULT TRUE
);

CREATE TABLE IF NOT EXISTS opd_sub_kegiatan (
  id TEXT PRIMARY KEY,
  opd_kegiatan_id TEXT NOT NULL REFERENCES opd_kegiatan(id) ON DELETE CASCADE,
  kode VARCHAR(30) NOT NULL,
  nama_sub_kegiatan TEXT NOT NULL,
  indikator_sub_kegiatan TEXT NOT NULL DEFAULT '',
  target TEXT NOT NULL DEFAULT '',
  dipilih_mr BOOLEAN NOT NULL DEFAULT TRUE
);

CREATE TABLE IF NOT EXISTS opd_proses_bisnis (
  id TEXT PRIMARY KEY,
  opd_sub_kegiatan_id TEXT NOT NULL REFERENCES opd_sub_kegiatan(id) ON DELETE CASCADE,
  urutan SMALLINT NOT NULL DEFAULT 1,
  nama_aktivitas TEXT NOT NULL
);

CREATE TABLE IF NOT EXISTS risiko (
  id TEXT PRIMARY KEY,
  periode_mr_id TEXT NOT NULL REFERENCES opd_periode_mr(id) ON DELETE CASCADE,
  tipe_risiko TEXT NOT NULL,
  kode_risiko VARCHAR(20) NOT NULL,
  rpjmd_sasaran_id TEXT REFERENCES master_rpjmd_sasaran(id) ON DELETE SET NULL,
  opd_iku_id TEXT REFERENCES opd_iku(id) ON DELETE SET NULL,
  proses_bisnis_id TEXT REFERENCES opd_proses_bisnis(id) ON DELETE SET NULL,
  tahapan_proses TEXT NOT NULL DEFAULT '',
  skenario_fraud TEXT NOT NULL DEFAULT '',
  kelompok_fraud TEXT NOT NULL DEFAULT '',
  pernyataan_risiko TEXT NOT NULL,
  pemilik_unit_id TEXT REFERENCES opd_unit_kerja(id) ON DELETE SET NULL,
  uraian_sebab TEXT NOT NULL DEFAULT '',
  sumber_penyebab TEXT NOT NULL DEFAULT 'Internal',
  controllable TEXT NOT NULL DEFAULT 'C',
  uraian_dampak TEXT NOT NULL DEFAULT '',
  pihak_terkena TEXT NOT NULL DEFAULT '',
  pengendalian_existing TEXT NOT NULL DEFAULT '',
  efektivitas_existing TEXT NOT NULL DEFAULT 'Belum',
  risiko_tersisa TEXT NOT NULL DEFAULT '',
  skala_kemungkinan SMALLINT NOT NULL DEFAULT 3,
  skala_dampak SMALLINT NOT NULL DEFAULT 3,
  opsi_perlakuan TEXT NOT NULL DEFAULT 'Mitigasi',
  FOREIGN KEY (skala_kemungkinan, skala_dampak) REFERENCES ref_matriks_risiko (kemungkinan, dampak)
);

CREATE TABLE IF NOT EXISTS fgd_responden (
  id TEXT PRIMARY KEY,
  periode_mr_id TEXT NOT NULL REFERENCES opd_periode_mr(id) ON DELETE CASCADE,
  urutan SMALLINT NOT NULL,
  nama_responden TEXT NOT NULL,
  jabatan TEXT NOT NULL DEFAULT ''
);

CREATE TABLE IF NOT EXISTS risiko_fgd_nilai (
  risiko_id TEXT NOT NULL REFERENCES risiko(id) ON DELETE CASCADE,
  responden_id TEXT NOT NULL REFERENCES fgd_responden(id) ON DELETE CASCADE,
  nilai_kemungkinan SMALLINT NOT NULL,
  nilai_dampak SMALLINT NOT NULL,
  PRIMARY KEY (risiko_id, responden_id)
);

CREATE TABLE IF NOT EXISTS rtp (
  id TEXT PRIMARY KEY,
  risiko_id TEXT NOT NULL REFERENCES risiko(id) ON DELETE CASCADE,
  celah_pengendalian TEXT NOT NULL DEFAULT '',
  rencana_tindak TEXT NOT NULL,
  pj_unit_id TEXT REFERENCES opd_unit_kerja(id) ON DELETE SET NULL,
  target_waktu TEXT NOT NULL DEFAULT '12 Bulan',
  status_pelaksanaan TEXT NOT NULL DEFAULT 'Berjalan',
  target_k_residual SMALLINT NOT NULL DEFAULT 2,
  target_d_residual SMALLINT NOT NULL DEFAULT 2
);

CREATE TABLE IF NOT EXISTS rtp_infokom (
  id TEXT PRIMARY KEY,
  rtp_id TEXT NOT NULL REFERENCES rtp(id) ON DELETE CASCADE,
  media_sarana TEXT NOT NULL DEFAULT '',
  penyedia_informasi TEXT NOT NULL DEFAULT '',
  penerima_informasi TEXT NOT NULL DEFAULT '',
  rencana_waktu TEXT NOT NULL DEFAULT '',
  realisasi_waktu TEXT NOT NULL DEFAULT '',
  keterangan TEXT NOT NULL DEFAULT ''
);

CREATE TABLE IF NOT EXISTS rtp_monitoring (
  id TEXT PRIMARY KEY,
  rtp_id TEXT NOT NULL REFERENCES rtp(id) ON DELETE CASCADE,
  metode_pemantauan TEXT NOT NULL DEFAULT '',
  pj_pemantauan TEXT NOT NULL DEFAULT '',
  rencana_waktu TEXT NOT NULL DEFAULT '',
  realisasi_waktu TEXT NOT NULL DEFAULT '',
  keterangan TEXT NOT NULL DEFAULT ''
);

CREATE TABLE IF NOT EXISTS kejadian_risiko (
  id TEXT PRIMARY KEY,
  risiko_id TEXT NOT NULL REFERENCES risiko(id) ON DELETE CASCADE,
  rtp_id TEXT REFERENCES rtp(id) ON DELETE SET NULL,
  periode_terjadi TEXT NOT NULL DEFAULT '',
  sebab_kejadian TEXT NOT NULL DEFAULT '',
  dampak_kejadian TEXT NOT NULL DEFAULT '',
  keterangan_kejadian TEXT NOT NULL DEFAULT '',
  rencana_pelaksanaan_rtp TEXT NOT NULL DEFAULT '',
  realisasi_pelaksanaan_rtp TEXT NOT NULL DEFAULT '',
  rtp_tambahan TEXT NOT NULL DEFAULT '',
  keterangan_rtp TEXT NOT NULL DEFAULT ''
);

CREATE TABLE IF NOT EXISTS reviu_inspektorat (
  id TEXT PRIMARY KEY,
  periode_mr_id TEXT NOT NULL REFERENCES opd_periode_mr(id) ON DELETE CASCADE,
  urutan SMALLINT NOT NULL,
  kode_formulir VARCHAR(30) NOT NULL,
  nama_formulir TEXT NOT NULL,
  catatan_inspektorat TEXT NOT NULL DEFAULT '',
  rekomendasi_inspektorat TEXT NOT NULL DEFAULT '-',
  uraian_tindak_lanjut TEXT NOT NULL DEFAULT '-',
  status_tindak_lanjut TEXT NOT NULL DEFAULT 'Sesuai'
);

-- Seed Matriks 5x5 BPKP
INSERT INTO ref_matriks_risiko (kemungkinan, dampak, skor, tingkat_risiko, warna_hex, keputusan_default) VALUES
(1,1,1,'Sangat Rendah','#1976D2','Diterima'),(1,2,3,'Sangat Rendah','#1976D2','Diterima'),
(1,3,5,'Sangat Rendah','#1976D2','Diterima'),(1,4,8,'Rendah','#388E3C','Diterima'),
(1,5,20,'Sangat Tinggi','#D32F2F','Dimitigasi'),(2,1,2,'Sangat Rendah','#1976D2','Diterima'),
(2,2,7,'Rendah','#388E3C','Diterima'),(2,3,11,'Rendah','#388E3C','Diterima'),
(2,4,13,'Sedang','#FBC02D','Dimitigasi'),(2,5,21,'Sangat Tinggi','#D32F2F','Dimitigasi'),
(3,1,4,'Sangat Rendah','#1976D2','Diterima'),(3,2,10,'Rendah','#388E3C','Diterima'),
(3,3,14,'Sedang','#FBC02D','Dimitigasi'),(3,4,17,'Tinggi','#F57C00','Dimitigasi'),
(3,5,22,'Sangat Tinggi','#D32F2F','Dimitigasi'),(4,1,6,'Rendah','#388E3C','Diterima'),
(4,2,12,'Sedang','#FBC02D','Dimitigasi'),(4,3,16,'Tinggi','#F57C00','Dimitigasi'),
(4,4,19,'Tinggi','#F57C00','Dimitigasi'),(4,5,24,'Sangat Tinggi','#D32F2F','Dimitigasi'),
(5,1,9,'Rendah','#388E3C','Diterima'),(5,2,15,'Sedang','#FBC02D','Dimitigasi'),
(5,3,18,'Tinggi','#F57C00','Dimitigasi'),(5,4,23,'Sangat Tinggi','#D32F2F','Dimitigasi'),
(5,5,25,'Sangat Tinggi','#D32F2F','Dimitigasi')
ON CONFLICT (kemungkinan, dampak) DO NOTHING;

-- View Form 5 Prioritas Otomatis (Skor >= Selera Risiko)
CREATE OR REPLACE VIEW v_form5_prioritas AS
SELECT r.*, m.skor AS skor_risiko, m.tingkat_risiko, t.selera_risiko
FROM risiko r
JOIN opd_periode_mr p ON p.id = r.periode_mr_id
JOIN master_tahun t ON t.id = p.tahun_id
JOIN ref_matriks_risiko m ON m.kemungkinan = r.skala_kemungkinan AND m.dampak = r.skala_dampak
WHERE m.skor >= t.selera_risiko
ORDER BY m.skor DESC;

-- Izin Akses API Supabase (anon & authenticated) untuk seluruh tabel & view di schema public
GRANT USAGE ON SCHEMA public TO anon, authenticated;
GRANT ALL ON ALL TABLES IN SCHEMA public TO anon, authenticated;
GRANT ALL ON ALL SEQUENCES IN SCHEMA public TO anon, authenticated;
ALTER DEFAULT PRIVILEGES IN SCHEMA public GRANT ALL ON TABLES TO anon, authenticated;
NOTIFY pgrst, 'reload schema';
