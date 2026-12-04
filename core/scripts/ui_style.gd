class_name UIStyle
extends RefCounted
## Helper styling untuk komponen GUI/HUD dari paket `Wawa_GUI_HUD_Pack.zip`
## (2026-11-22) — lihat docs/STYLE_GUIDE_GUI_HUD.md §2 untuk token ukuran
## (`icon.s`, `pill.action`) dan docs/ASSET_LIST.md untuk lokasi file.
##
## Ditaruh di `core/scripts/` (bukan `feature_*`) supaya aman dipakai
## lintas modul tanpa melanggar aturan "feature tidak boleh depend
## feature lain" di docs/ARCHITECTURE.md — sama posisinya dengan
## `AppColors`/`BigRoundButton`/`GameBackground`.

const PILL_ACTION_CREAM := "res://core/assets/images/gui/pill_action_cream.png"
const PILL_ACTION_ACCENT := "res://core/assets/images/gui/pill_action_accent.png"
const PILL_ACTION_SIZE := Vector2(280, 93)  # token `pill.action`, rasio 3:1

## Update 2026-11-29 (dilaporkan user: "polos lingkaran" — bandingkan ke
## `play_button.png`): `button_circle_neutral.png` lama diganti
## `icon_frame.png` (gaya sticker sama: outline coklat + rim emas +
## highlight dot), dipakai di SEMUA tombol ikon bulat (gear settings,
## panah kembali, rumah darurat, info) lewat `apply_icon_frame` di bawah.
const CIRCLE_FRAME := "res://core/assets/images/gui/icon_frame.png"
const ICON_S_SIZE := 88.0  # token `icon.s`


## Fix bug 2026-11-22: kalau cuma "font_color" yang di-override, tema
## default Godot tetap pakai font_hover_color sendiri (seringnya putih)
## — teks hilang begitu di-hover di atas background terang. Set semua
## state sekaligus. Dipindah dari `scenes/home.gd` (dulu method privat
## di sana) supaya dipakai ulang semua tombol pil, bukan cuma 2 tombol
## Home.
static func apply_ink_text_color(button: Button) -> void:
	for state in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color"]:
		button.add_theme_color_override(state, AppColors.INK)


## Pasang gaya "pill.action" (token 280x93, rasio 3:1) — pengganti
## tombol default Godot yang generik di "Kembali"/"Dengar Suaranya"/
## "Lihat Jawaban"/dll. `accent = true` pakai varian kuning (buat aksi
## yang perlu lebih menonjol). Fallback: kalau file belum ada, tombol
## tetap jalan normal (gaya default Godot), cuma tanpa gambar pil.
static func apply_pill_action(button: Button, accent: bool = false) -> void:
	button.custom_minimum_size = PILL_ACTION_SIZE
	button.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	apply_ink_text_color(button)
	var texture_path := PILL_ACTION_ACCENT if accent else PILL_ACTION_CREAM
	if FileAccess.file_exists(texture_path):
		var style := StyleBoxTexture.new()
		style.texture = load(texture_path)
		# Fix bug 2026-12-04 (ketahuan lewat screenshot framebuffer + crop
		# zoom langsung, bukan cuma baca kode): tombol pil BER-IKON (speaker
		# "Suara", info "Panduan Orang Tua", dkk) ikonnya kelihatan "nongol"
		# keluar lengkungan kiri pil — `Button.icon_alignment` default LEFT
		# menempel PERSIS di tepi kiri rect tombol (content_margin stylebox
		# default 0), padahal gambar pil sendiri punya lengkungan rounded
		# yang masuk ke dalam dari tepi rect itu. Kasih content margin biar
		# ikon (dan teks pendamping) ketarik masuk, aman dari lengkungan —
		# margin kiri/kanan SAMA biar teks tombol TANPA ikon (center-aligned,
		# "Aktif"/"Lihat"/"Kembali") tetap simetris, tidak kegeser.
		style.content_margin_left = 18.0
		style.content_margin_right = 18.0
		for state in ["normal", "hover", "pressed", "focus"]:
			button.add_theme_stylebox_override(state, style)


