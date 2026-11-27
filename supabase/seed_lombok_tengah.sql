-- ============================================================================
-- DATA AWAL (SEED) PEMERINTAH KABUPATEN LOMBOK TENGAH (2025-2029 / 2026)
-- Jalankan setelah schema.sql di SQL Editor Supabase / PostgreSQL
-- ============================================================================

-- 1. Matriks Risiko 5x5 BPKP / Perbup No. 8a Tahun 2026
INSERT INTO ref_matriks_risiko (kemungkinan, dampak, skor, tingkat_risiko, warna_hex, keputusan_default) VALUES
(1,1,1,'Sangat Rendah','#1976D2','Diterima'),
(1,2,3,'Sangat Rendah','#1976D2','Diterima'),
(1,3,5,'Sangat Rendah','#1976D2','Diterima'),
(1,4,8,'Rendah','#388E3C','Diterima'),
(1,5,20,'Sangat Tinggi','#D32F2F','Dimitigasi'),
(2,1,2,'Sangat Rendah','#1976D2','Diterima'),
(2,2,7,'Rendah','#388E3C','Diterima'),
(2,3,11,'Rendah','#388E3C','Diterima'),
(2,4,13,'Sedang','#FBC02D','Dimitigasi'),
(2,5,21,'Sangat Tinggi','#D32F2F','Dimitigasi'),
(3,1,4,'Sangat Rendah','#1976D2','Diterima'),
(3,2,10,'Rendah','#388E3C','Diterima'),
(3,3,14,'Sedang','#FBC02D','Dimitigasi'),
(3,4,17,'Tinggi','#F57C00','Dimitigasi'),
(3,5,22,'Sangat Tinggi','#D32F2F','Dimitigasi'),
(4,1,6,'Rendah','#388E3C','Diterima'),
(4,2,12,'Sedang','#FBC02D','Dimitigasi'),
(4,3,16,'Tinggi','#F57C00','Dimitigasi'),
(4,4,19,'Tinggi','#F57C00','Dimitigasi'),
(4,5,24,'Sangat Tinggi','#D32F2F','Dimitigasi'),
(5,1,9,'Rendah','#388E3C','Diterima'),
(5,2,15,'Sedang','#FBC02D','Dimitigasi'),
(5,3,18,'Tinggi','#F57C00','Dimitigasi'),
(5,4,23,'Sangat Tinggi','#D32F2F','Dimitigasi'),
(5,5,25,'Sangat Tinggi','#D32F2F','Dimitigasi')
ON CONFLICT (kemungkinan, dampak) DO NOTHING;

-- 2. Tahun Penilaian Aktif
INSERT INTO master_tahun (tahun, periode_label, selera_risiko, is_aktif) VALUES
(2026, 'Januari s.d. Desember 2026', 12, TRUE)
ON CONFLICT (tahun) DO NOTHING;

-- 3. Master OPD Kabupaten Lombok Tengah
INSERT INTO master_opd (kode_opd, nama_opd, urusan_pemerintahan, nama_kepala, pangkat_gol, nip_kepala, jabatan_ttd) VALUES
('DINSOS', 'Dinas Sosial', 'Urusan Wajib', 'H. MASNUN, S.Pd., M.Pd.', 'Pembina Utama Muda (IV/c)', '196812311993021013', 'Kepala Dinas Sosial'),
('BAPPERIDA', 'Badan Perencanaan Pembangunan, Riset dan Inovasi Daerah', 'Urusan Penunjang', 'LALU WIRANATA, S.IP, MA', 'Pembina Utama Muda (IV/c)', '197611282005011006', 'Kepala BAPPERIDA'),
('INSPEKTORAT', 'Inspektorat Daerah', 'Urusan Pengawasan', '', '', '', 'Inspektur Daerah'),
('DIKES', 'Dinas Kesehatan', 'Urusan Wajib', '', '', '', 'Kepala Dinas Kesehatan'),
('DIKBUD', 'Dinas Pendidikan dan Kebudayaan', 'Urusan Wajib', '', '', '', 'Kepala Dinas Pendidikan dan Kebudayaan'),
('DISDUKCAPIL', 'Dinas Kependudukan dan Pencatatan Sipil', 'Urusan Wajib', '', '', '', 'Kepala Dinas Dukcapil'),
('DISKOMINFO', 'Dinas Komunikasi dan Informatika', 'Urusan Wajib', '', '', '', 'Kepala Dinas Kominfo')
ON CONFLICT (kode_opd) DO NOTHING;

-- 4. Master Tujuan RPJMD 2025-2029 Kabupaten Lombok Tengah
INSERT INTO master_rpjmd_tujuan (periode_rpjmd, kode, uraian_tujuan) VALUES
('2025-2029', '1.1', 'Terwujudnya Kualitas Sumber Daya Manusia Menuju Generasi Emas, Sehat dan Cerdas'),
('2025-2029', '2.1', 'Terwujudnya Birokrasi dan Tata Kelola Pemerintahan yang Akuntabel, Efektif, Efisien dan Inovatif'),
('2025-2029', '3.1', 'Terwujudnya Ekonomi Daerah yang Inklusif dan Berkelanjutan'),
('2025-2029', '4.1', 'Terwujudnya Pembangunan Infrastruktur Antarwilayah Secara Seimbang dan Berkelanjutan'),
('2025-2029', '5.1', 'Terwujudnya Masyarakat yang Harmonis')
ON CONFLICT (periode_rpjmd, kode) DO NOTHING;
