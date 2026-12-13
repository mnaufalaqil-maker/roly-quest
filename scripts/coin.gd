extends Area2D

const BURST_SCENE := preload("res://scenes/coin_burst.tscn")
# Lebar minimum (35% dari skala awal) supaya koin tidak terlalu tipis.
const MIN_WIDTH_RATIO := 0.35

# Kecepatan putaran dalam radian per detik (3.0 = satu putaran ~2.09 detik).
@export var spin_speed: float = 3.0

@onready var _visual: Sprite2D = $Visual

var _collected := false
var _spin_time := 0.0
var _base_scale_x := 0.0

func _ready() -> void:
	# Baca skala awal Visual sekali saja (0.23 dari coin.tscn, tidak di-hardcode).
	_base_scale_x = _visual.scale.x
	# Fase awal acak supaya semua koin tidak berputar serempak.
	_spin_time = randf() * TAU

func _process(delta: float) -> void:
	if _collected:
		return
	_spin_time += delta * spin_speed
	# Sumbu Y tidak disentuh; hanya lebar (X) yang berubah seperti koin berputar.
	var width := cos(_spin_time)
	if width >= 0.0:
		width = maxf(width, MIN_WIDTH_RATIO)
	else:
		width = minf(width, -MIN_WIDTH_RATIO)
	_visual.scale.x = _base_scale_x * width

# Dipanggil oleh sinyal body_entered (disambung manual di panel Signals).
func _on_body_entered(body: Node2D) -> void:
	if _collected or not body.has_method("respawn"):
		return
	_collected = true
	AudioManager.play_sfx("coin")
	if body.has_method("show_happy"):
		body.show_happy()
	get_tree().call_group("level_stats", "add_coin")
	# Efek visual: spawn di scene level, bukan sebagai anak koin.
	var burst := BURST_SCENE.instantiate()
	get_tree().current_scene.add_child(burst)
	burst.global_position = global_position
	burst.emitting = true
	queue_free()
