extends Control
class_name StarRewardOverlay
## Overlay perayaan singkat di akhir sesi mini-game: 1 ikon keberhasilan +
## suara "berhasil", lalu **otomatis** lanjut (tidak perlu tombol "Lanjut",
## tidak ada jumlah bintang/skor ditampilkan).
##
## Update 2026-11-20: sebelumnya ada baris bintang (★☆☆) + tombol "Lanjut"
## — user minta dihapus total, karena menampilkan "dapet berapa" tetap
## terasa seperti skor/grading (bentuk lain dari menang/kalah). Sekarang
## cuma perayaan + transisi otomatis, konsisten dengan prinsip #4
## docs/UI_UX_DESIGN.md ("tidak ada game over yang menghukum" — dan versi
## sebaliknya, tidak ada "menang" yang dikuantifikasi juga).
##
## Update 2026-12-09 (diminta user): confetti bintang (`CPUParticles2D`)
## DIHAPUS — diganti suara "berhasil" (`sfx_success`). Alasan: efek visual
## tambahan (partikel beterbangan) di titik yang juga langsung diikuti
## transisi geser (lihat `GameFlow._goto_scene_gentle`) dianggap berlebihan/
## berisiko untuk anak kecil yang sensitif cahaya-berkedip — perayaan cukup
## lewat ikon diam (scale-in pelan) + suara, bukan gerakan ramai di layar.
##
## `stars_earned` TETAP diterima lewat parameter (dipakai `ProgressRepository`
## buat data progres internal, calon fitur dashboard orang tua nanti) tapi
## **tidak pernah ditampilkan ke anak** di overlay ini.

signal continued

const AUTO_CONTINUE_DELAY_SEC := 1.8
const SUCCESS_SFX_PATH := "res://core/assets/audio/sfx_success.wav"

@export var stars_earned: int = 0


func _ready() -> void:
	anchor_right = 1.0
	anchor_bottom = 1.0
	mouse_filter = Control.MOUSE_FILTER_IGNORE

	var backdrop := ColorRect.new()
	backdrop.color = Color(0, 0, 0, 0.4)
	backdrop.anchor_right = 1.0
	backdrop.anchor_bottom = 1.0
	add_child(backdrop)

	if FileAccess.file_exists(SUCCESS_SFX_PATH):
		SfxService.play(load(SUCCESS_SFX_PATH))

	# CenterContainer (bukan anchor 1-titik tanpa offset) supaya ikonnya
	# tidak kolaps ke size (0,0) — lihat bug yang sama di
	# parental_gate_dialog.gd, Decisions Log 2026-11-20.
	var center := CenterContainer.new()
	center.anchor_right = 1.0
	center.anchor_bottom = 1.0
	add_child(center)

	# Update 2026-11-22: pakai maskot "Wawa" pose merayakan (lihat
	# docs/ASSET_LIST.md #8) kalau filenya ada — fallback tanda ✓ polos
	# kalau belum. TETAP bukan skor/bintang, cuma ganti ikon perayaan.
	var mascot_path := "res://core/assets/images/mascot/wawa_merayakan.png"
	var icon: Control
	if FileAccess.file_exists(mascot_path):
		var mascot_icon := TextureRect.new()
		mascot_icon.texture = load(mascot_path)
		mascot_icon.custom_minimum_size = Vector2(220, 220)
		mascot_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		mascot_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		center.add_child(mascot_icon)
		icon = mascot_icon
	else:
		var checkmark := Label.new()
		checkmark.text = "✓"
		checkmark.add_theme_font_size_override("font_size", 96)
		checkmark.add_theme_color_override("font_color", AppColors.GOLD)
		center.add_child(checkmark)
		icon = checkmark

	var tween := create_tween()
	icon.scale = Vector2.ZERO
	tween.tween_property(icon, "scale", Vector2.ONE, 0.3).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

	await get_tree().create_timer(AUTO_CONTINUE_DELAY_SEC).timeout
	continued.emit()
