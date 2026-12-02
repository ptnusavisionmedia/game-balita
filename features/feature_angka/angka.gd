extends Control
## Mini-game berhitung: tampilkan N objek (1-5), anak pilih angka yang
## sesuai. Modul ini jadi contoh pola untuk 5 modul `feature_*` lain —
## lihat obsidian-vault/Specs/feature_angka.md.

const QUESTIONS_PER_SESSION := 4
const StarRewardOverlayScene := preload("res://core/scenes/StarRewardOverlay.tscn")
const HEART_IMAGE_PATH := "res://features/feature_angka/assets/images/hati.png"
const VO_PATHS := [
	"res://features/feature_angka/assets/audio/vo_01_satu.wav",
	"res://features/feature_angka/assets/audio/vo_02_dua.wav",
	"res://features/feature_angka/assets/audio/vo_03_tiga.wav",
	"res://features/feature_angka/assets/audio/vo_04_empat.wav",
	"res://features/feature_angka/assets/audio/vo_05_lima.wav",
]

var _targets: Array[int] = []
var _question_index: int = 0
var _correct_count: int = 0

var _hearts_box: HBoxContainer
var _choices_box: HBoxContainer


func _ready() -> void:
	anchor_right = 1.0
	anchor_bottom = 1.0
	var bg := GameBackground.new()
	bg.tint_color = AppColors.ACCENT_ANGKA
	bg.custom_texture_path = "res://features/feature_angka/assets/images/bg_angka.png"
	add_child(bg)

	randomize()
	for i in range(QUESTIONS_PER_SESSION):
		_targets.append(randi_range(1, 5))

	var vbox := VBoxContainer.new()
	vbox.anchor_right = 1.0
	vbox.anchor_bottom = 1.0
	vbox.alignment = BoxContainer.ALIGNMENT_CENTER
	vbox.add_theme_constant_override("separation", 24)
	add_child(vbox)

	var title := Label.new()
	title.text = "Berhitung"
	title.add_theme_font_size_override("font_size", 34)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	UIStyle.apply_playful_title(title, AppColors.ACCENT_ANGKA)
	vbox.add_child(title)

	_hearts_box = HBoxContainer.new()
	_hearts_box.alignment = BoxContainer.ALIGNMENT_CENTER
	vbox.add_child(_hearts_box)

	var speak_button := Button.new()
	speak_button.text = "Sebutkan"
	var speaker_icon_path := "res://core/assets/images/ui/speaker_on.png"
	if FileAccess.file_exists(speaker_icon_path):
		speak_button.icon = load(speaker_icon_path)
		speak_button.expand_icon = true
		speak_button.add_theme_constant_override("icon_max_width", 36)
	speak_button.pressed.connect(_play_current_target_vo)
	UIStyle.apply_pill_action(speak_button)
	vbox.add_child(speak_button)

	_choices_box = HBoxContainer.new()
	_choices_box.alignment = BoxContainer.ALIGNMENT_CENTER
	_choices_box.add_theme_constant_override("separation", 16)
	vbox.add_child(_choices_box)

	_render_question()
	_add_home_button()


## Tombol darurat, selalu terlihat — supaya mode "Play acak infinite" (lihat
## GameFlow) tidak "menjebak" anak/orang tua harus main terus tanpa jalan
## keluar. Pola ini wajib ditiru di 5 modul feature_* lain begitu dikerjakan.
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


func _current_target() -> int:
	return _targets[_question_index]


func _choices_for(target: int) -> Array[int]:
	var choices: Array[int] = [target]
	while choices.size() < 3:
		var candidate: int = clampi(target + randi_range(-2, 2), 1, 5)
		if not choices.has(candidate):
			choices.append(candidate)
	choices.shuffle()
	return choices


