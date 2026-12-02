# Plan Visual Besar — Papan GameModes, Background Unik per Modul, Transisi "Juicy"

> Dibuat 2026-12-02 atas permintaan user: "jangan polos" — GameModes butuh papan
> (kayu/kertas) yang bisa discroll, 6 mini-game butuh background unik masing-masing
> (bukan 1 `home_background.png` + tint tipis seperti sekarang), dan transisi antar
> layar jangan cuma fade hitam polos. Dokumen ini PLAN + PROMPT GENERASI LENGKAP —
> implementasi kode menyusul setelah asset jadi & disetujui user.

---

## 0. Kondisi sekarang (baseline, biar jelas apa yang diganti)

- **GameModes** (`scenes/game_modes.gd`): 4 kartu duduk di atas `UIStyle.make_stage_panel()`
  — `PanelContainer` *flat* `StyleBoxFlat` (cream + border tipis warna SUNSHINE). Tidak ada
  tekstur, tidak bisa discroll (nanti kalau nambah kartu/mode, mentok).
- **6 modul** (`feature_angka/warna/hewan/musik/mewarnai/puzzle`): semua pakai
  `GameBackground` yang SAMA (`core/assets/images/home_background.png`, 1 gambar langit+rumput
  generik) + `tint_color` tipis 10% alpha warna aksen modul. Jadi 6 modul kelihatan "itu-itu
  saja", cuma beda warna kabut tipis.
- **Transisi** (`core/scripts/game_flow.gd`): 1 `ColorRect` hitam, fade in 0.15s → ganti scene →
  fade out 0.15s. SAMA untuk semua perpindahan scene, tidak ada bentuk/warna/karakter — ini
  yang dikomplain user "efek transisi biasa saja".

Semua 3 hal ini diperbaiki di plan ini.

---

## 1. GameModes — "Papan Kayu" yang bisa discroll

**Keputusan gaya**: PAPAN KAYU (bukan kertas) — alasan: sudah ada gaya "sticker" (outline
coklat + rim emas, lihat `play_button.png`/`badge_neutral.png`/`card_*.png`) yang match natural
dengan kayu hangat, dan papan kayu terasa lebih "mainan fisik/board game" dibanding kertas yang
gampang kelihatan flat lagi kalau pencahayaan generate-nya rata. (Kalau user tetap mau versi
kertas nanti, tinggal generate ulang §1.2 dengan prompt varian kertas yang juga disediakan di
bawah sebagai cadangan.)

### 1.1 Struktur Godot (ringkas, untuk implementasi nanti)
- Ganti `UIStyle.make_stage_panel()` di `game_modes.gd` jadi 1 `ScrollContainer` (vertikal,
  `horizontal_scroll_mode = SCROLL_MODE_DISABLED`) berisi `NinePatchRect` papan kayu sebagai
  background, dan `cards_row`/konten kartu diletakkan DI ATASNYA (di dalam `MarginContainer` biar
  ada jarak dari tepi papan).
- Papan kayu dibuat 2 aset:
  1. `board_wood_frame.png` — bingkai NinePatchRect (sudut baut/paku tetap, tepi & tengah di-tile)
     — dipasang sebagai border/frame visual di sekeliling area scroll.
  2. `board_wood_fill.png` — tekstur urat kayu **seamless tileable** (kecil, misal 256×256,
     di-tile vertikal via shader/`TextureRect` mode TILE) buat isi area yang discroll, supaya
     scroll panjang tidak terlihat 1 gambar diulang kasar/terpotong di sambungan.
- Efek "papan digantung": tambah sedikit shadow di bawah papan (`StyleBoxFlat.shadow_*` di
  container pembungkus) + 2-4 "paku/baut" kecil di pojok atas papan (bisa bagian dari
  `board_wood_frame.png` sendiri, tidak perlu aset terpisah) kasih kesan fisik, bukan gambar rata.
- Nanti kalau mode/kartu bertambah (>4), scroll otomatis aktif karena tinggi konten > tinggi
  viewport papan — ini alasan utama kenapa diminta "bisa discroll" dari awal, bukan cuma estetika.

### 1.2 Prompt generasi — `board_wood_frame.png` (bingkai papan kayu, 9-slice)

