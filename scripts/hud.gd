extends CanvasLayer

@export var time_limit: float = 25.0

const TIMER_WARNING_COLOR := Color(1.0, 0.25, 0.25, 1.0)

@onready var coin_label: Label = $CoinLabel
@onready var timer_label: Label = $TimerLabel
@onready var heart_icons := [$Heart1, $Heart2, $Heart3]

var coins_collected := 0
var total_coins := 0
var level_finished := false
var elapsed_time := 0.0
var timer_running := true

# Animasi UI (hanya visual, tidak mengubah logika permainan).
var _last_hearts := 3
var _heart_tweens := [null, null, null]
var _coin_tween: Tween
var _timer_tween: Tween
var _timer_warning := false
var _last_tick_second := -1

func _ready() -> void:
	# Pivot di tengah agar animasi scale membesar dari pusat, bukan kiri-atas.
	coin_label.pivot_offset = coin_label.size * 0.5
	timer_label.pivot_offset = timer_label.size * 0.5
	for heart in heart_icons:
		heart.pivot_offset = heart.size * 0.5
	update_hearts(3)
	_update_timer_label()
	# Tunggu satu frame agar semua koin sudah masuk grup.
	call_deferred("_count_coins")

func _process(delta: float) -> void:
	if not timer_running or level_finished:
		return
	elapsed_time += delta
	_update_timer_warning()
	if elapsed_time >= time_limit:
		elapsed_time = time_limit
		_update_timer_label()
		stop_timer()
		get_tree().call_group("game_over_screen", "show_screen", "Waktu habis")
	else:
		_update_timer_label()
		var seconds_left := int(ceilf(_time_left()))
		if seconds_left != _last_tick_second and seconds_left > 0 and seconds_left <= 5:
			_last_tick_second = seconds_left
			AudioManager.play_sfx("tick")

func _count_coins() -> void:
	total_coins = get_tree().get_nodes_in_group("coins").size()
	_update_label()

# Dipanggil oleh setiap koin yang diambil.
func add_coin() -> void:
	coins_collected += 1
	_update_label()
	_bump_coin_label()

# Dipanggil oleh layar Level Selesai.
func mark_finished() -> void:
	level_finished = true
	# Pastikan denyut merah timer tidak jalan di belakang panel Level Selesai.
	_set_timer_warning(false)

func get_collected() -> int:
	return coins_collected

func get_total() -> int:
	return total_coins

func get_stars() -> int:
	if total_coins == 0:
		return 3
	if coins_collected >= total_coins:
		return 3
	if coins_collected * 2 >= total_coins:
		return 2
	if level_finished:
		return 1
	return 0

# Tampilkan hati sesuai sisa nyawa.
func update_hearts(remaining: int) -> void:
	var previous := _last_hearts
	var lost_index := -1
	if remaining < previous and remaining >= 0 and remaining < heart_icons.size():
		lost_index = remaining
	# Selalu perbarui jumlah hati, apa pun jalur kodenya.
	_last_hearts = remaining
	for i in heart_icons.size():
		heart_icons[i].visible = i < remaining
	if lost_index != -1:
		_play_heart_pop(lost_index)
	elif remaining > previous:
		# Hati dipulihkan: hentikan animasi yang mungkin masih berjalan.
		_reset_heart_tweens()

# Hentikan stopwatch saat level selesai.
func stop_timer() -> void:
	timer_running = false
	_set_timer_warning(false)
	_update_timer_label()

func get_time_string() -> String:
	return _format_time(elapsed_time)

func _time_left() -> float:
	return maxf(time_limit - elapsed_time, 0.0)

func _update_timer_label() -> void:
	timer_label.text = _format_time(ceilf(_time_left()))

func _format_time(seconds: float) -> String:
	var total_seconds := int(seconds)
	var minutes := total_seconds / 60
	var secs := total_seconds % 60
	return "%02d:%02d" % [minutes, secs]

func _update_label() -> void:
	coin_label.text = "Koin: %d/%d" % [coins_collected, total_coins]

# Hati yang baru hilang: membesar, bergoyang, lalu disembunyikan.
func _play_heart_pop(index: int) -> void:
	var heart: TextureRect = heart_icons[index]
	heart.visible = true
	heart.scale = Vector2.ONE
	heart.rotation = 0.0
	if _heart_tweens[index] != null and _heart_tweens[index].is_valid():
		_heart_tweens[index].kill()
	var tween := create_tween()
	_heart_tweens[index] = tween
	tween.tween_property(heart, "scale", Vector2(1.35, 1.35), 0.08).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tween.parallel().tween_property(heart, "rotation", 0.25, 0.08)
	tween.tween_property(heart, "scale", Vector2(0.9, 0.9), 0.08)
	tween.parallel().tween_property(heart, "rotation", -0.2, 0.08)
	tween.tween_property(heart, "scale", Vector2.ONE, 0.12).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tween.parallel().tween_property(heart, "rotation", 0.0, 0.12)
	tween.tween_callback(_finish_heart_pop.bind(index))

# Dipanggil setelah animasi hati selesai. Hanya sembunyikan jika hati itu
# memang masih kosong; kalau hati sudah dipulihkan, jangan diapa-apakan.
func _finish_heart_pop(index: int) -> void:
	_heart_tweens[index] = null
	# Pengaman: jangan sentuh apa pun jika HUD sudah keluar dari scene (Ulangi).
	if not is_inside_tree():
		return
	if index >= _last_hearts:
		var heart: TextureRect = heart_icons[index]
		heart.visible = false
		heart.scale = Vector2.ONE
		heart.rotation = 0.0

# Batalkan semua animasi hati dan kembalikan bentuk aslinya.
func _reset_heart_tweens() -> void:
	for i in heart_icons.size():
		if _heart_tweens[i] != null and _heart_tweens[i].is_valid():
			_heart_tweens[i].kill()
		_heart_tweens[i] = null
		heart_icons[i].scale = Vector2.ONE
		heart_icons[i].rotation = 0.0

# Label koin memantul kecil setiap kali jumlah koin bertambah.
func _bump_coin_label() -> void:
	if _coin_tween != null and _coin_tween.is_valid():
		_coin_tween.kill()
	coin_label.scale = Vector2.ONE
	_coin_tween = create_tween()
	_coin_tween.tween_property(coin_label, "scale", Vector2(1.18, 1.18), 0.08).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	_coin_tween.tween_property(coin_label, "scale", Vector2.ONE, 0.12).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

# Nyalakan/matikan mode peringatan waktu (<= 10 detik).
func _update_timer_warning() -> void:
	_set_timer_warning(_time_left() <= 10.0)

func _set_timer_warning(on: bool) -> void:
	if _timer_warning == on:
		return
	_timer_warning = on
	if _timer_tween != null and _timer_tween.is_valid():
		_timer_tween.kill()
	timer_label.scale = Vector2.ONE
	if on:
		timer_label.add_theme_color_override("font_color", TIMER_WARNING_COLOR)
		_timer_tween = create_tween()
		_timer_tween.set_loops()
		_timer_tween.tween_property(timer_label, "scale", Vector2(1.06, 1.06), 0.45).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		_timer_tween.tween_property(timer_label, "scale", Vector2.ONE, 0.45).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	else:
		# Hapus override supaya warna kembali ke warna asli dari scene.
		timer_label.remove_theme_color_override("font_color")