## Pasang bingkai bulat netral (token `icon.s`, 88x88) di belakang tombol
## ikon (home darurat, gear settings, panah kembali, tutup dialog).
## Dipanggil SEBELUM set `button.icon`/`expand_icon` sendiri oleh caller
## (fungsi ini cuma urus background + ukuran, bukan ikonnya).
##
## Fix bug 2026-11-26 (dilaporkan user, screenshot GameModes): ikon panah
## kembali kelihatan "keluar dari lingkaran" — bukan `expand_icon`/
## `icon_max_width` (sudah benar), tapi default `Button.icon_alignment`
## Godot 4 adalah LEFT (bukan CENTER kayak teks), jadi tombol ikon-saja
## (tanpa teks) kegeser ikonnya ke sisi kiri area konten, bukan di
## tengah lingkaran — kelihatan jelas di ikon panjang (panah), nyaris
## tak kelihatan di ikon simetris (rumah/gear/centang) jadi lolos tanpa
## dilaporkan sebelumnya. Paksa CENTER di sini supaya semua tombol ikon
## bulat yang pakai helper ini otomatis kena fix-nya, bukan cuma panah.
static func apply_icon_frame(button: Button, diameter: float = ICON_S_SIZE) -> void:
	button.custom_minimum_size = Vector2(diameter, diameter)
	button.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
	button.vertical_icon_alignment = VERTICAL_ALIGNMENT_CENTER
	button.alignment = HORIZONTAL_ALIGNMENT_CENTER
	if FileAccess.file_exists(CIRCLE_FRAME):
		var style := StyleBoxTexture.new()
		style.texture = load(CIRCLE_FRAME)
		for state in ["normal", "hover", "pressed", "focus"]:
			button.add_theme_stylebox_override(state, style)


## Fix bug class 2026-11-28 (dilaporkan user: "hitbox kadang sangat kecil,
## tidak pas"): child Control dekoratif (PanelContainer badge, TextureRect
## ikon, ModuleIcon custom-draw, dll) di DALAM sebuah Button composite
## punya `mouse_filter` default STOP — itu "menelan" klik SEBELUM event
## sempat jatuh ke Button induknya, bikin sebagian area visual kartu mati
## (tidak merespons tap), padahal ukuran tombolnya sendiri sudah benar.
## Panggil 1x di akhir tiap `_make_*_card`/`_make_*_tile` supaya SELURUH
## permukaan visual kartu ikut jadi hitbox, bukan cuma bagian yang
## kebetulan tidak tertutup child dekoratif.
static func make_fully_clickable(root: Control) -> void:
	for child in root.get_children():
		if child is Control and not child is BaseButton:
			child.mouse_filter = Control.MOUSE_FILTER_IGNORE
			make_fully_clickable(child)


## "Tema ikut diwarnai" (riset komposisi warna Pinterest, lihat Decisions
## Log 2026-11-28) — dipakai lintas layar (GameModes, Home, Settings) biar
## 1 bahasa visual konsisten, bukan masing-masing bikin gaya sendiri.
## Pil judul: bg CREAM + border SUNSHINE, menggantikan Label polos.
static func make_title_chip(text: String, font_size: int = 34) -> PanelContainer:
	var chip := PanelContainer.new()
	chip.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	var style := StyleBoxFlat.new()
	style.bg_color = AppColors.CREAM
	style.border_color = AppColors.SUNSHINE
	style.set_border_width_all(4)
	style.set_corner_radius_all(999)
	style.content_margin_left = 32
	style.content_margin_right = 32
	style.content_margin_top = 10
	style.content_margin_bottom = 10
	style.shadow_size = 10
	style.shadow_color = Color(0, 0, 0, 0.15)
	style.shadow_offset = Vector2(0, 4)
	chip.add_theme_stylebox_override("panel", style)

	var label := Label.new()
	label.text = text
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", AppColors.INK)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	chip.add_child(label)
	return chip


