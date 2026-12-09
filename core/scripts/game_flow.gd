extends Node
## Pusat navigasi antar scene + katalog game + mode "Play acak infinite".
## Autoload singleton — satu sumber kebenaran untuk daftar game (sebelumnya
## duplikat di home.gd). Lihat obsidian-vault/Decisions Log.md 2026-11-20.
##
## Semua navigasi scene (Home, Settings, mini-game) WAJIB lewat `goto_scene`
## di sini, bukan `get_tree().change_scene_to_file()` langsung — supaya
## transisi fade & debounce anti-klik-ganda konsisten di seluruh app.

## `implemented: false` = belum ada logic game sungguhan (masih placeholder),
## jadi tidak masuk pool "Play acak". Ganti jadi true begitu modulnya selesai.
const GAMES := [
	{"name": "Angka", "kind": "angka", "scene": "res://features/feature_angka/Angka.tscn", "implemented": true},
	{"name": "Warna", "kind": "warna", "scene": "res://features/feature_warna/Warna.tscn", "implemented": true},
	{"name": "Hewan", "kind": "hewan", "scene": "res://features/feature_hewan/Hewan.tscn", "implemented": true},
	{"name": "Musik", "kind": "musik", "scene": "res://features/feature_musik/Musik.tscn", "implemented": true},
	{"name": "Mewarnai", "kind": "mewarnai", "scene": "res://features/feature_mewarnai/Mewarnai.tscn", "implemented": true},
	{"name": "Puzzle", "kind": "puzzle", "scene": "res://features/feature_puzzle/Puzzle.tscn", "implemented": true},
]

## true kalau sesi main sekarang dimulai lewat tombol Play (acak) — dipakai
## `finish_game_session()` untuk tahu harus lempar ke game acak lain atau
## balik ke Home.
var infinite_mode: bool = false

## true kalau sesi main sekarang dimulai lewat "Mulai main bareng" di
## `ParentGuide` (Settings, di belakang `ParentalGateDialog`) — dibaca modul
## yang punya 2 mekanik (sekarang cuma `feature_hewan`) buat pilih render
## mode Mandiri vs Bareng Orang Tua. Lihat obsidian-vault/Specs/feature_hewan.md.
var guided_mode: bool = false

const _NAV_DEBOUNCE_MS := 600
var _last_nav_time: int = -_NAV_DEBOUNCE_MS
var _busy: bool = false

## Update 2026-12-02 (lihat obsidian-vault/Plan Visual Besar - Board, BG
## Modul, Transisi.md §3, dilaporkan user: "efek transisi biasa saja"):
## fade hitam rata (`ColorRect.color:a` 0→1→0) diganti "iris wipe" —
## lingkaran warna AKSEN TUJUAN yang menutup dari titik tap lalu membuka
## lagi di scene baru, lewat `core/shaders/iris_wipe.gdshader`. `_fade_rect`
## (nama dipertahankan biar diff kecil) sekarang pakai `ShaderMaterial`,
## bukan warna polos — `color` property-nya sendiri sudah tidak dipakai lagi.
const IrisShader := preload("res://core/shaders/iris_wipe.gdshader")
const StarTexturePath := "res://core/assets/images/rewards/star_filled.png"
const _IRIS_CLOSE_DURATION := 0.2
const _IRIS_OPEN_DURATION := 0.25
const _FLOURISH_STAR_COUNT := 5
## Harus > radius_max terbesar yang mungkin dihitung `_max_iris_radius`
## (jarak pojok layar terjauh, biasanya <3 untuk UV+aspect manapun) —
## dipakai sebagai state "terbuka penuh" saat idle, BUKAN 0 (lihat komentar
## di `_ready`).
const _IDLE_OPEN_RADIUS := 5.0

var _fade_rect: ColorRect
var _fade_material: ShaderMaterial


