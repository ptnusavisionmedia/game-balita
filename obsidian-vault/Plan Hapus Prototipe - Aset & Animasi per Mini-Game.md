# Plan: Hapus Semua Kode Gambar Prototipe → Ganti Aset ChatGPT + List Animasi per Game

> Dibuat 2026-12-02. Permintaan user: hilangkan SEMUA kode yang menggambar bentuk
> prototipe (`draw_circle`/`StyleBoxFlat` bulat polos/dll — sisa dari sebelum ada
> image-gen, lihat `obsidian-vault/Decisions Log.md` 2026-11-20), ganti semua
> dengan aset ilustrasi asli dari ChatGPT. Plus: list lengkap game apa yang masih
> butuh ANIMASI (bukan cuma gambar statis) ditambah.
>
> Dokumen ini hasil AUDIT KODE LANGSUNG (baca file satu-satu), bukan tebakan —
> tiap temuan menyebut file & baris/fungsi persisnya.

---

## A. Kode "prototipe bentuk" yang ditemukan — HARUS dihapus/diganti

| # | File | Fungsi | Apa yang digambar sekarang | Dipakai di mana | Ganti dengan |
|---|------|--------|------------------------------|------------------|----------------|
| 1 | `core/scripts/module_icon.gd` | `_draw()` + `_draw_angka/_draw_warna/_draw_hewan/_draw_musik/_draw_mewarnai/_draw_puzzle` | **`draw_circle`/`draw_rect` manual** — titik-titik, muka bulat 2 telinga, not musik, krayon kotak, grid 2x2 — SECARA EKSPLISIT dikomentari sebagai "placeholder ... sampai Asset 1 kirim ilustrasi final" | Ikon 96×96 di 6 kartu modul grid "Main Sendiri" (`game_modes.gd::_make_module_tile`) | 6 file ikon asli (§C.1) — `ModuleIcon` (seluruh `class_name`+`_draw`) **DIHAPUS TOTAL**, diganti `TextureRect` biasa seperti badge lain |
| 2 | `core/scripts/big_round_button.gd` | `_ready()` | `StyleBoxFlat` bulat POLOS (`set_corner_radius_all(999)`, warna solid `accent_color`) — tombol pilihan jawaban | `feature_angka`, `feature_warna`, `feature_hewan`, `feature_musik` (SEMUA tombol pilihan kuis & nada) | Asset `button_circle_action.png` (netral, sticker-style) dipasang via `StyleBoxTexture` + `modulate = accent_color` (pola sama `badge_neutral.png`) — §C.2 |
| 3 | `features/feature_warna/warna.gd` | `_reference_circle` (`ColorRect`) | Kotak `ColorRect` dibulatkan **cuma lewat ukuran**, sebenarnya kotak persegi polos (tidak ada corner radius sama sekali — bug kecil tambahan: ini bahkan bukan lingkaran visual) | Acuan warna yang harus dicari anak, tampil besar di tengah tiap soal | Asset `color_blob_frame.png` (bentuk tetesan cat/blob, outline sticker) + `modulate` warna target — §C.3 |
| 4 | `features/feature_mewarnai/mewarnai.gd` | `_make_palette_swatch()` | `StyleBoxFlat` bulat polos (sama pola #2) buat 6 swatch warna di palet | Baris palet warna di bawah kanvas mewarnai | Asset SAMA `color_blob_frame.png` (#C.3) + `modulate`, ditambah border/ring highlight saat aktif (lihat §B.5 — ini juga ketemu bug UX: TIDAK ADA indikator warna yang sedang aktif sama sekali) |
| 5 | `features/feature_mewarnai/mewarnai.gd` | `_make_rect_area_button()` + `_set_rect_button_color()` | Kotak warna polos posisi manual — **fallback lama**, cuma aktif kalau `mewarnai_data.json` belum punya field `"mask"` | Area yang diwarnai, HANYA kalau data belum pakai mask art | Sudah tidak aktif (data rabbit/flower/butterfly SUDAH pakai mask asli) — tetap **hapus fungsi fallback-nya** sekalian (dead code sumber kebingungan), bukan generate asset baru |
| 6 | `features/feature_puzzle/puzzle.gd` | `_style_piece/_style_slot_empty/_style_slot_filled` | Kotak warna polos bersudut — **fallback**, aktif kalau `_has_shape_images == false` | Keping/slot puzzle, HANYA kalau data belum punya `shape_image` | Data sekarang SUDAH punya `shape_circle/square/triangle.png` + `slot_*.png` (3 bentuk) — fallback sudah tidak aktif, tapi variasi bentuk masih cuma 3; §B.6 usul tambah bentuk (bintang/hati/hexagon) biar tidak itu-itu saja |
| 7 | `core/scripts/star_reward_overlay.gd` | `_spawn_confetti()` | `CPUParticles2D` TANPA `texture` diset → Godot render default-nya kotak kecil solid, bukan bentuk apa pun yang didesain | Overlay perayaan di akhir SETIAP sesi, 6 modul | Set `confetti.texture = load("res://core/assets/images/decor/confetti_star.png")` — §C.4 |
| 8 | `scenes/game_modes.gd` | `_make_module_tile()` → `label_chip` | `StyleBoxFlat` pill solid warna aksen (`corner_radius_all(999)`) buat label nama modul | Label di bawah `ModuleIcon` tiap kartu modul | Ini CHROME UI (bukan ilustrasi game), boleh TETAP kode — tapi dicatat di sini karena masih "flat" juga; opsional upgrade nanti pakai `pill_action_cream.png` style kalau user mau konsistensi total |

**Ringkasan**: #1 dan #2 adalah yang PALING KENTARA ("seperti circle dll" yang user maksud) —
dipakai di SEMUA 6 mini-game, bukan cuma 1 tempat. #3/#4 satu pola yang sama (lingkaran warna
polos). #5/#6 sebenarnya sudah tidak aktif (dead code fallback), tinggal dihapus bersih. #7
bukan "circle" tapi sama-sama "bukan ilustrasi asli". #8 opsional, bukan prioritas.

