extends Control
## Menu utama: 1 tombol "Play" besar di tengah (mode acak infinite lewat
## `GameFlow`) + tombol sekunder "Gamemodes" (ke `GameModes.tscn`) + Settings.
## Lihat obsidian-vault/Decisions Log.md 2026-11-20 & 2026-11-26.
##
## Update 2026-11-26: grid 6 modul pilih manual yang dulu langsung di sini
## (toggle di bawah tombol "Pilih Game") DIPINDAH ke `scenes/game_modes.gd`
## jadi isi kartu "Main Sendiri" — Home sekarang cuma Play + Gamemodes +
## Settings, grid-nya ada di layar Gamemodes sendiri.

const ParentalGateDialogScene := preload("res://core/scenes/ParentalGateDialog.tscn")


func _ready() -> void:
	anchor_right = 1.0
	anchor_bottom = 1.0

	add_child(GameBackground.new())

	var vbox := VBoxContainer.new()
	vbox.anchor_right = 1.0
	vbox.anchor_bottom = 1.0
	vbox.alignment = BoxContainer.ALIGNMENT_CENTER
	vbox.add_theme_constant_override("separation", 20)
	add_child(vbox)

	# Update 2026-11-28 (percobaan "panggung" tint SUNSHINE di belakang
	# Play/Gamemodes DITOLAK user — screenshot terlihat seperti kotak form
	# polos, bukan elemen game): dicabut lagi. Home sekarang TIDAK pakai
	# panel background sama sekali — cuma banner judul (dengan maskot kecil
	# di sampingnya, lihat di bawah) + tombol, langsung di atas
	# `GameBackground`, sama seperti sebelum pilot "tema ikut diwarnai"
	# dicoba. Pola `make_stage_panel` TETAP dipakai di GameModes (sudah
	# dikonfirmasi cocok di sana — beda konteks, 4 kartu butuh 1 wadah
	# visual, 2 tombol besar di Home tidak).
	var title_row := HBoxContainer.new()
	title_row.alignment = BoxContainer.ALIGNMENT_CENTER
	title_row.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	title_row.add_theme_constant_override("separation", 10)
	vbox.add_child(title_row)

	var mascot_path := "res://core/assets/images/mascot/wawa_melambai.png"
	if FileAccess.file_exists(mascot_path):
		var mascot := TextureRect.new()
		mascot.texture = load(mascot_path)
		mascot.custom_minimum_size = Vector2(56, 56)
		mascot.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		mascot.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		title_row.add_child(mascot)

	title_row.add_child(UIStyle.make_title_chip("Wawa", 40))

	# size_flags_horizontal = SHRINK_CENTER — tanpa ini, VBoxContainer
	# men-stretch tiap child ke lebar penuh layar (dilaporkan user
	# 2026-11-21, baru kelihatan jelas setelah GameBackground dipasang).
	#
	# Update 2026-11-29 (dilaporkan user: versi StyleBoxFlat+sheen code-only
	# "kurang bagus"/"terlalu glossy" di iterasi pertama): diganti ilustrasi
	# asli hasil generate (gaya "soft 3D sticker", outline coklat tebal +
	# rim emas + hijau matte — lihat docs/ASSET_LIST.md & Decisions Log
	# 2026-11-29), bukan lagi `StyleBoxFlat` + teks "▶". Ikon play SUDAH
	# ter-bake di gambar (beda dari pola pil teks lain yang sengaja kosong
	# supaya teks re-usable) — ini tombol tunggal, tidak perlu teks ganti.
	var play_button := TextureButton.new()
	const PLAY_DIAMETER := 220.0
	play_button.texture_normal = load("res://core/assets/images/gui/play_button.png")
	play_button.ignore_texture_size = true
	play_button.stretch_mode = TextureButton.STRETCH_KEEP_ASPECT_CENTERED
	play_button.custom_minimum_size = Vector2(PLAY_DIAMETER, PLAY_DIAMETER)
	play_button.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	play_button.pressed.connect(_on_play_pressed)
	UIStyle.add_press_bounce(play_button)
	vbox.add_child(play_button)

	# Update 2026-11-26: "Pilih Game" (grid 6 modul langsung di Home) diganti
	# jadi "Gamemodes" — pindah ke scene sendiri `GameModes.tscn` dengan 4
	# kartu tema (Main Sendiri/Bareng Orang Tua/Jelajah Kreatif/Tantangan
	# Harian), bukan cuma grid pilih manual. Lihat scenes/game_modes.gd &
	# obsidian-vault/Decisions Log.md 2026-11-26.
	# Update 2026-11-28 (dilaporkan user: "polos"): tambah emoji game
	# controller di depan teks — pola paling murah (tanpa generate asset
	# baru) buat kasih identitas visual "ini tombol ke mode permainan",
	# bukan cuma label teks kosong di atas pil.
	var choose_button := Button.new()
	choose_button.text = "🎮  Gamemodes"
	choose_button.custom_minimum_size = Vector2(342, 114)  # rasio 3:1, sama persis gambar sumber
	choose_button.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	choose_button.add_theme_font_size_override("font_size", 26)
	UIStyle.apply_ink_text_color(choose_button)
	_apply_texture_button_style(choose_button, "res://core/assets/images/button_secondary.png")
	choose_button.pressed.connect(func(): GameFlow.goto_scene("res://scenes/GameModes.tscn"))
	UIStyle.add_press_bounce(choose_button)
	vbox.add_child(choose_button)

	# Update 2026-11-22 (redesain ke-2): gear Settings pindah dari pojok
	# kanan atas ke BAWAH tengah layar (atas permintaan user) — "agak
	# besar cuman jangan terlalu besar" → 96x96 (naik dari 88, bukan
	# lompat ke ukuran Play yang 220).
	var settings_button := Button.new()
	UIStyle.apply_icon_frame(settings_button, 96.0)
	var settings_icon_path := "res://core/assets/images/ui/settings.png"
	if FileAccess.file_exists(settings_icon_path):
		settings_button.icon = load(settings_icon_path)
		settings_button.expand_icon = true
		settings_button.add_theme_constant_override("icon_max_width", 52)
	else:
		settings_button.text = "⚙"
	# Pojok kanan BAWAH (bukan tengah bawah) — supaya tidak ketiban grid
	# "Pilih Game" (3x2 kartu 340x220) begitu grid itu dibuka, karena
	# `vbox` isinya center-aligned vertikal (bisa melebar ke bawah).
	settings_button.anchor_left = 1.0
	settings_button.anchor_right = 1.0
	settings_button.anchor_top = 1.0
	settings_button.anchor_bottom = 1.0
	settings_button.offset_left = -104.0
	settings_button.offset_right = -8.0
	settings_button.offset_top = -104.0
	settings_button.offset_bottom = -8.0
	settings_button.pressed.connect(_open_settings)
	add_child(settings_button)