```
Create a children's game UI asset: a wooden picture-frame / cork-board style BORDER FRAME,
seen flat/front-on (no perspective), for a kids' educational mobile app.

Style: warm honey-brown wood with visible soft grain lines, rounded corners (large radius,
~40px at app scale), thick chunky border like a toy puzzle frame — NOT realistic wood photo,
flat sticker-illustration style with soft cel-shading, matching a playful app (think wooden
toy blocks, warm golden-brown #C98A4B to #8B5A2B gradient tones).

Details: 4 small round rivets/bolts (metallic gold, #FFD166) at each corner, very subtle drop
shadow baked in along the inner edge for depth, a soft warm highlight along the top edge.

CRITICAL layout requirement: the CENTER of the image must be a LARGE EMPTY/TRANSPARENT
rectangular area (at least 70% of the canvas, perfectly rectangular with sharp straight edges,
no texture bleeding into it) so it can be used as a 9-slice UI frame — only the border itself
(outer ~15% margin on each side) should have the wood/rivet illustration. Transparent PNG
background outside the frame shape too.

Square canvas, 1024x1024, transparent background (PNG), flat children's-book illustration
style, no text, no characters, no shadows outside the shape.
```

*(Catatan pipeline: ini termasuk kategori prompt "area kosong di tengah" yang di sesi sebelumnya
sering kena bug lubang hitam/halo ChatGPT — kalau itu terjadi lagi, pakai workaround yang sudah
terbukti: retry di conversation BARU, atau post-process `Clean-Interior`/alpha-threshold seperti
`pill_action_cream.png` sebelumnya.)*

### 1.3 Prompt generasi — `board_wood_fill.png` (tekstur kayu seamless, isi area scroll)

```
Create a SEAMLESSLY TILEABLE wood grain texture swatch for a children's game app background.

Style: warm honey/caramel brown wood plank texture (#D9A463 base tone with slightly darker
#B5783A grain streaks), flat illustrated/stylized — NOT photo-realistic — soft and friendly,
subtle horizontal grain lines, very low contrast (this will sit BEHIND colorful UI cards, so
it must stay calm and not busy/noisy).

CRITICAL: the texture must tile seamlessly in all directions — left edge must match right edge
pixel-for-pixel, top edge must match bottom edge, no visible seam when repeated in a grid.

Square canvas, 512x512, no transparency needed (opaque), no text, no border, no vignette,
no characters — pure repeatable background swatch only.
```

### 1.4 (Cadangan, kalau user ganti pikiran ke kertas) — `board_paper_frame.png`

```
Create a children's game UI asset: a kraft-paper cork-board style BORDER FRAME, flat/front-on.

Style: warm cream/kraft paper (#F3E3C3 base) with slightly torn/deckled soft edges (not sharp
rectangle — gentle wavy paper edge), 2-3 small pieces of colorful washi tape (#FF8A65 and
#6FCF97) stuck at the top corners like a bulletin board, very soft paper-grain texture, flat
children's-book illustration style, soft cel shading, subtle warm drop shadow baked in.

CRITICAL layout requirement: same as wood version — center 70% of canvas must be perfectly
empty/transparent rectangular area for 9-slice UI use; only the ~15% outer margin carries the
paper/tape illustration.

Square canvas, 1024x1024, transparent PNG background, no text, no characters.
```

---

## 2. Background unik per mini-game (6 aset baru, 1 per modul)

Semua tetap pakai `GameBackground` scaffolding yang sama (biar awan drift, tint overlay, dll
tetap jalan) — cuma `BACKGROUND_TEXTURE` di tiap `feature_*/*.gd` jadi file **berbeda per
modul**, bukan `home_background.png` bersama lagi. `tint_color` tetap dipasang (10% alpha, warna
aksen modul) di atas background baru ini — bukan dihapus, cuma sekarang jadi "aksen tambahan"
di atas komposisi yang SUDAH relevan ke tema modulnya, bukan satu-satunya pembeda.

Semua prompt di bawah pakai **gaya/aturan konsisten** ini (tempel di awal tiap prompt kalau
generate manual, supaya 6 background se-rasa):

> Flat children's-book illustration style, soft pastel colors, gentle rounded shapes, thick
> soft outlines, warm and inviting (NOT scary, NOT realistic/photo). 16:9 landscape canvas,
> 1920x1080. Keep the BOTTOM THIRD of the image visually calmer/emptier (lighter colors, fewer
> busy details) — UI buttons and cards will sit there. No text, no logos, no characters with
> faces looking directly at camera (keep it as pure environment/scenery, not a cast of
> characters). PNG, no watermark.

### 2.1 `feature_angka` (Belajar Angka) — aksen `#4FC3F7` sky blue
File: `features/feature_angka/assets/images/bg_angka.png`

```
[gaya umum di atas] +

Scene: a dreamy pastel-blue nursery sky meadow for counting/numbers theme. Soft blue sky with
a few fluffy round clouds, and 3-4 large, friendly floating balloons each showing a big soft
numeral (1, 2, 3, 4) in cheerful rounded font, balloons in soft pastel colors (sky blue, mint,
butter yellow, soft coral) with little string trailing down. A gentle grassy hill at the very
bottom edge, pale green, very simple. A few tiny twinkling star shapes scattered in the upper
sky for warmth. Overall feel: calm, counting, floating, light.
```