func _ready() -> void:
	var fade_layer := CanvasLayer.new()
	fade_layer.layer = 100
	_fade_rect = ColorRect.new()
	_fade_material = ShaderMaterial.new()
	_fade_material.shader = IrisShader
	_fade_rect.material = _fade_material
	_fade_rect.anchor_right = 1.0
	_fade_rect.anchor_bottom = 1.0
	_fade_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	# Update 2026-12-03 (ketahuan lewat screenshot framebuffer langsung,
	# BUKAN cuma baca kode — lihat obsidian-vault/Decisions Log.md): radius
	# BESAR = terbuka (area di dalam radius transparan), radius KECIL/0 =
	# TERTUTUP PENUH (lihat math di core/shaders/iris_wipe.gdshader: di
	# radius 0, hampir semua titik layar "di luar" radius, jadi alpha~1 di
	# mana-mana = layar ketutup warna aksen). Sebelumnya di-set 0.0 dengan
	# asumsi TERBALIK (dikira 0 = bersih/terbuka) — akibatnya layar PERTAMA
	# yang tampil (sebelum goto_scene pernah dipanggil sama sekali) ketutup
	# penuh warna solid, bukan bersih. _IDLE_OPEN_RADIUS harus BESAR (bukan
	# 0) supaya idle = benar-benar terbuka/tidak menutupi apa pun.
	_fade_material.set_shader_parameter("radius", _IDLE_OPEN_RADIUS)
	fade_layer.add_child(_fade_rect)
	# call_deferred: saat autoload _ready() jalan, tree root masih "busy
	# setting up children" (main scene sedang diinstansiasi bersamaan) —
	# add_child langsung gagal. Lihat obsidian-vault/Decisions Log.md 2026-11-20.
	get_tree().root.add_child.call_deferred(fade_layer)


## Pindah scene dengan transisi iris-wipe berwarna `accent_color` (default
## SUNSHINE kalau pemanggil tidak kirim warna modul tujuan — lihat
## `_accent_for` di `scenes/game_modes.gd` untuk pola pengiriman aksen per
## modul). Debounce: panggilan berulang dalam 600ms diabaikan (cegah klik
## ganda cepat bikin navigasi dobel/nyasar).
func goto_scene(scene_path: String, accent_color: Color = AppColors.SUNSHINE) -> void:
	var now := Time.get_ticks_msec()
	if _busy or now - _last_nav_time < _NAV_DEBOUNCE_MS:
		return
	_last_nav_time = now
	_busy = true

	var root := get_tree().root
	var screen_size: Vector2 = Vector2(root.get_visible_rect().size)
	var tap_pos: Vector2 = root.get_mouse_position()
	var origin_uv: Vector2 = tap_pos / screen_size
	var aspect: float = screen_size.x / max(screen_size.y, 1.0)
	var radius_max := _max_iris_radius(origin_uv, aspect)

	_fade_material.set_shader_parameter("accent_color", Color(accent_color.r, accent_color.g, accent_color.b, 1.0))
	_fade_material.set_shader_parameter("origin", origin_uv)
	_fade_material.set_shader_parameter("aspect_ratio", aspect)
	_fade_material.set_shader_parameter("radius", radius_max)
	_spawn_tap_flourish(tap_pos, accent_color)

	# `change_scene_to_file` dipanggil LANGSUNG di antara 2 `await`, bukan
	# lewat `tween_callback` di tengah 1 Tween yang sama lalu lanjut
	# tween_property lagi — pola itu kepanggil, tidak error, tapi Tween-nya
	# diam (tidak pernah emit "finished") setelah callback jalan, ketahuan
	# lewat test harness headless (lihat obsidian-vault/Decisions Log.md
	# 2026-12-03). 2 Tween terpisah + await di antaranya terbukti aman.
	var close_tween := create_tween()
	close_tween.tween_property(_fade_material, "shader_parameter/radius", 0.0, _IRIS_CLOSE_DURATION)
	await close_tween.finished

	get_tree().change_scene_to_file(scene_path)

	var open_tween := create_tween()
	open_tween.tween_property(_fade_material, "shader_parameter/radius", radius_max, _IRIS_OPEN_DURATION)
	await open_tween.finished
	_busy = false