---

## B. List per-game: ASET gambar + ANIMASI yang masih dibutuhkan

### B.1 `feature_angka` (Berhitung)
- **Aset**: sudah OK — `hati.png` (hitung), angka cuma teks di tombol (tidak butuh ilustrasi,
  angka SEBAGAI TEKS itu memang tujuannya, bukan placeholder). Cuma butuh `button_circle_action.png`
  (#A.2, shared) dan `ModuleIcon` angka (#A.1, shared).
- **Animasi yang BELUM ADA** (statis/instan sekarang):
  1. Hati muncul SEKALIGUS semua tiap soal baru (`_render_question`) — harusnya muncul SATU-SATU
     berurutan (pop-in bertahap ~0.1s antar hati) biar motion-nya bantu anak ikut menghitung.
  2. Tombol pilihan benar: cuma ganti soal langsung, tidak ada feedback visual "pop"/"bounce"
     sebelum soal berikutnya muncul.
  3. Tombol pilihan salah: cuma SFX, tombolnya sendiri diam — tambah shake kecil (horizontal
     wiggle 0.2s) di tombol yang salah ditekan.

### B.2 `feature_warna` (Cocokkan Warna)
- **Aset**: 6 buah (apel/anggur/blueberry/jeruk/melon/pisang) sudah ada ilustrasi asli — OK.
  Butuh `color_blob_frame.png` (#A.3) ganti `_reference_circle`.
- **Animasi yang BELUM ADA**:
  1. `_reference_circle` ganti warna INSTAN tiap soal baru — tambah scale-in bounce (0→1,
     `TRANS_BACK`) tiap kali warna acuan baru muncul, biar terasa "disajikan", bukan tiba-tiba ganti.
  2. Sama seperti angka: tombol benar tanpa feedback visual sebelum pindah soal.

### B.3 `feature_hewan` (Suara Hewan)
- **Aset**: 6 hewan (anjing/ayam/bebek/kambing/kucing/sapi) sudah ada ilustrasi — OK.
- **Animasi yang BELUM ADA**:
  1. Mode "Bareng Orang Tua": `_render_guided_current()` langsung `.visible = true/false` swap
     antara `_reveal_icon` (teks "？") dan `_reveal_image` — INSTAN, tidak ada transisi. Tambah
     crossfade (`modulate:a` tween 0→1, ~0.25s) + scale-in kecil pas gambar jawaban muncul, biar
     "reveal" terasa seperti momen, bukan cut tiba-tiba.
  2. Mode Mandiri: sama seperti angka/warna, tombol benar tanpa feedback sebelum lanjut.

### B.4 `feature_musik` (Main Musik)
- **Aset**: 6 bilah nada (`bilah_01_do.png`…`bilah_06_la.png`) sudah ada — OK.
- **Animasi yang BELUM ADA** (paling "diam" dari semua modul — cuma SFX, visual nol):
  1. Tiap `_on_note_pressed`: bilah yang ditekan HARUS "bergoyang"/bounce (scale 1→1.15→1,
     ~0.15s, `TRANS_ELASTIC` biar kesannya kayak dipukul/digetar) — sekarang nada keluar tapi
     bilahnya diam total, tidak terasa seperti alat musik yang dimainkan.
  2. Tambah glow/highlight sebentar (modulate flash lebih terang) bersamaan goyangan di atas.

### B.5 `feature_mewarnai` (Mewarnai)
- **Aset**: 3 gambar (rabbit/flower/butterfly) lineart+mask sudah lengkap — OK. Butuh
  `color_blob_frame.png` (#A.3/4, shared sama warna).
- **Bug UX ditemukan + Animasi yang BELUM ADA**:
  1. **Tidak ada indikator warna aktif** — `_make_palette_swatch` cuma `pressed.connect` ganti
     `_active_color` internal, TIDAK ADA tanda visual swatch mana yang sedang dipilih. Anak/ortu
     tidak tahu warna mana yang aktif sampai coba tap area. Perlu: ring/border highlight (scale
     up + border emas) di swatch yang sedang aktif, pindah tiap ganti pilihan.
  2. `_on_area_pressed`: `button.modulate = _active_color` INSTAN (langsung ganti warna, tidak
     ada transisi) — tambah tween singkat (`modulate` 0.15-0.2s) + sedikit "pop" scale biar
     terasa seperti "dicat", bukan di-swap.

### B.6 `feature_puzzle` (Susun Puzzle)
- **Aset**: 3 bentuk (circle/square/triangle) + versi slot sudah ada — OK, tapi cuma 3 variasi,
  terasa sedikit kalau user mau "banyak ide asset" — usul tambah 2-3 bentuk baru (bintang, hati,
  hexagon) sebagai konten baru, bukan ganti yang sudah ada.
- **Animasi**: drag manual + tween snap-to-slot SUDAH ADA (`_place_piece`) — relatif paling
  "hidup" dari semua modul. Yang masih kurang:
  1. Saat keping pas nempel di slot (`_place_piece`): cuma tween posisi + SFX, tidak ada
     flourish (mis. kedip/sparkle kecil, atau scale "pop" sesaat) — tambah sedikit feedback ekstra
     biar momen "cocok" lebih terasa dari sekadar "SFX + diam di tempat".

### B.7 Shared / lintas-modul
1. `StarRewardOverlay`: confetti pakai texture baru (§A.7/§C.4) — bentuk partikel saat ini
   kotak default Godot, tidak match gaya ilustrasi sticker yang sudah dibangun.
2. Transisi antar scene (fade hitam polos `game_flow.gd`) — SUDAH direncanakan di
   [Plan Visual Besar](Plan%20Visual%20Besar%20-%20Board%2C%20BG%20Modul%2C%20Transisi.md) §3,
   TIDAK diulang di sini (user minta "hilangkan efek circle dll", iris-wipe di plan lain itu
   JUSTRU ide aset/shader baru pengganti fade polos, bukan prototipe yang mau dihapus — kalau
   user mau itu juga dibatalkan/diganti pendekatan lain, konfirmasi dulu sebelum lanjut).

---

## C. Prompt generasi ChatGPT — aset baru yang menggantikan kode prototipe

Semua prompt pakai gaya umum yang SAMA dengan aset sesi-sesi sebelumnya (`play_button.png`,
`badge_neutral.png`, dll) supaya konsisten — tempel baris ini di awal tiap prompt:

> Flat children's sticker illustration style, soft cel-shading, thick warm brown outline,
> gold/cream rim accents, playful and chunky (like a wooden toy), NOT flat vector/corporate,
> NOT photo-realistic. Transparent PNG background, no text, no watermark, 1:1 square canvas
> unless stated otherwise.

### C.1 — 6 ikon modul pengganti `ModuleIcon` (`core/assets/images/gui/`)
Ukuran 512×512 tiap file, transparent background, dipakai di `TextureRect` 96×96 (jadi harus
jelas/simpel walau diperkecil — hindari detail terlalu kecil).

```
module_icon_angka.png
[gaya umum] + Subject: three chunky soft numbered blocks "1" "2" "3" stacked playfully at
slight angles, pastel sky-blue (#4FC3F7) and cream tones, like wooden counting blocks.

module_icon_warna.png
[gaya umum] + Subject: 3-4 overlapping paint drop/blob shapes in different candy colors
(coral, mint, butter yellow) splashed playfully together, like a mini rainbow paint splat.

module_icon_hewan.png
[gaya umum] + Subject: one cute simple animal face (round head, two ears, big friendly eyes,
small smile) in soft leaf-green (#6FCF97) tones — generic cute "pet" face, not a specific
species, so it reads as "animals" broadly.

module_icon_musik.png
[gaya umum] + Subject: one chunky xylophone bar with a small mallet resting on it, soft
lavender-purple (#B39DDB) tones, maybe 1-2 small floating music notes beside it.

module_icon_mewarnai.png
[gaya umum] + Subject: a small paint palette with 3 dabs of color (pink, yellow, mint) and
one chunky paintbrush crossing over it, soft pink (#F48FB1) accent tones.

module_icon_puzzle.png
[gaya umum] + Subject: 2 interlocking jigsaw puzzle pieces, one teal (#4DB6AC) one cream,
slightly offset/playful angle, chunky rounded puzzle-piece shape.
```

### C.2 — `button_circle_action.png` (pengganti `BigRoundButton` flat circle)
File: `core/assets/images/gui/button_circle_action.png`

```
[gaya umum] + Create a large circular ACTION BUTTON base (not a decorative badge — this is a
real tappable game button, so make it read as more "pressable"/chunky than a thin badge):
cream/off-white fill, thick warm-brown outline, a bold gold rim ring with visible bevel
highlight along the top-inner edge (like a glossy toy button), a soft drop shadow baked in
underneath for a "lifted" 3D feel, one small white highlight dot in the upper-left for shine.
Center must stay plain/empty (flat cream) so an icon or number can be placed on top of it by
the app. Square canvas 1024x1024, transparent background outside the circle.
```

### C.3 — `color_blob_frame.png` (pengganti `_reference_circle` ColorRect + palette swatch)
File: `core/assets/images/gui/color_blob_frame.png`

```
[gaya umum] + Create a cheerful paint-drop / blob shape (like a rounded teardrop or paint
splotch, NOT a perfect circle — slightly organic/wobbly edge for a "paint" feel), cream/white
fill with a thick warm-brown outline and a small glossy highlight dot, flat sticker style.
The whole shape should read clearly even at small size (this will be shown both large as a
"reference color" card and small as a palette swatch). Center must be plain/empty white so the
app can tint it with any color via multiply blend. Square canvas 800x800, transparent
background, no text.
```

### C.4 — `confetti_star.png` (pengganti partikel kotak default `StarRewardOverlay`)
File: `core/assets/images/decor/confetti_star.png`

```
[gaya umum tapi LEBIH SEDERHANA — ini partikel kecil, dilihat sekilas saat animasi, BUKAN UI
utama] + A single small chunky 4-point sparkle/star shape, flat solid gold (#FFD166) fill with
a thin soft white outline, no gradient, no shadow — simple enough to read clearly at ~16-24px
when scattered as a particle effect. Square canvas 128x128, transparent background.
```

### C.5 — (Opsional, §B.6) 3 bentuk puzzle tambahan
Kalau mau nambah variasi puzzle, generate dengan prompt sama seperti `shape_circle.png`/
`shape_square.png`/`shape_triangle.png` yang sudah ada (buka file itu dulu buat samakan gaya
persis), subjek diganti: bintang (star), hati (heart), segi-enam (hexagon) — masing-masing versi
"piece" (isi solid warna) + versi "slot" (outline kosong), total 6 file baru.

---

## D. Urutan kerja disarankan

1. **Hapus dulu kode mati** (§A.5, §A.6 fallback yang sudah tidak terpakai) — 0 aset butuh
   digenerate buat langkah ini, langsung edit kode, aman & cepat.
2. **Generate §C.1 (6 ikon modul)** — ganti `ModuleIcon`, dampaknya paling kelihatan (dipakai di
   grid "Main Sendiri") dan `class_name ModuleIcon` beserta `_draw()`-nya baru benar-benar bisa
   dihapus total setelah 6 file ini siap.
3. **Generate §C.2 (`button_circle_action.png`)** — dampak ke SEMUA 4 modul kuis sekaligus
   (angka/warna/hewan/musik), prioritas tinggi karena ini yang paling "polos" dirasakan di
   paling banyak tempat.
4. **Generate §C.3 (`color_blob_frame.png`)** — dampak ke warna + mewarnai.
5. **Generate §C.4 (`confetti_star.png`)** — kecil, cepat, dampak ke overlay reward semua modul.
6. **Implementasi animasi §B.1-B.7** — kode Tween, TIDAK butuh generate asset tambahan, bisa
   paralel/sesudah aset di atas selesai dipasang.
7. (Opsional) §C.5 — 3 bentuk puzzle baru, kalau user mau nambah variasi konten sekalian.
8. Tiap tahap: `godot --headless --import` + cek scene, lalu commit & push (standing instruction
   repo ini), update `obsidian-vault/Decisions Log.md` 1 entri per perubahan besar.
