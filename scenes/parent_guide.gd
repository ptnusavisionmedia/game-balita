extends Control
## "Panduan Orang Tua" — daftar kartu per modul, akses dari Settings
## (sudah di belakang ParentalGateDialog). Isi: kalimat scaffolding
## (Vygotsky) buat diucapkan orang tua sambil main, BUKAN panduan buat
## menilai performa anak. Lihat docs/PLAN_TUMBUH_KEMBANG.md.
##
## Untuk modul yang punya mekanik "Bareng Orang Tua" sendiri (sekarang
## cuma feature_hewan, lihat obsidian-vault/Specs/feature_hewan.md), kartu
## detailnya dapat tombol "Mulai main bareng" → GameFlow.start_guided_game().

const DATA_PATH := "res://core/data/parent_guide.json"

var _cards: Array = []
var _content: VBoxContainer


## Update 2026-12-03 (dilaporkan user lewat screenshot framebuffer langsung,
## "cek UI mana yang tidak cocok": layar ini kepanggang CenterContainer +
## PanelContainer + Button POLOS tanpa stylebox/tema custom APA PUN —
## begitu dibandingkan Settings/Home/GameModes (GameBackground ilustrasi +
## `UIStyle.make_title_chip` + kartu CREAM+border SUNSHINE + tombol pil
## `UIStyle.apply_pill_action`), layar ini kerasa "mentah"/beda app sama
## sekali (abu-abu tema default Godot). Disamakan ke pola yang SAMA dipakai
## `scenes/settings.gd` (kartu CREAM+border SUNSHINE di atas GameBackground,
## back_button pojok kiri atas, tombol pil), bukan desain baru — supaya
## konsisten dengan seluruh app, bukan screen yang kelupaan di-restyle.
func _ready() -> void:
	anchor_right = 1.0
	anchor_bottom = 1.0
	_cards = _load_cards()

	add_child(GameBackground.new())

	var back_button := Button.new()
	UIStyle.apply_icon_frame(back_button)
	var back_icon_path := "res://core/assets/images/ui/back_arrow.png"
	if FileAccess.file_exists(back_icon_path):
		back_button.icon = load(back_icon_path)
		back_button.expand_icon = true
		back_button.add_theme_constant_override("icon_max_width", 48)
	else:
		back_button.text = "←"
	back_button.anchor_left = 0.0
	back_button.anchor_right = 0.0
	back_button.offset_left = 8.0
	back_button.offset_right = 96.0
	back_button.offset_top = 12.0
	back_button.offset_bottom = 100.0
	back_button.pressed.connect(func(): GameFlow.goto_scene("res://scenes/Settings.tscn"))
	add_child(back_button)

	var vbox := VBoxContainer.new()
	vbox.anchor_right = 1.0
	vbox.anchor_bottom = 1.0
	vbox.alignment = BoxContainer.ALIGNMENT_CENTER
	vbox.add_theme_constant_override("separation", 20)
	# Bug class sama GameModes/Settings (lihat Decisions Log 2026-11-26):
	# `vbox` full-rect di-add SETELAH `back_button` bikin area kosongnya
	# menelan klik balik ke back_button di baliknya tanpa IGNORE ini.
	vbox.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(vbox)

	vbox.add_child(UIStyle.make_title_chip("Panduan Orang Tua", 36))

	var card := PanelContainer.new()
	card.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	var card_style := StyleBoxFlat.new()
	card_style.bg_color = AppColors.CREAM
	card_style.border_color = AppColors.SUNSHINE
	card_style.set_border_width_all(3)
	card_style.set_corner_radius_all(24)
	card_style.set_content_margin_all(28)
	card.add_theme_stylebox_override("panel", card_style)
	vbox.add_child(card)

	# ScrollContainer (bukan anchor 1-titik tanpa offset) supaya tidak
	# kolaps ke size (0,0) & tetap scroll-safe kalau konten lebih tinggi
	# dari layar — lihat bug ParentalGateDialog, Decisions Log 2026-11-20.
	var scroll := ScrollContainer.new()
	scroll.custom_minimum_size = Vector2(620, 480)
	card.add_child(scroll)

	_content = VBoxContainer.new()
	_content.add_theme_constant_override("separation", 14)
	scroll.add_child(_content)

	_render_list()


func _load_cards() -> Array:
	if not FileAccess.file_exists(DATA_PATH):
		return []
	var parsed = JSON.parse_string(FileAccess.get_file_as_string(DATA_PATH))
	return parsed if parsed is Array else []


func _clear_content() -> void:
	for child in _content.get_children():
		child.queue_free()