## Pasang gambar pil (`button_primary.png`/`button_secondary.png`) jadi
## background tombol via `StyleBoxTexture` — teksnya tetap dirender
## Godot (`Button.text`) di atasnya, BUKAN ter-bake di gambar, supaya 1
## gambar bisa dipakai ulang untuk teks apa pun & ukuran berapa pun
## (lihat docs/STYLE_GUIDE_ILUSTRASI.md 5.7b).
##
## Update 2026-11-22 (fix bug): percobaan pertama pakai `texture_margin_*`
## (9-slice) dengan angka dikira-kira — hasilnya tombol gepeng oval +
## ada "lipatan" kelihatan (salah hitung margin vs ukuran tombol,
## dilaporkan user). Diganti jadi stretch utuh TANPA margin sama sekali
## — aman selama `custom_minimum_size` tombol dibuat SAMA RASIO dengan
## gambar sumber (2172x724 = rasio 3:1), jadi ikut di-set di pemanggil.
## Update 2026-11-22: helper fix font_hover_color (dulu di sini) dipindah
## ke `core/scripts/ui_style.gd` (`UIStyle.apply_ink_text_color`) supaya
## dipakai ulang semua tombol pil di modul lain, bukan cuma 2 tombol Home.
func _apply_texture_button_style(button: Button, texture_path: String) -> void:
	var style := StyleBoxTexture.new()
	style.texture = load(texture_path)
	for state in ["normal", "hover", "pressed", "focus"]:
		button.add_theme_stylebox_override(state, style)


func _on_play_pressed() -> void:
	GameFlow.start_random_game()


func _open_settings() -> void:
	var gate := ParentalGateDialogScene.instantiate()
	add_child(gate)
	gate.passed.connect(func():
		gate.queue_free()
		GameFlow.infinite_mode = false
		GameFlow.goto_scene("res://scenes/Settings.tscn")
	)
	gate.cancelled.connect(func(): gate.queue_free())
