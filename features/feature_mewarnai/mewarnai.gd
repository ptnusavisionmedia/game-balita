extends Control
## Isi area dengan warna pilihan — lihat obsidian-vault/Specs/feature_mewarnai.md.
## SENGAJA tanpa benar/salah — ini ekspresi bebas, bukan kuis. Bukan
## freehand drawing piksel (di luar scope base model, lihat spek).
##
## Palet warna sengaja pakai AppColors (bukan data file terpisah) supaya
## konsisten dengan feature_warna tanpa feature_* saling depend satu sama
## lain (lihat docs/ARCHITECTURE.md "Aturan dependensi").
##
## Update 2026-11-22: dipasang ilustrasi asli (lineart + mask per area,
## lihat docs/ASSET_LIST.md #4 & docs/PRECISION_ASSETS.md) — ganti dari
## kotak abu-abu posisi manual. Area jadi `TextureButton` yang texture-nya
## = mask PNG itu sendiri: `modulate` mewarnai area (mask putih di atas
## alpha transparan, jadi `modulate` = warna cat langsung kelihatan di
## bentuk aslinya, bukan kotak), dan `texture_click_mask` (dibuat dari
## alpha mask saat runtime) bikin hit-area PAS ikut bentuk, bukan kotak
## bounding. Lineart digambar di atas semua area (mouse_filter=IGNORE,
## supaya klik tetap tembus ke area di bawahnya).

const DATA_PATH := "res://features/feature_mewarnai/data/mewarnai_data.json"
const StarRewardOverlayScene := preload("res://core/scenes/StarRewardOverlay.tscn")
const UNFILLED_COLOR := Color("#E0E0E0")

var _palette: Array = [
	AppColors.SUNSHINE, AppColors.LEAF, AppColors.CORAL,
	AppColors.ACCENT_MUSIK, AppColors.ACCENT_MEWARNAI, AppColors.GOLD,
]

var _areas: Array = []
var _filled_ids: Dictionary = {}
var _active_color: Color
var _area_buttons: Dictionary = {}
var _palette_swatches: Dictionary = {}
var _active_swatch_index: int = 0


func _ready() -> void:
	anchor_right = 1.0
	anchor_bottom = 1.0
	var bg := GameBackground.new()
	bg.tint_color = AppColors.ACCENT_MEWARNAI
	bg.custom_texture_path = "res://features/feature_mewarnai/assets/images/bg_mewarnai.png"
	add_child(bg)

	var pictures := _load_pictures()
	if pictures.is_empty():
		push_warning("feature_mewarnai: mewarnai_data.json kosong/gagal dibaca — modul tidak bisa jalan.")
		return
	randomize()
	var picture: Dictionary = pictures[randi() % pictures.size()]
	_areas = picture.get("areas", [])
	_active_color = _palette[0]

	var vbox := VBoxContainer.new()
	vbox.anchor_right = 1.0
	vbox.anchor_bottom = 1.0
	vbox.alignment = BoxContainer.ALIGNMENT_CENTER
	vbox.add_theme_constant_override("separation", 20)
	add_child(vbox)

	var title := Label.new()
	title.text = "Warnai %s" % picture.get("picture_name", "Gambar")
	title.add_theme_font_size_override("font_size", 34)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	UIStyle.apply_playful_title(title, AppColors.ACCENT_MEWARNAI)
	vbox.add_child(title)

	var canvas_size: Dictionary = picture.get("canvas_size", {"w": 360, "h": 360})
	var canvas := Control.new()
	canvas.custom_minimum_size = Vector2(canvas_size.get("w", 360), canvas_size.get("h", 360))
	# SHRINK_CENTER — tanpa ini VBoxContainer men-stretch canvas ke lebar
	# penuh layar, geser semua area (posisi absolut relatif ke pojok kiri
	# atas canvas) jadi menempel kiri, bukan di tengah (bug yang sama
	# dilaporkan user di scenes/home.gd 2026-11-21).
	canvas.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	vbox.add_child(canvas)

	for area in _areas:
		var button := _make_mask_area_button(area, canvas.custom_minimum_size)
		canvas.add_child(button)
		_area_buttons[area.get("id", "")] = button
	var lineart_path: String = picture.get("lineart", "")
	if lineart_path != "" and FileAccess.file_exists(lineart_path):
		var lineart := TextureRect.new()
		lineart.texture = load(lineart_path)
		lineart.anchor_right = 1.0
		lineart.anchor_bottom = 1.0
		lineart.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		lineart.stretch_mode = TextureRect.STRETCH_SCALE
		lineart.mouse_filter = Control.MOUSE_FILTER_IGNORE
		canvas.add_child(lineart)

	var palette_box := HBoxContainer.new()
	palette_box.alignment = BoxContainer.ALIGNMENT_CENTER
	palette_box.add_theme_constant_override("separation", 12)
	vbox.add_child(palette_box)

	for i in range(_palette.size()):
		var swatch := _make_palette_swatch(_palette[i], i)
		palette_box.add_child(swatch)
		_palette_swatches[i] = swatch
	_set_active_swatch(0)

	_add_home_button()


func _load_pictures() -> Array:
	if not FileAccess.file_exists(DATA_PATH):
		return []
	var parsed = JSON.parse_string(FileAccess.get_file_as_string(DATA_PATH))
	return parsed if parsed is Array else []