### 2.2 `feature_warna` (Tebak Warna / buah) — aksen `#FF8A65` coral
File: `features/feature_warna/assets/images/bg_warna.png`

```
[gaya umum di atas] +

Scene: a whimsical rainbow fruit orchard. Soft pastel sky with a gentle rainbow arch in the
upper half. 2-3 stylized fruit trees with round leafy canopies, each tree bearing a few large
oversized colorful fruits matching: a red apple, a purple grape cluster, an orange, a yellow
banana bunch, a blue blueberry, a green melon — spread naturally among the trees, not all on
one tree. Soft green grassy ground at the bottom, simple and calm. Warm cheerful color-mixing
feel, like a candy-colored orchard.
```

### 2.3 `feature_hewan` (Suara Hewan) — aksen `#6FCF97` leaf green
File: `features/feature_hewan/assets/images/bg_hewan.png`

```
[gaya umum di atas] +

Scene: a cheerful pastel farmyard. Soft blue-green sky, a small red-roofed wooden barn silhouette
on the left-mid background (simple, flat, no visible doors/characters), a white picket fence
running along the lower-middle area, a big soft sun in the upper corner, rolling green pasture
hills at the bottom. A few simple paw-print or hoof-print decorative shapes subtly scattered on
the grass (very light, decorative only). Warm, pastoral, cozy farm feeling — no actual animal
characters in the background itself (animals are separate sprites added by the game).
```

### 2.4 `feature_musik` (Alat Musik / bilah nada) — aksen `#B39DDB` lavender
File: `features/feature_musik/assets/images/bg_musik.png`

```
[gaya umum di atas] +

Scene: a dreamy twilight "cloud stage" for a music game. Soft lavender-purple sky gradient
(lighter purple top, soft pink-lavender near horizon), a few fluffy clouds shaped vaguely like
a stage platform in the mid-ground, floating musical notes (quarter notes, eighth notes) in
soft white/cream scattered gently across the upper sky like stars, a soft glowing crescent moon
in one corner. Bottom area: soft pale lavender mist, calm and simple. Overall feel: magical,
musical, cozy bedtime-concert mood.
```

### 2.5 `feature_mewarnai` (Mewarnai) — aksen `#F48FB1` pink
File: `features/feature_mewarnai/assets/images/bg_mewarnai.png`

```
[gaya umum di atas] +

Scene: a soft pastel flower-garden art corner. Pale pink sky, a simple wooden easel/art-table
silhouette off to one side (simple shapes only, no characters), a few oversized stylized
flowers (matching a simple round blossom look) and 2-3 butterflies gently scattered in the sky,
a paint-palette-shaped cloud or two with soft dabs of color (pink, yellow, mint) for whimsy.
Soft green-pink meadow ground at the bottom, kept simple and calm. Overall feel: creative,
gentle, blooming.
```

### 2.6 `feature_puzzle` (Puzzle Bentuk) — aksen `#4DB6AC` teal
File: `features/feature_puzzle/assets/images/bg_puzzle.png`

```
[gaya umum di atas] +

Scene: a playful pastel-teal "shape workshop" sky. Soft teal-turquoise gradient sky, several
large soft floating geometric shapes (a circle, a square, a triangle) rendered as big gentle
3D-ish toy blocks drifting in the upper half like balloons, in soft complementary pastel colors
(coral, butter yellow, mint) with the teal sky behind them. Simple pale sandy/teal ground strip
at the very bottom, calm and uncluttered. Overall feel: playful, geometric, buoyant.
```

### 2.7 Checklist konsistensi sebelum pakai hasil generate
- [ ] Rasio 16:9 asli (jangan di-crop ke rasio lain) — biar `STRETCH_KEEP_ASPECT_COVERED` yang
      sudah ada di `GameBackground` tidak memotong komposisi penting.
- [ ] 1/3 bawah memang lebih "lega" (bukan padat detail) — cek visual sebelum dipakai, karena
      kartu/tombol UI modul akan duduk di sana.
- [ ] Palet warna tidak bentrok terlalu keras sama `tint_color` aksen modul (karena tint tetap
      dipasang tipis di atasnya).
- [ ] Tidak ada teks/watermark/karakter wajah besar yang mengalihkan fokus dari konten utama.

---

## 3. Transisi antar layar — ganti dari fade hitam polos

Current state (`game_flow.gd`): 1 fade hitam 0.15s in/out, SAMA untuk semua perpindahan. Ini yang
dirasa "biasa saja". Plan ganti ke **iris/circle-wipe berwarna aksen tujuan**, + 1 flourish
partikel bintang kecil di titik tap — bukan aset gambar baru yang besar, murni dari shader +
aset yang SUDAH ADA (`star_filled.png` reward).

