-- ============================================================================
-- MIGRASI SUPABASE: TABEL USER (ISOLASI OPD) & TABEL AUDIT TRAIL / LOG
-- Jalankan di Supabase Dashboard -> SQL Editor -> New Query -> Run
-- ============================================================================

CREATE TABLE IF NOT EXISTS public.app_users (
  id TEXT PRIMARY KEY,
  username TEXT NOT NULL UNIQUE,
  nama_lengkap TEXT NOT NULL,
  password_hash TEXT NOT NULL,
  role TEXT NOT NULL CHECK (role IN ('ADMIN_PEMDA', 'OPERATOR_OPD', 'VIEWER_DATA', 'REVIEWER_INSPEKTORAT')),
  opd_id TEXT REFERENCES public.master_opd(id) ON DELETE SET NULL,
  is_aktif BOOLEAN NOT NULL DEFAULT TRUE,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  deleted_at TIMESTAMPTZ,
  deleted_by TEXT
);

-- Tambahkan kolom Soft Delete (deleted_at, deleted_by) ke tabel-tabel transaksi
ALTER TABLE public.app_users ADD COLUMN IF NOT EXISTS deleted_at TIMESTAMPTZ;
ALTER TABLE public.app_users ADD COLUMN IF NOT EXISTS deleted_by TEXT;
ALTER TABLE public.risiko ADD COLUMN IF NOT EXISTS deleted_at TIMESTAMPTZ;
ALTER TABLE public.risiko ADD COLUMN IF NOT EXISTS deleted_by TEXT;
ALTER TABLE public.rtp ADD COLUMN IF NOT EXISTS deleted_at TIMESTAMPTZ;
ALTER TABLE public.rtp ADD COLUMN IF NOT EXISTS deleted_by TEXT;
ALTER TABLE public.rtp_infokom ADD COLUMN IF NOT EXISTS deleted_at TIMESTAMPTZ;
ALTER TABLE public.rtp_infokom ADD COLUMN IF NOT EXISTS deleted_by TEXT;
ALTER TABLE public.rtp_monitoring ADD COLUMN IF NOT EXISTS deleted_at TIMESTAMPTZ;
ALTER TABLE public.rtp_monitoring ADD COLUMN IF NOT EXISTS deleted_by TEXT;
ALTER TABLE public.kejadian_risiko ADD COLUMN IF NOT EXISTS deleted_at TIMESTAMPTZ;
ALTER TABLE public.kejadian_risiko ADD COLUMN IF NOT EXISTS deleted_by TEXT;

CREATE TABLE IF NOT EXISTS public.audit_trail (
  id TEXT PRIMARY KEY,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  user_id TEXT NOT NULL,
  username TEXT NOT NULL,
  user_role TEXT NOT NULL,
  opd_id TEXT REFERENCES public.master_opd(id) ON DELETE SET NULL,
  aksi TEXT NOT NULL,
  modul TEXT NOT NULL,
  entitas_id TEXT,
  ringkasan TEXT NOT NULL,
  detail_json TEXT DEFAULT '{}'
);

CREATE INDEX IF NOT EXISTS idx_audit_trail_created_at ON public.audit_trail (created_at DESC);
CREATE INDEX IF NOT EXISTS idx_audit_trail_opd_id ON public.audit_trail (opd_id);
CREATE INDEX IF NOT EXISTS idx_audit_trail_user_id ON public.audit_trail (user_id);

-- Izin akses API untuk mode aplikasi saat ini
ALTER TABLE public.app_users DISABLE ROW LEVEL SECURITY;
ALTER TABLE public.audit_trail DISABLE ROW LEVEL SECURITY;

GRANT USAGE ON SCHEMA public TO anon, authenticated;
GRANT ALL ON TABLE public.app_users TO anon, authenticated;
GRANT ALL ON TABLE public.audit_trail TO anon, authenticated;
