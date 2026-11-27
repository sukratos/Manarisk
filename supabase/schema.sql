-- ============================================================================
-- SKEMA DATABASE TERNORMALISASI (3NF) — MANAJEMEN RISIKO MULTI-OPD
-- Pemerintah Kabupaten Lombok Tengah (SNI ISO 31000:2018 & Perbup No. 8a/2026)
-- Target: PostgreSQL 15+ / Supabase
-- ============================================================================

CREATE EXTENSION IF NOT EXISTS "pgcrypto";

-- ----------------------------------------------------------------------------
-- ENUM TYPES
-- ----------------------------------------------------------------------------
DO $$ BEGIN
  CREATE TYPE user_role_enum AS ENUM ('ADMIN_PEMDA', 'OPERATOR_OPD', 'REVIEWER_INSPEKTORAT');
EXCEPTION WHEN duplicate_object THEN NULL; END $$;

DO $$ BEGIN
  CREATE TYPE status_dokumen_enum AS ENUM ('DRAFT', 'DIAJUKAN', 'DIREVIU', 'FINAL');
EXCEPTION WHEN duplicate_object THEN NULL; END $$;

DO $$ BEGIN
  CREATE TYPE tipe_risiko_enum AS ENUM ('RSP', 'RSO', 'ROO', 'FRAUD', 'KEMITRAAN');
EXCEPTION WHEN duplicate_object THEN NULL; END $$;

DO $$ BEGIN
  CREATE TYPE sumber_penyebab_enum AS ENUM ('Internal', 'Eksternal', 'Internal & Eksternal');
EXCEPTION WHEN duplicate_object THEN NULL; END $$;

DO $$ BEGIN
  CREATE TYPE controllable_enum AS ENUM ('C', 'UC');
EXCEPTION WHEN duplicate_object THEN NULL; END $$;

DO $$ BEGIN
  CREATE TYPE efektivitas_existing_enum AS ENUM ('Memadai', 'Kurang Memadai', 'Belum');
EXCEPTION WHEN duplicate_object THEN NULL; END $$;

DO $$ BEGIN
  CREATE TYPE opsi_perlakuan_enum AS ENUM ('Mitigasi', 'Hindari', 'Bagi', 'Terima');
EXCEPTION WHEN duplicate_object THEN NULL; END $$;

DO $$ BEGIN
  CREATE TYPE status_rtp_enum AS ENUM ('Belum Mulai', 'Berjalan', 'Selesai');
EXCEPTION WHEN duplicate_object THEN NULL; END $$;

DO $$ BEGIN
  CREATE TYPE status_reviu_enum AS ENUM ('Belum', 'Dalam Proses', 'Telah Ditindaklanjuti', 'Sesuai');
EXCEPTION WHEN duplicate_object THEN NULL; END $$;

-- ----------------------------------------------------------------------------
-- LAPISAN 1: MASTER DATA PEMDA & REFERENSI
-- ----------------------------------------------------------------------------