### 3.1 Mekanisme (ringkas, untuk implementasi nanti — tidak perlu generate asset baru di sini)
- Ganti `ColorRect` fade polos jadi `ColorRect` + `ShaderMaterial` radial-mask (iris wipe):
  shader sederhana pakai `SCREEN_UV` jarak dari titik tengah (atau dari posisi tombol yang
  ditekan, dikirim sebagai uniform `origin`), warna lingkaran = `accent` tujuan (bukan hitam
  polos) → scene baru "muncul dari dalam lingkaran yang membesar", bukan fade rata.
- `GameFlow.goto_scene()` ditambah parameter opsional `accent_color: Color` (default
  `AppColors.SUNSHINE`) — tiap pemanggil (termasuk `_make_mode_card`/`_make_module_tile` di
  `game_modes.gd`) kirim `_accent_for(kind)` modul tujuan, supaya warna wipe terasa "milik" modul
  yang dibuka, konsisten sama pola "tema ikut diwarnai" yang sudah ada.
- Flourish tambahan (opsional, murah): spawn 4-6 `star_filled.png` kecil sebagai `Sprite2D`
  sekali pakai di titik tap, langsung scatter+fade out 0.3s bersamaan wipe mulai — pakai
  `UIStyle.add_press_bounce` sebagai referensi pola tween yang sudah established, bukan sistem
  particle baru yang berat.
- Durasi total transisi dinaikkan sedikit (0.15s → ~0.35-0.45s total) supaya gerakan iris
  kelihatan, tapi TETAP singkat (anak kecil, jangan sampai terasa lambat/nunggu).

### 3.2 Kenapa ini, bukan aset gambar transisi besar
Transisi butuh terasa RINGAN & cepat tiap kali (dipicu puluhan kali per sesi main) — aset
gambar/video overlay besar akan berat & justru bikin app terasa lamban. Shader + partikel kecil
dari aset yang sudah ada = "lebih bagus" tanpa menambah beban loading atau butuh generate ulang
tiap kali style berubah.

---

## 4. Ringkasan aset baru yang perlu digenerate (urutan prioritas disarankan)

| # | File | Prioritas | Alasan urutan |
|---|------|-----------|----------------|
| 1 | `core/assets/images/gui/board_wood_frame.png` | Tinggi | GameModes paling sering dibuka (hub utama), bug "polos" paling kentara di sini |
| 2 | `core/assets/images/gui/board_wood_fill.png` | Tinggi | Pasangan #1, wajib sepasang |
| 3-8 | `bg_angka.png` / `bg_warna.png` / `bg_hewan.png` / `bg_musik.png` / `bg_mewarnai.png` / `bg_puzzle.png` | Menengah | 6 modul, bisa 1-2 per sesi generate (pola sama sesi lalu — 1 asset per retry/crop) |
| — | Shader iris-wipe | Menengah (kode, bukan generate ChatGPT) | Tidak butuh aset gambar, tinggal ditulis |

**Catatan scope `CLAUDE.md`**: §1-2 (papan GameModes) & §3 (transisi/`game_flow.gd`) menyentuh
file INTI (`scenes/game_modes.gd`, `core/scripts/*`) yang lintas-modul — sesuai
`docs/ROLES.md`/`docs/ARCHITECTURE.md` biasanya ini wilayah developer inti, bukan 1 modul
`feature_*` tertentu. §2 (6 background) masing-masing HANYA menyentuh folder
`features/feature_xxx/assets/images/` modul terkait + 1 baris path di `feature_xxx/xxx.gd` —
aman sesuai batas modul per-modul kalau suatu saat dikerjakan developer modul masing-masing,
bukan cuma 1 orang lintas semua modul.

## 5. Langkah selanjutnya
1. User pilih: papan **kayu** (default rencana ini) atau **kertas** (§1.4) — atau generate
   KEDUANYA dan bandingkan baru pilih.
2. Generate aset sesuai urutan §4, lewat pipeline yang sudah terbukti sesi-sesi sebelumnya
   (ChatGPT conversation BARU per aset → download via Claude-in-Chrome → PowerShell cleanup
   alpha-threshold/crop kalau perlu → taruh di path yang ditentukan di atas).
3. Setelah semua aset siap: implementasi kode (`ScrollContainer`+`NinePatchRect` papan,
   ganti `BACKGROUND_TEXTURE` per modul, shader iris-wipe di `game_flow.gd`) — PR/commit
   terpisah per bagian supaya mudah di-review & rollback kalau salah satu kurang pas.
4. Verifikasi headless (`godot --headless --import` + scene check) + cek visual manual di Godot
   sebelum push, seperti pola sesi-sesi sebelumnya.
