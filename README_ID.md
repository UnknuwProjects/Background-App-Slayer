![Logo Background App Slayer](./LOGO.png)

# Background App Slayer (BAS)

**Bahasa Indonesia** | [English](README.md)

**Modul Magisk / KernelSU yang menutup aplikasi latar belakang secara otomatis saat kamu bermain game.**
Versi ini adalah pembaruan besar dari proyek lama [SmartAppClose](https://github.com/UNKNUW/SmartAppClose).

## Deskripsi

Background App Slayer (BAS) membantu kamu mendapatkan performa maksimal dan menghemat baterai saat bermain game. Saat game yang ada di daftar game terdeteksi berjalan, BAS menutup aplikasi latar belakang secara otomatis agar game mendapatkan RAM dan CPU yang dibutuhkannya.

Semua pengaturan dilakukan lewat file teks biasa — tanpa terminal, tanpa edit kode, dan tanpa perlu reboot setiap kali mengubah konfigurasi.

## Fitur

- Auto-kill aplikasi latar belakang begitu game yang terdaftar aktif.
- 3 mode kerja (lihat [Mode Kerja](#mode-kerja)):
  - `1` **Normal** — ringan dan aman.
  - `2` **Aggressive** — lebih banyak aplikasi ditutup.
  - `3` **Extreme** — semua ditutup kecuali aplikasi yang dilindungi di `Extreme.txt`.
- ExtraKill: package yang terdaftar di `listkill.txt` selalu dibersihkan, di semua mode.
- Konfigurasi lewat file teks di `/data/adb/modules/appslayer/list/`:
  - `gamelist.txt` — daftar game yang memicu aksi.
  - `whitelist.txt` — aplikasi yang tidak akan pernah ditutup.
  - `Extreme.txt` — aplikasi yang dilindungi di Mode Extreme (Mode 3).
  - `listkill.txt` — aplikasi yang selalu ditutup paksa.
- Mode aktif diatur di `/data/adb/modules/appslayer/config_mode/mode.txt` (isi `1`, `2`, atau `3`).
- Logging aktivitas di `/data/adb/modules/appslayer/log/`.
- Tombol Action di Magisk / KernelSU Manager untuk cek status mode dan info sistem.
- Ringan: file sementara ditaruh di RAM disk (`/dev`) agar hemat storage, dan deteksi melambat saat layar mati agar hemat baterai.

## Persyaratan

- Perangkat Android yang sudah root dengan **Magisk**, **KernelSU**, atau **KSU Next**.
- Opsional tapi disarankan: aplikasi pendamping **App Slayer** (`com.appslayer.official`) untuk notifikasi, ganti mode dari aplikasi, tombol "Eksekusi Sekarang", dan notifikasi update dari dalam aplikasi.

## Cara Install

1. Flash modulnya:
   - Buka Magisk / KernelSU > Modules > Install from storage.
   - Pilih file ZIP modul BAS.
   - Reboot.
2. Atur konfigurasi di folder `/data/adb/modules/appslayer/`:
   - `config_mode/mode.txt` — isi mode kerja: `1`, `2`, atau `3`.
   - `list/gamelist.txt` — isi dengan nama package game kamu.
   - `list/whitelist.txt` — aplikasi penting yang wajib tetap hidup.
   - `list/Extreme.txt` — aplikasi yang ingin kamu lindungi di Mode 3.

**Untuk pengguna Android 11:** jika mengalami error saat install, pakai cara yang sama seperti proyek sebelumnya: [klik di sini](https://github.com/UNKNUW/SmartAppClose/blob/main/for_Android_11.md).

## Mode Kerja

| Mode | Nama | Perilaku |
|------|------|----------|
| 1 | Normal | Ringan dan aman. Menutup aplikasi latar di luar whitelist. |
| 2 | Aggressive | Menutup lebih banyak aplikasi latar demi RAM yang lebih lega. |
| 3 | Extreme | Menutup **semua** aplikasi kecuali yang terdaftar di `Extreme.txt`. |

### Penting tentang Mode Extreme

Mode 3 menutup semua aplikasi **kecuali** yang ada di `list/Extreme.txt`. **Jangan hapus isi default file tersebut** — mengeluarkan aplikasi sistem dari daftar lindung bisa membuat sistem error dan freeze.

Kalau ingin menambahkan aplikasi untuk dilindungi di Mode 3, tambahkan nama package-nya di baris paling atas atau paling bawah file `Extreme.txt`.

Gunakan Mode Extreme sesuai kebutuhan saja, misalnya sebelum main game berat. Tidak disarankan aktif terus-menerus setiap hari.

## Perbandingan dengan SmartAppClose

| Fitur | SmartAppClose | BAS v5.1.4 |
|-------|---------------|------------|
| Mode kerja | Tidak ada | Ada 3 mode |
| Modular | Tidak | Ya |
| Logging | Minimal | Lengkap |
| Fleksibilitas | Rendah | Tinggi |
| User friendly | Cukup | Sangat |

## Changelog

Lihat [CHANGELOG.md](CHANGELOG.md) untuk riwayat versi lengkap. Modul ini juga bisa mengecek update sendiri lewat `update.json`.

## Dukungan

Kalau ada bug, lapor ke Telegram: [t.me/unknuwprojects](https://t.me/unknuwprojects) — jangan lapor ke service center, apalagi lapor polisi. Lapornya ke sini saja.

## Lisensi

Berlisensi GNU General Public License v3.0 — lihat [LICENSE](LICENSE).

> **DO WITH YOUR OWN RISK**
> Kamu tanggung sendiri kalau terjadi sesuatu.

Selamat ngoprek dan semoga lancar gaming-nya!

— @unknuw Projects Team