## Jarak terjauh dari `origin` (titik tap, UV 0-1) ke 4 pojok layar, di
## ruang UV yang sudah dikoreksi `aspect_ratio` (sumbu X dikali aspect,
## sama seperti shader) — supaya radius AWAL iris selalu cukup besar
## menutup SELURUH layar, berapa pun posisi tap & rasio layar device
## (HP vs tablet), bukan konstanta tebakan yang bisa kurang di layar lebar.
func _max_iris_radius(origin_uv: Vector2, aspect: float) -> float:
	var o := Vector2(origin_uv.x * aspect, origin_uv.y)
	var corners := [
		Vector2(0.0, 0.0), Vector2(aspect, 0.0),
		Vector2(0.0, 1.0), Vector2(aspect, 1.0),
	]
	var max_d := 0.0
	for c in corners:
		max_d = max(max_d, o.distance_to(c))
	return max_d + 0.02  # buffer kecil biar tepi smoothstep shader tidak terpotong


## Flourish murah (plan §3.1): beberapa bintang `star_filled.png` (aset
## yang SUDAH ADA, reward — bukan aset baru) muncul sekali pakai di titik
## tap, scatter kecil + fade out barengan iris mulai menutup. Dibikin child
## `root` (bukan scene yang akan diganti) supaya tetap kelihatan utuh
## walau scene berganti di tengah animasinya.
func _spawn_tap_flourish(tap_pos: Vector2, accent_color: Color) -> void:
	if not FileAccess.file_exists(StarTexturePath):
		return
	var root := get_tree().root
	var texture := load(StarTexturePath)
	for i in range(_FLOURISH_STAR_COUNT):
		var star := Sprite2D.new()
		star.texture = texture
		star.position = tap_pos
		star.scale = Vector2(0.4, 0.4)
		star.modulate = accent_color
		root.add_child(star)

		var angle := randf() * TAU
		var distance := randf_range(40.0, 90.0)
		var target := tap_pos + Vector2(cos(angle), sin(angle)) * distance

		var tween := create_tween()
		tween.set_parallel(true)
		tween.tween_property(star, "position", target, 0.3).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		tween.tween_property(star, "modulate:a", 0.0, 0.3)
		tween.chain().tween_callback(star.queue_free)


func start_random_game() -> void:
	infinite_mode = true
	guided_mode = false
	_goto_random_game()


## Dipakai `start_random_game()` (tombol "▶ Play" di Home, dipicu tap) —
## iris-wipe biasa, BEDA dari `_goto_random_game_gentle()` di bawah yang
## dipakai `finish_game_session()` (auto-continue, bukan tap). Lihat
## komentar `finish_game_session` untuk alasan 2 jalur terpisah ini.
func _goto_random_game() -> void:
	var pool: Array = GAMES.filter(func(g): return g["implemented"])
	if pool.is_empty():
		go_home()
		return
	var pick: Dictionary = pool[randi() % pool.size()]
	goto_scene(pick["scene"], _accent_for(pick["kind"]))


func start_specific_game(scene_path: String, accent_color: Color = AppColors.SUNSHINE) -> void:
	infinite_mode = false
	guided_mode = false
	goto_scene(scene_path, accent_color)


## Dipanggil dari tombol "Mulai main bareng" di `ParentGuide` — beda dari
## `start_specific_game` cuma soal `guided_mode`, supaya modul tujuan tahu
## harus render mekanik Bareng Orang Tua, bukan Mandiri.
func start_guided_game(scene_path: String, accent_color: Color = AppColors.SUNSHINE) -> void:
	infinite_mode = false
	guided_mode = true
	goto_scene(scene_path, accent_color)


func go_home() -> void:
	infinite_mode = false
	guided_mode = false
	goto_scene("res://scenes/Home.tscn")