func _add_wrapped_label(text: String, font_size: int = 20) -> void:
	var label := Label.new()
	label.text = text
	label.autowrap_mode = TextServer.AUTOWRAP_WORD
	label.custom_minimum_size = Vector2(520, 0)
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", AppColors.INK)
	_content.add_child(label)


func _render_list() -> void:
	_clear_content()

	_add_wrapped_label("Di app ini sengaja tidak ada bintang/skor atau \"menang-kalah\" — usia 1-5 tahun masih membangun rasa percaya diri, bukan dinilai dulu. Kartu di bawah ide ngobrol & bantu sambil main, bukan cara menilai anak.")

	for card in _cards:
		var button := Button.new()
		button.text = str(card.get("title", "?"))
		button.custom_minimum_size = Vector2(520, 72)
		# Update 2026-12-03 (dilaporkan user, screenshot: teks judul panjang
		# "Berhitung (feature_angka)" dkk menabrak lengkungan pil): `apply_
		# pill_action` didesain buat label PENDEK TETAP ("Aktif"/"Kembali",
		# lihat UIStyle.PILL_ACTION_SIZE 280x93) — dipakai di sini untuk
		# judul kartu yang panjang & variatif per data JSON, border bulat
		# tombolnya jadi mepet/menimpa akhir teks. Diganti StyleBoxFlat
		# persegi-rounded biasa (sama bahasa visual CREAM+border INK yang
		# dipakai kartu lain di app), full-width kiri-rata — muat teks
		# sepanjang apa pun tanpa kena lengkungan pil.
		var row_style := StyleBoxFlat.new()
		row_style.bg_color = AppColors.CREAM
		row_style.border_color = AppColors.INK
		row_style.set_border_width_all(2)
		row_style.set_corner_radius_all(16)
		row_style.content_margin_left = 20
		row_style.content_margin_right = 20
		for state in ["normal", "hover", "pressed", "focus"]:
			button.add_theme_stylebox_override(state, row_style)
		button.alignment = HORIZONTAL_ALIGNMENT_LEFT
		UIStyle.apply_ink_text_color(button)
		var icon_path := "res://core/assets/images/parent_guide/panduan_%s.png" % str(card.get("kind", ""))
		if FileAccess.file_exists(icon_path):
			button.icon = load(icon_path)
			button.expand_icon = true
			button.add_theme_constant_override("icon_max_width", 48)
		button.add_theme_font_size_override("font_size", 22)
		UIStyle.add_press_bounce(button)
		button.pressed.connect(_render_detail.bind(card))
		_content.add_child(button)

	_add_wrapped_label("Catatan: tiap anak berkembang dengan laju berbeda. Kalau ada kekhawatiran, konsultasikan ke dokter anak.", 16)


func _render_detail(card: Dictionary) -> void:
	_clear_content()

	var title := Label.new()
	title.text = str(card.get("title", "?"))
	title.add_theme_font_size_override("font_size", 28)
	title.add_theme_color_override("font_color", AppColors.INK)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_content.add_child(title)

	_add_wrapped_label("Lagi belajar apa?\n" + str(card.get("what_learning", "")))

	var phrases: Array = card.get("scaffolding_phrases", [])
	var phrases_text := "Coba ucapkan ini sambil main:"
	for phrase in phrases:
		phrases_text += "\n• %s" % phrase
	_add_wrapped_label(phrases_text)

	_add_wrapped_label("Lanjutan di luar app:\n" + str(card.get("offline_activity", "")))

	var guided_scene: String = str(card.get("guided_scene", ""))
	if guided_scene != "":
		var guided_button := Button.new()
		guided_button.text = "▶ Mulai Main Bareng"
		guided_button.add_theme_font_size_override("font_size", 24)
		guided_button.pressed.connect(func(): GameFlow.start_guided_game(guided_scene))
		UIStyle.apply_pill_action(guided_button, true)
		_content.add_child(guided_button)

	var back_button := Button.new()
	back_button.text = "Kembali"
	_apply_back_icon(back_button)
	back_button.add_theme_font_size_override("font_size", 24)
	UIStyle.apply_pill_action(back_button)
	back_button.pressed.connect(_render_list)
	_content.add_child(back_button)


## Ikon panah kembali asli (lihat docs/ASSET_LIST.md) — fallback teks
## panah kalau file belum ada.
func _apply_back_icon(button: Button) -> void:
	var path := "res://core/assets/images/ui/back_arrow.png"
	if FileAccess.file_exists(path):
		button.icon = load(path)
		button.expand_icon = true
		button.add_theme_constant_override("icon_max_width", 32)
	else:
		button.text = "← " + button.text
