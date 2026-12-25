# Galeri Foto — Kelompok 3 (Kelas 3B)

Aplikasi mobile **Galeri Foto** berbasis Flutter dengan penyimpanan online Supabase (dan penyimpanan lokal SQLite pada tahap lanjutan) untuk proyek kelompok Mata Kuliah Pemrograman Berorientasi Objek (DTI3019).

## Anggota Kelompok & Peran

| No | NIM      | Nama                     | Peran | Branch Minggu 1 |
| :-: |----------|--------------------------| --- | --- |
| 1 | 25090040 | Sinta Azqiya Amaylia     | Mahasiswa A — Repo & Integrasi | `main` |
| 2 | 25090055 | Maulana Adhiem Arrizqqie | Mahasiswa B — Data & Halaman Galeri | `setup/supabase` |
| 3 | 25090062 | Sigit Arianto            | Mahasiswa C — Form & Dokumentasi | `docs/readme` |

## Struktur Proyek

- `lib/models/` — Model data aplikasi (`photo.dart`)
- `lib/services/` — Layanan akses data (`photo_service.dart`)
- `lib/pages/` — Halaman antarmuka pengguna
- `lib/app_info.dart` — Identitas aplikasi
- `supabase/setup.sql` — Skrip SQL tabel `photos`, RLS, Realtime, dan bucket storage

## Cara Setup Supabase

1. Buat proyek baru di [Supabase](https://supabase.com/).
2. Buka menu **SQL Editor**, lalu jalankan skrip pada file `supabase/setup.sql` untuk membuat tabel `photos`, kebijakan **Row Level Security (RLS)**, mengaktifkan **Realtime**, dan membuat storage bucket `photos`.
3. Masuk ke **Project Settings → API**, lalu salin **Project URL** dan **anon public key** (jangan pernah menyalin atau mengunggah `service_role` key).

## Cara Menjalankan dengan `env.json`

1. Clone repositori ini dan install dependensi:
   ```bash
   git clone [https://github.com/sintaazqiya/galeri_foto.git](https://github.com/sintaazqiya/galeri_foto.git)
   cd galeri_foto
   flutter pub get