## "Panggung" tint lembut di belakang konten utama layar (kartu/tombol) —
## pasangan `make_title_chip`, bikin konten terasa 1 kesatuan tema, bukan
## chrome berwarna di atas background netral. `tint` default `SUNSHINE`
## (tema umum, dipakai Home/GameModes); modul `feature_*` pakai
## `AppColors.ACCENT_<MODUL>` masing-masing biar senada sama `GameBackground.tint_color`-nya.
static func make_stage_panel(tint: Color = AppColors.SUNSHINE) -> PanelContainer:
	var stage := PanelContainer.new()
	stage.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	var style := StyleBoxFlat.new()
	style.bg_color = AppColors.CREAM.lerp(tint, 0.12)
	style.border_color = tint
	style.set_border_width_all(2)
	style.set_corner_radius_all(32)
	style.set_content_margin_all(20)
	stage.add_theme_stylebox_override("panel", style)
	return stage


## Feedback tekan "juicy" ala game (bukan cuma ganti warna StyleBox
## seperti tombol web) — kartu/tombol mengecil sedikit saat ditekan,
## lalu lenting balik begitu dilepas. `pivot_offset` WAJIB di tengah
## supaya scale-nya memusat, bukan menarik dari pojok kiri-atas (kelihatan
## aneh/miring). Dipanggil setelah `custom_minimum_size` tombol fix.
static func add_press_bounce(button: BaseButton) -> void:
	button.pivot_offset = button.custom_minimum_size / 2.0
	button.button_down.connect(func():
		var tween := button.create_tween()
		tween.tween_property(button, "scale", Vector2(0.94, 0.94), 0.08)
	)
	var _release := func():
		var tween := button.create_tween()
		tween.tween_property(button, "scale", Vector2.ONE, 0.12) \
			.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	button.button_up.connect(_release)
	button.mouse_exited.connect(_release)


## Fix 2026-12-02 (user: "font hambar" — judul tiap mini-game cuma
## `Label.new()` + `font_size` dibesarkan, tanpa warna/outline/shadow
## apa pun, jadi menyatu datar dengan `GameBackground`). Gaya "pop" khas
## game anak: isi putih + outline TEBAL GELAP (`AppColors.INK`, bukan
## warna aksen modul) + shadow warna aksen modul di bawah — bukan chip/
## panel (`make_title_chip`) karena judul besar di atas ilustrasi sering
## lebih enak dibaca langsung di atas gambar, bukan dikotak-kotakkan.
##
## Percobaan pertama (outline = `accent_color`) GAGAL kontras — dicek
## visual (bukan cuma ditulis lalu dianggap selesai): `ACCENT_ANGKA`
## (#4FC3F7, sky blue) nyaris identik sama `GameBackground` (sky pastel),
## jadi outline-nya "hilang", judul tetap terasa flat. Outline GELAP
## universal (INK) menjamin kontras terhadap background pastel APA PUN
## (semua 6 background saat ini & rencana background baru per modul di
## "Plan Visual Besar" sama-sama pastel cerah) — identitas warna modul
## tetap ada lewat tint shadow, bukan lewat outline.
static func apply_playful_title(label: Label, accent_color: Color) -> void:
	label.add_theme_color_override("font_color", Color.WHITE)
	label.add_theme_color_override("font_outline_color", AppColors.INK)
	label.add_theme_constant_override("outline_size", 8)
	label.add_theme_color_override("font_shadow_color", Color(accent_color.r, accent_color.g, accent_color.b, 0.55))
	label.add_theme_constant_override("shadow_offset_x", 0)
	label.add_theme_constant_override("shadow_offset_y", 4)


