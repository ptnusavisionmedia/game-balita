# Decisions Log

Append-only. Jangan edit/hapus entri lama — kalau keputusan berubah, tambah entri baru yang menyatakan perubahannya (dan kenapa).

---

## 2026-11-18 — Stack: Flutter + monorepo feature-first

**Keputusan**: pakai Flutter (Dart), struktur monorepo `packages/` dikelola Melos, 1 package per mini-game.

**Alasan**: APK ringan (AOT, tree-shaking, split per ABI), satu codebase Android/iOS/web, Dart kuat tipe jadi mudah dibaca developer baru & AI, dan yang paling penting — modular per fitur bikin 7 orang bisa kerja paralel tanpa rebutan file, tiap sesi Claude cukup diberi konteks 1 folder saja.

**Alternatif yang dipertimbangkan**: native Android (Kotlin) — lebih ringan tapi tidak cross-platform & lebih lambat iterasi tim besar. React Native — kurang ideal untuk game.

## 2026-11-18 — Pembagian tim: per fitur, bukan per layer

**Keputusan**: 7 orang = 7 modul (1 lead pegang `core`+`app`, 6 dev masing-masing 1 mini-game), bukan dibagi FE/BE/Asset/QA.

**Alasan**: tiap mini-game kecil & hampir berdiri sendiri (tidak ada backend, state antar-fitur minim). Pembagian per layer bikin 1 fitur butuh koordinasi banyak orang untuk hal sepele.

## 2026-11-19 — Godot dipertimbangkan, tetap pakai Flutter

**Keputusan**: tetap Flutter, tidak pindah ke Godot.

**Alasan**: Godot lebih "game-engine-native" (particle effect, animasi sprite kompleks, scene editor visual untuk artist), tapi scope mini-game di app ini sederhana (tap/drag + audio + animasi ringan), dan scaffold Flutter sudah jalan — pindah engine berarti buang kerjaan dan mulai dari nol. Dicatat sebagai opsi kalau ke depan butuh fitur game-feel yang jauh lebih kompleks.

## 2026-11-19 — Fase 1 fokus "base model" dulu, bukan 7 modul paralel langsung

**Keputusan**: sebelum 6 dev mulai coding mini-game masing-masing, dulukan 1 vertical slice (`feature_angka` sebagai pilot) yang jalan end-to-end (navigasi, state/persistence, reward, audio, parental gate, settings). Lihat `docs/PLAN_BASE_MODEL.md` & `docs/JOBS_BASE_MODEL.md`.

**Alasan**: kalau 7 orang langsung coding paralel tanpa pola yang terbukti jalan, hasilnya 7 cara berbeda pakai `core` yang harus dirapikan ulang. 5 dev yang belum pegang modul coding selama fase ini mengerjakan spek + daftar asset dulu (lihat `Specs/`), supaya tidak nganggur dan begitu base model lolos, mereka langsung jalan tanpa delay.

**State management**: sengaja pakai `ChangeNotifier` bawaan Flutter dulu untuk `ProgressRepository`, bukan Riverpod/Bloc — alasan: barrier masuk rendah untuk tim dengan level campuran. Revisit kalau base model kerasa kurang.

## 2026-11-19 — Pilih library optimized daripada tulis sendiri (audio, reward, font)

**Keputusan**: `soundpool` untuk SFX pendek (bukan `audioplayers` yang latensinya lebih tinggi untuk suara berulang), `confetti` untuk animasi reward (bukan particle system manual), `flutter_animate` untuk micro-interaction (bukan `AnimationController` manual), `google_fonts` (Baloo 2) untuk tipografi, `flutter_svg` untuk ikon vektor. Tetap **tidak** menambah Flame/Riverpod/Rive di base model — dianggap belum perlu (lihat `docs/LIBRARIES.md` untuk rasional lengkap tiap pilihan).

**Alasan**: ini area yang "mudah dipertanyakan optimasinya" kalau ditulis sendiri (latensi audio, performa particle system di device low-end) — pakai library teruji lebih aman daripada reinvent.

## 2026-11-19 — Color palette & tipografi ditetapkan

**Keputusan**: palet warna hangat-kontras-tinggi (sunshine `#FFC93C`, cream `#FFFDF5`, ink `#2B2D42`, leaf/coral/gold untuk feedback, 6 warna aksen per mini-game), font Baloo 2. Detail & rasional lengkap (termasuk kenapa bukan merah untuk "salah") di `docs/UI_UX_DESIGN.md`. Implementasi: `packages/core/lib/src/theme/`.

**Keputusan tambahan**: tidak ada dark mode untuk base model — app anak selalu pakai tema cerah terlepas dari system theme.

## 2026-11-19 — Docker untuk konsistensi environment (analyze/test/build, bukan untuk `flutter run`)

**Keputusan**: pakai image Docker (`ghcr.io/cirruslabs/flutter:3.24.3`) yang sama di CI dan lokal (`docker-compose.yml`) untuk `melos bootstrap`/`analyze`/`test`/`build apk`. **Tidak** dipakai untuk `flutter run` ke emulator (butuh GPU/virtualisasi native, tidak praktis di Docker Windows) — dev tetap install Flutter SDK native untuk kerja harian dengan hot reload.

**Alasan**: menghindari masalah "beda versi Flutter antar laptop" di tim 7 orang. Instalasi Docker Desktop sendiri (butuh WSL2 + restart) sengaja tidak dijalankan otomatis — itu aksi sistem yang harus dijalankan manual oleh tiap orang, lihat `docs/DOCKER.md`.

## 2026-11-19 — Restructure tim: 4 developer + 3 asset creator (bukan 7 developer)

**Keputusan**: dari 7 orang, 4 jadi developer (Dev 1 pegang `core`+`app`, Dev 2-4 masing-masing pegang 2 modul `feature_*`), 3 jadi asset creator penuh (Asset 1 ilustrasi, Asset 2 audio/VO, Asset 3 video/marketing & Play Store listing) — **tidak coding**. Detail di `docs/TEAM.md`, tugas konkret per orang di `docs/JOBS_BASE_MODEL.md` Job 6-8.

**Alasan**: kualitas app anak sangat bergantung ilustrasi/audio/video yang menarik, bukan skill yang otomatis dimiliki developer. Memaksa 7 orang semua coding 1 modul penuh tidak efisien kalau kekuatan tim sebagian besar di konten, bukan kode. Asset creator kerja lintas-modul (bukan per modul) karena jumlahnya lebih sedikit dari jumlah modul, dan bisa mulai dari style guide + `feature_angka` (pilot) duluan.

## 2026-11-19 — Tambah CLAUDE.md & docs/TASK_BOARD.md: entry point wajib untuk sesi AI baru

**Keputusan**: `CLAUDE.md` di root repo (otomatis dibaca Claude Code tiap sesi baru) jadi entry point wajib, mengarahkan ke urutan dokumen yang harus dibaca + cara klaim task di `docs/TASK_BOARD.md` sebelum mulai kerja (tulis status `Claimed` + commit kecil, supaya 2 orang/2 sesi AI tidak kerja task yang sama tanpa sadar).

**Alasan**: sebelumnya tidak ada mekanisme ini — kalau 7 orang (atau sesi AI berbeda) jalan paralel tanpa papan task bersama, risiko kerja dobel atau task ke-skip semakin tinggi seiring tim membesar.

## 2026-11-19 — Nama Dev 1 diisi: Bramantyo (tanpa title "Lead")

**Keputusan**: Dev 1 (pegang `core`+`app`) namanya **Bramantyo**. Atas permintaan eksplisit, title "Lead/Architect" dihapus dari semua dokumen — dia tetap pegang `core`+`app` secara teknis (titik integrasi semua modul), tapi tanpa label jabatan "Lead". Referensi "Dev 1 (Lead)" di `docs/TEAM.md`, `docs/JOBS_BASE_MODEL.md`, `docs/GIT_WORKFLOW.md`, `docs/PLAN_BASE_MODEL.md`, `.github/CODEOWNERS`, `docs/TASK_BOARD.md` diganti jadi "Bramantyo".

## 2026-11-19 — Klaim task jadi LANGKAH 0 wajib di setiap sesi/conversation baru

**Keputusan**: `CLAUDE.md` diperketat — klaim task di `docs/TASK_BOARD.md` sekarang jadi **langkah pertama mutlak** tiap kali sesi AI/conversation baru dibuka di repo ini, sebelum baca dokumen lain atau mulai kerja. Kalau task belum jelas dari instruksi user, sesi AI **wajib tanya dulu**, tidak boleh menebak. Commit klaim pakai format baku `claim: <nama task> — <nama orang>`, commit selesai `done: <nama task> — <nama orang>`, dan **push duluan** sebelum mulai kerja task-nya.

**Alasan**: sebelumnya "klaim task" cuma salah satu langkah di tengah daftar baca — user minta ini jadi gerbang wajib paling awal, supaya tidak mungkin ada sesi/orang yang mulai kerja tanpa tercatat di board, dan nama di PIC langsung pakai nama asli begitu diketahui (bukan "Dev 1"/"Asset 2" generik terus-terusan).

## 2026-11-19 — docs/ROLES.md + CI scope-check: tabrakan dicegah 3 lapis, bukan cuma aturan tertulis

**Keputusan**: tambah `docs/ROLES.md` yang mendefinisikan **folder/file persis** yang boleh/tidak boleh disentuh tiap peran (bukan cuma "modul mana" seperti di TEAM.md). Tambah `scripts/check_pr_scope.sh` + job `scope-check` di CI yang **otomatis gagal** kalau 1 PR menyentuh lebih dari 1 folder `packages/<modul>`. Juga didokumentasikan: admin repo perlu aktifkan GitHub branch protection "Require review from Code Owners" di Settings → Branches, supaya PR yang menyentuh folder orang lain **tidak bisa merge** tanpa approval pemilik folder itu.

**Pengecualian baru**: commit yang HANYA mengubah baris status di `docs/TASK_BOARD.md` (klaim/done) boleh push langsung ke `main`, supaya klaim task cepat terlihat orang lain — tidak perlu nunggu PR untuk sekadar update status.

**Alasan**: user minta jaminan konkret "tidak tabrakan", bukan cuma janji di dokumen. Jawabannya 3 lapis: (1) struktural — folder per peran nyaris tidak overlap, (2) koordinasi — klaim di TASK_BOARD sebelum kerja, (3) teknis — CODEOWNERS + branch protection + CI scope-check yang benar-benar **menolak** perubahan di luar scope, bukan cuma mengandalkan orang ingat aturan.

## 2026-11-19 — Lapis 3 (CI scope-check + branch protection) DIBATALKAN, balik ke 2 lapis

**Keputusan**: `scripts/check_pr_scope.sh` dan job `scope-check` di CI **dihapus**. Rekomendasi branch protection "Require review from Code Owners" juga dibatalkan. Tinggal 2 lapis: (1) struktural (folder per peran nyaris tidak overlap) + (2) koordinasi (klaim di TASK_BOARD sebelum kerja). `.github/CODEOWNERS` tetap ada tapi cuma untuk auto-assign reviewer, bukan gate yang blok merge. Aturan "jangan edit folder orang lain" dilonggarkan untuk **bug fix kecil yang urgent** — boleh langsung, asal PR terpisah + tag pemilik modulnya, tidak wajib tunggu approval.

**Alasan**: user khawatir gate otomatis (CI yang menolak PR lintas-modul, atau approval wajib dari code owner) bikin bug fix mendadak jadi lambat/susah ditangani. Kecepatan menangani bug dinilai lebih penting daripada penegakan teknis yang kaku — cukup andalkan struktur folder + disiplin klaim task, sama seperti sebelum `docs/ROLES.md` ditambah lapis 3.

## 2026-11-19 — `ProgressRepository` selesai (Job 1, Bramantyo)

**Keputusan/implementasi**: `packages/core/lib/src/services/progress_repository.dart` — `ChangeNotifier` + `shared_preferences`, simpan `GameResult` (list, di-serialize JSON per entry) dan flag `soundEnabled`. API: `init()` (wajib dipanggil sekali di `main()` sebelum `runApp`), `recordResult()`, `latestResultFor(gameId)`, `setSoundEnabled()`. `GameResult` ditambah `toJson`/`fromJson`. Ada unit test (`packages/core/test/progress_repository_test.dart`) yang verifikasi data survive "re-init" (simulasi app ditutup-buka).

**Belum**: `ParentalGateDialog`, wiring navigasi Home↔Settings, `SettingsScreen` — sisa checklist Job 1 di `docs/JOBS_BASE_MODEL.md`.

## 2026-11-19 — Tim ditambah 8 orang jadi 15 (5 dev + 3 asset/design), BUKAN role QA/UI-UX/DevOps/Compliance terpisah

**Konteks**: user minta tambah 8 orang. Draf pertama dari sesi AI memecahnya jadi role spesialis (QA Tester, UI/UX Designer, DevOps/Release Engineer, Privacy & Compliance Officer, Ilustrator B, Composer) — user **membatalkan** draf itu dan minta yang lebih sederhana: **5 orang coding fitur + 3 orang design (assets gambar/video/sound, fleksibel)**.

**Keputusan final**: 15 orang = 9 developer (Bramantyo `core`, Dev App baru `app`, 6 developer @ 1 modul `feature_*` masing-masing — Dev 2/3/4 lama + Dev Warna/Musik/Puzzle baru, dan 1 Dev Testing baru lintas-modul untuk test+bugfix) + 6 asset/design creator (Asset 1-3 lama tetap lead per jenis media, Asset 4-6 baru generalist fleksibel lintas gambar/video/sound, bukan dipaku 1 jenis media). Detail di `docs/TEAM.md`, `docs/ROLES.md`, `docs/JOBS_BASE_MODEL.md` (semua ditulis ulang).

**Alasan**: user menilai role non-coding terpisah (QA/UI-UX/DevOps/Compliance) menambah kompleksitas tanpa perlu — lebih suka tim lean yang isinya murni coding + konten, dengan kebutuhan testing/QA dilebur ke 1 dev khusus (Dev Testing, tetap nulis kode: test + fix bug langsung) daripada jadi jabatan pelapor-saja yang tidak coding.

**Konsekuensi yang dicatat, belum diselesaikan**: Privacy Policy & Google Play Families Policy (wajib sebelum submit ke Play Store untuk app anak) **belum ada pemegang jelas** karena role Compliance Officer dihapus dari struktur — dicatat di `docs/TEAM.md` & `docs/JOBS_BASE_MODEL.md` sebagai keputusan tertunda yang wajib diputuskan sebelum Fase 2 selesai.

## 2026-11-19 — Base model (Job 1, 2, 3) selesai ditulis: `ParentalGateDialog`, `SettingsScreen`+navigasi, `feature_angka` penuh

**Implementasi**:
- `ParentalGateDialog` (`packages/core/lib/src/widgets/parental_gate_dialog.dart`) — tahan tombol 3 detik (`GestureDetector` onTapDown/onTapUp + `AnimationController`), dipanggil lewat `ParentalGateDialog.show(context)`.
- `SettingsScreen` (`packages/app/lib/src/settings_screen.dart`) — toggle suara, sinkron ke `ProgressRepository.soundEnabled` + `SfxService.muted` + `AudioService.muted` (keduanya ditambah properti `muted`).
- `HomeMenu` (`packages/app/lib/main.dart`) — tombol Settings di AppBar, wajib lewat `ParentalGateDialog` dulu; mute state di-restore dari `ProgressRepository` saat `main()` start.
- `feature_angka` (`packages/feature_angka/lib/src/angka_screen.dart`) — implementasi penuh: 4 soal/sesi, pilihan 3 angka (1 benar + 2 pengecoh), feedback via `SfxService`, reward `StarRewardOverlay`, simpan `GameResult` via `ProgressRepository`. Pakai ikon placeholder (`Icons.favorite`) karena ilustrasi final (Asset 1, Job 10) belum ada.
- **Bug fix sekaligus**: `StarRewardOverlay` sebelumnya backdrop-nya (`Container` tanpa `Positioned.fill`/`SizedBox.expand`) tidak akan memenuhi layar kalau diletakkan di dalam `Stack` lain — ditemukan & diperbaiki saat implementasi `feature_angka`.
- **Robustness**: `SfxService.preload` dan `AudioService.playAsset` sekarang di-`try/catch` — kalau file asset belum ada (Asset creator belum upload), tidak crash, cuma no-op. Ini penting karena base model ditulis duluan sebelum asset final siap.

**Belum diverifikasi jalan saat ditulis**: sesi AI ini tidak punya Flutter SDK, jadi semua di atas **belum pernah di-`flutter run`** sungguhan. Siapa pun dengan Flutter SDK terpasang perlu jadi orang pertama yang `flutter pub get` + `flutter run` dan cek Definition of Done di `docs/PLAN_BASE_MODEL.md`.

## 2026-11-19 — Base model DIVERIFIKASI jalan: Flutter SDK diinstall & dipakai di sesi ini

**Yang dilakukan**: install Flutter SDK (clone `stable` branch, hasilnya Flutter 3.50.0 / Dart 3.14.0 — ini versi stable sungguhan di tanggal environment ini, bukan pre-release), lalu jalankan `flutter pub get`, `flutter analyze`, `flutter test`, dan `flutter build web` untuk `packages/app`. **Semua lolos.** Tidak bisa jalankan `flutter run` ke emulator Android (sandbox ini tidak punya Android SDK/emulator/GPU) — itu satu-satunya bagian Definition of Done yang masih perlu device/emulator asli.

**Bug nyata yang ketemu & diperbaiki saat verifikasi**:
1. `StarRewardOverlay` di `star_reward_overlay.dart` memakai `AppColors.sky` yang **tidak ada** (nama konstanta sebenarnya `accentAngka`) — `flutter analyze` langsung menangkap ini sebagai `undefined_getter`. Diperbaiki.
2. `const` list literal di confetti colors sempat invalid karena item di atas bukan constant — ikut terselesaikan begitu nama konstanta diperbaiki.

**Masalah infrastruktur (bukan bug kode, tapi konfigurasi project) yang ketemu & diperbaiki**:
1. **Melos 7+ pindah cara konfigurasi total**: `melos.yaml` terpisah **sudah tidak dibaca lagi** sejak Melos v7 — konfigurasi (termasuk daftar package & scripts) wajib ada di **root `pubspec.yaml`**, dengan Melos didaftarkan sebagai `dev_dependency` di sana (bukan `dart pub global activate melos` seperti yang kita tulis sebelumnya — itu cara lama/v6 ke bawah). Perbaikan: hapus `melos.yaml`, tambah `packages/pubspec.yaml` di root dengan field native Dart `workspace:` (daftar 8 package member) + key `melos:` (isi `scripts:` analyze/test/format) + `dev_dependencies: melos: ^8.10.1`.
2. **Field `workspace:` butuh Dart >=3.6** (native pub workspaces) — tiap pubspec.yaml member wajib tambah `resolution: workspace` sebagai **key top-level** (bukan di dalam blok `environment:` — ini sempat salah taruh dan bikin error membingungkan "does not have resolution: workspace" padahal sudah ada, karena salah lokasi). Semua 8 `pubspec.yaml` member sudah diperbaiki.
3. **Dockerfile & CI sebelumnya pin `ghcr.io/cirruslabs/flutter:3.24.3`** — versi ini TERLALU LAMA, Dart yang dibundel di bawah 3.6 sehingga **tidak mendukung pub workspaces** yang baru kita setup. Diganti ke `3.50.0` (versi yang benar-benar dipakai & terverifikasi di sesi ini). `.github/workflows/ci.yml` dan `Dockerfile` sudah diupdate, juga drop langkah `dart pub global activate melos` (tidak perlu lagi, Melos ke-fetch otomatis lewat `flutter pub get` sebagai dev_dependency lokal).
4. **Script Melos custom harus pakai `dart run melos exec`**, bukan `melos exec` langsung — karena Melos di sini local dev_dependency (tidak di-global-activate), binary `melos` belum tentu ada di PATH. Semua referensi command di `README.md`, `CONTRIBUTING.md`, `docs/DOCKER.md`, `docs/GIT_WORKFLOW.md`, `.github/PULL_REQUEST_TEMPLATE.md` diupdate ke `dart run melos run <nama>`.
5. **Folder `test/` kosong di 5 modul `feature_*` yang belum ada implementasinya** bikin `melos exec --dir-exists=test -- flutter test` gagal (folder ada tapi tanpa file test, Flutter menganggap ini error, bukan "skip"). Folder-folder itu tidak pernah ter-commit (empty dir, git tidak track), jadi ini cuma masalah di working copy sesi ini — dihapus. Ditambah 1 widget test baru untuk `feature_angka` (`angka_screen_test.dart`) sebagai bukti pola pilot benar-benar teruji.
6. **`flutter/material.dart` ditandai `deprecated_member_use` oleh Flutter 3.50 stable** (demi `package:material_ui` yang baru) — ini **nyata**, bukan artefak pre-release, tapi migrasi ke `material_ui` di luar scope base model. Ditambahkan `analyzer.errors.deprecated_member_use: ignore` di `analysis_options.yaml` tiap package (baru dibuat untuk `core` + 6 `feature_*`, yang `app` sudah ada dari `flutter create` ditambah override yang sama). **Catatan untuk Fase 2+**: migrasi ke `material_ui` perlu direncanakan, jangan dibiarkan selamanya cuma di-ignore.

**Juga dilakukan**: `flutter create . --platforms=web` untuk `packages/app` (platform `android`/`ios` belum, butuh Android SDK/Xcode yang tidak ada di sandbox ini) — menghasilkan `web/`, `test/widget_test.dart` (diganti dengan smoke test asli untuk `HomeMenu`, bukan template counter default).

**Kesimpulan**: base model sekarang bukan cuma "kode sudah ditulis", tapi **terverifikasi benar-benar bisa di-build & lolos semua automated check**. Satu-satunya yang masih perlu manusia dengan device/emulator Android asli: interaksi sentuhan sungguhan (`ParentalGateDialog` tahan 3 detik, tap target di `feature_angka`, dengar SFX setelah Asset 2 upload file asli).

## 2026-11-19 — RESET: semua kode Flutter/Dart dihapus, mau revisi bahasa pemrograman

**Keputusan**: user minta hentikan build APK yang sedang jalan, lalu **hapus semua file kecuali `.md`** dari repo — artinya seluruh `packages/` (core + 6 `feature_*` + app), `pubspec.yaml` root, `Dockerfile`, `docker-compose.yml`, `.github/workflows/ci.yml`, `.github/CODEOWNERS`, `.gitignore`, `.dockerignore`, folder asset `marketing/` (kecuali `marketing/README.md`) — **dihapus dari git**. Yang tetap ada: semua dokumen `docs/`, `obsidian-vault/`, `CLAUDE.md`, `README.md`, `CONTRIBUTING.md`, template GitHub (`.md`).

**Alasan**: user mau ganti bahasa pemrograman (belum diputuskan penggantinya saat entri ini ditulis) — base model Flutter/Dart yang baru diverifikasi jalan (lihat entri di atas) sengaja dibuang semua, bukan disimpan sebagai referensi, supaya repo bersih untuk mulai dari nol dengan stack baru.

**Yang TIDAK ikut terhapus (di luar repo ini, di komputer sesi AI)**: instalasi Flutter SDK (`C:\Users\User\flutter`) dan Android SDK (`C:\Users\User\android-sdk`) yang sempat di-install untuk verifikasi — dibiarkan, tidak relevan lagi kalau bahasa pemrograman ganti, tapi tidak mengganggu karena di luar folder repo.

**Belum diputuskan**: bahasa/stack pengganti. Begitu dipilih, `docs/ARCHITECTURE.md`, `docs/LIBRARIES.md`, `docs/DOCKER.md`, `docs/UI_UX_DESIGN.md` (bagian implementasi), dan `docs/JOBS_BASE_MODEL.md` perlu direvisi menyesuaikan — isinya saat ini masih bicara konsep Flutter/Dart (package, pubspec, widget) yang sudah tidak relevan untuk kode, meski prinsip pembagian modul/tim kemungkinan masih bisa dipakai ulang.

## 2026-11-19 — Stack baru ditentukan: GODOT 4 (GDScript)

**Keputusan**: user memilih **Godot** sebagai pengganti Flutter. Ini juga membalik keputusan 2026-11-19 sebelumnya ("Godot dipertimbangkan, tetap pakai Flutter") — alasan "scaffold Flutter sudah jalan" di keputusan itu sudah tidak relevan karena Flutter sudah dihapus total duluan.

**Implementasi (base model ditulis ulang dari nol)**:
- `project.godot` — config utama, `[autoload]` untuk `ProgressRepository`/`SfxService`/`AudioService`.
- `core/scripts/`: `app_colors.gd` (palet, konstanta `UPPER_CASE` gaya GDScript), `progress_repository.gd` (autoload, pakai `ConfigFile` bawaan — setara `shared_preferences` tapi tanpa plugin), `sfx_service.gd` + `audio_service.gd` (2 `AudioStreamPlayer` terpisah, SFX vs musik/VO), `parental_gate_dialog.gd` (tahan tombol 3 detik, dibangun programatik lewat kode bukan node tree manual di `.tscn`), `big_round_button.gd`.
- `core/scenes/`: `BigRoundButton.tscn`, `StarRewardOverlay.tscn` (confetti via `CPUParticles2D`, bukan particle custom), `ParentalGateDialog.tscn` — semua scene minimal (root node + script), UI sesungguhnya dibangun di `_ready()` lewat kode, bukan di-drag manual di editor (lebih aman untuk ditulis sesi AI tanpa editor, risiko kesalahan `.tscn` tangan jadi minimal).
- `scenes/home.gd` + `Home.tscn`, `scenes/settings.gd` + `Settings.tscn` — menu utama + pengaturan, pola sama dengan `HomeMenu`/`SettingsScreen` versi Flutter tapi pakai `change_scene_to_file` bukan `Navigator.push`.
- `features/feature_angka/angka.gd` + `Angka.tscn` — pilot, logic sama (4 soal, 3 pilihan, reward, simpan progres) ditulis ulang di GDScript. Pakai ikon teks "♥" sebagai placeholder visual (bukan `Icons.favorite` Flutter lagi).
- 5 modul lain (`feature_warna/hewan/musik/mewarnai/puzzle`) — placeholder scene (label + tombol kembali), sama seperti versi Flutter.
- `docs/ARCHITECTURE.md`, `docs/LIBRARIES.md`, `docs/DOCKER.md`, `docs/UI_UX_DESIGN.md`, `docs/TEAM.md`, `docs/ROLES.md`, `docs/JOBS_BASE_MODEL.md`, `docs/PLAN_BASE_MODEL.md`, `docs/TASK_BOARD.md`, `docs/AI_WORKFLOW.md`, `docs/GIT_WORKFLOW.md`, `CONTRIBUTING.md`, `CLAUDE.md`, `README.md`, `.github/CODEOWNERS`, `.github/workflows/ci.yml`, PR/issue template — semua diupdate dari path/istilah Flutter (`packages/`, `pubspec.yaml`, widget) ke Godot (`core/`, `scenes/`, `features/`, scene/script, autoload).