-- 1. Master Tahun Penilaian & Selera Risiko
CREATE TABLE IF NOT EXISTS master_tahun (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  tahun SMALLINT NOT NULL UNIQUE,
  periode_label TEXT NOT NULL,
  selera_risiko SMALLINT NOT NULL DEFAULT 12 CHECK (selera_risiko BETWEEN 1 AND 25),
  is_aktif BOOLEAN NOT NULL DEFAULT FALSE,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- 2. Referensi Matriks Analisis Risiko 5x5 (BPKP / Perbup 8a/2026)
CREATE TABLE IF NOT EXISTS ref_matriks_risiko (
  kemungkinan SMALLINT NOT NULL CHECK (kemungkinan BETWEEN 1 AND 5),
  dampak SMALLINT NOT NULL CHECK (dampak BETWEEN 1 AND 5),
  skor SMALLINT NOT NULL CHECK (skor BETWEEN 1 AND 25),
  tingkat_risiko TEXT NOT NULL,
  warna_hex VARCHAR(7) NOT NULL,
  keputusan_default TEXT NOT NULL,
  PRIMARY KEY (kemungkinan, dampak)
);

-- 3. Master OPD Kabupaten Lombok Tengah
CREATE TABLE IF NOT EXISTS master_opd (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  kode_opd VARCHAR(30) NOT NULL UNIQUE,
  nama_opd TEXT NOT NULL,
  urusan_pemerintahan TEXT NOT NULL DEFAULT 'Urusan Wajib',
  nama_kepala TEXT NOT NULL DEFAULT '',
  pangkat_gol TEXT NOT NULL DEFAULT '',
  nip_kepala VARCHAR(40) NOT NULL DEFAULT '',
  jabatan_ttd TEXT NOT NULL DEFAULT '',
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- 4. Unit Kerja / Bidang di dalam OPD (Dropdown Pemilik Risiko & PJ RTP)
CREATE TABLE IF NOT EXISTS opd_unit_kerja (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  opd_id UUID NOT NULL REFERENCES master_opd(id) ON DELETE CASCADE,
  nama_unit TEXT NOT NULL,
  UNIQUE (opd_id, nama_unit)
);

-- 5. Master Tujuan RPJMD
CREATE TABLE IF NOT EXISTS master_rpjmd_tujuan (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  periode_rpjmd VARCHAR(30) NOT NULL DEFAULT '2025-2029',
  kode VARCHAR(20) NOT NULL,
  uraian_tujuan TEXT NOT NULL,
  UNIQUE (periode_rpjmd, kode)
);

-- 6. Master Sasaran RPJMD
CREATE TABLE IF NOT EXISTS master_rpjmd_sasaran (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  rpjmd_tujuan_id UUID NOT NULL REFERENCES master_rpjmd_tujuan(id) ON DELETE CASCADE,
  kode VARCHAR(20) NOT NULL,
  uraian_sasaran TEXT NOT NULL,
  iku_rpjmd TEXT NOT NULL DEFAULT '',
  target_iku TEXT NOT NULL DEFAULT '',
  UNIQUE (rpjmd_tujuan_id, kode)
);

-- 7. Pemetaan OPD Pengampu Sasaran RPJMD (Otomatis membentuk Form 2.a)
CREATE TABLE IF NOT EXISTS opd_rpjmd_mapping (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  opd_id UUID NOT NULL REFERENCES master_opd(id) ON DELETE CASCADE,
  rpjmd_sasaran_id UUID NOT NULL REFERENCES master_rpjmd_sasaran(id) ON DELETE CASCADE,
  UNIQUE (opd_id, rpjmd_sasaran_id)
);

-- 8. Profil Pengguna & Role (RBAC Supabase Auth)
CREATE TABLE IF NOT EXISTS user_profiles (
  id UUID PRIMARY KEY, -- mengacu ke auth.users(id) di Supabase
  nama_lengkap TEXT NOT NULL,
  email TEXT NOT NULL UNIQUE,
  role user_role_enum NOT NULL DEFAULT 'OPERATOR_OPD',
  opd_id UUID REFERENCES master_opd(id) ON DELETE SET NULL,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- ----------------------------------------------------------------------------
-- LAPISAN 2: POHON KINERJA / KONTEKS OPD (FORM 2.b & 2.c)
-- ----------------------------------------------------------------------------

-- 9. Header Periode MR per OPD per Tahun
CREATE TABLE IF NOT EXISTS opd_periode_mr (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  tahun_id UUID NOT NULL REFERENCES master_tahun(id) ON DELETE RESTRICT,
  opd_id UUID NOT NULL REFERENCES master_opd(id) ON DELETE CASCADE,
  sumber_renstra TEXT NOT NULL DEFAULT 'Renstra OPD Tahun 2025-2029',
  sumber_renja TEXT NOT NULL DEFAULT 'Renja Tahun 2026',
  status_dokumen status_dokumen_enum NOT NULL DEFAULT 'DRAFT',
  tanggal_ttd TEXT NOT NULL DEFAULT 'Praya, Desember 2025',
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  UNIQUE (tahun_id, opd_id)
);

-- 10a. Tujuan Strategis OPD
CREATE TABLE IF NOT EXISTS opd_tujuan (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  periode_mr_id UUID NOT NULL REFERENCES opd_periode_mr(id) ON DELETE CASCADE,
  nomor VARCHAR(20) NOT NULL,
  uraian_tujuan TEXT NOT NULL,
  dipilih_mr BOOLEAN NOT NULL DEFAULT TRUE
);

-- 10b. Sasaran Strategis OPD
CREATE TABLE IF NOT EXISTS opd_sasaran (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  opd_tujuan_id UUID NOT NULL REFERENCES opd_tujuan(id) ON DELETE CASCADE,
  nomor VARCHAR(20) NOT NULL,
  uraian_sasaran TEXT NOT NULL,
  dipilih_mr BOOLEAN NOT NULL DEFAULT TRUE
);

-- 10c. IKU Renstra OPD
CREATE TABLE IF NOT EXISTS opd_iku (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  opd_sasaran_id UUID NOT NULL REFERENCES opd_sasaran(id) ON DELETE CASCADE,
  nomor VARCHAR(20) NOT NULL,
  uraian_iku TEXT NOT NULL,
  target TEXT NOT NULL DEFAULT '',
  satuan TEXT NOT NULL DEFAULT '',
  dipilih_mr BOOLEAN NOT NULL DEFAULT TRUE
);

-- 11a. Program OPD
CREATE TABLE IF NOT EXISTS opd_program (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  opd_sasaran_id UUID NOT NULL REFERENCES opd_sasaran(id) ON DELETE CASCADE,
  kode VARCHAR(30) NOT NULL,
  nama_program TEXT NOT NULL,
  dipilih_mr BOOLEAN NOT NULL DEFAULT TRUE
);

-- 11b. Kegiatan OPD
CREATE TABLE IF NOT EXISTS opd_kegiatan (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  opd_program_id UUID NOT NULL REFERENCES opd_program(id) ON DELETE CASCADE,
  kode VARCHAR(30) NOT NULL,
  nama_kegiatan TEXT NOT NULL,
  sasaran_kegiatan TEXT NOT NULL DEFAULT '',
  indikator_kegiatan TEXT NOT NULL DEFAULT '',
  target TEXT NOT NULL DEFAULT '',
  dipilih_mr BOOLEAN NOT NULL DEFAULT TRUE
);

-- 11c. Sub Kegiatan OPD
CREATE TABLE IF NOT EXISTS opd_sub_kegiatan (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  opd_kegiatan_id UUID NOT NULL REFERENCES opd_kegiatan(id) ON DELETE CASCADE,
  kode VARCHAR(30) NOT NULL,
  nama_sub_kegiatan TEXT NOT NULL,
  indikator_sub_kegiatan TEXT NOT NULL DEFAULT '',
  target TEXT NOT NULL DEFAULT '',
  dipilih_mr BOOLEAN NOT NULL DEFAULT TRUE
);

-- 11d. Proses Bisnis / Aktivitas (Induk Form 3.c)
CREATE TABLE IF NOT EXISTS opd_proses_bisnis (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  opd_sub_kegiatan_id UUID NOT NULL REFERENCES opd_sub_kegiatan(id) ON DELETE CASCADE,
  urutan SMALLINT NOT NULL DEFAULT 1,
  nama_aktivitas TEXT NOT NULL
);

-- ----------------------------------------------------------------------------
-- LAPISAN 3: REGISTER RISIKO TERPUSAT & PENILAIAN FGD (KKKA)
-- ----------------------------------------------------------------------------

-- 12. Register Risiko (Single Source of Truth: RSP, RSO, ROO, FRAUD, KEMITRAAN)
CREATE TABLE IF NOT EXISTS risiko (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  periode_mr_id UUID NOT NULL REFERENCES opd_periode_mr(id) ON DELETE CASCADE,
  tipe_risiko tipe_risiko_enum NOT NULL,
  kode_risiko VARCHAR(20) NOT NULL,
  -- Relasi Pohon Kinerja (sesuai tipe_risiko)
  rpjmd_sasaran_id UUID REFERENCES master_rpjmd_sasaran(id) ON DELETE SET NULL,
  opd_iku_id UUID REFERENCES opd_iku(id) ON DELETE SET NULL,
  proses_bisnis_id UUID REFERENCES opd_proses_bisnis(id) ON DELETE SET NULL,
  -- Khusus Fraud & Kemitraan
  tahapan_proses TEXT NOT NULL DEFAULT '',
  skenario_fraud TEXT NOT NULL DEFAULT '',
  kelompok_fraud TEXT NOT NULL DEFAULT '',
  -- Identifikasi Risiko (Form 3)
  pernyataan_risiko TEXT NOT NULL,
  pemilik_unit_id UUID REFERENCES opd_unit_kerja(id) ON DELETE SET NULL,
  uraian_sebab TEXT NOT NULL DEFAULT '',
  sumber_penyebab sumber_penyebab_enum NOT NULL DEFAULT 'Internal',
  controllable controllable_enum NOT NULL DEFAULT 'C',
  uraian_dampak TEXT NOT NULL DEFAULT '',
  pihak_terkena TEXT NOT NULL DEFAULT '',
  pengendalian_existing TEXT NOT NULL DEFAULT '',
  efektivitas_existing efektivitas_existing_enum NOT NULL DEFAULT 'Belum',
  risiko_tersisa TEXT NOT NULL DEFAULT '',
  -- Analisis Risiko (3NF -> di-JOIN ke ref_matriks_risiko)
  skala_kemungkinan SMALLINT NOT NULL DEFAULT 3 CHECK (skala_kemungkinan BETWEEN 1 AND 5),
  skala_dampak SMALLINT NOT NULL DEFAULT 3 CHECK (skala_dampak BETWEEN 1 AND 5),
  -- Evaluasi SNI ISO 31000:2018
  opsi_perlakuan opsi_perlakuan_enum NOT NULL DEFAULT 'Mitigasi',
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  UNIQUE (periode_mr_id, kode_risiko),
  FOREIGN KEY (skala_kemungkinan, skala_dampak)
    REFERENCES ref_matriks_risiko (kemungkinan, dampak)
);

-- 13. Peserta FGD (KKKA)
CREATE TABLE IF NOT EXISTS fgd_responden (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  periode_mr_id UUID NOT NULL REFERENCES opd_periode_mr(id) ON DELETE CASCADE,
  urutan SMALLINT NOT NULL,
  nama_responden TEXT NOT NULL,
  jabatan TEXT NOT NULL DEFAULT '',
  UNIQUE (periode_mr_id, urutan)
);

-- 14. Nilai FGD per Risiko & Responden (1NF)
CREATE TABLE IF NOT EXISTS risiko_fgd_nilai (
  risiko_id UUID NOT NULL REFERENCES risiko(id) ON DELETE CASCADE,
  responden_id UUID NOT NULL REFERENCES fgd_responden(id) ON DELETE CASCADE,
  nilai_kemungkinan SMALLINT NOT NULL CHECK (nilai_kemungkinan BETWEEN 1 AND 5),
  nilai_dampak SMALLINT NOT NULL CHECK (nilai_dampak BETWEEN 1 AND 5),
  PRIMARY KEY (risiko_id, responden_id)
);

-- ----------------------------------------------------------------------------
-- LAPISAN 4: PERLAKUAN (RTP), INFOKOM, MONITORING & KEJADIAN RISIKO
-- ----------------------------------------------------------------------------

-- 15. Rencana Tindak Pengendalian (Form 7 + Mitigasi Fraud/Kemitraan)
CREATE TABLE IF NOT EXISTS rtp (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  risiko_id UUID NOT NULL REFERENCES risiko(id) ON DELETE CASCADE,
  celah_pengendalian TEXT NOT NULL DEFAULT '',
  rencana_tindak TEXT NOT NULL,
  pj_unit_id UUID REFERENCES opd_unit_kerja(id) ON DELETE SET NULL,
  target_waktu TEXT NOT NULL DEFAULT '12 Bulan',
  status_pelaksanaan status_rtp_enum NOT NULL DEFAULT 'Berjalan',
  target_k_residual SMALLINT NOT NULL DEFAULT 2 CHECK (target_k_residual BETWEEN 1 AND 5),
  target_d_residual SMALLINT NOT NULL DEFAULT 2 CHECK (target_d_residual BETWEEN 1 AND 5),
  FOREIGN KEY (target_k_residual, target_d_residual)
    REFERENCES ref_matriks_risiko (kemungkinan, dampak)
);

-- 16. Pengkomunikasian Pengendalian (Form 8)
CREATE TABLE IF NOT EXISTS rtp_infokom (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  rtp_id UUID NOT NULL REFERENCES rtp(id) ON DELETE CASCADE,
  media_sarana TEXT NOT NULL,
  penyedia_informasi TEXT NOT NULL,
  penerima_informasi TEXT NOT NULL,
  rencana_waktu TEXT NOT NULL,
  realisasi_waktu TEXT NOT NULL DEFAULT '',
  keterangan TEXT NOT NULL DEFAULT ''
);

-- 17. Rencana & Realisasi Pemantauan PI (Form 9)
CREATE TABLE IF NOT EXISTS rtp_monitoring (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  rtp_id UUID NOT NULL REFERENCES rtp(id) ON DELETE CASCADE,
  metode_pemantauan TEXT NOT NULL,
  pj_pemantauan TEXT NOT NULL,
  rencana_waktu TEXT NOT NULL,
  realisasi_waktu TEXT NOT NULL DEFAULT '',
  keterangan TEXT NOT NULL DEFAULT ''
);

-- 18. Pencatatan Kejadian Risiko & Realisasi RTP (Form 10)
CREATE TABLE IF NOT EXISTS kejadian_risiko (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  risiko_id UUID NOT NULL REFERENCES risiko(id) ON DELETE CASCADE,
  rtp_id UUID REFERENCES rtp(id) ON DELETE SET NULL,
  tanggal_terjadi DATE,
  periode_terjadi TEXT NOT NULL DEFAULT '',
  sebab_kejadian TEXT NOT NULL DEFAULT '',
  dampak_kejadian TEXT NOT NULL DEFAULT '',
  keterangan_kejadian TEXT NOT NULL DEFAULT '',
  rencana_pelaksanaan_rtp TEXT NOT NULL DEFAULT '',
  realisasi_pelaksanaan_rtp TEXT NOT NULL DEFAULT '',
  rtp_tambahan TEXT NOT NULL DEFAULT '',
  keterangan_rtp TEXT NOT NULL DEFAULT ''
);

-- ----------------------------------------------------------------------------
-- LAPISAN 5: REVIU INSPEKTORAT (FORM REVIU RISK & RTP — 14 POS)
-- ----------------------------------------------------------------------------

-- 19. Reviu APIP / Inspektorat
CREATE TABLE IF NOT EXISTS reviu_inspektorat (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  periode_mr_id UUID NOT NULL REFERENCES opd_periode_mr(id) ON DELETE CASCADE,
  urutan SMALLINT NOT NULL,
  kode_formulir VARCHAR(30) NOT NULL, -- FRAUD, KEMITRAAN, FORM_2A .. FORM_10
  nama_formulir TEXT NOT NULL,
  catatan_inspektorat TEXT NOT NULL DEFAULT '',
  rekomendasi_inspektorat TEXT NOT NULL DEFAULT '',
  uraian_tindak_lanjut TEXT NOT NULL DEFAULT '',
  status_tindak_lanjut status_reviu_enum NOT NULL DEFAULT 'Sesuai',
  reviewer_id UUID REFERENCES user_profiles(id) ON DELETE SET NULL,
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  UNIQUE (periode_mr_id, kode_formulir)
);

-- ----------------------------------------------------------------------------
-- VIEWS OTOMATIS (ANTI-TEMUAN INSPEKTORAT)
-- ----------------------------------------------------------------------------

-- View Form 4: Hasil Analisis Risiko lengkap dengan Skor & Level dari ref_matriks_risiko
CREATE OR REPLACE VIEW v_form4_analisis AS
SELECT
  r.*,
  m.skor AS skor_risiko,
  m.tingkat_risiko,
  m.warna_hex,
  t.selera_risiko,
  (m.skor >= t.selera_risiko) AS is_prioritas
FROM risiko r
JOIN opd_periode_mr p ON p.id = r.periode_mr_id
JOIN master_tahun t ON t.id = p.tahun_id
JOIN ref_matriks_risiko m
  ON m.kemungkinan = r.skala_kemungkinan
 AND m.dampak = r.skala_dampak;

-- View Form 5: Daftar Risiko Prioritas (OTOMATIS hanya skor >= selera_risiko!)
CREATE OR REPLACE VIEW v_form5_prioritas AS
SELECT *
FROM v_form4_analisis
WHERE is_prioritas = TRUE
ORDER BY skor_risiko DESC, kode_risiko ASC;

-- ----------------------------------------------------------------------------
-- TRIGGER OTOMATIS: HITUNG MODUS KKKA KE TABEL RISIKO
-- ----------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION fn_sync_kkka_mode() RETURNS TRIGGER AS $$
DECLARE
  v_risiko_id UUID;
  v_mode_k SMALLINT;
  v_mode_d SMALLINT;
BEGIN
  v_risiko_id := COALESCE(NEW.risiko_id, OLD.risiko_id);

  SELECT nilai_kemungkinan INTO v_mode_k
  FROM risiko_fgd_nilai
  WHERE risiko_id = v_risiko_id
  GROUP BY nilai_kemungkinan
  ORDER BY COUNT(*) DESC, nilai_kemungkinan DESC
  LIMIT 1;

  SELECT nilai_dampak INTO v_mode_d
  FROM risiko_fgd_nilai
  WHERE risiko_id = v_risiko_id
  GROUP BY nilai_dampak
  ORDER BY COUNT(*) DESC, nilai_dampak DESC
  LIMIT 1;

  IF v_mode_k IS NOT NULL AND v_mode_d IS NOT NULL THEN
    UPDATE risiko
    SET skala_kemungkinan = v_mode_k,
        skala_dampak = v_mode_d
    WHERE id = v_risiko_id;
  END IF;

  RETURN NULL;
END;
$$ LANGUAGE plpgsql;

DROP TRIGGER IF EXISTS trg_sync_kkka_mode ON risiko_fgd_nilai;
CREATE TRIGGER trg_sync_kkka_mode
AFTER INSERT OR UPDATE OR DELETE ON risiko_fgd_nilai
FOR EACH ROW EXECUTE FUNCTION fn_sync_kkka_mode();

-- ----------------------------------------------------------------------------
-- ROW LEVEL SECURITY (RLS) UNTUK MULTI-OPD SUPABASE
-- ----------------------------------------------------------------------------
ALTER TABLE opd_periode_mr ENABLE ROW LEVEL SECURITY;
ALTER TABLE risiko ENABLE ROW LEVEL SECURITY;
ALTER TABLE rtp ENABLE ROW LEVEL SECURITY;
ALTER TABLE reviu_inspektorat ENABLE ROW LEVEL SECURITY;

CREATE OR REPLACE FUNCTION current_user_role() RETURNS user_role_enum AS $$
  SELECT role FROM user_profiles WHERE id = auth.uid();
$$ LANGUAGE sql STABLE SECURITY DEFINER;

CREATE OR REPLACE FUNCTION current_user_opd_id() RETURNS UUID AS $$
  SELECT opd_id FROM user_profiles WHERE id = auth.uid();
$$ LANGUAGE sql STABLE SECURITY DEFINER;

-- Kebijakan baca: Admin & Inspektorat baca semua OPD; Operator OPD hanya baca OPD miliknya
DROP POLICY IF EXISTS p_read_periode ON opd_periode_mr;
CREATE POLICY p_read_periode ON opd_periode_mr FOR SELECT USING (
  current_user_role() IN ('ADMIN_PEMDA', 'REVIEWER_INSPEKTORAT')
  OR opd_id = current_user_opd_id()
);

-- Kebijakan tulis OPD: Admin & Operator OPD terkait
DROP POLICY IF EXISTS p_write_periode ON opd_periode_mr;
CREATE POLICY p_write_periode ON opd_periode_mr FOR ALL USING (
  current_user_role() = 'ADMIN_PEMDA'
  OR (current_user_role() = 'OPERATOR_OPD' AND opd_id = current_user_opd_id())
);