## Area ilustrasi asli: 1 `TextureButton` per area, texture = mask PNG-nya
## sendiri (putih di atas alpha transparan). `modulate` mewarnai bentuknya
## langsung (bukan kotak bounding), `texture_click_mask` dari alpha mask
## bikin hit-area ikut bentuk aslinya juga.
func _make_mask_area_button(area: Dictionary, canvas_size: Vector2) -> TextureButton:
	var mask_texture: Texture2D = load(str(area.get("mask", "")))
	var button := TextureButton.new()
	button.texture_normal = mask_texture
	button.ignore_texture_size = true
	button.stretch_mode = TextureButton.STRETCH_SCALE
	button.anchor_right = 1.0
	button.anchor_bottom = 1.0
	button.modulate = UNFILLED_COLOR
	button.texture_click_mask = _make_click_mask(mask_texture)
	button.pressed.connect(_on_area_pressed.bind(area.get("id", "")))
	return button


func _make_click_mask(texture: Texture2D) -> BitMap:
	var bitmap := BitMap.new()
	bitmap.create_from_image_alpha(texture.get_image())
	return bitmap


## Update 2026-12-02 (lihat obsidian-vault/Plan Hapus Prototipe - Aset &
## Animasi per Mini-Game.md §A.4/§C.3): `StyleBoxFlat` lingkaran polos
## DIHAPUS — diganti ilustrasi asli `color_blob_frame.png` (sama dengan
## `feature_warna`), warna dipasang lewat `modulate`. Swatch ini TIDAK
## punya icon/teks terpisah (bentuknya SENDIRI adalah konten warna), jadi
## aman pakai `modulate` langsung di Button tanpa risiko ikut mewarnai
## elemen lain (beda kasus dari `BigRoundButton`).
func _make_palette_swatch(color: Color, index: int) -> Button:
	var swatch := Button.new()
	swatch.custom_minimum_size = Vector2(64, 64)
	swatch.pivot_offset = Vector2(32, 32)
	swatch.flat = true
	swatch.icon = load("res://core/assets/images/gui/color_blob_frame.png")
	swatch.expand_icon = true
	swatch.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
	swatch.vertical_icon_alignment = VERTICAL_ALIGNMENT_CENTER
	swatch.add_theme_constant_override("icon_max_width", 64)
	swatch.modulate = color
	swatch.pressed.connect(_on_palette_pressed.bind(index))
	return swatch


## Fix bug UX 2026-12-02 (lihat plan §B.5): sebelumnya TIDAK ada indikasi
## sama sekali warna mana yang sedang aktif dipakai — anak harus menebak.
## Swatch aktif diperbesar (`scale`) supaya kelihatan jelas yang dipilih.
func _set_active_swatch(index: int) -> void:
	_active_swatch_index = index
	_active_color = _palette[index]
	for i in _palette_swatches:
		var swatch: Button = _palette_swatches[i]
		swatch.scale = Vector2(1.2, 1.2) if i == index else Vector2(1.0, 1.0)


func _on_palette_pressed(index: int) -> void:
	_set_active_swatch(index)


## Tween warna + "pop" kecil saat area diisi (plan §B.5) — sebelumnya
## `modulate` diganti INSTAN, terasa seperti di-swap bukan "dicat".
func _animate_area_fill(button: Control, target_color: Color) -> void:
	button.pivot_offset = button.size / 2.0
	var tween := create_tween()
	tween.tween_property(button, "modulate", target_color, 0.18)
	tween.parallel().tween_property(button, "scale", Vector2(1.05, 1.05), 0.09).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tween.tween_property(button, "scale", Vector2.ONE, 0.09).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_IN)


## Tidak ada "benar/salah" — tap area mana pun, warna apa pun, selalu
## valid. Cuma dihitung "sudah pernah diisi" buat tahu sesi selesai.
func _on_area_pressed(area_id: String) -> void:
	var button: Control = _area_buttons.get(area_id)
	if button == null:
		return
	_animate_area_fill(button, _active_color)
	SfxService.play(load("res://core/assets/audio/sfx_tap.wav"))

	if not _filled_ids.has(area_id):
		_filled_ids[area_id] = true
		if _filled_ids.size() >= _areas.size():
			_show_reward()


## Tombol darurat, selalu terlihat — pola wajib dari feature_angka.
func _add_home_button() -> void:
	var home_button := Button.new()
	_apply_home_icon(home_button)
	home_button.custom_minimum_size = Vector2(88, 88)
	home_button.anchor_left = 0.0
	home_button.anchor_right = 0.0
	home_button.offset_left = 8.0
	home_button.offset_right = 96.0
	home_button.offset_top = 12.0
	home_button.offset_bottom = 100.0
	home_button.pressed.connect(func(): GameFlow.go_home())
	add_child(home_button)


## Ikon rumah asli (lihat docs/ASSET_LIST.md #11) — fallback emoji kalau
## file belum ada. Dipakai 6 modul feature_* (duplikasi disengaja, pola
## sama `_add_home_button`, lihat komentarnya).
func _apply_home_icon(button: Button) -> void:
	UIStyle.apply_icon_frame(button)
	var path := "res://core/assets/images/ui/home.png"
	if FileAccess.file_exists(path):
		button.icon = load(path)
		button.expand_icon = true
		button.add_theme_constant_override("icon_max_width", 48)
	else:
		button.text = "🏠"


func _show_reward() -> void:
	var overlay := StarRewardOverlayScene.instantiate()
	# stars_earned TIDAK berarti "benar/salah" — cuma jumlah area yang
	# sudah pernah diwarnai (pola sama feature_musik).
	overlay.stars_earned = _filled_ids.size()
	add_child(overlay)
	overlay.continued.connect(func():
		ProgressRepository.record_result("feature_mewarnai", _filled_ids.size())
		GameFlow.finish_game_session()
	)