func _render_question() -> void:
	for child in _hearts_box.get_children():
		child.queue_free()
	for child in _choices_box.get_children():
		child.queue_free()

	var target := _current_target()
	var has_heart_image := FileAccess.file_exists(HEART_IMAGE_PATH)
	for i in range(target):
		var heart: Control
		if has_heart_image:
			var heart_image := TextureRect.new()
			heart_image.texture = load(HEART_IMAGE_PATH)
			heart_image.custom_minimum_size = Vector2(48, 48)
			heart_image.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			heart_image.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			heart = heart_image
		else:
			var heart_label := Label.new()
			heart_label.text = "♥"
			heart_label.add_theme_font_size_override("font_size", 40)
			heart_label.add_theme_color_override("font_color", AppColors.CORAL)
			heart = heart_label
		_hearts_box.add_child(heart)
		# Update 2026-12-02 (lihat plan §B.1): hati SATU-SATU muncul berurutan
		# (bukan sekaligus semua) — bantu anak ikut menghitung lewat motion.
		_animate_pop_in(heart, i * 0.1)

	for choice in _choices_for(target):
		var button := BigRoundButton.new()
		button.accent_color = AppColors.ACCENT_ANGKA
		button.text = str(choice)
		button.pivot_offset = button.custom_minimum_size / 2.0
		button.pressed.connect(_on_choice_pressed.bind(choice, button))
		_choices_box.add_child(button)


## Shared helper animasi pop-in bertahap — dipakai hati (angka). `delay`
## biar tiap elemen muncul berurutan, bukan sekaligus.
func _animate_pop_in(node: Control, delay: float) -> void:
	node.scale = Vector2.ZERO
	node.pivot_offset = node.custom_minimum_size / 2.0
	var tween := create_tween()
	tween.tween_interval(delay)
	tween.tween_property(node, "scale", Vector2.ONE, 0.2).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


## Pop kecil di tombol yang benar sebelum pindah soal — feedback visual,
## sebelumnya langsung ganti soal tanpa jeda sama sekali (plan §B.1).
func _animate_correct_feedback(button: Control) -> void:
	var tween := create_tween()
	tween.tween_property(button, "scale", Vector2(1.15, 1.15), 0.12).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tween.tween_property(button, "scale", Vector2.ONE, 0.12).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_IN)
	await tween.finished


## Shake horizontal kecil di tombol yang salah — sebelumnya cuma SFX,
## tombolnya sendiri diam total (plan §B.1).
func _animate_wrong_feedback(button: Control) -> void:
	var original_x := button.position.x
	var tween := create_tween()
	for offset in [-8.0, 8.0, -6.0, 6.0, 0.0]:
		tween.tween_property(button, "position:x", original_x + offset, 0.04)


func _play_current_target_vo() -> void:
	var target := _current_target()
	var path: String = VO_PATHS[target - 1] if target >= 1 and target <= VO_PATHS.size() else ""
	if path != "" and FileAccess.file_exists(path):
		SfxService.play(load(path))


func _on_choice_pressed(choice: int, button: Button) -> void:
	if choice == _current_target():
		SfxService.play(load("res://core/assets/audio/sfx_correct.wav"))
		_correct_count += 1
		await _animate_correct_feedback(button)
		if _question_index + 1 >= _targets.size():
			_show_reward()
		else:
			_question_index += 1
			_render_question()
	else:
		SfxService.play(load("res://core/assets/audio/sfx_try_again.wav"))
		_animate_wrong_feedback(button)


func _show_reward() -> void:
	var stars := roundi(float(_correct_count) * 3.0 / float(_targets.size()))
	var overlay := StarRewardOverlayScene.instantiate()
	overlay.stars_earned = stars
	add_child(overlay)
	overlay.continued.connect(func():
		ProgressRepository.record_result("feature_angka", stars)
		# GameFlow.finish_game_session() — bukan langsung ke Home — supaya
		# mode "Play acak infinite" lempar ke mini-game lain, bukan mampir Home.
		GameFlow.finish_game_session()
	)