## Update 2026-12-02 (lihat obsidian-vault/Plan Visual Besar - Board, BG
## Modul, Transisi.md §1): pengganti `make_stage_panel()` KHUSUS untuk
## GameModes — "papan kayu" fisik (bingkai 9-slice + tekstur urat kayu
## tile), bukan `StyleBoxFlat` rata. `make_stage_panel()` TETAP dipakai
## Home/Settings (tidak dihapus) — papan kayu ini sengaja TIDAK dipakai
## ulang di situ karena konteksnya beda (GameModes = "mainan fisik di
## atas meja", Home/Settings = chrome UI biasa).
##
## `content` (biasanya `cards_row`) ditaruh di dalam `ScrollContainer`
## vertikal (horizontal DIMATIKAN — papan ini untuk daftar mode yang
## bisa bertambah ke BAWAH, bukan ke samping) supaya kalau suatu saat
## mode/kartu bertambah lebih dari muat 1 layar, papan otomatis bisa
## discroll — bukan dipotong/overflow diam-diam. `BOARD_MARGIN` kasih
## jarak dari tepi bingkai kayu ke konten, biar tidak nempel langsung ke
## gambar bingkai.
const BOARD_FRAME_PATH := "res://core/assets/images/gui/board_wood_frame.png"
const BOARD_FILL_PATH := "res://core/assets/images/gui/board_wood_fill.png"
const BOARD_SIZE := Vector2(1280.0, 420.0)
const BOARD_MARGIN := 40.0
## Diukur langsung dari aset yang digenerate (1254x1254, tebal bingkai
## ~101px di tengah tepi) — lihat Decisions Log 2026-12-02. Sengaja
## SEDIKIT lebih kecil (95) daripada tebal asli supaya area "stretch"
## 9-slice (di luar margin ini) selalu jatuh di tekstur kayu solid,
## tidak pernah menyenggol lubang transparan di tengah.
const BOARD_FRAME_PATCH_MARGIN := 95

static func make_wood_board(content: Control) -> Control:
	var board := Control.new()
	board.custom_minimum_size = BOARD_SIZE
	board.size_flags_horizontal = Control.SIZE_SHRINK_CENTER

	# Shadow "papan digantung" lewat StyleBoxFlat transparan (bukan aset
	# baru) — pola sama `shadow_size` di `make_title_chip`.
	var shadow_panel := PanelContainer.new()
	shadow_panel.anchor_right = 1.0
	shadow_panel.anchor_bottom = 1.0
	shadow_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var shadow_style := StyleBoxFlat.new()
	shadow_style.bg_color = Color(0, 0, 0, 0)
	shadow_style.set_corner_radius_all(40)
	shadow_style.shadow_size = 18
	shadow_style.shadow_color = Color(0, 0, 0, 0.25)
	shadow_style.shadow_offset = Vector2(0, 8)
	shadow_panel.add_theme_stylebox_override("panel", shadow_style)
	board.add_child(shadow_panel)

	if FileAccess.file_exists(BOARD_FILL_PATH):
		var fill := TextureRect.new()
		fill.texture = load(BOARD_FILL_PATH)
		fill.anchor_right = 1.0
		fill.anchor_bottom = 1.0
		fill.stretch_mode = TextureRect.STRETCH_TILE
		fill.mouse_filter = Control.MOUSE_FILTER_IGNORE
		board.add_child(fill)

	if FileAccess.file_exists(BOARD_FRAME_PATH):
		var frame := NinePatchRect.new()
		frame.texture = load(BOARD_FRAME_PATH)
		frame.anchor_right = 1.0
		frame.anchor_bottom = 1.0
		frame.patch_margin_left = BOARD_FRAME_PATCH_MARGIN
		frame.patch_margin_right = BOARD_FRAME_PATCH_MARGIN
		frame.patch_margin_top = BOARD_FRAME_PATCH_MARGIN
		frame.patch_margin_bottom = BOARD_FRAME_PATCH_MARGIN
		frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
		board.add_child(frame)

	var scroll := ScrollContainer.new()
	scroll.anchor_right = 1.0
	scroll.anchor_bottom = 1.0
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	board.add_child(scroll)

	var margin := MarginContainer.new()
	for side in ["left", "right", "top", "bottom"]:
		margin.add_theme_constant_override("margin_%s" % side, BOARD_MARGIN)
	scroll.add_child(margin)
	margin.add_child(content)

	return board