**Belum tercover, perlu library/fitur Godot yang setara dicari ulang nanti**:
- `docs/LIBRARIES.md` versi Flutter sempat merencanakan `soundpool`, `confetti`, `flutter_animate`, `google_fonts`, `flutter_svg`, `mocktail` — ditulis ulang: hampir semua kebutuhan itu **sudah built-in Godot** (lihat `docs/LIBRARIES.md` baru), jadi tidak perlu addon pengganti satu-satu.
- Testing: `mocktail`/`flutter_test` tidak ada penggantinya langsung — kalau Dev Testing (Job 9) perlu automated test, addon [GUT](https://github.com/bitwes/Gut) jadi pilihan pertama, belum dipasang.
- CI/Docker: `.github/workflows/ci.yml` ditulis pakai image `barichello/godot-ci` dan command `godot4 --headless --quit-after 10`, **tapi belum pernah dijalankan/diverifikasi** — beda dari versi Flutter yang sempat benar-benar dicoba jalan (lihat entri "Flutter SDK diinstall & dipakai di sesi ini"). Perlu dicek ulang begitu Godot terpasang.

**Belum diverifikasi sama sekali**: tidak ada instalasi Godot di sesi ini (beda dari Flutter yang sempat diinstall penuh + Android SDK). Semua kode di atas **belum pernah dibuka di Godot Editor**, jadi mungkin ada typo/error GDScript atau `.tscn` yang salah format yang belum ketahuan. Siapa pun yang install Godot 4 duluan: tolong buka project dan laporkan error pertama yang ketemu.

## 2026-11-19 — Godot DIVERIFIKASI jalan: install Godot 4.7.2, semua scene lolos headless

**Yang dilakukan**: download & extract Godot 4.7.2 stable (standard, non-Mono, Windows) dari rilis resmi GitHub `godotengine/godot`. Jalankan `--headless --path . --import` (import project, cek semua `class_name` ter-register tanpa error) lalu jalankan tiap scene satu-satu headless (`--headless --path . <scene> --quit-after 1`): `scenes/Home.tscn`, `scenes/Settings.tscn`, `features/feature_angka/Angka.tscn`, dan 5 scene placeholder (`Warna`, `Hewan`, `Musik`, `Mewarnai`, `Puzzle`). **Semua exit code 0, tanpa error GDScript/parse.**

**Bug nyata yang ketemu & diperbaiki**: 5 `.tscn` placeholder (`feature_warna/hewan/musik/mewarnai/puzzle`) salah path `ext_resource` ke script-nya — tertulis `res://feature_xxx/nama.gd`, seharusnya `res://features/feature_xxx/nama.gd` (kurang folder `features/`). Ini bug dari generate-script bash (heredoc loop) yang dipakai sesi sebelumnya, ketangkap langsung begitu scene dijalankan (`ERROR: Attempt to open script ... File not found`). `feature_angka/Angka.tscn` dan `scenes/Home.tscn`/`Settings.tscn` tidak kena bug ini karena ditulis manual satu-satu, bukan lewat loop.

**CI diperbaiki juga**: `.github/workflows/ci.yml` sebelumnya pakai binary `godot4` yang salah — dicek ke [contoh resmi repo godot-ci](https://github.com/abarichello/godot-ci/blob/master/.github/workflows/godot-ci.yml), binary yang benar di image `barichello/godot-ci` adalah `godot` (tanpa angka). Step CI diupdate jadi loop buka semua 8 scene headless (bukan cuma main scene), supaya kalau ada modul lain yang kena bug serupa (path salah), CI langsung gagal — tidak nunggu ketahuan manual seperti kasus di atas.

**Belum diverifikasi**: export APK/executable sungguhan (butuh `export_presets.cfg` yang belum disiapkan, dan Android export template kalau target Android — lihat Job 1 di `docs/JOBS_BASE_MODEL.md`). Interaksi sentuhan nyata (parental gate tahan 3 detik, tap target) juga belum dicoba — headless run cuma membuktikan tidak ada error saat load/`_ready()`, bukan membuktikan gameplay-nya terasa benar.

## 2026-11-19 — Tim di-ramping dari 15 orang (9 dev + 6 asset) jadi 8 orang (5 dev + 3 asset)

**Keputusan**: user minta ulang struktur tim jadi lebih kecil — awalnya diminta "4 dev + 4 asset", lalu diklarifikasi jadi **5 developer + 3 asset/design creator = 8 orang total**, menggantikan struktur 15 orang sebelumnya.

**Struktur baru**:
- **Bramantyo** — `core/` + `scenes/` digabung jadi 1 orang (role "Dev App" terpisah dihapus).
- **Dev 2** — `feature_angka` (pilot) + `feature_warna` (2 modul, bukan 1).
- **Dev 3** — `feature_hewan` + `feature_musik` (2 modul).
- **Dev 4** — `feature_mewarnai` + `feature_puzzle` (2 modul).
- **Dev Testing** — tetap dipertahankan sebagai role coding terpisah lintas-modul (satu-satunya tambahan dari struktur 7-orang paling awal sebelum ekspansi ke 15).
- **Asset 1-3** — ilustrasi/audio/video, generalist Asset 4-6 (dari ekspansi 15 orang) **dihapus**.

**Alasan**: struktur 15 orang (QA Tester/UI-UX Designer/DevOps/Compliance Officer terpisah, Asset 4-6 generalist, Dev App terpisah dari Bramantyo) dirasa menambah koordinasi tanpa menambah kecepatan sebanding untuk fase base model — balik ke ukuran yang lebih ramping, cukup jauh, mendekati struktur 7-orang paling awal (Dev 2-4 masing-masing 2 modul, Asset 1-3 generalist per jenis media), ditambah 1 pelajaran yang tetap dipertahankan dari eksperimen 15-orang: **Dev Testing sebagai role coding terpisah**.

**Yang diupdate**: `docs/TEAM.md`, `docs/ROLES.md`, `.github/CODEOWNERS`, `docs/JOBS_BASE_MODEL.md` (job direnumbering 1-8, bukan 1-15 lagi), `docs/TASK_BOARD.md`, `docs/PLAN_BASE_MODEL.md` ("Urutan kerja"), serta semua mention "15 orang" di `README.md`, `CLAUDE.md`, `docs/ARCHITECTURE.md`, `docs/AI_WORKFLOW.md`, `docs/GIT_WORKFLOW.md`, `docs/DOCKER.md`, `CONTRIBUTING.md`, `obsidian-vault/Project Overview.md`. Kode (`core/`, `scenes/`, `features/*`) **tidak berubah** — restructure ini murni dokumen pembagian tim, bukan kode.

## 2026-11-19 — `feature_angka` DIMAINKAN SUNGGUHAN (bukan cuma headless) — semua lolos

**Yang dilakukan**: atas permintaan user, buka Godot Editor via terminal (`Godot_v4.7.2-stable_win64.exe --path . -e`, GUI, bukan `--headless`) dan jalankan scene `features/feature_angka/Angka.tscn` berdiri sendiri (`--path . features/feature_angka/Angka.tscn`, tanpa `--headless`) sebagai window game terpisah di desktop Windows. User lalu **benar-benar klik tombol** menjawab 4 soal, semua benar.

**Hasil**: reward bintang + confetti (`StarRewardOverlay`) muncul seperti dirancang. Dicek file save `C:\Users\User\AppData\Roaming\Godot\app_userdata\Bayi GuguGaga\progress.cfg` — **terisi 4 entri `GameResult` nyata** dengan timestamp asli (bukan simulasi/dugaan): `game_id: "feature_angka"`, `stars_earned: 3` tiap entri.

**Ini verifikasi paling kuat sejauh ini** — sebelumnya cuma headless (`exit 0`, tidak crash saat load) yang membuktikan tidak ada error GDScript, tapi tidak membuktikan gameplay-nya BENAR. Sekarang: logic soal, deteksi jawaban benar, `SfxService.play(null)` placeholder tidak crash, `StarRewardOverlay` dengan `CPUParticles2D` render dengan benar, dan `ProgressRepository.record_result()` + `ConfigFile.save()` benar-benar menulis ke disk — semua terbukti jalan.

**Side-effect**: Godot Editor otomatis menulis ulang `project.godot` saat pertama dibuka (tambah section `[animation]`, ubah `config/features` dari `"4.3"` ke `"4.7"` menyesuaikan versi editor 4.7.2) — ini perilaku normal Godot, bukan perubahan manual, dibiarkan apa adanya.

**Masih belum dicoba**: navigasi lewat `Home.tscn` (sesi ini langsung buka scene `Angka.tscn` berdiri sendiri, bukan lewat tombol di Home), `ParentalGateDialog`/Settings secara sentuhan asli, toggle suara (belum ada SFX asli untuk didengar), export APK, dan testing di device Android asli (baru di desktop Windows).

## 2026-11-20 — Generate image AI GAGAL (butuh plan berbayar), diganti ikon vector lewat kode

**Yang dicoba**: user minta dibuatkan assets (app icon + ikon 6 tile Home). Sesi AI ini punya akses tool generate image (`generate_image_batch`, model `gpt_image_2_6`), sudah dicek estimasi biaya (0.25 kredit/gambar) — tapi **submit gagal semua**: `"Requires basic plan or higher"`. Dicoba juga `use_free_gens: true`, ditolak juga (`"free generations can be spent from the ChatGPT (OpenAI) Higgsfield connector only"`). Jadi generate image AI **tidak tersedia** di akun/plan ini sekarang.

**Keputusan user**: daripada tunggu upgrade plan atau Asset 1 (illustrator asli), bikin placeholder yang lebih baik dari teks polos — **digambar langsung lewat kode Godot** (`draw_circle`/`draw_rect`), gratis & langsung jadi.

**Implementasi**: `core/scripts/module_icon.gd` — `class_name ModuleIcon`, `Control` dengan `_draw()` custom per `kind` (angka/warna/hewan/musik/mewarnai/puzzle), semua bentuk dasar (titik, bulatan warna, muka sederhana, not musik, krayon, grid puzzle) — bukan ilustrasi asli, murni placeholder vektor abstrak. `scenes/home.gd` diupdate: tiap tile sekarang punya warna latar sesuai aksen modul (`docs/UI_UX_DESIGN.md`) + `ModuleIcon` di tengah + label nama di bawah (sebelumnya cuma tombol teks polos).

**Diverifikasi**: setelah re-import (`--headless --import`, perlu supaya `class_name ModuleIcon` ter-register), `scenes/Home.tscn` lolos headless (`exit 0`) dan dicoba dibuka visual (non-headless) via terminal — user konfirmasi tile-nya muncul dengan warna & ikon yang benar.

**Catatan untuk tim**: ini TETAP placeholder, bukan pengganti Job 6 (Asset 1 — ilustrasi asli). `obsidian-vault/Specs/style-guide-ilustrasi.md` dan ilustrasi final tetap perlu dibuat manusia (atau AI image gen begitu plan-nya di-upgrade) — `ModuleIcon` cuma supaya Home tidak kosong/polos sampai itu selesai.

## 2026-11-20 — Tambah docs/WORK_BREAKDOWN.md: tiap job dipecah jadi bagian detail

**Keputusan**: user minta job di `docs/JOBS_BASE_MODEL.md` dipecah lebih rinci jadi bagian-bagian kecil dengan langkah konkret (bukan cuma checklist bullet umum). Dibuat dokumen baru `docs/WORK_BREAKDOWN.md` (pelengkap, bukan pengganti `JOBS_BASE_MODEL.md`) — tiap Job 1-8 dipecah jadi "Part X.Y" dengan tujuan, langkah, input/output, dan kriteria selesai eksplisit.

**Isi utama**: Part 1.1-1.6 (Bramantyo — setup Android export template, `export_presets.cfg`, CI export job, verifikasi navigasi Home, verifikasi ParentalGateDialog/Settings sentuhan asli, keputusan Privacy Policy), Part 2.x-4.x (spek 5 modul lain), Part 5.x (Dev Testing — QA checklist, evaluasi GUT, test device asli), Part 6.x-7.x (Asset 1/2 — style guide, ilustrasi, SFX/VO, integrasi ke kode), Part 8.x (Asset 3 — riset, storyboard, listing, rekam demo).

**Alasan**: sebagian besar Job 1-2 sudah selesai & terverifikasi (lihat entri sebelumnya), tapi sisa kerjaannya (export APK, verifikasi interaktif Home/Settings, keputusan Privacy Policy) belum punya langkah konkret di mana pun — `WORK_BREAKDOWN.md` mengisi itu supaya siapa pun (manusia atau sesi AI baru) bisa langsung eksekusi tanpa perlu tanya "caranya gimana".

## 2026-11-20 — Part 1.1-1.3 SELESAI: APK Android debug berhasil di-export sungguhan

**Yang dilakukan** (pakai `docs/PROMPT_BRAMANTYO.md`, eksekusi lewat terminal, tanpa klik GUI sama sekali):

1. **Part 1.1 — Export template**: download `Godot_v4.7.2-stable_export_templates.tpz` (1.28GB) dari rilis resmi `godotengine/godot`. Download pertama (timeout 180s) **terpotong jadi 644MB** — gagal, bukan corrupt file acak, sekadar belum lengkap. Download ulang dengan timeout 540s, curl exit 0, ukuran pas 1.28GB. Extract & pindahkan ke `%APPDATA%\Godot\export_templates\4.7.2.stable\`.

2. **Part 1.2 — `export_presets.cfg`**: ditulis manual, formatnya diambil dari contoh resmi `abarichello/godot-ci/test-project/export_presets.cfg` (bagian preset Android) supaya tidak menebak-nebak field yang Godot 4 harapkan. `package/unique_name="com.gugugaga.bayigugugaga"`.
   - **Percobaan export pertama GAGAL**: `"ETC2/ASTC texture compression is required for Android export"`. Fix: tambah `textures/vram_compression/import_etc2_astc=true` di `[rendering]` `project.godot`.
   - **Percobaan kedua BERHASIL**: `godot --headless --export-debug "Android" build/android/app-debug.apk` — APK ter-sign pakai debug keystore (Godot otomatis temukan Android SDK di `%LOCALAPPDATA%\Android\Sdk`, bukan yang di-install manual sebelumnya di `C:\Users\User\android-sdk` — ada 2 instalasi SDK di komputer ini, Godot pakai yang terdaftar di Editor Settings). File `app-debug.apk` ~27MB.
   - `export_presets.cfg` **sengaja dikeluarkan dari `.gitignore`** (sebelumnya di-ignore dari setup awal) — aman di-commit karena cuma pakai debug keystore, tidak ada secret. `build/` (folder output APK) ditambahkan ke `.gitignore` sebagai gantinya.

3. **Part 1.3 — Job export di CI**: `.github/workflows/ci.yml` ditambah job `export-debug-apk`, image di-pin `barichello/godot-ci:4.7.2` (dicek tag-nya ada via Docker Hub API, sama dengan versi lokal). **Belum diverifikasi jalan sungguhan di GitHub Actions** — baru ditulis ikut pola resmi + terverifikasi lokal di Windows, CI jalan di Linux container, beda environment.

**Kesimpulan**: base model sekarang **punya file APK Android asli**, bukan cuma kode yang lolos headless. Ini maju signifikan dari status sebelumnya. **Belum**: install APK ke device/emulator Android asli dan coba jalan (baru sampai tahap file APK terbentuk & ter-sign), dan verifikasi CI export job di GitHub Actions sungguhan.

## 2026-11-20 — `ParentalGateDialog` diganti total: dari "tahan tombol 3 detik" jadi soal tambah + keypad angka

**Konteks**: user mencoba Part 1.4-1.5 secara interaktif (navigasi Home + gate) — navigasi Home↔game↔Home **berhasil benar**. Untuk parental gate, user minta mekanismenya diganti jadi "seperti pertanyaan" (soal angka, input jawaban) — ditanya detailnya, user pilih: **soal tambah sederhana** ("4 + 5 = ?") dengan **keypad angka di layar** untuk input jawaban, **mengganti sepenuhnya** mekanisme tahan-tombol 3 detik (bukan tambahan).

**Implementasi**: `core/scripts/parental_gate_dialog.gd` ditulis ulang total — hapus `ProgressBar`/hold-timer, ganti jadi: 2 angka acak (2-9) ditampilkan sebagai soal, keypad 0-9 + tombol ⌫ (hapus) + ✓ (konfirmasi) dibangun lewat `GridContainer`, label jawaban yang terupdate tiap digit ditekan. Jawaban salah → **soal baru digenerate** (bukan cuma "coba lagi" soal yang sama) supaya tidak bisa ditembus tebak-tebakan brute force oleh anak. `signal passed`/`cancelled` tetap sama, jadi `scenes/home.gd` tidak perlu diubah sama sekali — bukti manfaat desain signal-based yang sudah dipakai dari awal.

**Diverifikasi**: headless re-import + run `Home.tscn` lolos (`exit 0`), dan dibuka visual via terminal untuk user coba sentuhan asli — **menunggu konfirmasi hasil tesnya** (akan dicatat di entri berikutnya kalau ada temuan).

**Yang diupdate**: `docs/JOBS_BASE_MODEL.md`, `docs/PLAN_BASE_MODEL.md`, `docs/WORK_BREAKDOWN.md` — semua mention "tahan tombol 3 detik" diganti jadi "soal tambah + keypad angka".

## 2026-11-20 — Home di-redesign total: tombol "▶ Play" tengah + mode acak infinite + `GameFlow`

**Konteks**: user konfirmasi "sudah bagus" untuk perubahan `ParentalGateDialog` (entri sebelumnya), lalu minta Home diganti: dari grid 6 tile langsung tampil, jadi 1 tombol "▶ Play" besar di tengah. Ditanya detail perilaku Play lewat AskUserQuestion, user pilih **"Minigame acak infinite"** — selesai 1 sesi, lanjut otomatis ke mini-game acak lain (bukan balik ke Home). User lalu minta seluruh plan terkait (termasuk polish lain) dikerjakan sekaligus: **"kerjakan 1 persatu, secara detail dan menyeluruh"**.

**Implementasi** (detail lengkap di `docs/WORK_BREAKDOWN.md` Part 1.7):
- Autoload baru `GameFlow` (`core/scripts/game_flow.gd`) — satu sumber kebenaran katalog game (field `implemented` per modul, cuma `feature_angka` yang `true`), navigasi (`goto_scene` dengan fade hitam 0.15s in/out + debounce 600ms anti-klik-ganda), dan mode infinite (`start_random_game`/`start_specific_game`/`finish_game_session`/`go_home`).
- `scenes/home.gd` ditulis ulang: "▶ Play" tengah (masuk mode acak infinite), "Pilih Game" sekunder (grid manual, tersembunyi default, 1 sesi lalu balik Home), dekorasi background sederhana (lingkaran transparan kode, bukan ilustrasi asli).
- `scenes/splash.gd` + `Splash.tscn` baru — jadi `run/main_scene`, splash ~1.2s sebelum Home.
- Tombol darurat 🏠 (selalu terlihat) ditambah di `feature_angka` — **wajib ditiru** di 5 modul lain begitu dikerjakan, karena mode infinite tidak otomatis balik Home.
- Semua `get_tree().change_scene_to_file(...)` manual (6 `feature_*.gd` + `settings.gd` + reward callback) diganti lewat `GameFlow`.

**Bug ditemukan & diperbaiki**: `GameFlow._ready()` awalnya add_child synchronous ke `get_tree().root` untuk fade layer → error "Parent node is busy setting up children" di SEMUA scene saat headless-verify (tree root masih sibuk instansiasi main scene bersamaan waktu autoload `_ready()` jalan). Fix: pakai `add_child.call_deferred(...)`. Pola ini dicatat sebagai komentar di kode itu sendiri supaya tidak terulang kalau ada autoload lain yang perlu nambah node ke root.

**Diverifikasi**: re-import (`godot --headless --import`) supaya autoload baru terdaftar, lalu semua scene di-run headless (`--quit-after 1`) satu-satu — semua lolos `exit 0` setelah fix bug di atas. App juga dijalankan non-headless (window sungguhan) untuk user coba interaktif, dengan checklist 4 poin (Play → feature_angka, tombol 🏠 darurat, lanjut otomatis setelah reward karena infinite, toggle "Pilih Game"). **Hasil test interaktif ini belum dikonfirmasi user saat entri ini ditulis** — commit/push tetap dilakukan sekarang karena seluruh perubahan sudah headless-verified dan merupakan unit kerja yang lengkap; kalau user melaporkan bug dari test, akan jadi entri/perbaikan baru.

**Diupdate juga**: `docs/ARCHITECTURE.md` (GameFlow ditambah ke daftar autoload), `docs/UI_UX_DESIGN.md` (diagram information architecture ditulis ulang, bullet transisi scene ditambah), `docs/PLAN_BASE_MODEL.md` (scope App shell diupdate), `docs/WORK_BREAKDOWN.md` (Part 1.7 baru, Part 1.4 ditandai superseded), `docs/TASK_BOARD.md` (baris baru, status Done).

## 2026-11-20 — Privacy Policy & Play Families Policy: Bramantyo pegang

**Keputusan**: `docs/TEAM.md` baris "belum ada pemegang jelas" diisi — **Bramantyo** pegang Privacy Policy & Google Play Families Policy, rangkap dengan infra/release manager yang sudah dia pegang (export APK, CI, koordinasi listing dengan Asset 3). Ditanya ke user lewat AskUserQuestion (opsi: Bramantyo / Asset 3 / orang baru), user pilih Bramantyo.

**Catatan**: ini baru keputusan **siapa pegang**, bukan dokumen Privacy Policy/Play Families Policy itu sendiri — draftnya masih task terpisah (`docs/WORK_BREAKDOWN.md` Part 1.6), wajib ada sebelum submit Play Store.

## 2026-11-20 — Framing akhir sesi: "keberhasilan + pindah game", bukan "menang/kalah"

**Keputusan**: user tegaskan 1 aturan tambahan untuk prinsip #4 (`docs/UI_UX_DESIGN.md`, "tidak ada game over yang menghukum") — akhir 1 sesi mini-game **tidak boleh** dibahasakan sebagai menang/kalah di mana pun (teks UI, komentar kode, nanti SFX/VO). Yang benar: tampilkan **keberhasilan** (bintang + confetti di `StarRewardOverlay`) lalu **perpindahan ke permainan lain** (tombol "Lanjut" → `GameFlow.finish_game_session()`), konsisten dengan mode "Play acak infinite" yang sudah ada (lihat entri 2026-11-20 sebelumnya tentang redesign Home).

**Implementasi**: komentar di `core/scripts/star_reward_overlay.gd` yang sebelumnya bilang `"rasa menang"` diganti jadi "rasa keberhasilan" + catatan eksplisit bukan framing menang/kalah. Tidak ada teks UI yang perlu diubah (overlay sudah netral: bintang + tombol "Lanjut", tidak ada kata "menang"/"kalah" di mana pun sebelumnya) — jadi ini lebih ke **menegaskan aturan untuk modul-modul lain** yang belum dikerjakan (Warna/Hewan/Musik/Mewarnai/Puzzle), supaya developernya nanti tidak menulis "Kamu Menang!"/"Kamu Kalah" waktu bikin reward/fail state sendiri.

## 2026-11-20 — Sistem responsive canvas/UI: `[display]` stretch belum pernah dikonfigurasi

**Konteks**: user coba main prototype di device nyata, lapor "UI kececeran" (layout berantakan) + "banyak tombol tidak bisa diklik" antara HP dan tablet. Dicek `project.godot` — ternyata **tidak ada section `[display]` sama sekali** sejak awal base model, jadi Godot pakai default: `window/stretch/mode="disabled"` (viewport mentah 1:1 ke resolusi device, tidak ada scaling konsisten) dan orientasi tidak dikunci (`sensor`, bisa rotasi ke landscape) — padahal semua scene di app ini didesain vertikal (`VBoxContainer` full-anchor). Kombinasi "tidak ada base resolusi" + "orientasi bisa landscape" itulah sumber UI berantakan & tombol yang posisinya tidak konsisten antar device (bukan bug per-scene, tapi hilang 1 config project-level yang sejak awal belum pernah disentuh).

**Keputusan/fix**: tambah `[display]` di `project.godot`:
- `window/size/viewport_width=720`, `window/size/viewport_height=1280` — resolusi desain acuan (portrait HP umum). Semua angka piksel di kode (`custom_minimum_size`, dll) dihitung relatif ke ini.
- `window/stretch/mode="canvas_items"` + `window/stretch/aspect="expand"` — scale seluruh UI 2D secara uniform ke resolusi device asli (HP kecil maupun tablet besar), termasuk pemetaan koordinat sentuh/klik ikut ter-scale otomatis (ini kemungkinan jadi akar "tombol tidak bisa diklik": tanpa stretch mode, Godot tidak menjamin pemetaan 1:1 yang konsisten kalau device aspect ratio beda jauh dari asumsi default 1152x648).
- `window/handheld/orientation="portrait"` — kunci portrait, konsisten dengan prinsip #8 `docs/UI_UX_DESIGN.md` yang dari awal sudah mensyaratkan ini tapi belum pernah diimplementasikan.

**Diverifikasi**: `godot --headless --path . --import` lalu semua 9 scene (`Splash`, `Home`, `Settings`, 6 `feature_*`) di-run headless `--quit-after 1` — semua lolos `exit 0`, tidak ada error baru.

**Belum**: belum dites sentuhan asli di device/emulator Android sungguhan (baru headless) — perlu re-export APK (`docs/WORK_BREAKDOWN.md` Part 1.1-1.3) dan install ulang untuk konfirmasi fix ini benar-benar menyelesaikan laporan user. `ParentalGateDialog` (card ter-center, tumbuh sesuai konten) belum dikasih `ScrollContainer` fallback untuk device super pendek — kalau masih ada laporan keypad kepotong setelah fix ini, itu langkah berikutnya.

## 2026-11-20 — Bug ditemukan & diperbaiki: UI `ParentalGateDialog` ("Mode Orang Tua") kolaps

**Laporan user**: "mode orang tua uinya ancur" — soal tambah + keypad numpuk/berantakan saat dibuka.

**Akar masalah**: `core/scripts/parental_gate_dialog.gd` nge-center kartu (`PanelContainer`) pakai anchor 1 titik (`anchor_left=anchor_top=anchor_right=anchor_bottom=0.5`) tanpa `offset` apa pun. Di Godot, Control baru defaultnya offset `(0,0,0,0)` — jadi rect-nya benar-benar kolaps ke size `(0,0)` di titik tengah, bukan auto-membesar sesuai isi. Semua anak (judul, soal, keypad 3x4, tombol Batal) numpuk di satu titik ber-size nol → tampil "ancur". Ini **pre-existing** dari waktu `ParentalGateDialog` ditulis ulang (ganti dari tahan-tombol ke soal tambah), baru ketahuan sekarang karena test interaktif sebelumnya cuma cover Play/Home/infinite mode, bukan buka Settings.

**Fix**: ganti jadi `CenterContainer` full-rect (`anchor_right/bottom=1.0`) membungkus `PanelContainer` — `CenterContainer` otomatis center-kan child sesuai `minimum_size` aslinya, tanpa perlu hitung offset manual. Pola ini (anchor-titik tanpa offset untuk "center" sebuah Container) dicatat sebagai jebakan umum Godot — kalau nanti ada dialog serupa di modul lain, pakai `CenterContainer`, jangan tiru pola lama.

**Diverifikasi**: headless re-run `scenes/Settings.tscn` & `scenes/Home.tscn` — tidak ada error baru. Belum dites visual sentuhan asli — perlu konfirmasi user begitu dicoba lagi.

## 2026-11-20 — Job 7 (Audio/VO): nama asli "Farel" diketahui, sinkron ke semua dokumen

**Konteks**: Farel (anggota tim, commit langsung `f58adf1`) update `docs/JOBS_BASE_MODEL.md` ganti label "Job 7 (Asset 2)" jadi "Job 7 (Farel)" — sesuai aturan `CLAUDE.md` LANGKAH 0 kalau nama asli sudah diketahui, pakai nama asli bukan placeholder generik "Asset 2" terus-terusan.

**Yang disinkronkan** (sesi ini, melanjutkan 1 baris yang Farel ubah): `docs/TEAM.md` (baris #7), `docs/TASK_BOARD.md` (PIC "SFX dasar" + "VO angka 1-5"), `docs/WORK_BREAKDOWN.md` (heading Job 7 + Part 7.3), `docs/PLAN_BASE_MODEL.md` (2 mention). `docs/MASTER_PROMPT.md` **sengaja tidak diubah** — itu template role untuk orang baru pilih saat mulai sesi ("Asset 2 - Audio/VO" di sana adalah nama ROLE, bukan nama orang). Entri Decisions Log lama yang sudah menyebut "Asset 2" **tidak diedit** (append-only, sesuai aturan `CLAUDE.md`).

## 2026-11-20 — Draft Privacy Policy & Play Families Policy ditulis

**Keputusan user**: lanjutkan kerja Bramantyo (Part 1.6) ke langkah berikutnya — tulis draft dokumennya, bukan cuma keputusan siapa yang pegang.

**Isi draft** (`docs/PRIVACY_POLICY.md`): rangkuman jujur apa adanya sesuai kode yang sudah ada — app 100% offline, tidak ada SDK iklan/analytics/login pihak ketiga (dicek silang ke `docs/LIBRARIES.md`, tidak ada yang mengirim data keluar device), tidak ada permission Android khusus (`export_presets.cfg` `permissions/custom_permissions` kosong), progres cuma lokal lewat `ProgressRepository`/`ConfigFile`. Bagian kepatuhan Google Play Families Policy menautkan ke mekanisme yang sudah ada di kode: `ParentalGateDialog` (gate sebelum ke Settings) dan prinsip-prinsip `docs/UI_UX_DESIGN.md` (tidak ada iklan/IAP, tidak ada game-over menghukum, tidak ada media sosial/chat).

**Belum**: dokumen ini **belum dipublikasikan ke URL publik** (field `[ISI: ...]` kontak juga belum diisi) — Google Play Console mensyaratkan link publik yang bisa diakses browser, bukan file di repo GitHub privat. Ditambahkan baris baru di `docs/TASK_BOARD.md` untuk langkah publish ini, PIC tetap Bramantyo.

## 2026-11-20 — `StarRewardOverlay`: hapus jumlah bintang + tombol "Lanjut", auto-transisi

**Laporan user**: "jangan berikan lanjut dan dapet bintang berapa, jangan diberikan, tidak ada sistem kalah atau menang" — menegaskan ulang aturan "tidak ada menang/kalah" (entri sebelumnya) ternyata belum tuntas diterapkan: `StarRewardOverlay` masih menampilkan `★★☆` (jumlah bintang) dan tombol teks "Lanjut" yang harus ditekan manual. Walau tidak literal menulis kata "menang"/"kalah", **menampilkan skor/jumlah tetap terasa seperti grading** ke anak — bentuk halus dari sistem menang-kalah yang sudah dilarang.

**Fix**: `core/scripts/star_reward_overlay.gd` ditulis ulang — hapus baris bintang dan tombol "Lanjut" sepenuhnya. Sekarang cuma: confetti + 1 ikon ✓ (animasi scale-in), lalu **otomatis** emit signal `continued` setelah ~1.8 detik tanpa interaksi apa pun dari anak. Parameter `stars_earned` tetap ada di kode (dipakai `ProgressRepository.record_result(...)` buat data internal, calon dashboard progres orang tua nanti) tapi **tidak pernah ditampilkan ke anak**.

**Bug lain ketemu sambil di sini**: `PanelContainer` di overlay lama pakai pola anchor 1-titik tanpa offset (sama seperti bug `ParentalGateDialog` sebelumnya) — sudah tidak relevan karena card-nya dihapus total, tapi kalau butuh container center lagi nanti, pakai `CenterContainer` seperti yang sekarang dipakai buat ikon ✓.

**Diverifikasi**: headless re-import + run `features/feature_angka/Angka.tscn` — lolos tanpa error. Belum dites sentuhan asli (auto-timer 1.8s belum dicoba rasanya kecepatan/kelambatannya di device nyata — bisa disesuaikan kalau user merasa kurang pas).

**Diupdate juga**: `docs/UI_UX_DESIGN.md` prinsip #4, `docs/PLAN_BASE_MODEL.md`, `docs/WORK_BREAKDOWN.md` (QA checklist), `obsidian-vault/Specs/feature_angka.md` — semua mention "bintang"/"tombol Lanjut" di spek disesuaikan.

## 2026-11-20 — Bug ditemukan & diperbaiki: window Windows "selalu landscape/miring" saat dev-test

**Laporan user**: window app saat dites di Windows selalu landscape/miring, bukan portrait, meski `window/handheld/orientation="portrait"` sudah diset.

**Akar masalah**: `window/handheld/orientation` **cuma berlaku untuk Android/handheld**, tidak ngaruh ke bentuk jendela desktop. Bentuk jendela desktop ikut `window/size/viewport_width`/`viewport_height` (720x1280, portrait) **kalau cukup muat** — tapi dicek pakai Win32 `GetWindowRect` API lewat PowerShell, layar laptop testing ini cuma **1366x768** (working area ~728px tinggi). Windows otomatis klem window 1280px tinggi supaya muat ke layar, tapi klem itu **tidak proporsional** (lebar & tinggi diklem independen) → window jadi ~736x788 (nyaris persegi), bukan portrait lagi — makanya terasa "miring"/landscape dibanding bentuk HP yang diharapkan.

**Fix**: tambah `window/size/window_width_override=405` + `window/size/window_height_override=720` di `[display]` `project.godot` — field ini **cuma ngaruh ke ukuran jendela desktop** (dev-test di Windows/Mac/Linux), **tidak ngaruh ke export Android** (device asli selalu pakai resolusi device sendiri lewat `window/stretch/mode="canvas_items"` yang sudah ada). 405x720 tetap rasio 9:16 (sama proporsi dengan base desain 720x1280), kecil cukup buat muat di layar manapun tanpa diklem Windows.

**Diverifikasi**: cek ulang `GetWindowRect` setelah fix — window sekarang ~421x759 (portrait proporsional, bukan dipaksa persegi). Headless re-import + re-run `Splash`/`Home`/`Settings`/`Angka` — semua lolos tanpa error.

## 2026-11-20 — Orientasi direvisi: LANDSCAPE, bukan portrait

**Klarifikasi user**: setelah bug window "selalu landscape/miring" di entri sebelumnya (yang ternyata cuma salah ukuran jendela desktop, bukan beneran landscape), user tegaskan maksudnya justru **mau landscape**, bukan portrait — supaya layar lebih lebar dan lebih pas menyesuaikan HP (rotasi) maupun tablet.

**Fix**: `project.godot` `[display]` dibalik — base resolusi desain jadi `1280x720` (16:9 landscape, sebelumnya `720x1280` portrait), `window/handheld/orientation="landscape"` (sebelumnya `"portrait"`), `window_width/height_override` jadi `960x540` (sebelumnya `405x720`) — tetap rasio 16:9, muat nyaman di layar testing 1366x768. `window/stretch/mode="canvas_items"` + `aspect="expand"` tidak berubah (itu yang bikin scaling lintas device tetap konsisten, lihat entri sebelumnya).

**Diverifikasi**: cek ulang `GetWindowRect` — window sekarang ~976x579 (landscape proporsional, tidak diklem Windows). Headless re-import + re-run semua 9 scene (`Splash`, `Home`, `Settings`, 6 `feature_*`) — lolos tanpa error.

**Belum**: belum dites sentuhan asli di device/emulator Android — perlu re-export APK untuk konfirmasi orientasi landscape benar-benar terkunci di device nyata (bukan cuma window desktop). Layout yang ada (semua `VBoxContainer` center full-anchor) belum ditinjau ulang khusus buat proporsi landscape yang lebih lebar & lebih pendek — kalau ada elemen yang terasa terlalu "melar" horizontal atau sempit vertikal pas dites, itu perlu penyesuaian per-scene berikutnya.

## 2026-11-21 — Plan baru: fitur tumbuh-kembang, "Bareng Orang Tua" vs "Belajar Mandiri"

**Permintaan user**: pelajari teori tumbuh-kembang anak, lalu buat fitur di mana orang tua bisa mengajari atau anak bisa belajar sendiri — plan mendalam, bukan langsung eksekusi.

**Dikerjakan**: riset singkat (WebSearch) 4 teori utama — milestone CDC per usia, Piaget (tahap praoperasional), Erikson (otonomi/inisiatif), Vygotsky (ZPD/scaffolding), Montessori (sensitive periods + auto-edukasi) — lalu ditulis jadi `docs/PLAN_TUMBUH_KEMBANG.md`. Temuan penting: keputusan "tidak ada menang/kalah" & "hapus bintang/skor" yang sudah diambil sebelumnya (entri 2026-11-20) **ternyata selaras dengan teori** (Erikson: usia 1-5 masih bangun rasa percaya diri/otonomi, belum siap konsep menang-kalah yang baru matang kognitifnya ~5 tahun per CDC) — bukan cuma preferensi gaya, ada dasarnya.

**Isi plan**: 2 mode dalam 1 app (bukan 2 app terpisah) — "Bareng Orang Tua" (kartu panduan singkat per modul di Settings, isi scaffolding ala Vygotsky: kalimat contoh buat diucapkan orang tua) dan "Belajar Mandiri" (audit bahwa gameplay yang sudah ada bisa dimainkan tanpa baca teks, ala prinsip self-correcting Montessori). Fasing: A (tulis konten dulu, non-coder-editable) → B (1 scene baru `ParentGuide.tscn`, taruh di belakang Settings/`ParentalGateDialog` yang sudah ada, **tidak sentuh `GameFlow`/gameplay sama sekali**) → C (audit mandiri per modul) → D (review konten oleh manusia yang paham anak usia dini, bukan dianggap final dari 1 sesi riset AI).

**Caveat penting dicatat di dokumen**: ini bukan nasihat medis/klinis, sumber riset level "tips umum" (SimplyPsychology/NAEYC/Montessori Academy/CDC) bukan jurnal akademik, dan dilarang di-overclaim di marketing ("berbasis riset" oke, "disetujui ahli" tidak — kecuali memang direview manusia kompeten).

**Status**: DRAFT, belum ada baris baru di `docs/TASK_BOARD.md` (sengaja menunggu konfirmasi user dulu sebelum jadi task nyata buat tim) — berbeda dari pola dokumen plan sebelumnya yang langsung dieksekusi.

## 2026-11-21 — Plan tumbuh-kembang disetujui, masuk Task Board

**Keputusan user**: lanjutkan `docs/PLAN_TUMBUH_KEMBANG.md` jadi task nyata. Ditambahkan 5 baris baru di `docs/TASK_BOARD.md` — Fase A (konten kartu, Bramantyo), Fase B (scene `ParentGuide`, Bramantyo), Fase C (audit mandiri per modul, Dev 2-4 + Dev Testing), Fase D (review konten oleh manusia yang paham anak usia dini — PIC belum ditentukan, **wajib** sebelum publish karena bukan nasihat medis), + ilustrasi kartu (opsional, Asset 1). Status di `PLAN_TUMBUH_KEMBANG.md` diubah dari DRAFT jadi DISETUJUI.

## 2026-11-21 — Spek `feature_hewan`: 2 mekanik (Mandiri + Bareng Orang Tua), 1 titik masuk yang menentukan

**Konteks**: user usul ide "tebak hewan dari suara, orang tua bisa buka jawaban dengan klik" (mencontoh pola flashcard umum). Dikoreksi dulu sebelum ditulis spek (lihat diskusi di chat): (1) ini bukan modul ke-11, tapi isi `feature_hewan` yang memang sudah ada slotnya tapi belum pernah ditulis logic-nya; (2) awalnya diusulkan 1 mekanik saja (self-correcting) demi hemat scope, tapi user minta tetap 2 mekanik.

**Keputusan arsitektur buat jalankan 2 mekanik tanpa nambah layar baru ke anak**: fork ditentukan dari **jalur masuk**, bukan dari pertanyaan baru di Home — Home → Play/Pilih Game tetap mekanik Mandiri (self-correcting, pola sama `feature_angka`) seperti modul lain; Settings → "Panduan Orang Tua" → tombol "Mulai main bareng" (baru, bagian dari Fase B `docs/PLAN_TUMBUH_KEMBANG.md`) masuk ke mekanik Bareng Orang Tua (reveal manual, tanpa ✓/✗, orang tua pegang pace). Prinsip #3 UI_UX_DESIGN.md ("satu aksi utama per layar") tetap utuh — anak tidak pernah lihat pilihan mode.

**Konsekuensi teknis**: butuh 1 state baru di `GameFlow` (`guided_mode`, pola sama `infinite_mode`) dan fungsi baru `start_guided_game(...)` — perubahan `core/` pertama yang didorong kebutuhan 1 modul `feature_*` spesifik, bukan dari Bramantyo sendiri. `features/feature_hewan/hewan.gd` baca flag itu, 1 script 2 cabang render, data hewan (6 ekor awal: kucing/anjing/sapi/ayam/kambing/bebek) di 1 file data supaya mudah ditambah tanpa ubah logic.

**Spek lengkap**: `obsidian-vault/Specs/feature_hewan.md`. **Sengaja tidak dijadikan pola default** untuk 5 modul lain — ini keputusan khusus `feature_hewan`, bukan standar baru untuk semua modul.

## 2026-11-21 — `feature_hewan` diimplementasikan: 2 mekanik jalan, placeholder aset

**Dikerjakan**: `features/feature_hewan/hewan.gd` ditulis penuh sesuai `obsidian-vault/Specs/feature_hewan.md` — data 6 hewan di `features/feature_hewan/data/hewan_data.json` (bukan hardcode array di `.gd`, supaya Asset/non-coder bisa edit nanti), mekanik Mandiri (dengar suara → pilih 1 dari 3, pola sama `feature_angka`, reuse `StarRewardOverlay`+`ProgressRepository`+`GameFlow.finish_game_session()`), dan mekanik Bareng Orang Tua (gambar disamarkan "？" → tombol "🔊 Dengar Suaranya" + "🔍 Lihat Jawaban" [tanpa tanda benar/salah] + "Hewan Lain →", hint kalimat scaffolding cuma muncul di hewan pertama). Fork 2 mekanik dibaca dari `GameFlow.guided_mode` (state baru, pola sama `infinite_mode`) + `start_guided_game(...)` (belum ada pemanggilnya sampai `ParentGuide.tscn` dibangun di Fase B). `GameFlow.GAMES` baris Hewan diubah `implemented: false → true`, jadi sekarang ikut masuk pool "Play acak".

**Placeholder yang masih perlu diganti** (bukan bug, sengaja — base model harus bisa ditest tanpa aset final): `placeholder_emoji` (🐱🐶🐮🐔🐐🦆) di `hewan_data.json` ganti ilustrasi asli dari Asset 1; `sfx` kosong + semua `SfxService.play(null)` ganti suara asli dari Farel.

**Diverifikasi**: headless re-import + run `Hewan.tscn` 2 kali — sekali dengan `GameFlow.guided_mode` default (`false`, mekanik Mandiri), sekali dipaksa `true` sementara (lalu dikembalikan ke `false`) buat mastiin cabang Bareng Orang Tua juga bebas error. Re-run semua 9 scene lain — semua lolos tanpa error baru. App juga dijalankan non-headless buat preview visual user.

**Belum**: tombol "Mulai main bareng" di `ParentGuide` (scene-nya belum ada, Fase B) — jadi mekanik Bareng Orang Tua untuk sekarang **tidak bisa diakses dari UI manapun**, cuma lewat flag manual kayak di atas. Tidak masalah untuk base model (gameplay-nya sudah siap, tinggal nunggu pintu masuknya), tapi perlu dicatat supaya tidak dikira "sudah selesai sepenuhnya".

## 2026-11-21 — `ParentGuide.tscn` dibangun: Fase A+B fitur tumbuh-kembang selesai

**Dikerjakan**: `core/data/parent_guide.json` (Fase A — isi 6 kartu panduan orang tua, satu per modul, format sesuai `docs/PLAN_TUMBUH_KEMBANG.md` bagian 2.1: "lagi belajar apa", kalimat scaffolding, ide lanjutan di luar app) + `scenes/ParentGuide.tscn`/`parent_guide.gd` (Fase B — daftar kartu, tap buka detail, tombol "Mulai main bareng" cuma muncul kalau kartu punya `guided_scene` terisi — sekarang cuma `feature_hewan`). Akses: Settings → "Panduan Orang Tua" (lewat `GameFlow.goto_scene`, sudah di belakang `ParentalGateDialog`).

**Konten**: 1 kalimat generik di atas daftar soal "kenapa tidak ada nilai/menang-kalah" (muncul sekali, bukan diulang per kartu, sesuai desain di plan). Disclaimer "bukan nasihat medis" ditaruh di bawah daftar, bukan diam-diam dihilangkan.

**Layout**: `CenterContainer` + `ScrollContainer` (ukuran minimum 560x520) + `PanelContainer` — pola yang sama dipakai buat hindari bug kolaps `ParentalGateDialog` (anchor titik tanpa offset) sekaligus kasih fallback scroll kalau konten (6 tombol + teks) lebih tinggi dari layar. Konten dirender ulang (`_render_list()`/`_render_detail()`) tiap ganti tampilan, pola sama `angka.gd`.

**Diverifikasi**: headless re-import + run `ParentGuide.tscn` + 9 scene lain — semua lolos tanpa error. App dijalankan non-headless buat preview user.

**Belum**: Fase C (audit mandiri per modul) & Fase D (review konten oleh manusia yang paham anak usia dini) masih Open di `docs/TASK_BOARD.md` — konten 6 kartu ini draft pertama, bukan final.

## 2026-11-21 — Spek 4 modul tersisa ditulis: `feature_warna`, `feature_musik`, `feature_mewarnai`, `feature_puzzle`

**Dikerjakan**: lengkapi `obsidian-vault/Specs/` buat 4 modul yang masih kosong, dasarnya dari `docs/UI_UX_DESIGN.md` tabel "Pola interaksi per tipe mini-game" + prinsip yang sudah berlaku. Keputusan penting per modul:

- **`feature_warna`**: 1 mekanik (tap, cocokkan warna acuan ke benda — pola sama `feature_angka`), reuse `AppColors` yang sudah ada, 6 warna+benda placeholder (emoji). Dicatat eksplisit: larangan "merah murni" di `docs/UI_UX_DESIGN.md` itu soal warna feedback-salah, **bukan** larangan mengajarkan konsep warna merah itu sendiri.
- **`feature_musik`**: **sengaja tanpa struktur soal benar/salah** — tap bebas 4-6 tombol nada, selesai setelah 8 ketukan (bukan kuis). Alasan: "tidak perlu presisi musikal" di UI_UX_DESIGN.md secara alami berarti tidak ada target benar/salah untuk musik usia 1-5 tahun.
- **`feature_mewarnai`**: juga tanpa benar/salah — isi 2-4 area besar dengan warna pilihan sendiri (bukan freehand drawing piksel, itu di luar scope base model, dicatat jelas sebagai batasan prototipe bukan bug). Reuse palet warna dari `feature_warna`.
- **`feature_puzzle`**: drag 3-4 keping (bukan langsung 6) ke outline, snap longgar, diam (tanpa suara negatif) kalau belum pas. Dicatat sebagai modul paling pas buat scaffolding orang tua (`core/data/parent_guide.json` sudah ada kartunya), tapi **tetap 1 mekanik gameplay** — tidak ikut pola 2-mode `feature_hewan`.

**Status**: 4 spek ini DITULIS, **implementasi kode belum dikerjakan** — ditambahkan sebagai baris Open terpisah per modul di `docs/TASK_BOARD.md` (PIC sesuai `docs/TEAM.md`: Dev 2 untuk warna, Dev 3 untuk musik, Dev 4 untuk mewarnai+puzzle).

## 2026-11-21 — Fase 2 dilanjutkan: 4 modul tersisa diimplementasikan, semua 6 modul kini ada kode

**Dikerjakan**: implementasi penuh `feature_warna`, `feature_musik`, `feature_mewarnai`, `feature_puzzle` sesuai spek masing-masing (ditulis sesi sebelumnya hari ini). Semua `GameFlow.GAMES` baris sekarang `implemented: true` — ke-6 modul masuk pool "Play acak".

- **`feature_warna`**: pola sama `feature_angka` (dengar/lihat acuan → pilih 1 dari 3), 6 warna reuse `AppColors` + emoji placeholder, hex "Merah" sengaja dibuat hangat (`#E57373`) bukan merah murni.
- **`feature_musik`**: tap bebas 6 tombol nada, **tanpa struktur soal sama sekali** — selesai otomatis di ketukan ke-8 (bukan kuis, sesuai spek).
- **`feature_mewarnai`**: isi 4 area gambar "Kelinci" (placeholder kotak rounded, bukan ilustrasi asli) pakai palet dari `AppColors` — **sengaja tidak baca data dari `feature_warna`** supaya tidak melanggar aturan "feature_* tidak boleh saling depend" di `docs/ARCHITECTURE.md`, cukup sumber warna yang sama (`AppColors`) dipakai dua-duanya secara independen.
- **`feature_puzzle`**: drag & drop asli pakai `Control._get_drag_data()`/`_can_drop_data()`/`_drop_data()` bawaan Godot (2 script baru: `puzzle_piece.gd`, `puzzle_slot.gd`) — 4 keping kotak warna polos (match warna sebagai placeholder, bukan potongan gambar asli), snap longgar (area drop = ukuran slot itu sendiri, bukan radius piksel kecil). Keping yang salah taruh cuma diam (ditolak `_can_drop_data`), tidak ada suara/animasi "salah" — modul ini satu-satunya yang pakai drag & drop sungguhan sampai sekarang.

**Diverifikasi**: headless re-import + run 10 scene (`Splash`, `Home`, `Settings`, `ParentGuide`, 6 `feature_*`) — semua lolos tanpa error. App dijalankan non-headless buat preview user.

**Status proyek**: ini melengkapi seluruh "Fase 2" dari sisi kode — **ke-6 mini-game sekarang semua punya gameplay asli**, bukan placeholder "Kembali" doang. Yang tersisa murni: aset asli (ilustrasi/SFX/VO, semua masih placeholder) dan test interaktif sentuhan asli buat 4 modul terbaru (cuma `feature_angka` yang sudah pernah dites manusia beneran sampai sekarang).

## 2026-11-21 — Bug ditemukan & diperbaiki: keping `feature_puzzle` tidak bisa diklik/drag

**Laporan user**: keping puzzle (kotak warna) tidak bisa diklik atau ditarik sama sekali. Dicek silang dengan `feature_mewarnai` (yang dites user lolos) — bedanya, `mewarnai.gd` pakai `Button.new()` (widget bawaan terbukti jalan), sedangkan `puzzle_piece.gd`/`puzzle_slot.gd` pakai pola BARU: `Control` polos + child `Panel` (buat visual warna) dengan `mouse_filter = IGNORE` di atasnya, ditambah override `_get_drag_data`/`_can_drop_data`/`_drop_data` di root.

**Akar masalah (kemungkinan besar)**: pola "child Panel IGNORE di atas root yang override input" belum pernah dipakai di modul lain — asumsi bahwa event akan "jatuh" ke parent (root) begitu child IGNORE tidak mengklaimnya ternyata tidak reliable buat drag-initiation (`_get_drag_data`), beda dengan klik biasa di `Button`.

**Fix**: ganti total jadi gambar lewat `_draw()` LANGSUNG di root `Control` (pola sama `core/scripts/module_icon.gd` yang sudah terbukti jalan di tile Home) — tidak ada child Panel lagi, jadi tidak ada ambiguitas node mana yang menang hit-test. `puzzle_slot.gd` juga disederhanakan: visual "terisi" langsung di-set dalam `_drop_data()` (hapus method `mark_filled_visual()` terpisah yang sekarang tidak perlu).

**Diverifikasi**: headless re-import + run `Puzzle.tscn` — lolos tanpa error. **Belum dikonfirmasi user** apakah drag sungguhan sekarang jalan — menunggu hasil retest.

## 2026-11-21 — `feature_puzzle` fix ke-2: ganti ke `ColorRect`/`Panel` bawaan

**Laporan user (lanjutan)**: setelah fix ke-1 (`_draw()` manual di root Control), piece JADI bisa diklik, tapi "ada point kecil yang harus diklik baru bisa" meski kotaknya kelihatan besar — area klik tidak sinkron dengan area gambar.

**Fix**: ganti total dari `Control` + `_draw()` manual jadi node bawaan Godot langsung — `puzzle_piece.gd` sekarang `extends ColorRect` (bukan `Control`), `puzzle_slot.gd` sekarang `extends Panel` (pakai `StyleBoxFlat` buat border kosong vs isi warna). Alasan: `ColorRect`/`Panel` sudah dipakai di banyak tempat lain di codebase ini (background Home/Splash, `fade_rect` GameFlow, card `ParentalGateDialog`/`StarRewardOverlay`) dan **terbukti** ukuran visual = ukuran hit-test-nya konsisten — menghindari kemungkinan bug di cara manual `_draw()` menghitung rect vs cara engine menghitung hit-test area buat Control custom.

**Diverifikasi**: headless re-import + run `Puzzle.tscn` — lolos tanpa error. **Menunggu konfirmasi user** apakah area klik sekarang sudah full sesuai ukuran kotak yang terlihat.

## 2026-11-21 — `feature_puzzle` fix ke-3 (final): drag diganti total jadi "tap pilih, tap taruh"

**Laporan user (lanjutan dari 2 fix sebelumnya)**: setelah ganti ke `ColorRect`/`Panel`, masalah SAMA masih muncul — "hit dari box yang dibuat tidak pas". 3 percobaan beda (Control+child Panel, Control+`_draw()`, ColorRect/Panel) semuanya gagal dengan simptom serupa (area klik/drop tidak sinkron dengan yang kelihatan).

**Kesimpulan**: ini bukan soal node type yang dipakai — Godot drag & drop asli (`Control._get_drag_data`/`_can_drop_data`/`_drop_data`) sendiri yang **tidak reliable** di kombinasi setup project ini (`window/stretch/mode="canvas_items"` + orientasi landscape + window size override desktop). Kemungkinan ada mismatch koordinat antara preview drag (digambar di screen-space) vs hit-test drop target (dihitung di canvas-space) yang tidak konsisten — bukan sesuatu yang bisa diperbaiki dengan ganti-ganti node type sambil nebak.

**Fix final**: ganti mekanik total — **tap pilih keping, lalu tap taruh ke slot** — pakai `Button` biasa (bukan drag sama sekali). Ini aman karena `Button.pressed` signal sudah TERBUKTI konsisten jalan di semua modul lain (`feature_angka`, `feature_hewan`, `feature_warna`, `feature_musik`, `feature_mewarnai`) di bawah setup canvas-stretch yang sama — kalau ini juga gagal, berarti masalahnya bukan di drag API tapi sesuatu yang lebih dasar (yang sampai sekarang tidak terjadi). File `puzzle_piece.gd`/`puzzle_slot.gd` **dihapus total** (tidak perlu class terpisah lagi, semua logic di `puzzle.gd` pakai `Button` + `Dictionary` state, pola sama modul lain).

**Kenapa ini bukan cuma workaround**: tap-pilih-lalu-taruh juga **lebih sesuai motorik anak 1-5 tahun** dibanding gesture drag sungguhan (drag butuh kontrol jari lebih halus — tahan, geser presisi, lepas di tempat yang benar — yang belum matang di usia ini). Jadi perubahan ini punya alasan desain, bukan cuma "karena kepepet bug".

**Diupdate**: `obsidian-vault/Specs/feature_puzzle.md` (mekanik + feedback diupdate total), `docs/UI_UX_DESIGN.md` (tabel interaksi), `obsidian-vault/Project Overview.md`.

**Pelajaran buat modul lain**: kalau nanti ada modul yang "butuh" drag & drop sungguhan (tidak ada di 6 modul sekarang), **jangan asumsikan otomatis beres** cuma karena dokumentasi Godot bilang begitu — test sungguhan dulu di project ini sebelum percaya, karena history-nya 3x gagal berturut-turut untuk kasus yang kelihatannya sepele.

## 2026-11-21 — Riset kompetitor (Lucas & Friends) + visual polish: `GameBackground`, hit-area 120px

**Permintaan user**: "gamenya kurang menarik, coba buat gamenya simpel dan dipahami namun menyenangkan" + minta pelajari dokumen Notion referensi kompetitor "Lucas & Friends" (RV AppStudios) — dianalisis tim lain dengan menjalankan app asli di tablet via ADB.

**Insight utama dari referensi** (disalin lengkap ke `obsidian-vault/Referensi-LucasAndFriends.md`, supaya tidak perlu akses Notion): prinsip warna sejuk=latar/warna hangat=interaktif, target sentuh ≥120px, alur "infinity" (X=lanjut bukan keluar), mode bebas diselingi mini-game bertujuan, parent gate kompetitor pakai kode dieja KATA (bukan digit, pre-reader-proof).

**Validasi penting**: beberapa keputusan yang SUDAH diambil sebelumnya (alur infinite `GameFlow.start_random_game()`, `feature_musik`/`feature_mewarnai` tanpa soal benar/salah, tidak ada status "gagal" terlihat) **ternyata sudah match** pola kompetitor yang terbukti berhasil — bukan cuma asumsi/tebakan desain kita sendiri.

**Dikerjakan (visual polish, pure code, tanpa aset baru)**:
- `AppColors.SKY`/`GRASS`/`GRASS_DARK` (baru) + `core/scripts/game_background.gd` (`GameBackground`, gambar `_draw()` langit+rumput+matahari, pola sama `ModuleIcon`) — dipasang di Home (gantikan dekorasi lingkaran lama) + **semua 6 `feature_*`** (yang SEBELUMNYA TIDAK PUNYA BACKGROUND SAMA SEKALI — polos warna default kosong Godot, kemungkinan besar salah satu penyebab "kurang menarik").
- `BigRoundButton` custom_minimum_size 88px → **120px** (ikut rekomendasi riset), keping & slot `feature_puzzle` juga dinaikkan ke 110-120px.

**Belum diadopsi** (dicatat sebagai ide di `Referensi-LucasAndFriends.md`, bukan keputusan): parent gate versi "kode dieja kata" (punya kita baru saja selesai dites, tidak diubah tanpa diminta eksplisit), tombol exit app terpisah, panel kurasi konten orang tua, kontrol durasi main, lapisan koleksi/hadiah ("Toko Kiko" — disebut di sumber tapi perlu klarifikasi user, bukan rencana yang sudah ada di repo ini), maskot karakter (app ini belum punya maskot sama sekali — dicatat sebagai kebutuhan aset baru di `docs/ASSET_LIST.md`).

**Juga dikerjakan**: `docs/ASSET_LIST.md` (baru) — konsolidasi SEMUA kebutuhan aset (ilustrasi/SFX/VO) dari 6 `obsidian-vault/Specs/feature_*.md` jadi 1 checklist lintas modul dengan path taruh file, atas permintaan eksplisit user.

**Diverifikasi**: headless re-import + run 10 scene — semua lolos tanpa error. App dijalankan non-headless buat preview.

## 2026-11-21 — Bug layout: tombol melar jadi pil selebar layar (VBoxContainer stretch)

**Laporan user**: screenshot Home menunjukkan "▶ Play" jadi pil raksasa selebar layar, "Pilih Game" jadi bar gelap tanpa gaya menempel di bawahnya tanpa jarak — baru kelihatan jelas setelah `GameBackground` dipasang (sebelumnya background kosong/CREAM menyamarkan masalah ini).

**Akar masalah**: `VBoxContainer` secara default men-stretch tiap child ke LEBAR PENUH container (bukan cuma pakai `custom_minimum_size`-nya) kalau child itu tidak diberi `size_flags_horizontal = SIZE_SHRINK_CENTER`. `play_button` (`BigRoundButton`, harusnya bulat) dan `choose_button` (`Button` polos tema default Godot) di `scenes/home.gd` keduanya kena ini — sudah ada dari awal redesign Home (2026-11-20), cuma baru kelihatan sekarang.

**Dicek silang ke modul lain** — pola yang sama (widget ukuran-tetap langsung jadi child VBoxContainer tanpa `SHRINK_CENTER`) ketemu juga di: `_reference_circle` (`feature_warna`) dan `canvas` (`feature_mewarnai`, container area-area mewarnai) — keduanya diperbaiki sekalian walau belum ada laporan user spesifik buat 2 modul ini (urutan posisi area-area mewarnai relatif ke canvas yang local-positioned akan ikut geser ke kiri kalau canvas-nya melar, bukan cuma "kelihatan aneh" tapi beneran salah posisi).

**Fix**: tambah `size_flags_horizontal = Control.SIZE_SHRINK_CENTER` di 3 tempat (`play_button`, `choose_button`, `_grid` di `home.gd`; `_reference_circle` di `warna.gd`; `canvas` di `mewarnai.gd`). `choose_button` juga diberi stylebox custom (outline, bukan tema default abu-abu gelap Godot yang tidak jelas di atas `GameBackground`).

**Diverifikasi**: headless re-import + run `Home`/`Warna`/`Mewarnai` — lolos tanpa error. **Belum dikonfirmasi** user secara visual.

**Pelajaran**: setiap kali taruh widget ukuran-tetap (bukan `HBoxContainer`/`VBoxContainer` lain) langsung sebagai child `VBoxContainer`/`HBoxContainer`, WAJIB cek apakah perlu `size_flags_horizontal`/`vertical` SHRINK — jangan asumsikan `custom_minimum_size` saja cukup buat menjaga bentuk visual yang dimaksud.

## 2026-11-21 — Style guide ilustrasi ditulis: siap buat generate AI

**Permintaan user**: jelaskan gaya desainnya supaya aset ilustrasi nanti tinggal di-generate AI (bukan cuma daftar "apa"-nya seperti `docs/ASSET_LIST.md`, tapi "bagaimana gaya visualnya" + prompt siap pakai).

**Isi `docs/STYLE_GUIDE_ILUSTRASI.md`**: arah gaya (flat vector, bentuk membulat, proporsi ramah anak, flat shading — bukan realistis/anime), aturan warna wajib (tidak ada merah murni, warna hangat buat objek karena latar sudah diurus `GameBackground`, tabel hex aksen per modul yang sudah ada di kode), spesifikasi teknis file (PNG transparan, kanvas persegi, margin, resolusi minimum), negative prompt generik, lalu **prompt siap-tempel** per kategori aset (6 hewan, 6 benda warna, puzzle, mewarnai, objek hitung, app icon/splash, usulan maskot).

**Catatan penting yang disisipkan** (bukan cuma kasih prompt lalu selesai): 2 kategori aset (`feature_puzzle`, `feature_mewarnai`) **tidak bisa langsung "jadi" dari 1x generate AI** — puzzle butuh dipotong manual jadi 4 keping sama besar, mewarnai butuh di-trace ulang jadi region terpisah (line art AI cuma referensi visual, bukan file game-ready dengan area terpisah). Ini supaya tim tidak kaget nanti kalau hasil AI generate belum langsung bisa dipakai apa adanya untuk 2 modul ini.

**Status**: draft pertama, `docs/TASK_BOARD.md` baris "Style guide ilustrasi" diubah dari Open jadi **Claimed** (bukan Done) — wajib direview Asset 1 dulu sebelum dianggap final, karena ini draft dari sesi AI, bukan keputusan desain visual yang sudah final dari manusia yang berkompeten di bidang ini.

## 2026-11-22 — Percobaan generate AI untuk aset Home diblokir lagi (sama seperti 2026-11-19/20)

**Permintaan user**: generate aset gambar buat menu utama (Home) — background + tombol, gaya kartun bagus tapi tidak realistis, dan tombolnya didesain reusable/responsive.

**Dicoba**: `estimate_image_cost` berhasil (0.75 kredit buat test prompt) — sempat kelihatan seperti akan jalan — tapi `generate_image_batch` (3 request: background + tombol primer + tombol sekunder) DAN `generate_image` tunggal **sama-sama gagal** dengan error `"Requires basic plan or higher"`. Ini kendala yang SAMA seperti yang sudah tercatat 2026-11-19/20 (lihat entri lama) — akun ini masih belum punya plan berbayar yang dibutuhkan, belum berubah.

**Keputusan user** (ditanya lewat AskUserQuestion): pilih opsi **"Beri prompt siap pakai"** — bukan upgrade plan, bukan lanjut code-drawn dulu.

**Dikerjakan**: tambah bagian "5.7b Menu utama / Home" di `docs/STYLE_GUIDE_ILUSTRASI.md` — 3 prompt siap tempel (background landscape, tombol "Play" primer, tombol "Pilih Game" sekunder), semua didesain sebagai **pill/kapsul kosong tanpa teks ter-bake** (teks tetap dirender Godot `Label`/`Button.text` di atasnya) dengan bentuk "ujung bulat + badan lurus" supaya nanti bisa dipasang sebagai `NinePatchRect` (9-slice) — ini yang dimaksud user soal "reusable/responsive": 1 gambar kecil bisa di-stretch jadi tombol lebar berapa pun tanpa distorsi, menyesuaikan panjang teks beda atau ukuran layar beda.

**Ditambahkan juga** ke `docs/ASSET_LIST.md`: baris 7b (background Home ilustrasi asli) & 7c (tombol pill reusable) — keduanya butuh **task kode tambahan** setelah file ada (pasang `NinePatchRect`, bukan cuma taruh file gambar), dicatat eksplisit supaya tidak dikira "tinggal taruh file selesai".

**Belum**: file gambar sungguhan belum ada (masih prompt doang) — generate manual oleh tim lewat tool AI mereka sendiri, atau tunggu akun ini di-upgrade kalau user mau coba generate dari sesi ini lagi nanti.

## 2026-11-22 — Aset ilustrasi asli Home terpasang (background + tombol)

**Dikerjakan user**: generate 3 gambar lewat ChatGPT sendiri (di luar sesi ini, akses generate AI dari sesi ini masih diblokir — lihat entri sebelumnya) pakai prompt dari `docs/STYLE_GUIDE_ILUSTRASI.md` 5.7b, hasilnya ditaruh di folder Downloads: "Langit Ceria dan Bukit Hijau" (background 1672x941), "Tombol kapsul kuning cerah" (tombol primer 2172x724), "Tombol game kapsul krem berbingkai amber" (tombol sekunder 2172x724).

**Dipindahkan & diintegrasikan**: file disalin ke `core/assets/images/` (`home_background.png`, `button_primary.png`, `button_secondary.png`) — folder baru, aset pertama yang benar-benar "asli" di app ini (sebelumnya semua placeholder emoji/kode).

- `core/scripts/game_background.gd` (`GameBackground`) — diganti total dari `_draw()` code-drawn jadi `TextureRect` + `home_background.png`, pakai `STRETCH_KEEP_ASPECT_COVERED` + `clip_contents=true` (gambar sumber nyaris 16:9 sama dengan base desain, tapi mode ini jamin tidak akan distorsi di device dengan rasio beda, cuma crop tepi kalau perlu).
- `scenes/home.gd` — `play_button`/`choose_button` ganti dari `BigRoundButton`/stylebox-flat jadi `Button` biasa + `StyleBoxTexture` (9-slice) pakai `button_primary.png`/`button_secondary.png`. Teks ("▶ Play"/"Pilih Game") TETAP dirender Godot (`Button.text`), bukan ter-bake di gambar — sesuai desain "reusable" yang diminta user sebelumnya.

**Catatan jujur soal margin 9-slice**: ukuran ujung kapsul di gambar asli (~362px radius dari tinggi 724px) lebih besar dari lebar tombol kita sendiri (480px) — kalau `texture_margin_*` diset sebesar radius asli, 2 sisi margin itu sendiri sudah melebihi lebar tombol (bikin broken/overlap). Dipilih `texture_margin_left/right=150`, `top/bottom=40` sebagai kompromi aman (tidak melebihi separuh lebar tombol) — konsekuensinya ujung kapsul MUNGKIN tidak sebulat sempurna gambar aslinya. **Belum dites visual** — kalau kelihatan kepotong/gepeng pas dicek, tinggal kecilkan angka margin atau perbesar ukuran tombolnya, dicatat jelas di komentar kode.

**Diverifikasi**: headless re-import + run 10 scene (`Home` + `Splash` + `Settings` + `ParentGuide` + 6 `feature_*`) — semua lolos tanpa error (perubahan `GameBackground` berdampak ke semua scene, bukan cuma Home). App dijalankan non-headless buat preview user.

**Status**: `docs/ASSET_LIST.md` baris 7b & 7c diubah dari Open jadi ✅ Selesai — ini aset asli PERTAMA yang benar-benar terpasang di app ini sejak awal base model.

## 2026-11-22 — Bug fix: tombol gepeng/ber-lipatan + background tidak full + font default diganti

**Laporan user** (screenshot Home): "Assets hancur" — tombol "▶ Play"/"Pilih Game" jadi oval gepeng dengan garis lipatan kelihatan, background langit terlalu dominan (rumput nyaris hilang di bawah layar), teks pakai font default Godot yang terasa polos.

**Akar masalah #1 (tombol)**: `StyleBoxTexture.texture_margin_*` yang di-set kemarin (150/150/40/40) itu salah perhitungan — kombinasi margin segitu dengan ukuran tombol yang dipilih menghasilkan stretch tidak proporsional (kelihatan sebagai lipatan/seam). **Fix**: hapus semua `texture_margin_*` (jadi 0, stretch utuh tanpa 9-slice) — aman selama `custom_minimum_size` tombol PERSIS rasio 3:1 sama seperti gambar sumber (2172x724), karena stretch uniform di rasio yang sama = tidak ada distorsi sama sekali. `choose_button` dirapikan ke `342x114` (sebelumnya `340x113`, meleset dikit dari 3:1 persis).

**Akar masalah #2 (background)**: `TextureRect` dengan `stretch_mode = STRETCH_KEEP_ASPECT_COVERED` TIDAK bekerja seperti diharapkan tanpa `expand_mode = EXPAND_IGNORE_SIZE` — defaultnya (`EXPAND_KEEP_SIZE`) bikin node melapor ukuran minimumnya = ukuran asli gambar (1672x941), jadi yang kelihatan cuma bagian kiri-atas gambar nyaris 1:1 piksel (kebanyakan langit, rumput ke-crop habis di bawah batas layar). **Fix**: tambah `texture_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE` sebelum `stretch_mode`.

**Permintaan user (font)**: ganti font default yang "polos" — ternyata ini sudah DIRENCANAKAN dari awal base model (`docs/UI_UX_DESIGN.md` sudah sebut "Tipografi: Baloo 2") tapi **file font-nya belum pernah benar-benar diunduh**, cuma rencana di dokumen. Diunduh sekarang: `Baloo2[wght].ttf` (variable font, SIL Open Font License, dari repo resmi `google/fonts`) → `core/assets/fonts/Baloo2.ttf` + lisensi `Baloo2-OFL.txt`. Dipasang jadi font default SELURUH app lewat 1 baris `project.godot` `[gui] theme/custom_font` — bukan di-set manual per Label/Button satu-satu.

**Diverifikasi**: headless re-import + run `Home.tscn` — lolos tanpa error. App dijalankan langsung dari `Home.tscn` (bukan `Splash`) buat recheck cepat. **Belum dikonfirmasi** user secara visual.

**Catatan penting**: 3 gambar aset yang sudah ada (background + 2 tombol) KEMUNGKINAN BESAR TIDAK PERLU digenerate ulang — masalahnya murni bug kode (margin 9-slice salah hitung + `expand_mode` kurang), bukan kualitas gambarnya. Disampaikan ke user supaya tidak buang-buang kuota generate ChatGPT buat regenerate yang sebenarnya tidak perlu.

## 2026-11-22 — App resmi diganti nama jadi "Wawa"

**Permintaan user**: ganti nama dari "Bayi GuguGaga", TAPI dengan syarat eksplisit — cari dulu lewat web search apakah nama kandidat sudah dipakai app/brand lain, jangan pakai kalau bentrok.

**Dikerjakan**: cari & cek beberapa kandidat lewat WebSearch sebelum ditawarkan ke user —
- ❌ **"Kiko"** — ditolak, sudah ada app belajar anak bernama persis itu (`in.axpertz.kiko`) + "PlayKiko" (iOS). Ini sempat jadi usulan awal (nyambung ke "Toko Kiko" di `obsidian-vault/Referensi-LucasAndFriends.md`) tapi gagal cek bentrok.
- ❌ **"Momo Pintar"**/"Lolo & Kawan-Kawan"** — ditolak: "Lolo" kebentur keras sama keluarga app populer "LooLoo Kids" + "Lola Panda" (banyak judul serupa), "Momo" berisiko asosiasi negatif (Momo Challenge).
- ✅ **"Riang"**, **"Mekar"**, **"Wawa"**, **"Comel"** — tidak ketemu app/brand kids yang bentrok di pencarian. Ditawarkan ke user, **user pilih "Wawa"** (pendek, gampang diucap anak kecil sendiri).

**Dieksekusi — rename app lengkap** (BUKAN rename folder/repo, cuma nama tampilan app): `project.godot` (`config/name`), `export_presets.cfg` (`package/unique_name` → `com.wawaapp.wawa`, `package/name`), `scenes/home.gd` + `scenes/splash.gd` (title text), `CLAUDE.md`, `README.md`, `docs/MASTER_PROMPT.md`, `docs/PRIVACY_POLICY.md`, `docs/PROMPT_BRAMANTYO.md`, `core/scripts/app_colors.gd` (komentar), `obsidian-vault/Project Overview.md`, `obsidian-vault/README.md`, `obsidian-vault/Referensi-LucasAndFriends.md`. `docs/WORK_BREAKDOWN.md` (Part 1.2, catatan historis package id lama) dikasih catatan tambahan, bukan dihapus. **Entri lama di Decisions Log ini sendiri TIDAK diedit** (append-only, sesuai aturan `CLAUDE.md`) — histori tetap menyebut "Bayi GuguGaga" apa adanya karena itu memang nama app saat kejadian itu terjadi.

**Catatan penting**: pengecekan di atas pakai web search biasa, **bukan** pencarian merek dagang resmi (misal DJKI buat Indonesia) — kalau mau benar-benar aman secara hukum sebelum publish Play Store, tetap perlu dicek lebih formal, bukan dianggap selesai cuma dari ini.

**Sekaligus dikerjakan** (user minta font lebih bagus di pesan sebelumnya): font **Baloo 2** (Google Fonts, SIL OFL) diunduh & dipasang jadi font default seluruh app lewat `project.godot` `[gui] theme/custom_font` — ini realisasi rencana lama yang sudah disebut di `docs/UI_UX_DESIGN.md` sejak base model tapi filenya baru benar-benar ada sekarang.

**Diverifikasi**: headless re-import + run `Splash`/`Home` — lolos tanpa error. App dijalankan ulang buat preview. **Belum dikonfirmasi user** secara visual (nama baru + font baru).

## 2026-11-22 — Prompt aset lengkap untuk SEMUA kategori, beberapa konsep direvisi

**Permintaan user**: daftar prompt lengkap buat semua aset game (hewan, tombol khusus, nada piano sederhana, buah-buahan, bentuk kotak/segitiga/lingkaran ala shape-sorter, UI settings & lainnya) — digenerate user sendiri lewat ChatGPT.

**Revisi konsep yang muncul dari permintaan ini** (bukan cuma tambah prompt, ada keputusan desain baru):
- **`feature_warna`**: diseragamkan jadi 1 kategori "buah-buahan" murni (apel, pisang, jeruk, anggur, melon, blueberry) — sebelumnya campuran buah+daun (lemon/daun/jeruk/anggur/blueberry/apel). `features/feature_warna/data/warna_data.json` placeholder emoji diupdate sekalian (kuning: 🍋→🍌, hijau: 🍃→🍈) supaya konsisten di aplikasi SEKARANG, bukan cuma di dokumentasi.
- **`feature_puzzle`**: konsep diganti dari "1 gambar dipotong 4 keping" jadi **shape-sorter** (kotak/lingkaran/segitiga solid + versi outline kosong buat slot) — lebih sesuai mekanik tap-pilih-taruh yang sudah ada (match bentuk/warna, bukan potongan gambar). Belum diupdate ke `obsidian-vault/Specs/feature_puzzle.md` — masih ide/prompt dulu, spek diupdate kalau konsep ini jadi dieksekusi di kode.
- **`feature_musik`**: diputuskan pakai gaya "toy xylophone" (bilah lonceng mainan warna-warni), BUKAN piano key hitam-putih realistis — alasan: piano asli netral (hitam/putih) bertentangan sama prinsip "warna hangat jenuh = interaktif" yang sudah jadi aturan sejak riset kompetitor 2026-11-21.
- **Maskot "Wawa"**: sekarang punya NAMA (app resmi "Wawa", diputuskan sebelumnya hari ini) — prompt maskot diupdate pakai nama itu, bukan generik lagi.
- **Baru**: ikon UI (gear/home/speaker/magnifying-glass/checkmark/padlock) buat ganti emoji unicode yang sekarang dipakai di banyak tombol (🏠🔊🔍✓⚙) — dicatat eksplisit butuh task kode tambahan (`Button.text` emoji → `Button.icon`/`TextureRect`), bukan cuma taruh file gambar.

**Dikerjakan**: semua prompt ditambahkan ke `docs/STYLE_GUIDE_ILUSTRASI.md` (bagian 5.2 direvisi, 5.7 diupdate nama maskot, 5.8-5.10 baru: shape-sorter, xylophone, ikon UI) + `docs/ASSET_LIST.md` (baris baru #10 nada musik, #11 ikon UI, baris #3/#6/#8 direvisi sesuai konsep baru di atas).

**Status**: semua ini masih PROMPT, belum ada file gambar sungguhan untuk kategori baru ini (beda dari background+tombol Home yang sudah selesai). Perubahan konsep `feature_puzzle`/`feature_warna`/`feature_musik` juga baru di level dokumentasi/data-placeholder, BELUM ada perubahan kode gameplay yang mengikuti (misal `feature_puzzle` masih pakai kode warna polos, belum benar-benar jadi shape kotak/lingkaran/segitiga — itu nunggu aset + keputusan eksekusi kalau user minta lanjut).

## 2026-11-22 — Paket aset lengkap digenerate & diintegrasikan ke semua modul

**Permintaan user**: `Wawa_Seluruh_Aset.zip` di folder Downloads — hasil generate ChatGPT dari seluruh prompt di `docs/STYLE_GUIDE_ILUSTRASI.md` (minta dibaca file `.txt` di dalamnya dulu).

**Isi paket** (lihat `wawa_asset_pack/README.md`, `ASSET_MANIFEST.json`, `docs/PRECISION_ASSETS.md` di dalam ZIP): 73 PNG + 22 WAV + 33 SVG, terstruktur PERSIS mengikuti path yang sama dengan `docs/ASSET_LIST.md` (`features/feature_*/assets/...`, `core/assets/...`) — jadi integrasi tinggal salin ke path yang sama + sambung lewat kode/data JSON, bukan perlu desain struktur baru. Status audio eksplisit ditandai "draf sintetis/kandidat uji dengar", BUKAN final — terutama suara 6 hewan ("prototipe sintetis bergaya kartun, bukan rekaman hewan") dan VO angka 1-5 ("dibuat lewat mesin Flite/CMU SLT berbahasa Inggris, bukan rekaman penutur Indonesia").

**Dikerjakan — integrasi penuh ke 6 modul + core**, headless-verified tiap tahap (re-import + boot semua scene, exit 0 tanpa SCRIPT ERROR):
- `feature_hewan`, `feature_warna`: ganti emoji placeholder di data JSON + script jadi gambar asli; `feature_hewan` juga pakai suara asli (kedua mekanik Mandiri & Bareng Orang Tua).
- `feature_angka`: ikon hati asli ganti simbol ♥; tombol baru "🔊 Sebutkan" pakai VO angka 1-5.
- `feature_musik`: 6 bilah xilofon asli + nada do-la asli ganti lingkaran polos+SFX kosong.
- `feature_puzzle`: **direvisi jadi shape-sorter sungguhan** (persegi/lingkaran/segitiga, solid+outline) — realisasi konsep yang baru didokumentasikan hari ini juga (lihat entri di atas). Turun dari 4 keping jadi 3 (cuma 3 bentuk yang ada di paket). Fallback kotak warna polos tetap ada di kode kalau suatu saat gambar hilang.
- `feature_mewarnai`: **redesain total** dari kotak abu-abu posisi manual jadi ilustrasi asli (kelinci/bunga/kupu-kupu, dipilih ACAK per sesi untuk variasi) — lineart + 4 mask per gambar. Area jadi `TextureButton` dengan `texture_click_mask` (dibuat dari alpha mask mask PNG lewat `BitMap.create_from_image_alpha()` saat runtime) supaya hit-area ikut bentuk asli, bukan kotak bounding — sesuai rekomendasi `docs/PRECISION_ASSETS.md` di paket. Fallback kotak lama tetap ada di kode.
- SFX bersama (`sfx_correct`/`sfx_try_again`/`sfx_tap`) dipasang di `core/assets/audio/`, ganti SEMUA `SfxService.play(null)` TODO di 6 modul.
- Ikon UI (gear/home/speaker on-off/reveal/checkmark/kunci orang tua) dipasang — Home (gear), Settings (speaker toggle), ParentalGateDialog (kunci+centang), feature_hewan mode Bareng Orang Tua (reveal), tombol darurat 🏠 di 6 modul. Semua pakai fallback emoji/teks lama kalau file belum ada (future-proof kalau aset dihapus/diganti).
- Maskot "Wawa": pose melambai dipasang di Splash (ganti judul teks polos), pose merayakan dipasang di `StarRewardOverlay` (ganti tanda ✓ polos) — **TETAP bukan skor/bintang**, cuma ganti ikon perayaan, prinsip #4 `docs/UI_UX_DESIGN.md` tidak dilanggar. Pose netral & berbicara belum dipakai di mana pun.
- Ilustrasi panduan orang tua (6 kategori) dipasang jadi ikon di daftar `ParentGuide.tscn`.
- App icon + boot splash landscape asli dipasang di `project.godot` (`config/icon`, `boot_splash/*`), ganti ikon Godot default.

**Keputusan eksplisit — TIDAK dipasang**: aset `core/assets/images/rewards/` (star_filled/star_empty/medal/trophy) DIBAWA masuk ke repo (siapa tahu dipakai nanti) tapi **sengaja tidak disambungkan ke UI apa pun** — app ini sengaja tanpa skor/bintang yang ditampilkan ke anak (keputusan 2026-11-20 di atas), jadi memasangnya tanpa diminta eksplisit akan bertentangan dengan prinsip yang sudah disepakati. Perlu keputusan baru yang jelas (misal: cuma buat dashboard progres orang tua, bukan ditampilkan ke anak) sebelum dipakai.

**Belum dikerjakan / masih Open**: review pendengaran SFX hewan + VO angka oleh penutur Bahasa Indonesia sebelum rilis (lihat README paket + baris baru `docs/TASK_BOARD.md`); verifikasi visual/sentuh langsung di Godot editor atau device untuk `feature_mewarnai` (mask-click) dan `feature_puzzle` (shape-sorter) — baru headless-verified, belum dites interaktif user; keputusan penempatan lanjutan maskot pose netral/berbicara; ekspor ikon launcher Android (adaptive icon) di `export_presets.cfg` masih belum disentuh, app icon yang dipasang baru untuk editor/desktop.

## 2026-11-22 — Bug ikon kunci raksasa (fix) + style guide GUI/HUD baru

**Bug dilaporkan user** (screenshot): ikon `parental_lock.png` di
`ParentalGateDialog` tampil RAKSASA, menutupi hampir seluruh layar Home di
belakangnya. **Penyebab**: `TextureRect` tanpa `expand_mode =
EXPAND_IGNORE_SIZE` melaporkan "minimum size"-nya = ukuran asli file
gambar (bisa 1024×1024), mengabaikan `custom_minimum_size` yang di-set di
kode — bug KELAS SAMA yang sudah pernah dialami `GameBackground` (lihat
entri 2026-11-22 sebelumnya soal "bg tidak full dipakai"), cuma arah
sebaliknya (kebesaran, bukan kekecilan/terpotong). **Diperbaiki** di 5
`TextureRect` ikon berdiri sendiri yang luput dari fix sebelumnya:
`parental_gate_dialog.gd` (kunci), `hewan.gd` (reveal jawaban),
`splash.gd` (maskot), `star_reward_overlay.gd` (maskot merayakan),
`angka.gd` (ikon hati).

**Sekalian ditemukan & diperbaiki** (kelihatan jelas setelah ikon kunci
dikecilkan ke ukuran benar): `ParentalGateDialog`-nya `PanelContainer`
TIDAK punya `stylebox` eksplisit — background-nya nyaris transparan, teks
Home di belakang bocor tembus bikin dialog susah dibaca. Dikasih
`StyleBoxFlat` solid (krem + border, `set_content_margin_all`) + warna
teks judul/soal eksplisit (`AppColors.INK`), supaya tidak bergantung ke
tema default Godot lagi.

**Permintaan user berikutnya**: minta saran desain HUD/GUI profesional —
audit, sistem ukuran tombol/ikon konsisten, panduan animasi (mana yang
butuh aset mana yang cukup kode), dan daftar prompt lengkap buat
digenerate lewat ChatGPT, karena chrome UI di luar `BigRoundButton`/pill
Home masih pakai tombol default Godot yang generik.

**Dikerjakan**: `docs/STYLE_GUIDE_GUI_HUD.md` (baru) — pelengkap
`docs/STYLE_GUIDE_ILUSTRASI.md` yang sudah ada (itu khusus ilustrasi dunia
game, ini khusus chrome UI). Isinya: audit temuan, tabel token ukuran
(`icon.xs/s/m/l`, `pill.primary/secondary/action`), 3 prinsip "jangan
generate yang tidak perlu" (panel SELALU code-drawn, JANGAN minta
spritesheet maskot multi-frame — kelemahan konsistensi karakter generator
gambar-tunggal, JANGAN minta "versi tablet" terpisah — `canvas_items`
stretch sudah handle, cukup generate di resolusi sumber lebih besar),
tabel animasi (hampir semua bisa Tween, tidak perlu aset baru), dan
prompt siap-pakai untuk kategori BARU (`pill.action` generik pengganti
tombol default, ikon bulat kosong buat `BigRoundButton`, 4 ikon nav
tambahan: back/close/next/info, progress dot non-numerik).

**Belum dieksekusi**: semua prompt di atas baru dokumentasi — menunggu
user generate via ChatGPT lagi (pola sama paket aset sebelumnya) sebelum
ada perubahan kode lanjutan (kecuali bug fix di atas yang sudah jalan).

## 2026-11-22 — Besarkan semua teks & tombol (prinsip: balita tidak baca teks kecil)

**Permintaan user**: besarkan tombol/teks di seluruh app supaya lebih
mudah dibaca — eksplisit disebut "ini app balita, balita tidak seharusnya
lihat teks kecil", tapi tetap harus responsif (bukan hardcode 1 ukuran
yang pecah di device lain).

**Kenapa aman buat "tetap responsif"**: `project.godot` sudah pakai
`window/stretch/mode="canvas_items"` sejak awal — semua ukuran piksel di
kode (font size, `custom_minimum_size`) dihitung relatif ke base desain
1280×720, lalu Godot scale proporsional ke resolusi device asli. Jadi
menaikkan angka dasar di kode TIDAK mengorbankan responsivitas, teks/
tombol baru ini akan ikut ter-scale sama persis seperti yang lama.

**Dikerjakan**:
- `project.godot`: tambah `[gui] theme/default_font_size=22` — baseline
  baru buat SEMUA Label/Button yang sebelumnya diam-diam pakai ukuran
  default Godot (~16px, kekecilan), tanpa perlu sentuh tiap file.
- Semua judul mini-game (28→34), judul Home (32→40), judul Splash
  (40→48), judul Settings/ParentGuide (28/26/24→34/32/30), label acuan
  warna/nama hewan (22-24→28), teks tombol Play/Pilih Game (32/20→38/26).
- Semua tombol kecil dibesarkan: ikon darurat 🏠 di 6 modul + gear
  Settings (56×56→72×72, termasuk hitung ulang offset anchor-nya supaya
  tetap di pojok yang sama), tombol aksi teks (Dengar Suaranya/Lihat
  Jawaban/Hewan Lain/Sebutkan/toggle suara/Panduan Orang Tua/Kembali/
  Batal, semua ~56-64px→72px tinggi), keypad `ParentalGateDialog`
  (56×56→72×72), swatch palet warna mewarnai (56×56→64×64), ikon kunci
  orang tua (56×56→64×64).
- `scenes/parent_guide.gd`: lebar wrap teks dinaikkan (480→520px), font
  wrapped label (16/13→20/16), panel scroll dibesarkan (560×520→620×560)
  biar muat teks yang lebih besar tanpa kepotong.

**Belum disentuh (sengaja)**: `BigRoundButton` tetap 120×120 (sudah
cukup besar, prinsip touch-target anak sudah terpenuhi sejak riset
kompetitor 2026-11-21) — cuma font size teksnya yang naik (28→34).

## 2026-11-22 — Redesain GUI/HUD pakai paket Wawa_GUI_HUD_Pack.zip

**Permintaan user**: redesain tampilan pakai aset baru di
`Wawa_GUI_HUD_Pack.zip` (hasil generate ChatGPT dari prompt
`docs/STYLE_GUIDE_GUI_HUD.md`) — paket ini juga menyertakan
`docs/GUI_HUD_SPEC.md` (token ukuran mengunci `icon.s = 88x88`, bukan 72
seperti yang sempat dipasang sebelumnya) dan 12 mockup PNG/SVG per layar
di `previews/` sebagai acuan visual konkret.

**Dikerjakan** (headless-verified semua scene setelah, exit bersih):
- **Aset baru disalin**: `core/assets/images/gui/` (pill_action_cream/
  accent, button_circle_neutral, progress_dot_filled/empty) dan 4 ikon UI
  tambahan (`back_arrow`, `close_x`, `info`, `next_arrow`). File yang
  sudah ada sebelumnya di paket (home_background, button_primary/
  secondary, maskot, dll — disebut README paket "disalin tanpa
  perubahan") TIDAK disalin ulang, biar tidak menimpa tanpa perlu.
- **`core/scripts/ui_style.gd` (baru, class `UIStyle`)**: helper
  reusable — `apply_pill_action()` (tombol pil 280x93 + fix
  font_hover_color), `apply_icon_frame()` (bingkai bulat 88x88),
  `apply_ink_text_color()` (dipindah dari `scenes/home.gd`, cuma
  duplikat 2 tombol sebelumnya). Ditaruh di `core/scripts/` (bukan
  `feature_*`) — posisi sama dengan `AppColors`/`BigRoundButton`, BUKAN
  pelanggaran aturan "feature tidak boleh depend feature lain".
- **`scenes/home.gd`**: gear Settings pakai bingkai bulat; **kartu Pilih
  Game dirombak total** dari kotak kecil 120x120 warna solid + teks
  putih, jadi kartu krem besar 340x220 (border warna aksen, ikon modul
  96px, nama modul di dalam "chip" pil warna aksen) — ikut
  `previews/02_pilih_game.png`. Grid 2 kolom → 3 kolom.
- **`scenes/settings.gd`**: dirombak total jadi 1 kartu krem berisi baris
  "Suara" (toggle pil, teks "Aktif"/"Nonaktif" ganti-ganti sesuai state)
  dan "Panduan Orang Tua" (pil + ikon info), plus tombol kembali bulat
  pojok kiri atas — ikut `previews/10_pengaturan.png`.
- **`core/scripts/parental_gate_dialog.gd`**: tombol "Batal" di bawah
  DIHAPUS, diganti tombol tutup (X) bulat di pojok kanan atas judul —
  ikut `previews/09_parental_gate.png`. Keypad (digit/hapus/konfirmasi)
  dipindah dari kotak 72x72 ke bingkai bulat 88x88, font digit naik ke
  40px, backspace ganti teks "Hapus" (dari glyph ⌫).
- **6 modul feature_***: tombol 🏠 darurat naik dari 72x72→88x88
  (ikut token resmi paket) + dikasih bingkai bulat; tombol aksi generik
  ("Dengar Suaranya", "Lihat Jawaban", "Hewan Lain", "Sebutkan", tombol
  Panduan Orang Tua/Kembali) dipindah dari tombol default Godot ke
  `UIStyle.apply_pill_action()` + ikon terkait (speaker/next_arrow/
  back_arrow) kalau filenya ada.

**Catatan penting — bug class yang HARUS selalu diingat ke depannya**:
setiap kali `Button.icon` di-set, WAJIB sekalian set `expand_icon = true`
(+ `icon_max_width` kalau tombolnya lebar fleksibel) — SATU KALI LAGI
lupa di `scenes/settings.gd` (`_sound_button`) bikin ikon speaker
raksasa nutupin seluruh layar Settings (dilaporkan user, sudah
diperbaiki sore ini sebelum redesain ini dikerjakan). Pola yang benar
sudah dijadikan standar di `UIStyle.apply_pill_action()`/
`apply_icon_frame()` supaya tidak keulang lagi secara manual di tiap
file.

**Script class baru butuh 1 langkah ekstra**: `class_name` baru
(`UIStyle`) TIDAK langsung dikenali headless run biasa
(`--quit-after`) — perlu 1x `godot --headless --editor --path . --quit-after N`
(mode editor penuh, bukan cuma jalanin game) supaya Godot registrasi
`global_script_class_cache.cfg`-nya dulu. Kalau nanti nambah
`class_name` baru lagi dan headless test tiba-tiba bilang "Identifier
tidak declared", ini penyebabnya, bukan typo kode.

**Belum dikerjakan** (scope sengaja dibatasi, bukan di semua 12 mockup
persis 1:1): kartu opak di belakang konten `feature_angka` (hati di
dalam kotak krem seperti `previews/03_angka.png`) belum dipasang di
modul manapun; `close_x`/`info`/progress dot cuma dipakai di 2 tempat
(ParentalGateDialog, Settings) — belum ada per-screen speaker-toggle di
HUD gameplay seperti yang tampak di mockup (itu fitur baru, bukan cuma
reskin, perlu keputusan terpisah); animasi gerak (§6 GUI_HUD_SPEC: press
bounce, pop-in, idle maskot) belum diimplementasikan — masih di
`docs/STYLE_GUIDE_GUI_HUD.md` sebagai panduan, bukan kode jalan.

## 2026-11-22 — Perbaikan presisi setelah redesain GUI/HUD (ronde 2)

**Feedback user dari screenshot hasil redesain sebelumnya**: placement
tidak presisi, teks masih terlalu kecil, Settings kurang jelas, dan 2
permintaan desain baru untuk Home — tombol Play jadi LINGKARAN BESAR
isinya cuma tanda "▶" (TANPA teks "Play" sama sekali), dan gear Settings
pindah dari pojok kanan atas ke BAWAH layar, ukurannya naik sedikit
("agak besar cuman jangan terlalu besar").

**Dikerjakan** (headless-verified):
- `scenes/home.gd`: tombol Play BUKAN pil gambar `button_primary.png`
  lagi (gambar itu rasio 3:1, tidak cocok jadi lingkaran tanpa gambar
  baru) — diganti `StyleBoxFlat` solid SUNSHINE berbentuk lingkaran
  sempurna (`corner_radius = diameter/2`), diameter 220px, isi cuma
  glyph "▶" font 80px, TANPA label teks. Gear Settings pindah ke pojok
  kanan BAWAH (bukan tengah-bawah — supaya tidak ketiban grid "Pilih
  Game" 3x2 kartu kalau grid itu dibuka), naik dari 88→96px.
- `core/scripts/parental_gate_dialog.gd`: keypad naik dari 88→100px
  (konstanta `KEYPAD_DIAMETER`), font digit 40→46, judul 26→30, soal
  34→40, kotak jawaban 30→34, tombol tutup (X) naik ke 72px, margin
  kartu 20→28 + separation 12→18 — kartu otomatis lebih lebar & longgar
  (bukan sempit-memanjang seperti sebelumnya).
- `scenes/settings.gd`: judul 36→42, label baris 26→30, subjudul 20→24
  (+ autowrap), font teks tombol pil di-set eksplisit 24 (sebelumnya
  ikut default 22), kartu melebar 760→840px + margin 28→36.

**Catatan**: `core/assets/images/button_primary.png` (pil kuning Home)
sekarang NGANGGUR — tidak dipakai di mana pun lagi sejak Play jadi
lingkaran code-drawn. Dibiarkan di repo (bukan dihapus, siapa tahu
dipakai ulang buat elemen pil lain nanti), tapi dicatat di sini supaya
jelas kenapa asetnya ada tapi tidak ke-referensi dari kode manapun.

## 2026-11-26 — "Pilih Game" jadi "Gamemodes": 4 kartu tema, bukan 1 grid

**Permintaan user**: bertindak sebagai game developer profesional, realisasikan
ide — "Pilih Game" diganti "Gamemodes" isinya 4 flashcard vertikal 4 tema,
WAJIB salah satunya "belajar bersama orang tua" (orang tua ajar anak nebak
suara/gambar hewan dll, berbasis teori tumbuh kembang).

**Keputusan desain (4 tema, bukan 4 modul baru — tetap 6 mini-game yang
sudah ada, cuma 4 CARA MASUK yang berbeda filosofi)**:
1. **Main Sendiri** — grid manual 6 modul (persis grid lama yang dulu
   langsung di Home), dipindah ke sini. Rasional: usia 3-5 tahun mulai
   butuh otonomi memilih sendiri (self-directed play).
2. **Bareng Orang Tua** — jalan pintas langsung ke `ParentGuide.tscn` yang
   SUDAH ADA (kartu scaffolding per modul + "Mulai Main Bareng" ke mekanik
   Bareng Orang Tua `feature_hewan` — nebak suara & gambar hewan, PERSIS
   yang diminta user). Sengaja TANPA `ParentalGateDialog` di jalur ini
   (gate itu buat lindungi Settings dari anak klak-klik sendiri, bukan
   buat konten ini — di mode ini orang tua diasumsikan sedang duduk
   bareng anak). Rasional: scaffolding Vygotsky (Zone of Proximal
   Development) — anak belajar lebih cepat lewat interaksi aktif orang
   dewasa dibanding main sendirian.
3. **Jelajah Kreatif** — random di antara Mewarnai/Puzzle saja (bukan
   dari 6 modul seperti Play di Home) — 2 modul yang sengaja tanpa
   benar/salah. Rasional: pentingnya unstructured/open-ended play buat
   ekspresi & motorik halus.
4. **Tantangan Harian** — pick 1 modul deterministik dari hari-ke-berapa
   dalam tahun (bukan `randi()`), jadi SAMA sepanjang hari ini, ganti
   besok. Rasional: rutinitas yang konsisten/terprediksi penting buat
   anak kecil (predictability di tumbuh kembang usia dini) — beda dari
   Play di Home yang acak tiap tap.

**Dikerjakan** (headless-verified semua scene):
- `scenes/game_modes.gd` + `GameModes.tscn` (baru) — 4 kartu lebar
  (badge emoji bulat warna aksen + judul + 1 baris deskripsi), grid 6
  modul (dipindah dari `home.gd`) toggle di bawah kartu "Main Sendiri".
- `scenes/home.gd` — tombol "Pilih Game" → "Gamemodes", navigasi ke
  scene baru (bukan toggle grid inline lagi); kode grid lama
  (`_make_tile`/`_accent_for`/`_on_toggle_grid`/`_on_tile_pressed`)
  dihapus dari sini (duplikatnya sekarang di `game_modes.gd`).

**Catatan**: tidak ada modul baru ("tebak suara", "tebak gambar hewan")
yang dibuat dari nol — itu sudah ada di `feature_hewan` (mekanik Bareng
Orang Tua) sejak sebelumnya, cuma aksesnya dulu tersembunyi di balik
Settings → ParentalGateDialog → ParentGuide. Sekarang jadi salah satu
dari 4 pilihan utama di Gamemodes, lebih kelihatan.

## 2026-11-26 — Tier usia "Sentuh & Dengar" (1-2 tahun) vs Gamemodes (3-5 tahun)

**Konteks**: user minta pemikiran kritis soal app ramah usia 1-5 tahun.
Masalah inti: 1-2 tahun belum punya kontrol motorik/pemahaman buat
navigasi menu atau pilihan (grid 6 modul, 4 kartu Gamemodes, dst) —
semua itu didesain buat 3-5 tahun yang sudah paham konsep "pilih".
Daripada bikin 1 UI generik buat semua umur, dipecah jadi 2 tier
eksplisit yang dipilih ORANG TUA di Settings (bukan dideteksi otomatis).

**Tier baru — "Sentuh & Dengar" (`scenes/touch_and_listen.gd` +
`TouchAndListen.tscn`)**:
- Full-layar, NOL menu/navigasi/grid, NOL kemungkinan "salah". Tap di
  MANA SAJA di layar → gambar (hewan/nada musik, daur ulang aset yang
  sudah ada, BUKAN aset baru) muncul pop-bounce di titik tap + bunyi
  langsung — sebab-akibat sederhana, satu-satunya mekanik yang cocok
  umur ini.
- Tiap 5 tap, maskot Wawa muncul merayakan sebentar — reaksi hangat
  berkala, BUKAN reward/skor (anak tetap tidak pernah lihat angka).
- Satu-satunya jalan keluar: gear kecil TRANSPARAN (opacity 0.35, 56px
  — sengaja lebih kecil & samar dari gear Settings normal) pojok kanan
  bawah, tetap di belakang `ParentalGateDialog` yang sama.
- Teknis: pakai `_unhandled_input` (bukan `_gui_input`) buat deteksi tap
  di mana saja — tombol gear (Button biasa) otomatis "accept" klik-nya
  sendiri duluan, jadi tap di gear TIDAK nyasar jadi spawn gambar juga.

**Routing**: `ProgressRepository.toddler_mode` (baru, persisten lewat
`ConfigFile` sama kayak `sound_enabled`) — diset lewat toggle baru
"Mode Usia Anak" di `scenes/settings.gd`. `scenes/splash.gd` baca flag
ini buat lempar ke `TouchAndListen` vs `Home` setelah splash. Tombol
back di Settings juga disesuaikan: kalau `toddler_mode` aktif, "kembali"
balik ke `TouchAndListen`, bukan Home/Gamemodes.

**Catatan**: tier 3-5 tahun (Home → Gamemodes → 6 modul, grid/kuis/dll)
TIDAK diubah sama sekali — murni nambah 1 tier baru + 1 toggle, bukan
reskin yang sudah ada.

## 2026-11-26 — feature_puzzle balik ke drag-and-drop (tap-pilih-taruh diganti lagi)

**Permintaan user langsung** (bukan laporan bug): "gak bisa ditekan dan
digeser, hanya bisa diklik lalu klik tempatnya, padahal kan seperti
balok" — user mau keping bisa DISERET pakai jari, bukan 2-step
tap-pilih-lalu-tap-taruh yang dipakai sejak 2026-11-21 (ke-3).

**Kenapa dulu diganti ke tap** (2026-11-21): 3 percobaan drag PAKAI API
BAWAAN Godot (`Control._get_drag_data`/`_can_drop_data`/`_drop_data`)
semuanya gagal — area klik/drop tidak sinkron sama yang kelihatan di
layar, karena API itu render "drag preview" lewat jalur koordinat OS
layar MENTAH yang tidak otomatis ikut transform stretch `canvas_items`
proyek ini.

**Kenapa dicoba lagi sekarang & kenapa kali ini beda**: BUKAN pakai API
bawaan itu lagi. Drag digerakkan manual: root `puzzle.gd` dengerin
`_input()` level scene (pola sama `touch_and_listen.gd` yang sudah
terbukti akurat), lalu keping (`Button`, `mouse_filter = IGNORE` biar
tidak ikut proses klik GUI biasa) di-reposisi langsung lewat
`global_position` dari `event.position` tiap frame selagi ditekan.
Koordinat `event.position`/`global_position` Control SUDAH otomatis
konsisten satu sama lain di ruang kanvas yang sama (beda dari drag
preview API bawaan yang terpisah dari transform itu) — ini akar kenapa
3 percobaan sebelumnya meleset, dan kenapa pendekatan baru ini harusnya
tidak kena masalah yang sama.

**Mekanik baru**: tekan keping → terangkat (border emas, naik ke
depan) → geser → lepas. Lepas dekat (radius 80px, longgar) slot yang
cocok → keping "nempel" (animasi tween ke posisi slot) + slot terisi.
Lepas di tempat lain → keping pegas balik ke posisi awal (tween
`TRANS_BACK`), diam saja tanpa suara negatif — sama prinsip "tidak ada
feedback salah" kayak sebelumnya.

**Dikerjakan** (headless-verified `Puzzle.tscn`):
- `features/feature_puzzle/puzzle.gd` — ditulis ulang total bagian
  interaksi (`_input`, `_try_start_drag`, `_update_drag`, `_end_drag`,
  `_place_piece`, `_free_pieces_from_container`), styling/data loading
  TIDAK berubah.
- `obsidian-vault/Specs/feature_puzzle.md` — bagian interaksi/feedback
  diupdate menyesuaikan (bukan dihapus riwayatnya, cuma ditambah
  update terbaru).

**Catatan buat PIC modul ini kalau mau lanjutkan**: kalau drag ini
ternyata MASIH meleset di device/resolusi nyata (belum dites di luar
Godot editor desktop sesi ini), kemungkinan besar bukan API bawaan
Godot lagi yang jadi biang masalah (sudah dihindari), tapi cek dulu
`DROP_MATCH_RADIUS` (80px, mungkin perlu disesuaikan ke ukuran
layar/kepadatan piksel device asli) sebelum coba pendekatan lain.

## 2026-11-28 — Audit "bisa dimainkan tanpa baca" + fix BigRoundButton icon

Audit kritis 6 `feature_*` + `home.gd`/`game_modes.gd`/`touch_and_listen.gd`
(atas permintaan user: "permainannya harus tidak ada bug sama sekali").
Hasil: 1 bug nyata ditemukan, sisanya aman/sudah sesuai desain (teks
"Bareng Orang Tua" di `feature_hewan` memang untuk orang tua, bukan
anak; pola container full-rect penelan klik yang pernah ditemukan di
back-button GameModes/Settings TIDAK terulang di modul manapun — semua
tombol darurat 🏠 sudah di-`add_child` paling akhir).

**Bug ditemukan**: `core/scripts/big_round_button.gd` (`BigRoundButton`)
tidak set `icon_alignment`/`vertical_icon_alignment` — kelas ini
terpisah dari `UIStyle` (yang sudah di-fix 2026-11-26) jadi miss fix
yang sama. Dipakai icon-only (tanpa teks) di `feature_warna` (ikon
buah) & `feature_musik` (ikon bilah xilofon) — berisiko ikon kegeser/
kepotong dari lingkaran, gejala sama persis "keluar lingkaran" yang
dilaporkan user sebelumnya di tombol back, cuma kali ini di gameplay
inti. Fix: tambah 3 baris `icon_alignment`/`vertical_icon_alignment`/
`alignment` CENTER di `_ready()`. Headless-verified 6 modul.

---

## 2026-11-28 — Bug class baru: hitbox mati (`mouse_filter`), modal overlay (bukan reflow), fix awan snap

Atas laporan user (screenshot + deskripsi langsung): "hitbox kadang
sangat kecil/tidak pas", "kartu hambar seperti website", "tombol
function malah mengeser UI, bukan page pop up/page baru", + bug lama
awan background kadang "sangat besar tiba-tiba bergeser". Plan lengkap
disetujui user dulu sebelum eksekusi (lihat riwayat chat 2026-11-28).

**Bug class baru ditemukan (root cause, bukan tebakan)**: child Control
dekoratif (`PanelContainer` badge, `ModuleIcon` custom-draw) di DALAM
sebuah `Button` composite yang TIDAK di-set `mouse_filter = IGNORE`
"menelan" klik duluan (default Godot = `STOP`) sebelum event jatuh ke
`Button` induknya — beda bug class dari `icon_alignment` (2026-11-26/28)
tapi akibatnya serupa: sebagian area visual kartu tidak merespons tap.
Ketemu 2 kasus konkret: badge 96px di 4 kartu mode (`game_modes.gd`
`_make_mode_card`) dan ikon `ModuleIcon` 96px di 6 kartu modul
(`_make_module_tile`). Audit grep ke 11 file lain (`PanelContainer.new()`/
`TextureRect.new()`) — SISANYA aman (dekorasi di luar `Button`, bukan di
dalamnya). Fix: `UIStyle.make_fully_clickable(root)` — helper rekursif
set `IGNORE` ke semua descendant non-`BaseButton`, dipanggil 1x di akhir
tiap `_make_*_card`/`_make_*_tile` supaya bug class ini otomatis
ketutup di modul baru juga, bukan cuma 2 kasus yang ketemu sekarang.

**"Main Sendiri" reflow→modal**: dulu `_on_main_sendiri_pressed()` toggle
`visible` sebuah wrapper INLINE di dalam `outer` (VBoxContainer
center-aligned) — begitu grid 6 modul muncul, tinggi total `outer`
membesar, SELURUH kolom (termasuk 4 kartu mode di atasnya) ikut
bergeser. Fix: komponen baru `core/scripts/modal_overlay.gd`
(`ModalOverlay`) — layer terpisah (backdrop dim + panel scale-in bounce,
tap-backdrop/tombol × untuk tutup), konten modul grid dibangun on-demand
lewat `_build_module_grid_content()`. Reusable untuk modul lain nanti.

**Kartu "hambar"**: tambah `shadow_size`/`shadow_color`/`shadow_offset`
ke `StyleBoxFlat` kartu (depth, bukan flat), `UIStyle.add_press_bounce()`
(scale mengecil-lenting saat ditekan, feedback "juicy" ala game) dipasang
ke semua kartu mode/modul + `play_button`/`choose_button` Home, badge
kartu mode dibesarkan 96→132px (ilustrasi dominan, bukan teks), subtitle
dipersingkat jadi 1 frasa pendek. Generate 1 aset tekstur kartu baru
ditunda (scope dibatasi perbaikan kode dulu) — tetap tercatat terbuka di
`obsidian-vault/RINGKASAN_BESAR.md` §6.

**Fix awan snap**: `core/scripts/game_background.gd` — `_drift_once`
lama bikin `Tween` baru tiap siklus dengan `screen_width` di-cache di
AWAL siklus; kalau viewport resize di tengah tween, target lama jadi
usang → snap di titik sambung siklus. Ganti ke `_process(delta)`
kontinu, `screen_width` dibaca ULANG tiap frame (tidak pernah stale).

**Diverifikasi**: `godot --headless --import` lalu semua 9 scene utama
(`Home`, `GameModes`, `Settings`, 6 `feature_*`) di-run headless — semua
lolos tanpa error baru (1 warning ObjectDB di `Hewan.tscn` pre-existing,
tidak terkait perubahan ini). Belum dites sentuhan asli — perlu
konfirmasi user begitu dicoba (klik tepat di badge/ikon tiap kartu, buka
"Main Sendiri" pastikan 4 kartu mode tidak bergeser, amati awan).

---

## 2026-11-28 — Tint background per modul (riset komposisi warna Pinterest)

Atas permintaan user: riset UI game anak di Pinterest fokus KOMPOSISI
WARNA (bukan fitur) — hasil: referensi yang "enak dipandang" selalu
mewarnai BACKGROUND sesuai kategori/tema yang sedang dibuka (app hutan
dengan mascot beruang: background rumput hijau tua + chrome UI coklat/
krem senada, bukan background putih generik yang sama di semua layar).
Dibandingkan ke `AppColors.gd` Wawa: sistem warna kita SUDAH benar di
banyak hal (palet terdokumentasi, pastel-untuk-background vs
jenuh-untuk-aksi, 1 warna aksen per modul via `ACCENT_*`) — tapi warna
aksen itu baru dipakai di border+badge kartu, belum sampai ke
background gameplay-nya sendiri. 6 modul masih pakai `GameBackground`
yang identik, anak tidak dapat isyarat warna "lagi main yang mana"
begitu layar terbuka.

**Fix**: `core/scripts/game_background.gd` — tambah `@export var
tint_color`, dirender sebagai `ColorRect` tipis (alpha 0.1, konstanta
`TINT_ALPHA`) di ATAS ilustrasi background asli, BUKAN ganti gambarnya
(prinsip sama dengan awan: nambah rasa, bukan elemen baru yang
mengalihkan fokus). Tiap 1 dari 6 `feature_*.gd` sekarang set
`bg.tint_color = AppColors.ACCENT_<modul>` sebelum `add_child(bg)` —
Angka=biru, Warna=oranye, Hewan=hijau, Musik=ungu, Mewarnai=pink,
Puzzle=teal (warna sama persis yang sudah dipakai border kartu modul
itu di GameModes, konsisten). `Home`/`Settings`/`GameModes`/
`TouchAndListen` SENGAJA dibiarkan netral (tanpa tint) — itu bukan
layar 1 modul tertentu.

**Diverifikasi**: `godot --headless --import` + re-run 9 scene utama —
semua lolos tanpa error baru.

---

## 2026-11-28 — Pilot "tema ikut diwarnai" di GameModes (bukan cuma chrome UI)

Rekomendasi #2 dari riset komposisi warna Pinterest (lihat entri tint
background di atas): referensi yang enak dipandang mewarnai SATU
kesatuan tema (background+chrome UI nyambung), bukan cuma kartu warna-
warni ditaruh di atas background netral. Dipilih `scenes/game_modes.gd`
sebagai PILOT (1 layar dulu, bukan semua sekaligus) — baru saja
direnovasi jadi sudah paling gampang diverifikasi efeknya.

**Yang diubah**: judul "Mode Permainan" dari `Label` polos jadi banner
pil (`PanelContainer` bg `CREAM` + border `SUNSHINE` + shadow, konsisten
gaya kartu). 4 kartu mode sekarang didudukkan di atas 1 "panggung"
(`stage`, `PanelContainer` bg `CREAM` di-`lerp` ke `SUNSHINE` 12% +
border tipis `SUNSHINE`, radius 32) — bukan mengambang langsung di atas
`GameBackground`. `SUNSHINE` dipilih karena warna brand primer app
(dipakai juga di tombol Play Home), BUKAN warna 1 modul tertentu —
cocok untuk layar hub yang menaungi SEMUA modul, beda dari tint per-
modul di `feature_*` (entri sebelumnya).

**Belum diputuskan**: apakah pola ini diperluas ke layar lain (Home,
Settings) — SENGAJA ditahan dulu sampai pilot ini dikonfirmasi user
secara visual, sesuai prinsip "1 pilot dulu, bukan ubah semua sekaligus
tanpa validasi".

**Diverifikasi**: `godot --headless --import` + run `GameModes.tscn` —
lolos tanpa error baru.

## 2026-11-28 — Pilot dikonfirmasi, pola diperluas ke Home & Settings (+ di-refactor jadi helper reusable)

User konfirmasi pilot GameModes (entri di atas) secara visual lewat
Godot interaktif ("sudah bagus"). Lanjut perluas pola "tema ikut
diwarnai" ke Home & Settings, sesuai catatan "belum diputuskan" di
entri sebelumnya.

**Refactor dulu, sebelum duplikasi ke-3**: kode `title_chip`/`stage`
yang tadinya inline di `game_modes.gd` dipindah jadi 2 static helper
baru di `core/scripts/ui_style.gd`:
- `UIStyle.make_title_chip(text, font_size)` — pil judul (bg `CREAM`,
  border `SUNSHINE`).
- `UIStyle.make_stage_panel(tint)` — panel tint lembut di belakang
  konten utama (`tint` default `SUNSHINE` buat layar hub; modul
  `feature_*` nanti bisa pakai `AppColors.ACCENT_<MODUL>` masing-masing
  kalau pola ini mau dipakai di sana juga).

`game_modes.gd` di-refactor pakai 2 helper ini (perilaku sama, cuma
hilangkan ~30 baris duplikasi).

**Home** (`scenes/home.gd`): judul "Wawa" → `make_title_chip`. Tombol
Play (lingkaran "▶") + "Gamemodes" dipindah ke dalam `make_stage_panel`
(lewat 1 `stage_box` VBoxContainer baru) — jadi 1 kesatuan visual, sama
seperti 4 kartu mode di GameModes duduk di atas panggungnya. Tombol
Settings (pojok kanan bawah) SENGAJA TIDAK dimasukkan ke stage — dia
utility corner button, bukan bagian alur konten utama.

**Settings** (`scenes/settings.gd`): judul "Pengaturan" → `make_title_chip`
saja. `card` (`PanelContainer` CREAM+border SUNSHINE) yang sudah ada
sejak redesain 2026-11-22 SUDAH berfungsi sebagai "panggung" — tidak
perlu `make_stage_panel` tambahan di sini, cuma judulnya yang belum
mengikuti pola pil.

**Diverifikasi**: `godot --headless --import` + run `Home.tscn`,
`GameModes.tscn`, `Settings.tscn` — ketiganya lolos tanpa error/warning
baru.

## 2026-11-28 — Panggung Home DICABUT (feedback user langsung dari screenshot), tombol Play/Gamemodes di-redesign code-only, generate asset logo/tombol baru TERBLOKIR (kredit habis)

User kirim screenshot hasil entri sebelumnya: panggung tint SUNSHINE di
belakang Play+Gamemodes di Home dinilai JELEK — "jangan diberikan seperti
itu, jangan diberikan background", kesannya kotak form polos, bukan
elemen game. **Dicabut dari Home** (`scenes/home.gd` balik tanpa
`UIStyle.make_stage_panel()` sama sekali, langsung di atas
`GameBackground` lagi). `make_stage_panel` TETAP dipakai di GameModes —
itu sudah dikonfirmasi cocok sebelumnya (beda konteks: 4 kartu kecil
butuh 1 wadah visual supaya tidak kelihatan berantakan, 2 tombol besar
Home tidak butuh itu).

User juga minta redesign Play & Gamemodes "jangan polos", pakai asset
generate ChatGPT + cari referensi dulu. **Dicoba generate 3 aset baru**
(tombol Play bulat glossy, tombol Gamemodes pil + ikon controller
baked-in, logo judul "Wawa" + maskot) lewat image-gen MCP — **GAGAL,
akun habis kredit** (`nano_banana_2`/`gpt_image_2_6` sama-sama ditolak:
"Out of credits on free plan"/"Requires basic plan"). User belum
dikasih tahu soal top-up kredit sebelum sesi ini lanjut — ini keputusan
ADA BIAYA UANG, bukan sesuatu yang boleh diputuskan sepihak oleh AI
(lihat aturan keras "pembelian/pembayaran perlu izin eksplisit").

**Fallback sementara (code-only, TANPA generate aset baru) yang
DIKERJAKAN**: `UIStyle.add_glossy_sheen()` — highlight kaca/jelly
semi-transparan di sepertiga atas tombol (StyleBoxFlat putih alpha 0.3,
radius ikut radius tombol), dipasang di Play. Border Play 4→6px + shadow
ditambah. Gamemodes dapat emoji "🎮" di depan teks (bukan ikon gambar
baru) sebagai penanda visual murah. Judul "Wawa" dikasih maskot
`wawa_melambai.png` (ASET YANG SUDAH ADA, bukan baru) di sampingnya
sebagai logo sementara — BUKAN logo asli hasil generate yang diminta
user, cuma pendekatan interim pakai aset yang sudah dibayar/ada.

**Belum selesai, perlu keputusan user**: logo judul "Wawa" hasil
GENERATE (bukan maskot+pil teks biasa) dan tombol Play/Gamemodes versi
ilustrasi asli (bukan StyleBoxFlat+sheen code-only) BELUM BISA dikerjakan
sampai user top-up kredit akun image-gen — ini ditawarkan ke user,
BUKAN dieksekusi otomatis.

**Diverifikasi**: `godot --headless --import` + run `Home.tscn` — lolos
tanpa error/warning baru.

## 2026-11-29 — Tombol Play dapat ilustrasi asli (gaya "soft 3D sticker"), via ChatGPT manual user (bukan MCP image-gen)

Kredit MCP image-gen (Higgsfield) masih 0 — user pilih TIDAK top-up.
Sebagai gantinya, user generate sendiri lewat ChatGPT (akun Pro) secara
MANUAL di Chrome-nya sendiri (bukan lewat otomasi Claude in Chrome —
dicoba dulu, GAGAL: klik sintetis ke tombol download ChatGPT tidak
dihitung Chrome sebagai user-gesture asli, jadi tidak ada file
tersimpan; lihat juga sesi riset "otomasi browser tidak bisa gantikan
klik manusia utk download" — bukan diagnosis final, cukup diketahui
sebagai batasan praktis). User juga sempat connect ke device Chrome
yang salah (`list_connected_browsers`/`select_browser` dipakai buat
pindah ke browser yang benar-benar terlihat di layarnya).

**Iterasi gaya (2 ronde, feedback user langsung)**:
1. Ronde 1 (oranye-kuning): ditolak — "warnanya kurang bagus".
2. Ronde 2 (hijau+rim emas, tapi masih gaya glossy-kaca/chrome-ball
   render): ditolak lagi — "terlalu glossy, kurang ramah balita".
3. Ronde 3 (FINAL, dipakai): diarahkan ke gaya **"soft 3D sticker"**
   (dicontohkan ala Duolingo/Toca Boca, BUKAN flat vector, BUKAN
   glossy-glass render) — outline coklat tebal, rim kuning-emas, isi
   hijau matte (bukan neon/glossy), 1 highlight lembut saja (bukan
   kilau kaca berlapis), shading minim di bawah. Riset referensi
   (Google Images "cute toddler kids app play button UI design")
   dipakai buat kalibrasi gaya ini sebelum menulis prompt final.

**Fix teknis terkait**: `UIStyle.add_press_bounce()` parameternya
diubah dari `Button` ke `BaseButton` — perlu supaya helper ini juga bisa
dipakai di `TextureButton` (Play sekarang `TextureButton`, bukan
`Button`+`StyleBoxFlat` lagi), karena `TextureButton` bukan subclass
`Button` di Godot 4 (keduanya sibling, sama-sama turunan `BaseButton`).
`UIStyle.add_glossy_sheen()` (fallback code-only dari entri sebelumnya)
DIHAPUS — sudah tidak terpakai sama sekali setelah Play pakai ilustrasi
asli, bukan lagi `StyleBoxFlat` polos.

Asset disimpan: `core/assets/images/gui/play_button.png` (ikon play
SUDAH ter-bake di gambar — beda dari pola pil teks lain di
`docs/STYLE_GUIDE_GUI_HUD.md` yang sengaja dikosongkan biar teks bisa
diganti; ini tombol tunggal tanpa teks, jadi baking ikon aman).

**Diverifikasi**: `godot --headless --import` + run `Home.tscn` — lolos
tanpa error/warning baru.

## 2026-11-29 — Otomasi Chrome berhasil dipakai penuh (device browser benar) + tombol Play & Gamemodes full-asset

User minta "jangan pakai code, pakai assetsnya" untuk SEMUA tombol di
app — scope besar, dikerjakan bertahap mulai dari Home.

**Terobosan teknis**: sebelumnya otomasi `claude-in-chrome` konek ke
device Chrome yang BUKAN yang kelihatan di layar user (2 device
terhubung — lihat `list_connected_browsers`), jadi semua interaksi
(generate, klik download) tidak pernah kelihatan/berhasil nyata di sisi
user. Setelah `select_browser` pindah ke device yang benar (dikonfirmasi
user: `onThisComputer: true`), klik tombol download ChatGPT (ikon panah
di viewer gambar fullscreen, BUKAN dialog "Bagikan" — dialog itu sempat
salah download file LAMA/cache, terbukti dari hash MD5 identik) berhasil
tersimpan ke `C:\Users\User\Downloads\Image\`. Ini membuka jalan
generate-asset otomatis penuh tanpa perlu user klik manual lagi.

**Tombol Play**: shadow yang ter-bake (dikomplain user) di-crop manual
pakai .NET `System.Drawing` (bounding-box scan pixel alpha → crop ke
persegi pas lingkaran, buang ekor shadow ~68px di bawah) — lebih cepat
& deterministik daripada coba-coba prompt ulang ke ChatGPT.

**Tombol Gamemodes**: awalnya diminta ikon kiri + area kanan kosong
(pola sama `button_secondary.png`/pill.action — lihat
`docs/STYLE_GUIDE_GUI_HUD.md`), tapi ChatGPT berulang kali gagal
("render added shading in the blank area", retry otomatis beberapa
kali tetap ada noda gelap artifact) — kemungkinan model kesulitan
dengan instruksi "sebagian area harus transparan/kosong sempurna".
Disederhanakan: ikon controller memenuhi TENGAH pil (bukan badge
kiri+area kosong kanan), hasil bersih langsung tanpa artifact.

Konsekuensi desain: `choose_button` (Home) sekarang `TextureButton`
ikon-only (sama pola `play_button`), teks "Gamemodes" dipindah jadi
`Label` caption TERPISAH di bawah tombol (bukan ditumpuk di atas ikon)
— beda dari Play yang murni ikon tanpa teks sama sekali, karena ikon
joystick kurang se-universal ▶ buat orang tua yang baru pertama pakai
app. `_apply_texture_button_style()` (helper lama buat pasang
`button_primary.png`/`button_secondary.png`) DIHAPUS dari
`scenes/home.gd` — sudah tidak terpakai sama sekali (kedua PNG lama itu
sekarang nganggur di repo, belum dihapus filenya, cuma tidak direferensi
kode).

**Assets baru**: `core/assets/images/gui/play_button.png` (update,
shadow di-crop), `core/assets/images/gui/gamemodes_button.png` (baru).

**Belum selesai** (scope besar, lanjut bertahap): 4 badge kartu mode +
6 tile modul di GameModes, tombol jawaban kuis (`BigRoundButton`), kartu
Settings — semua masih code-drawn (`StyleBoxFlat` lingkaran/border),
rencana diganti asset serupa satu per satu.

**Diverifikasi**: `godot --headless --import` + run `Home.tscn` — lolos
tanpa error/warning baru.

## 2026-11-29 — Shadow ternyata masih ada (halus, salah diagnosis sebelumnya) — dibersihkan pakai alpha threshold, bukan crop ulang

User kirim screenshot: shadow MASIH kelihatan di Play & Gamemodes
(entri sebelumnya cuma crop berdasarkan bounding-box alpha>10, ternyata
tidak cukup — shadow ChatGPT dirender sebagai gradient alpha SANGAT
rendah (1-90 dari 255) warna coklat-gelap yang menyebar lebar, bukan
blok solid). Dikonfirmasi lewat pixel-probe manual (`System.Drawing`
`GetPixel` per titik): warna di area "shadow" itu BUKAN abu-abu/hitam
netral seperti dugaan awal, tapi coklat redup ber-alpha rendah — makanya
kalau cuma dicek "apakah ada piksel gelap solid" jadi lolos, padahal
secara visual (dikomposit di atas background biru langit) tetap
kelihatan sebagai noda/haze gelap karena alpha rendah tapi menyebar di
area luas.

**Fix**: bukan crop (sudah terbukti tidak cukup untuk shadow yang
menyebar lembut, beda dari shadow versi awal yang block solid), tapi
alpha-threshold seluruh gambar via `System.Drawing` `LockBits` (akses
pixel buffer langsung, jauh lebih cepat dari `GetPixel`/`SetPixel` per
piksel untuk gambar 1000px+): semua piksel dengan alpha < 140 dipaksa
jadi transparan penuh (0,0,0,0). Ini menghapus SEMUA jejak gradient
shadow sekaligus (shadow manapun di gambar manapun), tanpa memotong
bentuk tombol solidnya sendiri (yang alpha-nya konsisten ~253 di area
intinya). Diterapkan ke `play_button.png` DAN `gamemodes_button.png`
sekaligus (bukan cuma yang dikomplain user — defensive fix, bukan
reaktif 1 per 1).

**Pelajaran buat generate aset selanjutnya**: `System.Drawing` biasa
(`GetPixel`) lambat untuk scan piksel per piksel (puluhan detik buat 1
gambar ~1000x1000), `LockBits` + `Marshal.Copy` jauh lebih cepat (bisa
dipakai lagi kalau perlu bersihkan shadow/artifact serupa dari aset
berikutnya — GameModes badge, module tile, dll).

**Diverifikasi**: `godot --headless --import` + run `Home.tscn` — lolos
tanpa error/warning baru.

## 2026-11-29 — Bug lama ketemu lagi: 1 awan drift bisa jadi RAKSASA (root cause baru, beda dari fix 2026-11-28)

User kirim screenshot: 1 awan drift tiba-tiba menutupi separuh layar,
nimpa tombol Play/Gamemodes. Sempat dikira background statis
(`home_background.png`) yang salah — DICEK ULANG, gambar sumbernya
bersih, tidak ada awan di kiri-bawah sama sekali. Ternyata bug beda
dari yang diperbaiki 2026-11-28 (itu soal snap/lompat posisi karena
resize, BUKAN soal ukuran).

**Root cause**: `core/scripts/game_background.gd` `_process()` membaca
`cloud_width` dari `cloud.size.x` (dibaca ULANG dari node tiap frame),
bukan dari nilai tetap config. Kalau di 1 frame mana pun ukurannya
sempat melenceng dari yang diminta (misal race condition layout
sebelum anchor ter-apply penuh), frame BERIKUTNYA baca `.size.x` yang
SUDAH TERLANJUR besar itu lagi untuk hitung `offset_right`/
`offset_bottom` — snowball, tidak ada mekanisme yang pernah
mengembalikan ke ukuran kecil semula sekali melenceng.

**Fix**: simpan `size` (dari config, angka tetap 120/80) di dictionary
`_clouds` saat `_add_drifting_cloud`, `_process` pakai `c["size"]`
tersebut — TIDAK PERNAH baca balik `cloud.size.x` dari node. Ukuran
pixel jadi mustahil melenceng dari yang diminta config, berapa pun
lama game jalan. Juga set `cloud.anchor_left/right = 0.0` eksplisit di
`_add_drifting_cloud` (sebelumnya cuma andalkan default Godot) — lebih
jelas & defensif.

**Bonus (dikonfirmasi user)**: caption teks "Gamemodes" di bawah
tombol (ditambah beberapa jam sebelumnya) DIHAPUS lagi — konsisten
murni ikon tanpa teks, sama seperti Play.

**Diverifikasi**: `godot --headless --import` + run `Home.tscn`,
`GameModes.tscn`, `features/feature_angka/Angka.tscn` (modul lain yang
sama-sama pakai `GameBackground`) — ketiganya lolos tanpa error/warning
baru.

## 2026-11-29 — Tombol Play menceng (hasil ChatGPT tidak presisi simetris) — diperbaiki pakai crop presisi, bukan generate ulang berkali-kali

User kirim screenshot: ring emas tombol Play keliatan lebih tebal di 1
sisi (menceng), bukan cuma soal shadow. Dicek: ChatGPT emang tidak
pernah menjamin simetri piksel-sempurna biar diminta eksplisit sekalipun
("perfect radial symmetry" di prompt) — wajar untuk generator gambar,
bukan vector/geometri matematis.

**Insiden kecil**: percobaan pertama re-generate nyasar — ChatGPT
mengedit GAMBAR TERAKHIR YANG DIPILIH di chat (ternyata itu tombol
Gamemodes, bukan Play), hasilnya malah jadi "lingkaran biru controller"
yang tidak diminta. **Pelajaran**: kalau mau generate independen yang
sama sekali tidak berhubungan dengan gambar sebelumnya, mulai
percakapan BARU ("Obrolan baru"), jangan lanjut di thread yang sudah
ada gambar lain — ChatGPT bisa salah tangkap "gambar yang dimaksud"
dari konteks sebelumnya.

**Fix final**: generate ulang di chat baru (hasil kali ini jauh lebih
simetris dari generate sebelumnya, tapi tetap diverifikasi, bukan
dipercaya mentah), lalu dikonfirmasi & dipresisikan lewat kode
(`System.Drawing`): scan bounding-box alpha>200 per piksel → hitung
margin kiri/kanan/atas/bawah (ternyata masih beda ~9px dari ~1254px
canvas, kecil tapi ada) → crop ulang PERSIS ke kotak persegi yang
dipusatkan pada titik tengah bounding-box (`center = (min+max)/2`,
`half = diameter/2`) — hasilnya margin kiri=kanan=atas=bawah TERJAMIN
sama persis secara matematis, tidak lagi bergantung presisi render
ChatGPT. Pola ini (crop-presisi-by-code sebagai langkah FINAL setelah
generate) dicatat sebagai pendekatan standar ke depan — jangan
berharap ChatGPT sendiri hasilnya presisi piksel, selalu double-check +
crop manual kalau makna "simetris"/"center" penting (badge, ikon bulat,
dll).

**Diverifikasi**: `godot --headless --import` + run `Home.tscn` — lolos
tanpa error/warning baru.

## 2026-11-29 — "Mode Usia Anak" 1-2 Tahun tidak lagi reroute ke TouchAndListen

User lapor "tombol hilang semua" waktu toggle ke 1-2 Tahun — ternyata
BUKAN bug, itu perilaku `TouchAndListen.tscn` yang sudah didesain
sengaja sejak 2026-11-26 (tap-di-mana-saja, nol tombol, lihat
`scenes/touch_and_listen.gd`). Setelah dijelaskan, user memutuskan:
**cabut saja routing itu** — 1-2 Tahun & 3-5 Tahun sama-sama masuk Home
normal sekarang.

**Perubahan**: `scenes/splash.gd` & `scenes/settings.gd` (tombol
kembali) tidak lagi cek `ProgressRepository.toddler_mode` buat
reroute ke `TouchAndListen.tscn` — keduanya selalu ke Home.
`TouchAndListen.tscn`/`touch_and_listen.gd` DAN toggle "Mode Usia Anak"
di Settings SENGAJA TIDAK dihapus (kode & file masih ada, cuma tidak
lagi dipakai di 2 titik routing itu) — kalau nanti user mau aktifkan
lagi fitur ini, tinggal kembalikan pengecekan `toddler_mode` di 2 file
itu, tidak perlu bangun ulang dari nol.

**Diverifikasi**: `godot --headless --import` + run `Splash.tscn` &
`Settings.tscn` — lolos tanpa error/warning baru.

## 2026-11-29 — 4 kartu mode GameModes pakai ilustrasi asli (card_yellow/green/pink/purple.png)

Lanjutan "jangan pakai code, pakai assets" — setelah badge, giliran
BACKGROUND kartu (`StyleBoxFlat` CREAM+border aksen+shadow code-drawn)
diganti ilustrasi asli. BEDA dari badge (1 file + `modulate`): di sini
4 FILE TERPISAH per warna (kuning/hijau/pink/ungu), karena kartu bawa 2
warna sekaligus (fill krem + rim aksen) — `modulate` akan ikut
menggeser warna krem jadi kehijauan/kepinkan juga kalau dipaksa 1 aset,
beda dari badge yang monokrom (boleh di-tint bebas).

**Bug generate yang sama lagi ketemu** (3x dari 4 generate: hijau,
pink, ungu) — interior "kosong/blank" yang diminta berulang kali
gagal, muncul lubang hitam besar di tengah (pola identik sama
"Bingkai lencana cincin krem berlubang" entri sebelumnya). **2 strategi
beda dipakai**:
1. **Hijau & ungu**: cukup diulang generate di CHAT BARU (bukan edit
   gambar lama) — kadang langsung bersih di percobaan ke-2/pertama chat
   baru, tanpa perlu post-processing sama sekali.
2. **Pink**: ChatGPT SENDIRI mendeteksi hasilnya cacat ("do not meet
   your specification") dan MINTA IZIN memperbaiki PNG-nya langsung
   (bukan generate ulang) — diizinkan, hasilnya bersih
   (`pink-card-repaired.png`). Baru pertama kali lihat ChatGPT
   menawarkan koreksi proaktif begini di sesi ini.
3. Pink & ungu masih ada jejak halus (teks bayangan/watermark sangat
   samar di tengah, cuma kelihatan kalau di-zoom) — dibersihkan pakai
   teknik yang sama dengan badge: paksa isi cream solid di zona
   interior (inset dari bounding-box), BUKAN di seluruh kanvas (supaya
   rim warna + outline coklat di tepi tidak ikut tertimpa).

**Perubahan kode**: `_make_mode_card()` sekarang terima parameter baru
`card_path` (path PNG per warna), ganti `Button` jadi `TextureButton`
+ child `TextureRect` (`STRETCH_SCALE`, nempel penuh ke rect tombol)
sebagai background. Return type fungsi diubah dari `Button` ke
`BaseButton` (wajib — `TextureButton` bukan subclass `Button` di Godot
4, cuma sama-sama turunan `BaseButton`, pola sama kasus
`UIStyle.add_press_bounce` sebelumnya).

**Diverifikasi**: `godot --headless --import` + run `GameModes.tscn` —
lolos tanpa error/warning baru.

## 2026-11-29 — `icon_frame.png` baru gantikan `button_circle_neutral.png` (ada artefak merah lama)

User minta semua tombol ikon bulat (gear settings, panah kembali,
rumah darurat, info — dipakai lewat `UIStyle.apply_icon_frame`, satu
frame dipakai ulang di 6+ lokasi) jangan "polos lingkaran". Dicek:
`button_circle_neutral.png` yang lama ternyata memang cacat dari
pembuatannya — ada noda MERAH menyebar di sekeliling tepi lingkaran
(artefak lama yang tidak pernah dibersihkan, baru ketahuan sekarang).

**Fix**: generate ulang `icon_frame.png` (gaya sticker sama persis
`play_button.png` — outline coklat + rim emas + highlight dot, isi
krem kosong buat ikon ditumpuk di atasnya), dibersihkan pakai 2 teknik
yang sudah terbukti di aset sebelumnya: alpha-threshold (hapus noda
alpha rendah) + crop-presisi-circle-mask (bounding-box center, radius
tetap) — hasilnya genuinely simetris & bersih, bukan cuma "kelihatan
oke" di preview kecil. `UIStyle.CIRCLE_FRAME` diarahkan ke file baru
ini — otomatis berlaku ke SEMUA pemanggil `apply_icon_frame` tanpa
perlu ubah kode di 6+ lokasi.

**Belum selesai**: tombol "Privacy & Policy" yang diminta user BELUM
ada di app sama sekali (cuma ada draft teksnya di
`docs/PRIVACY_POLICY.md`) — perlu ditambah dulu ke Settings sebagai
item baru, bukan cuma "diganti assetnya" (karena belum ada apa-apa
buat diganti). Rencana: tambah 1 baris pengaturan baru di
`scenes/settings.gd` (pola sama `_make_setting_row`) yang buka dialog
ringkasan privacy policy.

**Diverifikasi**: `godot --headless --import` + run `Home.tscn`,
`Settings.tscn`, `GameModes.tscn`, `features/feature_angka/Angka.tscn`
— keempatnya lolos tanpa error/warning baru.

## 2026-11-29 — Pill-action asset baru + baris "Privasi & Kebijakan" ditambah ke Settings

**Pill aksi generik** (`pill_action_cream.png`, dipakai `apply_pill_action`
di 4+ tombol: toggle suara, Mode Usia Anak, Panduan Orang Tua, dan
sekarang Privasi) diganti gaya sticker konsisten (outline coklat + rim
emas + highlight dot), sama pola crop/threshold dengan aset
sebelumnya. Varian aksen (`pill_action_accent.png`, dipakai pas state
"aktif"/ON) SENGAJA belum diganti sesi ini — scope dibatasi dulu,
dicatat sebagai item terbuka.

**Fitur baru**: baris "Privasi & Kebijakan" di Settings (setelah
"Panduan Orang Tua") — BELUM ADA SAMA SEKALI sebelumnya di app (cuma
draft teks di `docs/PRIVACY_POLICY.md`, PIC Bramantyo, belum
dipublikasikan). Dibuka lewat `ModalOverlay` (pola sama "Main Sendiri"
GameModes) menampilkan RINGKASAN bahasa sederhana (bagian 1 dokumen
asli: data tidak pernah ke internet, cara hapus data) — SENGAJA
ditulis ulang manual di `scenes/settings.gd` (`_PRIVACY_SUMMARY`),
bukan load file `.md` dari disk, supaya isi yang ditampilkan di app
stabil & terkontrol lewat kode (bukan ikut berubah kalau draft .md
diedit orang lain tanpa sadar).

**Catatan scope**: `docs/PRIVACY_POLICY.md` sendiri (dokumen lengkap
buat submit Play Store) TIDAK disentuh — itu tetap PIC Bramantyo,
yang ditambah di sini cuma UI ringkasannya di app.

**Diverifikasi**: `godot --headless --import` + run `Settings.tscn` —
lolos tanpa error/warning baru.

## 2026-12-02 — Mulai eksekusi "Plan Hapus Prototipe": hapus dead-code fallback `feature_mewarnai`

**Konteks**: lihat `obsidian-vault/Plan Hapus Prototipe - Aset & Animasi per Mini-Game.md`
§A.5 — user minta semua kode gambar prototipe (circle/shape manual) dihapus total, diganti
aset ChatGPT. Langkah pertama yang TIDAK butuh generate aset sama sekali: hapus fallback mati.

**Yang dihapus** di `features/feature_mewarnai/mewarnai.gd`: variable `_uses_mask_art`, fungsi
`_make_rect_area_button()` dan `_set_rect_button_color()` (kotak warna polos posisi manual),
plus percabangan `if _uses_mask_art / else` di `_ready()` dan `_on_area_pressed()` disederhanakan
jadi 1 jalur (selalu pakai mask art asli).

**Kenapa aman dihapus (bukan cuma dirasa tidak kepake)**: dicek langsung
`features/feature_mewarnai/data/mewarnai_data.json` — jumlah field `"mask"` (12) PERSIS sama
dengan jumlah total area (`"id"`, 12) di SEMUA 3 gambar (rabbit/flower/butterfly). Artinya
`_uses_mask_art` selalu `true` di kondisi nyata manapun — cabang `else`/fallback itu sudah jadi
dead code sejak mask art lengkap dipasang (sebelum sesi ini), bukan cuma sekarang jadi tidak
perlu.

**Belum disentuh di commit ini** (lihat plan untuk urutan lengkap): §A.1-4/7 (ModuleIcon,
BigRoundButton, color_blob_frame, confetti) masih MENUNGGU aset ChatGPT digenerate dulu — itu
TIDAK bisa langsung dihapus kode-nya sebelum penggantinya ada, beda dari fallback mewarnai ini
yang penggantinya (mask art) SUDAH terpasang duluan.

**Diverifikasi**: `godot --headless --path . features/feature_mewarnai/Mewarnai.tscn
--quit-after 1` — lolos tanpa error/warning baru. Grep `_uses_mask_art|_make_rect_area_button|
_set_rect_button_color` di file itu — 0 hasil, bersih.

## 2026-12-02 — 6 ikon modul asli (ChatGPT) gantikan total `ModuleIcon` (`_draw` manual)

**Konteks**: lanjutan `obsidian-vault/Plan Hapus Prototipe - Aset & Animasi per Mini-Game.md`
§A.1/§C.1 — item PALING KENTARA dari semua "kode gambar prototipe" (dipakai di 6 kartu modul
grid "Main Sendiri", `game_modes.gd::_make_module_tile`).

**Yang dihapus**: `core/scripts/module_icon.gd` (+ `.gd.uid`) — seluruh `class_name ModuleIcon`
dan fungsi `_draw()`/`_draw_angka`/`_draw_warna`/`_draw_hewan`/`_draw_musik`/`_draw_mewarnai`/
`_draw_puzzle` (draw_circle/draw_rect manual), DIHAPUS TOTAL, bukan dikomentari.

**Yang ditambah**: 6 aset baru `core/assets/images/gui/module_icon_{angka,warna,hewan,musik,
mewarnai,puzzle}.png` — digenerate via ChatGPT (pipeline sama sesi-sesi sebelumnya: fresh
conversation per aset, gaya "flat children's sticker, cel-shading, outline coklat tebal, rim
emas/krem" biar konsisten sama `play_button.png`/`badge_neutral.png`), didownload via trik
`fetch()` blob-URL + elemen `<a download>` lewat `javascript_tool` (lebih reliable daripada
klik tombol download UI ChatGPT — ternyata itu JUGA jalan, cuma Chrome profil ini
dikonfigurasi `default_directory` ke `Downloads\Image`, bukan `Downloads` langsung, sempat
bikin salah kira "tidak kedownload" — dicatat di sini biar sesi berikutnya tidak bingung lagi).

**`scenes/game_modes.gd`**: `_make_module_tile()` — `ModuleIcon.new()` diganti `TextureRect`
biasa + fungsi baru `_module_icon_path_for(kind)` (pola sama `_accent_for`), load
`res://core/assets/images/gui/module_icon_<kind>.png`.

**Diverifikasi**: `godot --headless --import` — 6 aset ter-import bersih. `godot --headless
--path . scenes/GameModes.tscn --quit-after 1` — lolos tanpa error/warning baru.

**Belum disentuh** (urutan selanjutnya di plan): §A.2 `BigRoundButton` (lingkaran flat di 4
modul kuis), §A.3/4 `color_blob_frame.png` (warna + mewarnai), §A.7 confetti texture.

## 2026-12-02 — `BigRoundButton` ganti lingkaran flat → ilustrasi asli, TANPA tint whole-button

**Konteks**: lanjutan `obsidian-vault/Plan Hapus Prototipe...` §A.2/§C.2 — `BigRoundButton`
dipakai di 4 modul kuis sekaligus (angka/warna/hewan/musik), prioritas tinggi karena paling
banyak dipakai dari semua "circle polos".

**Aset baru**: `core/assets/images/gui/button_circle_action.png` — lingkaran sticker gold-rim
gaya sama `badge_neutral.png`/`play_button.png`, generate ChatGPT bersih (tidak kena bug
hole/halo sesi-sesi sebelumnya), area tengah sengaja polos krem buat diisi icon/teks.

**Keputusan desain PENTING — kenapa TIDAK pakai `modulate` di node Button itu sendiri** (beda
dari pola badge `game_modes.gd`): `modulate`/`self_modulate` pada `Button` ikut mewarnai
icon/teks yang digambar Button itu sendiri, bukan cuma stylebox background-nya (icon/teks
Button digambar oleh node yang sama, bukan child terpisah). Di `feature_warna` & `feature_musik`,
warna pada tombol ITU SENDIRI adalah konten game (warna buah asli yang harus dicocokkan, warna
nada) — kalau ikut ter-tint, anak akan melihat warna yang salah/bergeser dari warna acuan
aslinya. **Fix**: `core/scripts/big_round_button.gd` sekarang pasang `flat = true` (matikan
stylebox default Button) + child `TextureRect` TERPISAH (`z_index = -1`, `z_as_relative = true`)
yang menampilkan `button_circle_action.png` dengan `modulate = accent_color` — modulate HANYA
kena child itu, digambar DI BELAKANG icon/teks Button yang tetap warna asli di depan.

**API publik `BigRoundButton` TIDAK berubah** (`.accent_color`, `.icon`, `.text`,
`.expand_icon`, `.icon_alignment`, `.add_theme_constant_override(...)`, `.pressed.connect(...)`)
— class tetap `extends Button`, jadi 4 modul pemanggil (`feature_angka/warna/hewan/musik`)
TIDAK perlu diubah sama sekali.

**Diverifikasi**: `godot --headless --import`, lalu headless-run ke-4 scene
(`Angka/Warna/Hewan/Musik.tscn`) — 3 bersih; `Hewan.tscn` melaporkan 1 leaked AudioStreamWAV
(SFX hewan belum selesai diputar saat engine dipaksa quit) — dicek dengan `--verbose`, ini
bug SFX pre-existing tidak terkait perubahan tombol (leak-nya AudioStreamPlaybackWAV, bukan
apa pun yang disentuh commit ini), tidak diperbaiki di sini (di luar scope).

**Belum disentuh**: §A.3/4 `color_blob_frame.png` (reference-color warna + palette mewarnai),
§A.7 confetti texture.

## 2026-12-02 — `color_blob_frame.png` selesai: ganti reference-circle warna + palette swatch mewarnai

**Konteks**: lanjutan `obsidian-vault/Plan Hapus Prototipe...` §A.3/§A.4/§C.3.

**Aset baru**: `core/assets/images/gui/color_blob_frame.png` — paint-blob/teardrop shape (bukan
lingkaran polos), isi putih SOLID opaque, outline coklat tebal + rim emas, highlight dot kecil,
800x800 transparent PNG. **Gotcha generate kali ini**: ChatGPT (skill imagegen) berkali-kali
menghasilkan versi dengan lubang transparan di tengah (background removal/alpha-matting salah
mengira area putih besar sebagai background, bukan isi) — kelihatan jelas kalau dicek lewat
Read tool (render di atas putih/transparan, bukan cuma percaya thumbnail chat yang bg gelap).
Butuh koreksi eksplisit ("center masih transparan, bukan solid") + approval eksplisit untuk
ChatGPT pindah ke "direct PNG repair" (edit pixel langsung alih-alih regenerate dari prompt)
sebelum akhirnya dapat hasil opaque bersih. **Juga**: hasil akhir yang benar ada di attachment
chat (`paint_blob_solid_800.png`, didownload lewat klik lightbox + tombol download bawaan),
BUKAN di `<img>` blob terakhir di DOM — trik `javascript_tool` grab-last-blob-src yang dipakai
sesi sebelumnya sempat menangkap thumbnail PREVIEW lama (versi berlubang) karena ada banyak
`<img>` thumbnail kandidat di sidebar "Output" yang sama-sama blob: URL. Kalau ada beberapa
kandidat/revisi di satu thread, klik attachment final dulu baru download dari situ, jangan
asal ambil blob terakhir di halaman.

**Wiring**:
- `features/feature_warna/warna.gd`: `_reference_circle` berubah dari `ColorRect` (kotak,
  tidak bulat sama sekali) jadi `TextureRect` pakai `color_blob_frame.png`, warna target
  dipasang lewat `.modulate` (ganti `.color`). Tidak perlu pola z-index terpisah seperti
  `BigRoundButton` — node ini TIDAK punya icon/teks lain yang perlu dihindari ikut ter-tint,
  bentuknya sendiri sepenuhnya konten warna.
- `features/feature_mewarnai/mewarnai.gd`: `_make_palette_swatch()` — `StyleBoxFlat` lingkaran
  polos diganti `Button` dengan `icon = color_blob_frame.png` + `modulate = color` (alasan sama
  di atas: swatch tidak punya icon/teks terpisah, aman modulate langsung).
- **Sekaligus fix bug UX** (dicatat plan §B.5, belum pernah diminta eksplisit tapi scope-nya
  pas di titik yang sama): sebelumnya TIDAK ADA indikasi visual warna mana yang sedang aktif
  dipilih di palet mewarnai — anak harus menebak. Ditambah `_set_active_swatch()`/
  `_on_palette_pressed()`: swatch aktif di-`scale` 1.2x, yang lain normal. State disimpan di
  `_palette_swatches: Dictionary` (index → Button) + `_active_swatch_index`.

**Diverifikasi**: `godot --headless --import`, lalu headless-run `Warna.tscn` & `Mewarnai.tscn`
— keduanya bersih, tanpa error/warning baru.

**Belum disentuh**: §A.7 confetti texture, seluruh daftar animasi §B (hearts sequential,
feedback bounce, reference-circle scale-in, hewan crossfade, musik bar bounce, mewarnai fill
tween, puzzle snap flourish), dan "Plan Visual Besar" (board kayu, 6 background unik, iris-wipe
transition) — masih sepenuhnya belum dikerjakan.

## 2026-12-02 — `confetti_star.png` selesai: `CPUParticles2D` di `StarRewardOverlay` pakai tekstur asli

**Konteks**: lanjutan `obsidian-vault/Plan Hapus Prototipe...` §A.7/§C.4 — item terakhir dari
daftar "ganti aset prototipe/circle polos", dipakai di overlay reward SEMUA 6 mini-game (bukan
cuma 1 modul).

**Aset baru**: `core/assets/images/decor/confetti_star.png` — sparkle 4-titik sederhana, gold
solid (`#FFD166`, sama persis `AppColors.GOLD`) + outline putih tipis, tanpa gradient/shadow
(sengaja lebih sederhana dari aset UI utama — partikel kecil dilihat sekilas, bukan UI utama),
128x128 transparent PNG, opaque penuh (tidak kena bug lubang transparan seperti sesi
`color_blob_frame.png` sebelumnya — kali ini generate pertama langsung bersih).

**Implementasi**: `core/scripts/star_reward_overlay.gd` `_spawn_confetti()` — `confetti.texture`
dipasang (sebelumnya TIDAK PERNAH diset sama sekali, jadi Godot render default kotak kecil
solid, bukan bentuk yang didesain). Tambah `scale_amount_min/max` (0.15-0.3) supaya tekstur
128x128 px tidak muncul sebesar aslinya saat disebar sebagai partikel. `confetti.color =
AppColors.GOLD` TETAP dipertahankan (sebelumnya mewarnai partikel kotak default) — karena
nilainya persis sama dengan warna fill tekstur (`#FFD166`), ini jadi no-op multiply (outline
putih tekstur tidak ikut berubah, isi gold tetap gold), bukan double-tint yang mengubah warna.

**Diverifikasi**: `godot --headless --import`, lalu headless-run SEMUA 6 scene mini-game
(`Angka/Warna/Hewan/Musik/Mewarnai/Puzzle.tscn`, bukan cuma 1 karena overlay ini dipakai
bersama) — 5 bersih; `Hewan.tscn` tetap melaporkan 1 leaked AudioStreamWAV yang SAMA dengan yang
sudah dicatat di entri `BigRoundButton` sebelumnya (pre-existing, tidak terkait perubahan ini).

**Kesimpulan — seluruh daftar §A "ganti aset prototipe/circle polos" (plan §A.1-§A.7) SELESAI**:
ModuleIcon → 6 ikon modul, BigRoundButton → `button_circle_action.png`, reference-circle warna
+ palette mewarnai → `color_blob_frame.png`, confetti → `confetti_star.png`. Dead-code fallback
(`_uses_mask_art`, `_make_rect_area_button`) sudah dihapus di awal sesi. Sisa dari
`obsidian-vault/Plan Hapus Prototipe...` yang BELUM dikerjakan: seluruh daftar animasi §B
(hearts sequential, feedback bounce, reference-circle scale-in, hewan crossfade, musik bar
bounce, mewarnai fill tween + indikator aktif — SUDAH ditambah duluan di entri sebelumnya,
puzzle snap flourish), §C.5 opsional (3 bentuk puzzle baru). "Plan Visual Besar" (board kayu,
6 background unik per mini-game, iris-wipe transition) masih sepenuhnya terpisah & belum
dikerjakan.

## 2026-12-02 — Seluruh daftar animasi §B diimplementasikan (6 modul)

**Konteks**: lanjutan `obsidian-vault/Plan Hapus Prototipe...` §B — semua modul sebelumnya
statis/instan (ganti state langsung tanpa transisi), dicatat sebagai motion yang hilang waktu
audit prototipe. Semua pakai `Tween` bawaan Godot (bukan AnimationPlayer/addon), pola yang
sudah terbukti di `touch_and_listen.gd`/`modal_overlay` sebelumnya.

**`feature_angka` (§B.1)** `features/feature_angka/angka.gd`:
- Hati sekarang muncul SATU-SATU berurutan (`_animate_pop_in`, delay `i * 0.1`s, scale 0→1
  `TRANS_BACK`), bukan sekaligus semua — bantu anak ikut menghitung lewat motion.
- Tombol benar: pop kecil (`_animate_correct_feedback`, scale 1→1.15→1) sebelum pindah soal —
  `_on_choice_pressed` sekarang `await` tween-nya dulu, baru lanjut.
- Tombol salah: shake horizontal kecil (`_animate_wrong_feedback`, 5 langkah offset `position:x`).

**`feature_warna` (§B.2)** `features/feature_warna/warna.gd`:
- `_reference_circle` scale-in bounce (`_animate_scale_in`) tiap soal baru, bukan ganti warna
  instan.
- Tombol benar: pop sama pola `feature_angka` (`_animate_correct_feedback`).

**`feature_hewan` (§B.3)** `features/feature_hewan/hewan.gd`:
- Mode Bareng Orang Tua: `_render_guided_current(true)` sekarang crossfade (`modulate:a` 0→1)
  + scale-in kecil (`_animate_reveal`) pas gambar jawaban muncul — sebelumnya swap `.visible`
  instan antara "？" dan jawaban.
- Mode Mandiri: pop di tombol benar, sama pola 2 modul di atas.

**`feature_musik` (§B.4)** `features/feature_musik/musik.gd`:
- `_on_note_pressed`: bilah yang ditekan goyang + flash singkat (`_animate_bar_bounce`, scale
  1→1.15→1 `TRANS_ELASTIC` + `modulate` brightness flash 1.3x lalu balik). Ini modul paling
  "diam" sebelumnya (SFX keluar, visual nol total) — sekarang terasa seperti dipukul/digetar.
  **Catatan desain**: flash modulate di SELURUH `BigRoundButton` (bukan cuma child background
  seperti pola `accent_color`) — aman karena ini BRIGHTNESS multiply (×1.3 lalu kembali ×1.0,
  tidak mengganti hue), beda dari kasus `accent_color` yang assign warna SPESIFIK yang bisa
  salah-informasi kalau kena icon/teks.

**`feature_mewarnai` (§B.5, sisa)** `features/feature_mewarnai/mewarnai.gd`:
- `_on_area_pressed`: `_animate_area_fill` — tween `modulate` (0.18s) + pop scale kecil, ganti
  assignment instan. Indikator warna aktif di palette sudah ditambah di entri `color_blob_frame.png`
  sebelumnya.

**`feature_puzzle` (§B.6)** `features/feature_puzzle/puzzle.gd`:
- `_place_piece`: setelah slot ditandai terisi, `_animate_snap_flourish` — pop scale di slot
  (`TRANS_BACK`) + sparkle kecil `CPUParticles2D` (reuse `confetti_star.png`, BUKAN aset baru,
  `amount=8`, one-shot, auto `queue_free()` lewat timer) di posisi slot. Sebelumnya cuma tween
  posisi + SFX, momen "cocok" kurang terasa.

**Diverifikasi**: `godot --headless --import`, lalu headless-run SEMUA 6 scene
(`Angka/Warna/Hewan/Musik/Mewarnai/Puzzle.tscn`) — 5 bersih; `Hewan.tscn` tetap melaporkan 1
leaked AudioStreamWAV yang SAMA/pre-existing (dicatat berkali-kali di entri sebelumnya, bukan
dari perubahan animasi ini). Mode "Bareng Orang Tua" `feature_hewan` (jalur `GameFlow.guided_mode
== true`) TIDAK ikut tercover headless-run tunggal ini (perlu set state sebelum load scene, di
luar jangkauan CLI `--quit-after`) — perlu dicoba visual/interaktif oleh siapa pun yang pegang
device untuk konfirmasi crossfade-nya kelihatan benar.

**Sisa dari plan**: §C.5 opsional (3 bentuk puzzle baru — bintang/hati/hexagon), dan seluruh
"Plan Visual Besar" (board kayu scrollable GameModes, 6 background unik per mini-game,
iris-wipe transition) — kedua-duanya masih sepenuhnya belum dikerjakan.

## 2026-12-02 — Bug kritis ditemukan & diperbaiki: lingkaran `BigRoundButton` TIDAK KELIHATAN SAMA SEKALI

**Cara ketemu**: atas permintaan eksplisit user ("cek visual dan screenshot atau kamu cek layar dari
godot" — bukan headless saja, dan "aku mau kamu berprilaku kritis dan tidak menerima mentah mentah
hasilnya"), dijalankan `features/feature_angka/Angka.tscn` berdiri sendiri (non-headless) lalu
screenshot desktop langsung (lewat PowerShell `System.Drawing`/`System.Windows.Forms`, karena
`mcp__computer-use__request_access` tidak bisa resolve executable Godot portable yang tidak
terdaftar di installed-app list Windows). Hasil: 3 tombol pilihan angka ("3"/"2"/"4") tampil cuma
sebagai **teks polos mengambang**, TANPA bentuk lingkaran/gold-rim sama sekali — padahal headless
run sebelumnya (§B, entri animasi) lolos `exit 0` tanpa error, karena headless tidak pernah
benar-benar me-render apa pun secara visual.

**Akar masalah (diverifikasi baca kode, bukan tebakan)**: `core/scripts/big_round_button.gd` pasang
tekstur lingkaran sebagai child `TextureRect` terpisah dengan `z_index = -1` + `z_as_relative = true`
— niatnya "di belakang icon/teks Button SENDIRI saja" (supaya `modulate` warna cuma kena lingkaran,
bukan ikut mewarnai icon/teks, lihat komentar lama di file itu). Tapi `z_index` di Godot **global**:
dihitung relatif ke SEMUA leluhur yang `z_as_relative=true`, bukan cuma 1 parent langsung. Dicek
`core/scripts/game_background.gd` — root dekorasi full-layar ini **tidak pernah set `z_index` sendiri**
(default 0). Jadi `z_index=-1` itu bukan menaruh lingkaran "di belakang icon/teks Button", tapi
menaruhnya di belakang SELURUH `GameBackground` yang full-layar — lingkaran jadi tertutup total,
cuma teks/icon (digambar Button sendiri, tetap z=0) yang kelihatan.

**Fix**: `GameBackground._ready()` sekarang set `z_index = -100` secara eksplisit — memastikan
background dekoratif ini SELALU paling belakang di scene, berapa pun offset negatif lokal yang
dipakai elemen UI lain di atasnya (termasuk `BigRoundButton`). `big_round_button.gd` sendiri **tidak
diubah** — pola `z_index=-1`+`z_as_relative=true`-nya sudah benar secara niat, cuma butuh lantai
(`GameBackground`) yang sungguh-sungguh di bawahnya.

**Diverifikasi VISUAL** (bukan cuma headless) — screenshot ulang setelah fix: 3 tombol "2"/"3"/"1"
sekarang tampil benar sebagai lingkaran teal solid dengan gold rim, konsisten dengan tombol speaker
"Sebutkan" di atasnya. Headless re-run (`--headless --path . --import` + `Angka.tscn --quit-after 1`)
tetap lolos `exit 0`.

**Dampak**: bug ini mempengaruhi SEMUA modul yang pakai `BigRoundButton` (`feature_angka`,
`feature_warna`, `feature_hewan` mode mandiri, `feature_musik`) — bukan cuma `feature_angka` yang
kebetulan diperiksa. Fix di `GameBackground` otomatis menyelesaikannya di semua modul sekaligus
(1 titik perbaikan, bukan 4).

**Pelajaran proses**: headless-verify TERBUKTI tidak cukup untuk menangkap bug visual murni (tidak
crash, tidak ada warning, tapi tampilan benar-benar rusak) — perlu dicek visual sungguhan (screenshot
atau langsung lihat) minimal sekali per fitur UI baru, bukan cuma andalkan `exit 0`.

## 2026-12-02 — "Kurang memuaskan" (user): analisis kritis visual + fix font & shadow tombol

**Konteks**: setelah fix z-index di atas, user bilang hasilnya "kurang memuaskan" dan diminta
analisis game lebih jauh soal 3 hal: tampilan tombol, background yang tidak cocok per mini-game,
font yang hambar. Dianalisis pakai screenshot + baca kode (bukan tebakan) — semua 3 keluhan
terkonfirmasi nyata:
1. **Tombol** (`BigRoundButton`) — cuma 1 sticker lingkaran di-tint, tanpa shadow, terasa
   "nempel" flat di layar, bukan tombol fisik.
2. **Background tidak cocok** — SEMUA 6 mini-game pakai `home_background.png` yang SAMA, cuma
   beda tint 10% alpha (nyaris tidak kelihatan). Sudah ada plan detail untuk ini
   (`obsidian-vault/Plan Visual Besar - Board, BG Modul, Transisi.md`, dibuat sebelumnya) tapi
   belum pernah dieksekusi — di luar scope sesi ini, user pilih urutan kerja font+shadow dulu.
3. **Font hambar** — semua judul 6 modul cuma `Label.new()` + `font_size` dibesarkan, TANPA
   warna/outline/shadow apa pun — menyatu datar dengan background.

**Fix #1 (shadow tombol)**: `core/scripts/big_round_button.gd` — tambah child `TextureRect`
kedua (`shadow`), reuse `BUTTON_TEXTURE_PATH` yang sama, di-tint hitam transparan (`alpha 0.28`)
+ digeser 4px kanan, 7px bawah, `z_index = -2` (lebih negatif dari `bg` yang `z_index = -1` —
urutan draw eksplisit, bukan cuma tree order, jadi pasti di bawah `bg` apa pun). Tidak perlu
aset baru. Aman dari bug z-index global (entri di atas) karena `GameBackground` sudah dikunci
`z_index = -100`, jauh di bawah `-2` ini.

**Fix #2 (font pop)**: `UIStyle.apply_playful_title(label, accent_color)` baru di
`core/scripts/ui_style.gd` — isi putih + outline tebal (`outline_size=8`) + shadow lembut
offset 4px ke bawah. Dipasang di judul semua 6 `feature_*.gd` (termasuk 2 title di
`feature_hewan` untuk mode guided & mandiri), tiap modul kirim `AppColors.ACCENT_<MODUL>`
masing-masing.

**Bug ditemukan & diperbaiki SENDIRI sebelum commit** (bukti verifikasi visual beneran dipakai,
bukan ditulis-lalu-dianggap-selesai): percobaan pertama pakai outline = `accent_color` langsung
— screenshot zoom membuktikan GAGAL, karena `ACCENT_ANGKA` (#4FC3F7, sky blue) nyaris identik
dengan warna `GameBackground` (sky pastel), outline jadi "hilang", judul tetap terasa flat.
Diganti: outline SELALU `AppColors.INK` (gelap, kontras universal terhadap background pastel
apa pun), identitas warna modul dipindah ke tint SHADOW (bukan outline) — screenshot zoom ulang
setelah fix ini membuktikan kontras jauh lebih baik ("Berhitung" sekarang jelas putih-outline
gelap-shadow, bukan menyatu dengan langit).

**Diverifikasi**: headless re-import + semua 6 scene `--quit-after 1` lolos (1 warning leak
`ObjectDB` pre-existing di `feature_hewan`, tidak terkait perubahan ini — sudah ada sebelum sesi
ini, mode guided belum pernah full headless-verified, dicatat di entri animasi §B sebelumnya).
Visual: screenshot `feature_angka` sebelum & sesudah fix outline, zoom ke judul & tombol,
keduanya dikonfirmasi berubah seperti dimaksud (lihat dua paragraf di atas).

**Belum dikerjakan** (di luar scope sesi ini, menunggu giliran): background unik per mini-game
(§2 "Plan Visual Besar" — butuh generate 6 aset baru), papan kayu GameModes (§1 plan yang sama),
transisi iris-wipe (§3 plan yang sama).

## 2026-12-02 — Background unik per mini-game (eksekusi §2 "Plan Visual Besar")

**Konteks**: lanjutan langsung dari entri di atas ("Belum dikerjakan"). 6 modul sebelumnya semua
pakai `home_background.png` yang sama persis — tidak ada isyarat visual modul mana yang sedang
dibuka selain `tint_color` tipis (10% alpha), yang terlalu halus untuk anak 1-5 tahun.

**Aset**: 6 ilustrasi baru digenerate via ChatGPT (pipeline sama seperti aset GUI/HUD sebelumnya
— prompt dari `obsidian-vault/Plan Visual Besar - Board, BG Modul, Transisi.md` §2, gaya flat
children's-book pastel, 16:9, sepertiga bawah sengaja dibuat lebih kosong/tenang untuk tempat
tombol/kartu UI), ditaruh di `features/feature_<modul>/assets/images/bg_<modul>.png`:
`bg_angka.png` (balon angka di langit), `bg_warna.png` (pohon buah + pelangi), `bg_hewan.png`
(peternakan), `bg_musik.png` (langit senja lavender), `bg_mewarnai.png` (sudut melukis taman
bunga), `bg_puzzle.png` (bentuk geometri mengambang).

**Fix mekanisme**: `core/scripts/game_background.gd` — tambah `@export var custom_texture_path:
String = ""`. Di `_ready()`, kalau path diisi DAN filenya ada (`FileAccess.file_exists`), load
itu; kalau tidak, fallback ke `BACKGROUND_TEXTURE` (`home_background.png`) seperti semula. Sengaja
pakai `String` path + file-exists check (pola sama `_apply_home_icon` dkk), bukan `Texture2D`
export langsung — supaya modul yang (hipotetis) belum sempat dapat aset barunya tetap aman
fallback, bukan crash `load()` null. Tiap `feature_*.gd` set `bg.custom_texture_path` sebelum
`add_child(bg)`, persis sebelum/sesudah `bg.tint_color` yang sudah ada — `tint_color` TETAP
dipakai di atas gambar baru (bukan dihapus), jadi 2 isyarat visual (ilustrasi unik + tint warna
modul) jalan bersamaan, bukan saling gantikan.

**Diverifikasi**: `godot --headless --path . --import` — 6 aset baru lolos re-import tanpa error.
Semua 6 scene `--quit-after 1` lolos (`feature_hewan` masih warning resource-leak yang SUDAH
dicatat pre-existing di entri sebelumnya, tidak terkait perubahan ini — pola `load()` yang sama
dipakai di 5 modul lain tanpa warning serupa). Visual: `feature_angka` dicek langsung lewat
screenshot game berjalan (bukan cuma asumsi kode benar) — balon bernomor, awan, bukit hijau pucat
tampil persis seperti aset yang digenerate, menggantikan `home_background.png` lama. 5 modul
lainnya TIDAK sempat dicek visual langsung di sesi ini (percobaan screenshot `feature_hewan`
gagal 2x karena window fokus kalah rebutan dengan aplikasi lain yang sedang aktif dipakai user
secara bersamaan — dihentikan supaya tidak mengganggu, bukan diabaikan) — mekanismenya identik ke
`feature_angka` yang sudah terbukti visual (`custom_texture_path` sama persis, cuma beda nilai
string), jadi risiko rendah, tapi tetap dicatat sebagai belum-diverifikasi-visual, bukan diklaim
selesai 100%.

## 2026-12-02 — Papan kayu GameModes bisa discroll (eksekusi §1 "Plan Visual Besar")

**Konteks**: lanjutan §1 plan yang sama. `GameModes` sebelumnya pakai `UIStyle.make_stage_panel()`
— `PanelContainer` *flat* `StyleBoxFlat` (cream + border tipis), tidak ada tekstur, tidak bisa
discroll. User pilih gaya **kayu** (bukan kertas §1.4) sesuai rekomendasi plan.

**Aset**: 2 file baru via ChatGPT di `core/assets/images/gui/`:
- `board_wood_frame.png` — bingkai 9-slice (diminta 1024x1024, hasil aktual **1254x1254**, pola
  oversize yang sama seperti aset-aset sebelumnya sesi ini). ChatGPT sendiri sempat melaporkan
  "residual pixels along transparent edges" di respons generasinya — **dicek manual lewat
  PowerShell `System.Drawing`** (bukan diterima mentah-mentah): scan grid di area tengah 18%-82%
  kanvas, HASIL: 0 pixel non-transparan ditemukan, interior benar-benar bersih. "Halo" cokelat
  yang sempat kelihatan di lightbox ChatGPT ternyata cuma efek compositing UI dark-mode ChatGPT
  sendiri (glow di belakang elemen transparan), bukan baked ke file PNG asli. Juga diukur tebal
  bingkai asli secara presisi (scan pixel dari tepi kiri sampai alpha jatuh ke 0 di baris tengah):
  bingkai mulai x=16, interior transparan mulai x=117 → tebal ~101px dari total 1254px kanvas.
- `board_wood_fill.png` — tekstur urat kayu tileable (diminta 512x512, hasil 1254x1254 — tidak
  masalah untuk `STRETCH_TILE`, cuma tile sedikit lebih jarang/detail, tidak perlu resize).

**Implementasi**: `UIStyle.make_wood_board(content)` baru (`core/scripts/ui_style.gd`) —
`PanelContainer` shadow transparan (StyleBoxFlat shadow_size, pola sama `make_title_chip`) +
`TextureRect` fill (`STRETCH_TILE`) + `NinePatchRect` frame (`patch_margin_* = 95`, SEDIKIT lebih
kecil dari tebal asli 101px terukur — supaya area "stretch" 9-slice tidak pernah menyenggol lubang
transparan) + `ScrollContainer` vertikal (`horizontal_scroll_mode = DISABLED`) berisi
`MarginContainer` (jarak 40px dari tepi bingkai) membungkus `content`. `make_stage_panel()` lama
TIDAK dihapus — tetap dipakai Home/Settings (konteks beda: GameModes = "mainan fisik di atas
meja", Home/Settings = chrome UI biasa). `scenes/game_modes.gd`: `stage.add_child(cards_row)`
diganti `UIStyle.make_wood_board(cards_row)`, `cards_row` sekarang dibuat duluan baru dibungkus
board (bukan sebaliknya) karena `make_wood_board` butuh `content` sebagai parameter, bukan child
yang ditambah belakangan.

**Diverifikasi**: `godot --headless --path . --import` — 2 aset baru lolos re-import tanpa error.
`godot --headless --path . scenes/GameModes.tscn --quit-after 1` — lolos TANPA warning sama
sekali (lebih bersih dari `feature_hewan` yang punya warning pre-existing tidak terkait). Visual
langsung di Godot TIDAK sempat dilakukan sesi ini — 2x percobaan fokus window gagal karena user
sedang aktif chat di Discord di layar yang sama (window fokus kalah rebutan, bukan bug di kode) —
dihentikan supaya tidak mengganggu, konsisten dengan keputusan yang sama untuk `feature_hewan` di
entri sebelumnya. Patch margin NinePatchRect (95px) dihitung dari pengukuran pixel presisi
(bukan ditebak dari deskripsi prompt 1024px yang ternyata meleset dari hasil aktual 1254px), jadi
risiko salah-crop rendah meski belum dicek visual langsung — tetap dicatat sebagai
belum-diverifikasi-visual, bukan diklaim selesai 100%.

## 2026-12-03 — Transisi "iris wipe" ganti fade rata (eksekusi §3 "Plan Visual Besar")

**Keputusan**: `GameFlow.goto_scene()` (satu-satunya jalur pindah scene, lihat komentar di atas
`const GAMES` di `core/scripts/game_flow.gd`) diganti dari fade hitam rata (`ColorRect.color:a`
0→1→0) jadi "iris wipe": lingkaran **warna aksen modul tujuan** (bukan hitam) yang menutup dari
titik tap lalu membuka lagi setelah scene baru dimuat — lewat shader baru
`core/shaders/iris_wipe.gdshader` (`distance(uv, origin)` vs `radius` animasi, `smoothstep` tepi
halus, `aspect_ratio` dikali ke sumbu X supaya tetap lingkaran bukan elips di layar non-persegi).
Ditambah flourish murah: 5 `star_filled.png` (aset reward yang SUDAH ADA, bukan aset baru)
scatter+fade di titik tap. `accent_color` dialirkan dari pemanggil lewat parameter baru di
`goto_scene`/`start_specific_game`/`start_guided_game`/`_goto_random_game`, dan di
`scenes/game_modes.gd` tiap pemanggilan `start_specific_game` sekarang kirim `accent` modul
tujuan (sebelumnya tidak kirim apa-apa, selalu default SUNSHINE).

**Alasan**: dilaporkan user fade rata "efek transisinya biasa saja" — iris-wipe berwarna aksen
modul kelihatan lebih seperti transisi game sungguhan, bukan loading screen generik, dan warna
aksen jadi penanda visual kecil "kamu menuju modul [X]" sebelum scene-nya kelihatan.

**Debugging headless yang perlu dicatat** (konsisten pola "kritis, verifikasi" sesi ini — JANGAN
asal percaya asumsi sendiri): rencana awal 1 `Tween` tunggal — `tween_property` (tutup) →
`tween_callback` (panggil `change_scene_to_file`) → `tween_property` (buka) — terbukti SELALU
diam tanpa error setelah callback jalan (Tween tidak pernah emit `finished`), ketahuan lewat test
harness headless custom (`_tmp_transition_test.gd`/`.tscn`, scaffolding, SUDAH DIHAPUS sebelum
commit ini) yang memanggil `goto_scene` langsung tanpa perlu window/fokus visual. **Diganti** jadi
2 `Tween` terpisah dengan `change_scene_to_file` dipanggil LANGSUNG di antara 2 `await
tween.finished` — pola ini terbukti lolos sampai tuntas (semua langkah print debug sampai akhir
fungsi, `_busy` kembali `false`).

**Temuan penting lanjutan, BUKAN bug di kode kita**: setelah fix di atas, test harness ternyata
*masih* "macet" — tapi investigasi lanjutan (isolasi sampai ke `get_tree().change_scene_to_file()`
POLOS, tanpa `GameFlow`/`Tween`/shader sama sekali, bahkan ke scene kosong trivial) membuktikan ini
BUKAN bug di `goto_scene` atau shader kita: **`--headless` + argumen scene command-line override +
`change_scene_to_file` di tengah jalan** membuat SEMUA pemrosesan `Timer`/frame lanjutan di
Godot 4.7.2 berhenti total setelah scene berganti, sekalipun scene tujuannya kosong total — limitasi
engine/mode headless itu sendiri, tervalidasi lewat 6+ percobaan isolasi bertahap (lihat transkrip
sesi 2026-12-03 kalau perlu detail tiap langkah). Static scene-load check (`--quit-after 1`, yang
TIDAK pernah mengeksekusi `change_scene_to_file` di runtime) tetap jadi cara verifikasi headless
yang valid untuk perubahan ini — dan itu yang dipakai di bawah.

**Diverifikasi**: `godot --headless --path . --import` bersih. `--quit-after 1` di 10 scene kunci
(`Splash`, `Home`, `GameModes`, `Settings`, 6 `feature_*`) semua lolos tanpa error BARU (1 warning
leaked-ObjectDB pre-existing di `feature_hewan`, tidak terkait perubahan ini). Logika inti
`goto_scene` (Tween radius close→change_scene→Tween radius open, lengkap sampai `_busy=false`)
terverifikasi LEWAT eksekusi nyata di harness headless custom sebelum limitasi engine di atas
ditemukan — bukan cuma dibaca kodenya. Visual langsung di Godot (lihat animasi iris & warna aksen
sungguhan) **TIDAK dilakukan** sesi ini — konsisten alasan sama seperti 2 entri sebelumnya (window
focus kalah rebutan dengan aktivitas desktop user) — tetap dicatat sebagai
belum-diverifikasi-visual, bukan diklaim selesai 100%.

## 2026-12-03 — Bug kritis: radius idle iris-wipe TERBALIK, ketahuan lewat screenshot framebuffer langsung

**Konteks**: user minta verifikasi visual LANGSUNG di Godot (bukan cuma baca kode) untuk cek UI mana
yang tidak cocok. `computer-use` tidak bisa mengenali Godot sebagai app (resolver-nya cuma kenal app
terdaftar/Start Menu, portable exe tidak terdeteksi sama sekali — bukan soal izin, beberapa kali
percobaan `request_access` dengan variasi nama semua gagal di tahap resolusi nama, tidak sampai ke
dialog user). `PrintWindow` (capture window background tanpa foreground) juga dicoba — berhasil
ambil window chrome tapi viewport OpenGL-nya tetap kosong abu-abu (limitasi umum PrintWindow vs
konten GPU-rendered).

**Solusi yang dipakai**: tempel kode debug SEMENTARA (gated marker file `_debug_tour.flag`, tidak
pernah ada di repo asli) di `GameFlow._ready()` yang otomatis `goto_scene` berturut-turut ke semua
scene (Home → GameModes → modal 6 modul → 6 feature game) sambil `get_viewport().get_texture().
get_image().save_png(...)` tiap scene — ini screenshot FRAMEBUFFER ASLI dari dalam engine, bukan
screen-capture OS, jadi SAMA SEKALI tidak butuh window foreground/fokus. Dijalankan lewat instance
Godot baru (windowed biasa, BUKAN `--headless` — raw OpenGL rendering perlu render context asli).
Kode debug ini SUDAH DIHAPUS lagi dari `game_flow.gd` sebelum commit ini (lihat diff — cuma
`_IDLE_OPEN_RADIUS` fix yang tersisa).

**Bug yang ketemu (nyata, bukan cuma teori)**: screenshot `00_home.png` (scene pertama yang pernah
tampil, SEBELUM `goto_scene` pernah dipanggil sekalipun) menunjukkan layar penuh warna solid kuning
(SUNSHINE) — Home sama sekali tidak kelihatan. Root cause: `_ready()` set `radius` awal = `0.0` dengan
asumsi "0 = bersih/tidak menutupi apa pun" — TERBALIK dari math shader
(`core/shaders/iris_wipe.gdshader`): `alpha = smoothstep(radius-edge, radius+edge, distance(uv,
origin))` — di radius≈0, HAMPIR SEMUA titik di layar punya jarak ke origin > radius, jadi
`alpha≈1` di mana-mana = **seluruh layar ketutup warna aksen**, kebalikan dari yang dimaksud. Radius
BESAR (di luar jangkauan layar) yang berarti "terbuka penuh". Ini TIDAK pernah ketahuan dari
`--quit-after 1` (static check) ataupun baca kode manual — cuma kelihatan dari screenshot framebuffer
sungguhan.

**Fix**: tambah `const _IDLE_OPEN_RADIUS := 5.0` (lebih besar dari radius_max manapun yang mungkin
dihitung `_max_iris_radius` untuk aspect ratio manapun), dipakai sebagai nilai awal `radius` di
`_ready()` (ganti dari `0.0`). Sudah diverifikasi ulang lewat tour screenshot yang sama — `00_home.png`
sekarang render normal (Play/Gamemodes/Settings/background penuh), bukan blok kuning.

**Temuan UI lain (dicatat, BELUM diperbaiki — di luar scope modul ini, lihat `docs/ROLES.md`)**:
screenshot `feature_hewan` (2 ronde berbeda, random hewan) menunjukkan label teks jawaban
("Kambing"/"Sapi"/"Kucing", lalu "Kambing"/"Anjing"/"Bebek") TUMPANG TINDIH langsung di atas ikon
hewan di tombol bulat — bukan tersusun ikon-atas/teks-bawah seperti yang kelihatannya dimaksud
(`features/feature_hewan/hewan.gd::_apply_animal_icon`, baris ~186-196: `vertical_icon_alignment =
VERTICAL_ALIGNMENT_TOP` diset tapi Godot `Button` TIDAK otomatis mereservasi ruang vertikal
terpisah untuk ikon vs teks — keduanya tetap dirender di area yang sama/overlap). Bukan bug yang
diperkenalkan sesi ini, dan `feature_hewan` bukan modul yang sedang dikerjakan — dilaporkan ke user,
belum di-fix.

**Diverifikasi**: screenshot framebuffer langsung (lihat di atas) untuk Home (sebelum & sesudah fix),
GameModes, modal 6 modul, dan 6 feature game — semua selain bug di atas terlihat sesuai desain.
`godot --headless --path . --import` + `--quit-after 1` di `Home.tscn`/`GameModes.tscn` tetap bersih
setelah fix.

## 2026-12-03 — Fix overlap label feature_hewan + logo "Wawa" ilustrasi baru

**Fix label/ikon tumpang tindih (`features/feature_hewan/hewan.gd::_apply_animal_icon`)**: root
cause persis seperti dugaan di entri sebelumnya — `Button.icon` + `vertical_icon_alignment =
VERTICAL_ALIGNMENT_TOP` + `button.text` dalam 1 properti Button TIDAK mereservasi ruang vertikal
terpisah untuk icon vs text, keduanya digambar di area yang sama walau icon digeser TOP, text tetap
center di tinggi penuh tombol → tumpang tindih. **Fix**: pecah jadi 2 child `Control` terpisah di
dalam `BigRoundButton` (120×120) — `TextureRect` icon di region atas (offset_top 8 → offset_bottom
76) + `Label` teks di region bawah (offset_top 76 → offset_bottom 116), masing-masing
`mouse_filter = IGNORE` (pola sama `BigRoundButton` sendiri pakai buat bg/shadow) supaya area tetap
jadi hitbox tombol. `button.icon`/`button.text` bawaan tidak dipakai lagi untuk kasus ini.
Diverifikasi lewat screenshot framebuffer langsung (teknik sama entri sebelumnya) — 2 ronde random
berbeda ("Ayam/Sapi/Kucing" dan "Sapi/Kucing/Bebek"), label dan ikon sudah terpisah bersih,
tidak overlap.

**Logo baru `assets/logo_wawa.png`**: user minta logo "lebih bagus", ada tulisan "Wawa" — saran yang
diberikan (dan dipilih user): teks **"Wawa" saja** (bukan "Wawa & Friends" — lebih singkat, konsisten
nama app resmi 2026-11-22, lebih gampang diingat anak kecil, lebih muat di ukuran kecil). Generate via
pipeline ChatGPT yang sama dipakai semua aset sesi ini (prompt pakai bahasa/gaya dari
`docs/STYLE_GUIDE_ILUSTRASI.md` §5.7 "maskot Wawa" + §1 prinsip visual, TAPI sengaja TERMASUK teks di
prompt — beda dari aturan "tidak ada teks" §3 yang berlaku utk aset gameplay, karena ini MEMANG logo)
— hasil: 1 gambar landscape 1672×941, maskot matahari Wawa pose melambai + wordmark bubble-letter
"Wawa" gaya sticker (outline coklat tebal, gradient oranye-kuning), background transparan
**diverifikasi pixel-level** (sample 6 titik tepi/pojok, semua alpha=0 — bukan cuma kelihatan
transparan di preview dark-mode ChatGPT, pola verifikasi sama kasus `board_wood_frame.png` sebelumnya).

Dipasang di 2 tempat (fallback ke treatment lama kalau file tidak ada, supaya tidak crash kalau aset
sengaja dihapus/di-regenerate):
- `scenes/splash.gd`: ganti maskot melambai + `Label` teks polos kode → 1 `TextureRect` logo (custom
  minimum height 340px).
- `scenes/home.gd`: ganti mascot kecil 56px + `UIStyle.make_title_chip("Wawa")` pill kode → 1
  `TextureRect` logo (custom minimum height 72px) — konsisten branding Splash & Home, bukan 2
  treatment beda buat nama yang sama.

**Diverifikasi**: screenshot framebuffer langsung — Splash (logo besar di atas background kuning
solid, sesuai desain lama), Home (logo kecil di atas tombol Play, proporsional, tidak mendominasi).
`godot --headless --path . --import` + `--quit-after 1` di `Splash`/`Home`/`GameModes`/`Hewan` bersih
(1 warning leaked-ObjectDB pre-existing di `Hewan`, sama seperti sebelumnya, tidak terkait perubahan
ini).

---

## 2026-12-03 — Audit visual penuh (cek langsung di Godot semua scene) + restyle `ParentGuide`

**Konteks**: user minta cek ulang langsung di Godot ("pastikan semua UI lain masih oke") setelah
perbaikan hitbox/modal GameModes. Ditemukan plan hitbox/modal/awan-snap (`UIStyle.make_fully_clickable`,
`ModalOverlay`, `add_press_bounce`, fix drift awan `game_background.gd`) TERNYATA SUDAH ter-commit &
ter-push sebelumnya di commit `28e75b4` — diverifikasi lewat `git log`, bukan dikerjakan ulang. Audit
tambahan ke 10 file lain (`settings.gd`, `touch_and_listen.gd`, `parental_gate_dialog.gd`,
`feature_angka/angka.gd`, `feature_hewan/hewan.gd`, `parent_guide.gd`, `feature_mewarnai/mewarnai.gd`,
`star_reward_overlay.gd`, `home.gd`, `splash.gd`) untuk bug class `mouse_filter` yang sama — bersih,
tidak ada temuan baru.

**Tour screenshot framebuffer** ke 11 scene (Home, GameModes, ParentGuide, TouchAndListen, Settings,
+ 6 `feature_*`) ketemu 1 masalah nyata: **`scenes/parent_guide.gd`** ("Panduan Orang Tua") TIDAK
PERNAH kena redesain yang sama dipakai Home/Settings/GameModes — masih `ColorRect` polos +
`CenterContainer`/`PanelContainer`/`Button` tanpa stylebox/tema custom apa pun, jadi kelihatan abu-abu
tema default Godot, beda total dari seluruh app yang sudah pakai `GameBackground` ilustrasi + kartu
CREAM+border SUNSHINE + tombol pil ilustrasi. TouchAndListen yang screenshot-nya kelihatan "kosong"
BUKAN bug — itu memang didesain tap-di-mana-saja tanpa UI (lihat komentar di file), gear exit kecil
tersamar di pojok kanan bawah sudah ada, cuma tidak mencolok (sesuai niat).

**Fix `parent_guide.gd`**: disamakan ke pola `settings.gd` — `GameBackground`, `back_button` pojok kiri
atas (ganti pola lama tombol "Kembali" di dalam scroll), `UIStyle.make_title_chip`, kartu
CREAM+border SUNSHINE. Sempat salah pakai `UIStyle.apply_pill_action` (ukuran TETAP 280×93, didesain
utk label pendek "Aktif"/"Kembali") buat tombol list judul kartu yang PANJANG & variatif dari JSON
("Berhitung (feature_angka)" dkk) — ketahuan lewat screenshot, teks menabrak lengkungan pil. Diganti
`StyleBoxFlat` persegi-rounded biasa, full-width kiri-rata, muat teks sepanjang apa pun.

**Diverifikasi**: screenshot framebuffer — list view (6 baris kartu, teks muat sempurna) & detail view
kartu "Suara Hewan" (tombol "▶ Mulai Main Bareng" di pill aksen, teks pas tanpa klip). Kode debug tour
(di `game_flow.gd` & `parent_guide.gd`) + file `_debug_tour.flag`/`_debug_tour/` dihapus sebelum commit,
`git diff --stat` dicek bersih (cuma `scenes/parent_guide.gd` yang berubah, selain noise `project.godot`
biasa).

---

## 2026-12-03 — Fix `TouchAndListen` ("Sentuh & Dengar" usia 1-2 tahun): gambar tap & maskot celebrate RAKSASA

**Konteks**: user minta coba jalankan tier "Sentuh & Dengar" (usia 1-2 tahun, `scenes/touch_and_listen.gd`)
secara langsung — scene ini sebelumnya cuma kelihatan "kosong" di screenshot tour (memang sesuai desain,
isinya baru muncul setelah tap). Disimulasikan tap lewat debug tour (panggil `_spawn_at()`/`_celebrate()`
langsung, print posisi+ukuran node sungguhan) karena simulasi klik lewat `InputEventMouseButton` tidak
sesederhana navigasi scene biasa.

**Bug ditemukan (BUKAN cuma baca kode — ketahuan dari `print` posisi/ukuran node sungguhan +
screenshot)**: gambar yang muncul waktu tap (`_spawn_at`) dan maskot perayaan tiap 5 tap (`_celebrate`)
render RAKSASA (`pic.size` kebaca `1254x1254`, bukan `180x180` yang diminta) & salah posisi (nongol di
pojok kanan-bawah, bukan di titik tap / tengah layar). **Akar masalah**: kode set `custom_minimum_size`
lalu `size` DULU, baru `expand_mode = EXPAND_IGNORE_SIZE` BELAKANGAN. Default `expand_mode`
(`EXPAND_KEEP_SIZE`) bikin minimum size `TextureRect` = resolusi ASLI file gambar (aset hewan/musik di
app ini di-export tinggi, ~1254x1254px) — `Control.set_size()` meng-clamp nilai yang diminta ke
`max(requested, combined_minimum_size)`, jadi `size=180` kalah sama minimum 1254 yang BELUM di-"matikan"
oleh `expand_mode` karena urutannya salah. Fix: pindahkan `expand_mode` ke SEBELUM
`custom_minimum_size`/`size` di 2 lokasi (`_spawn_at`, `_celebrate`).

**Audit lanjutan** (atas inisiatif sendiri, cek bug class yang sama di file lain yang pakai
`expand_mode`): dicek 10 file lain — TIDAK ada yang reproduksi mekanisme bug yang SAMA (clamp sinkron
lewat `.size =` eksplisit), karena semuanya diatur lewat `Container` (VBoxContainer/CenterContainer)
yang baca state property FINAL di frame layout berikutnya, bukan di tengah eksekusi statement — urutan
assignment dalam 1 fungsi tidak relevan buat kasus itu. Juga dicek klaim terpisah soal
`TextureRect.ignore_texture_size` (dipakai di 2 tempat `game_modes.gd`, properti yang "harusnya" cuma
milik `TextureButton`) — **diverifikasi langsung lewat probe script** (`get_property_list()` +
assignment test): properti itu memang tidak muncul di `get_property_list()`, TAPI assignment-nya tetap
berfungsi (alias kompatibilitas internal Godot) — `expand_mode` benar berubah jadi `EXPAND_IGNORE_SIZE`
dan `combined_minimum_size` benar `132x132`, bukan 1230x1230 (resolusi asli `badge_neutral.png`). Bukan
bug, tidak diubah.

**Diverifikasi**: screenshot framebuffer ulang setelah fix — gambar tap kecil (180px) tepat di titik
sentuh, maskot celebrate (220px) tepat di tengah layar, gerbang PIN orang tua (`ParentalGateDialog`)
muncul normal lewat gear tersamar pojok kanan-bawah. Kode debug (`print`, `_run_debug_tour`,
`_debug_probe.gd`) + `_debug_tour.flag`/`_debug_tour/` dihapus sebelum commit.

---

## 2026-12-04 — Audit simetri/posisi UI penuh: 2 fix (ikon badge off-center, ikon pil "nongol")

**Konteks**: user minta cek ulang semua UI, fokus ke posisi gambar kurang tengah / slot kurang simetris.
Screenshot framebuffer semua scene (Home, GameModes, ParentGuide, Settings, 6 `feature_*`) di-crop-zoom
pakai `System.Drawing` (PowerShell) buat ukur presisi piksel, bukan cuma tebak dari mata.

**Fix 1 — ikon badge "Main Sendiri" tidak center dalam kanvasnya sendiri**:
`core/assets/images/gui/mode_main_sendiri.png` — diukur bounding-box piksel non-transparan: konten
pusat di `(553,631)` padahal kanvas 1254x1254 pusatnya `(627,627)` — offset ~74px ke kiri (margin kiri
11% vs kanan 23%, asimetris). 3 ikon mode lain (`tantangan_harian`, `bareng_ortu`, `jelajah_kreatif`)
DIUKUR JUGA dan ternyata SUDAH center (offset <1%) — kesan "off-center" di screenshot awal buat yang
itu cuma salah baca mata, BUKAN bug (dikoreksi setelah diukur, bukan cuma dipercaya dari screenshot).
**Fix**: geser konten PNG +74px kanan, -4px atas (operasi geser piksel murni lewat `System.Drawing`,
bukan generate ulang asetnya) — hasil ukur ulang: pusat konten jadi tepat `(627,627)`.

**Fix 2 — ikon speaker/info "nongol" keluar lengkungan kiri tombol pil** (`UIStyle.apply_pill_action`,
`core/scripts/ui_style.gd`): kena di SEMUA tombol pil ber-ikon app ini (Settings "Suara"/"Panduan Orang
Tua", `feature_angka` "Sebutkan", `feature_hewan` "Dengar Suaranya"/"Lihat Jawaban"/dll). Akar masalah:
`Button.icon_alignment` default LEFT nempel PERSIS di tepi kiri rect tombol (stylebox `content_margin`
default 0), padahal gambar pil (`pill_action_cream.png`/`pill_action_accent.png`) punya lengkungan
rounded yang masuk ke dalam dari tepi rect — diukur lewat sampling piksel per baris: di pita vertikal
tempat ikon berada, lengkungan masuk ~5-20px (makin ke atas/bawah makin dalam). **Fix**: tambah
`style.content_margin_left = style.content_margin_right = 18.0` di `apply_pill_action` — 1 perbaikan
di 1 tempat otomatis kena ke SEMUA tombol pil ber-ikon di app, teks tombol tanpa ikon (center-aligned)
tidak kegeser karena margin kiri=kanan simetris.

**Scene lain diperiksa, TIDAK ada temuan**: hearts/hati `feature_angka` (jumlah bervariasi 1-5 itu
MEKANIK GAME — jumlah objek yang harus dihitung anak — bukan indikator nyawa yang "kurang", sempat
disalahsangka sebelum baca kode `_render_question()`), balon besar warna-warni di background `feature_angka`
adalah bagian ilustrasi `bg_angka.png` (bukan elemen UI dinamis), swatch warna `feature_warna` & kunci
xylophone `feature_musik` sudah center presisi (diukur), slot vs keping `feature_puzzle` yang kelihatan
"tidak sejajar" (kotak di bawah kotak-kosong TAPI isinya segitiga, dst) itu SENGAJA diacak (gameplay),
bukan bug tata letak.

**Diverifikasi**: `godot --headless --import` (reimport PNG yang diedit) + screenshot framebuffer ulang
— badge "Main Sendiri" & ikon pil Settings sudah benar. Kode debug tour dihapus sebelum commit.

## 2026-12-09 — Hapus confetti bintang di `StarRewardOverlay`, ganti suara + transisi GESER tenang saat auto-lanjut game

User minta: hilangkan bintang yang spawn saat selesai 1 sesi mini-game, ganti suara "berhasil", dan
lanjut ke game berikutnya TANPA efek flash/warna layar penuh — alasan eksplisit: anak kecil tidak boleh
disuguhi stimulus flash/berkedip (risiko kejang foto-sensitif), konsisten dengan prinsip #6 yang SUDAH
ada di `docs/UI_UX_DESIGN.md` sejak awal tapi belum pernah benar-benar diaudit untuk titik ini.

**Root cause 2 lapis yang sebelumnya terjadi tiap selesai 1 sesi mini-game** (baik mode manual maupun
mode "Play acak infinite", jadi berulang terus tiap pindah ke game lain):
1. `StarRewardOverlay._spawn_confetti()` — 60 partikel `CPUParticles2D` tekstur bintang beterbangan,
   `explosiveness = 0.8` (meledak cepat).
2. Diikuti `GameFlow.finish_game_session()` → `goto_scene()` — iris-wipe WARNA SOLID menutup penuh layar
   lalu membuka lagi (+ 5 bintang flourish tambahan dari posisi TAP TERAKHIR yang sudah basi, karena
   transisi ini dipicu otomatis oleh `continued` signal, bukan oleh tap anak sungguhan).

Kombinasi keduanya (partikel ramai + warna layar penuh bergantian cepat, berulang tiap sesi) persis pola
yang prinsip #6 `docs/UI_UX_DESIGN.md` bilang harus dihindari — hanya saja prinsip itu ditulis 2026-11-20
dan baru benar-benar diperiksa ulang terhadap titik SELESAI-MAIN ini sekarang, dipicu laporan user.

**Fix**:
1. `core/scripts/star_reward_overlay.gd`: `_spawn_confetti()` dihapus total. Diganti 1 baris play SFX
   baru `res://core/assets/audio/sfx_success.wav` (no-op aman kalau file belum ada — pola sama seperti
   aset lain di app ini, lihat `docs/ASSET_LIST.md`). Ikon ✓/maskot tetap (scale-in pelan, bukan flash).
2. `core/scripts/game_flow.gd`: `finish_game_session()` dipisah jalurnya dari navigasi biasa — fungsi
   baru `_goto_scene_gentle()` (dipanggil lewat `_go_home_gentle()`/`_goto_random_game_gentle()`) ganti
   iris-wipe dengan transisi GESER: screenshot layar sekarang (`get_viewport().get_texture().get_image()`)
   dipasang sebagai `TextureRect` di atas scene baru yang sudah diganti (`change_scene_to_file`), lalu
   di-tween geser ke kiri (`TRANS_SINE`/`EASE_IN_OUT`, 0.5s) — TIDAK ADA warna layar penuh yang berganti,
   TIDAK ADA partikel. Fungsi `goto_scene()` (iris-wipe) & `_goto_random_game()` (dipakai tombol "▶ Play"
   di Home — tap sungguhan) **TIDAK diubah** — scope perubahan sengaja dibatasi ke titik auto-continue
   saja, karena navigasi yang dipicu tap anak jelas sebab-akibatnya & jarang terjadi berulang cepat,
   beda dari auto-lanjut mode infinite yang bisa terjadi berkali-kali berturutan.

**Verifikasi**: debug-tour (instantiate `StarRewardOverlay` manual + panggil `_goto_random_game_gentle()`
langsung, screenshot 3 titik selama slide) — konfirmasi: overlay cuma ikon+dim backdrop (tanpa partikel),
slide berjalan mulus tanpa frame warna solid/kosong yang kelihatan. Sempat ada bug sendiri saat refactor:
`_goto_random_game()` (dipakai `start_random_game()` tombol Play) sempat KETIMPA nama fungsi baru
`_goto_random_game_gentle()` alih-alih ditambah terpisah — ketahuan langsung lewat `SCRIPT ERROR` saat
run (bukan lolos diam-diam), diperbaiki sebelum lanjut. Diulang juga full 12-scene tour biasa — tidak ada
regresi di scene lain. `sfx_success.wav` dicatat sebagai aset SFX baru yang perlu diproduksi di
`docs/ASSET_LIST.md` (saat ini no-op karena filenya belum ada). Kode debug tour dihapus sebelum commit.

## 2026-12-09 (lanjutan, sesi sama) — Isi placeholder `sfx_success.wav`

User minta file placeholder-nya langsung dibuat (bukan ditinggal kosong sampai Farel produksi aset
asli). Di-generate lewat kode (PowerShell + `System.IO.BinaryWriter`, tulis header+data WAV PCM manual),
BUKAN lewat rekaman/generator audio AI — chime pendek (~0.5 detik) 2 nada naik (C5→G5, overlap dikit
biar nyambung halus) dengan envelope sinus di tiap nada supaya tidak ada klik/pop di awal-akhir. Taruh
di `core/assets/audio/sfx_success.wav`, lalu `godot --headless --path . --import` supaya `.import`-nya
ikut tergenerate (pola sama seperti aset PNG yang diedit manual sebelumnya di sesi ini).

**Diverifikasi**: debug-tour instantiate `StarRewardOverlay` sungguhan (bukan cuma baca kode) — file
berhasil dimuat & dimainkan `SfxService`, tidak ada error. **PENTING**: ini TETAP placeholder sintetis,
bukan aset final — dicatat di `docs/ASSET_LIST.md` sebagai yang WAJIB diganti Farel sebelum rilis, sama
seperti status VO Flite di baris lain.

## 2026-12-09 (lanjutan ke-2, sesi sama) — Perbaikan hitbox kecil & "background lingkaran" di feature_puzzle/musik/hewan

User kirim 3 screenshot (Puzzle, Musik, Hewan) + komplain spesifik: (1) Puzzle — "ada border aneh" +
ukuran kecil sekali; (2) Musik — bilah xilofon yang sudah punya ilustrasi sendiri masih dikasih
background lingkaran custom (warna beda, bentrok); (3) Hewan — tombol pilihan sangat kecil, text
placement jelek. Ditambah arahan umum: jangan pola "background lingkaran custom ganti warna" dipakai
di semua tempat tanpa mikir cocok tidaknya dengan konten ilustrasinya.

**Root cause per kasus (dicek baca kode langsung, bukan tebak)**:
- Puzzle (`puzzle.gd`): `_style_slot_empty` SELALU pasang border kotak rounded INK 3px, termasuk saat
  `slot_image` (ilustrasi outline shape) sudah terpasang — 2 garis tepi tumpang tindih (kotak generik +
  outline gambar). Slot 120px/keping 110px juga di bawah standar hit-area 120-130px yang sudah dipakai
  modul lain.
- Musik (`musik.gd`): bilah xilofon (`bilah_0X_*.png`, sudah berwarna+berbentuk lengkap sendiri — 1 PNG
  per bar) dipasang sebagai `icon` di `BigRoundButton`, yang nambahin lingkaran sticker ber-`accent_color`
  TERPISAH di belakangnya — dobel background, warnanya pun beda dari warna bilah aslinya.
- Hewan (`hewan.gd`, mode Mandiri): pilihan jawaban pakai `BigRoundButton` 120x120 (hardcoded di
  `big_round_button.gd`, tidak bisa di-override pemanggil) dengan icon+label dijejalkan di dalamnya
  (icon 68px tinggi, label font 18px di sisa ruang) — kerasa sempit.

**Fix**:
- `core/scripts/big_round_button.gd`: tambah `@export var button_size` (default tetap 120x120, bisa
  di-override pemanggil SEBELUM node masuk tree) — `_ready()` pakai `button_size`, bukan hardcode lagi.
- `puzzle.gd`: slot 120→160px, keping 110→150px, `DROP_MATCH_RADIUS` 80→100 (ikut lebih longgar sesuai
  elemen yang lebih besar), icon_max_width 88→130. `_style_slot_empty` HANYA pasang border kalau TIDAK
  ada `slot_image` (fallback lama) — kalau ada ilustrasi, outline-nya sendiri sudah cukup.
- `musik.gd`: note button sekarang 2 jalur — kalau gambar bilah ADA, pakai `Button` polos TANPA
  background apa pun (`flat = true`, tanpa child bg/shadow `BigRoundButton`), gambar bilah jadi
  "tombol"-nya sendiri, diperbesar ke 150x260. Fallback teks "♪" (belum ada aset) TETAP pakai
  `BigRoundButton` lama (perlu bentuk+warna buatan karena tidak ada ilustrasi).
- `hewan.gd`: `CHOICE_BUTTON_SIZE` baru 170x170 (pakai `button_size` baru di atas), offset icon/label di
  `_apply_animal_icon` diubah dari pixel tetap jadi proporsional (`size.y * rasio`) supaya ikut kalau
  ukurannya berubah lagi nanti, font label 18→22px.

**Diverifikasi**: debug-tour screenshot 3 scene (Puzzle, Musik, Hewan Mandiri) langsung dari Godot —
border ganda di Puzzle sudah hilang & ukuran jelas lebih besar, bilah Musik tampil sebagai bilah asli
tanpa lingkaran tambahan, tombol Hewan terlihat jauh lebih besar dengan label yang tidak lagi
berdesakan. Tidak ada SCRIPT ERROR baru. Kode debug tour dihapus sebelum commit (`git diff --stat`
nol di `game_flow.gd`).