## Dipanggil otomatis dari `StarRewardOverlay.continued` tiap mini-game
## selesai (bukan lewat tombol, auto-continue) — supaya mode infinite bisa
## lempar ke game acak lain tanpa mampir ke Home dulu.
##
## Update 2026-12-09 (diminta user): dipindah dari `goto_scene` (iris-wipe
## warna solid + bintang beterbangan dari posisi tap) ke `_goto_scene_gentle`
## (geser/slide, tanpa warna layar penuh) — KHUSUS buat titik ini (selesai
## main → lanjut otomatis), bukan navigasi lain. Alasan: transisi ini
## otomatis (tidak dipicu tap anak), jadi `tap_pos` di `goto_scene` tidak
## ada artinya (posisi mouse terakhir yang stale) DAN perubahan warna layar
## penuh yang cepat berpotensi jadi stimulus flash — berisiko untuk anak
## kecil yang sensitif cahaya/warna berkedip. Navigasi yang dipicu tap
## langsung oleh anak (tombol Home/Settings/dst) TETAP pakai `goto_scene`
## iris-wipe — itu dipicu aksi jelas, bukan otomatis, jadi tidak diubah.
func finish_game_session() -> void:
	if infinite_mode:
		_goto_random_game_gentle()
	else:
		_go_home_gentle()


func _go_home_gentle() -> void:
	infinite_mode = false
	guided_mode = false
	_goto_scene_gentle("res://scenes/Home.tscn")


func _goto_random_game_gentle() -> void:
	var pool: Array = GAMES.filter(func(g): return g["implemented"])
	if pool.is_empty():
		_go_home_gentle()
		return
	var pick: Dictionary = pool[randi() % pool.size()]
	_goto_scene_gentle(pick["scene"])


const _GENTLE_SLIDE_DURATION := 0.5

## Transisi "geser" tenang: screenshot layar SEKARANG (mini-game yang baru
## selesai) dijadikan gambar diam yang digeser pelan ke kiri, menyingkap
## scene berikutnya yang sudah diam di baliknya — BUKAN fade/flash warna
## penuh layar. Tidak ada partikel/bintang beterbangan (lihat komentar di
## `finish_game_session`). Dipakai HANYA untuk auto-continue selesai main.
func _goto_scene_gentle(scene_path: String) -> void:
	var now := Time.get_ticks_msec()
	if _busy or now - _last_nav_time < _NAV_DEBOUNCE_MS:
		return
	_last_nav_time = now
	_busy = true

	var root := get_tree().root
	var screen_size: Vector2 = Vector2(root.get_visible_rect().size)

	var snapshot_layer := CanvasLayer.new()
	snapshot_layer.layer = 100
	var snapshot_rect := TextureRect.new()
	snapshot_rect.position = Vector2.ZERO
	snapshot_rect.size = screen_size
	snapshot_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	snapshot_rect.texture = ImageTexture.create_from_image(root.get_texture().get_image())
	snapshot_layer.add_child(snapshot_rect)
	root.add_child(snapshot_layer)

	get_tree().change_scene_to_file(scene_path)
	# 2 frame biar scene baru sempat selesai di-_ready() & ter-render dulu
	# di belakang snapshot, sebelum snapshot mulai digeser — supaya tidak
	# ada 1 frame "layar kosong"/warna default yang kelihatan sekilas.
	await get_tree().process_frame
	await get_tree().process_frame

	var slide_tween := create_tween()
	slide_tween.tween_property(snapshot_rect, "position:x", -screen_size.x, _GENTLE_SLIDE_DURATION)\
		.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	await slide_tween.finished

	snapshot_layer.queue_free()
	_busy = false


## Duplikat kecil dari `scenes/game_modes.gd::_accent_for` — sengaja tidak
## di-share lewat 1 fungsi (scene itu bukan autoload, tidak bisa dipanggil
## dari sini tanpa depend balik), dan daftarnya pendek+stabil (6 modul).
func _accent_for(kind: String) -> Color:
	match kind:
		"angka": return AppColors.ACCENT_ANGKA
		"warna": return AppColors.ACCENT_WARNA
		"hewan": return AppColors.ACCENT_HEWAN
		"musik": return AppColors.ACCENT_MUSIK
		"mewarnai": return AppColors.ACCENT_MEWARNAI
		"puzzle": return AppColors.ACCENT_PUZZLE
		_: return AppColors.SUNSHINE
