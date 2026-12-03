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
	#
	# Update 2026-12-03 (atas permintaan user, "logo lebih bagus, ada
	# tulisan Wawa"): maskot kecil + `UIStyle.make_title_chip` (pill teks
	# kode) DIGANTI 1 aset logo utuh (`assets/logo_wawa.png`, sama yang
	# dipakai `scenes/splash.gd`) — konsisten branding Splash & Home,
	# bukan 2 treatment beda buat nama app yang sama.
	# Update lanjutan (sama hari, dilaporkan user: "logonya kurang besar"
	# — review screenshot langsung memang kelihatan kecil dibanding tombol
	# Play 220px): tinggi dinaikkan dari 72 ke 140 (hampir 2x).
	var logo_path := "res://assets/logo_wawa.png"
	var logo_aspect := 1672.0 / 941.0
	if FileAccess.file_exists(logo_path):
		var logo := TextureRect.new()
		logo.texture = load(logo_path)
		logo.custom_minimum_size = Vector2(140.0 * logo_aspect, 140.0)
		logo.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		logo.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		logo.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		vbox.add_child(logo)
	else:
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
	# Update 2026-11-29 (dilaporkan user: "polos"/"masih pakai code border" —
	# minta semua tombol pakai ilustrasi asli, bukan StyleBoxTexture pil
	# generik + emoji): ganti ke `TextureButton` ilustrasi asli (gaya sama
	# dengan Play: outline coklat + rim emas + ikon controller ter-bake),
	# pola sama `play_button`. Update lanjutan (sama hari): caption teks
	# "Gamemodes" di bawah tombol DIHAPUS lagi atas permintaan user —
	# konsisten murni ikon tanpa teks sama sekali, sama seperti Play.
	var choose_button := TextureButton.new()
	const GAMEMODES_SIZE := Vector2(260, 86.6)  # rasio 3:1, sama gambar sumber
	choose_button.texture_normal = load("res://core/assets/images/gui/gamemodes_button.png")
	choose_button.ignore_texture_size = true
	choose_button.stretch_mode = TextureButton.STRETCH_KEEP_ASPECT_CENTERED
	choose_button.custom_minimum_size = GAMEMODES_SIZE
	choose_button.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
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
