extends Button
class_name BigRoundButton
## Tombol bulat besar, hit-area minimum 120px (lihat docs/UI_UX_DESIGN.md
## — dinaikkan dari 88px 2026-11-21, mengikuti rekomendasi riset
## kompetitor di obsidian-vault/Referensi-LucasAndFriends.md).
## Dipakai semua mini-game supaya konsisten.
##
## Update 2026-12-02 (lihat obsidian-vault/Plan Hapus Prototipe - Aset &
## Animasi per Mini-Game.md §A.2/§C.2): lingkaran `StyleBoxFlat` polos
## (`set_corner_radius_all(999)`) DIHAPUS — diganti ilustrasi asli
## `button_circle_action.png` (sticker gold-rim, gaya sama
## `badge_neutral.png`).
##
## TIDAK pakai `modulate` di SELF (beda dari badge kartu mode
## `game_modes.gd`): `modulate`/`self_modulate` Button ikut mewarnai
## icon/teks yang digambar Button itu sendiri (bukan cuma stylebox-nya),
## dan warna di tombol ini SERING bagian dari KONTEN game, bukan dekorasi
## — `feature_warna` menampilkan warna buah asli yang harus dicocokkan,
## `feature_musik` menampilkan warna nada; tertinting salah = anak
## dikasih info warna yang salah. Jadi tekstur background dipasang
## sebagai child `TextureRect` TERPISAH dengan `z_index = -1` (+
## `z_as_relative`) supaya digambar DI BELAKANG icon/teks Button sendiri
## — modulate HANYA kena child itu, icon/teks Button tetap warna asli.
const BUTTON_TEXTURE_PATH := "res://core/assets/images/gui/button_circle_action.png"

@export var accent_color: Color = AppColors.SUNSHINE


func _ready() -> void:
	custom_minimum_size = Vector2(120, 120)
	add_theme_color_override("font_color", Color.WHITE)
	add_theme_font_size_override("font_size", 34)
	# Fix bug class 2026-11-26 (lihat UIStyle.apply_icon_frame &
	# Decisions Log): default Button.icon_alignment Godot 4 itu LEFT,
	# bukan CENTER — kelas ini TIDAK pakai UIStyle jadi miss fix itu.
	# Dipakai icon-only (tanpa teks) di feature_warna/feature_musik;
	# tanpa ini ikon kegeser/kepotong dari lingkaran bulat.
	icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
	vertical_icon_alignment = VERTICAL_ALIGNMENT_CENTER
	alignment = HORIZONTAL_ALIGNMENT_CENTER

	flat = true  # hilangkan stylebox default Button — background datang dari _bg di bawah

	var bg := TextureRect.new()
	bg.texture = load(BUTTON_TEXTURE_PATH)
	bg.modulate = accent_color
	bg.anchor_right = 1.0
	bg.anchor_bottom = 1.0
	bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	bg.stretch_mode = TextureRect.STRETCH_SCALE
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bg.z_index = -1
	bg.z_as_relative = true
	add_child(bg)
