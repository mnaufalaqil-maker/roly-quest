extends Area2D

# Pengaturan naik-turun monster (bisa diubah di Inspector).
@export var bob_height: float = 30.0
@export var bob_speed: float = 2.0

# Patroli horizontal (bisa diubah per-instance di Inspector).
# 0 = tidak patroli, perilaku sama seperti sebelumnya.
@export var patrol_distance: float = 0.0
@export var patrol_speed: float = 90.0

const LOW_TEXTURE := preload("res://assets/monster_low.png")
const HIGH_TEXTURE := preload("res://assets/monster_high.png")

@onready var visual: Sprite2D = $Visual

var _start_position := Vector2.ZERO
var _time := 0.0
var _is_high := false
var _patrol_direction: float = 1.0

func _ready() -> void:
	_start_position = position
	_apply_pose(false)

func _process(delta: float) -> void:
	_time += delta

	# 0 = paling bawah, 1 = paling atas.
	var progress := (1.0 - cos(_time * bob_speed)) * 0.5

	# Seluruh node bergerak, jadi collision ikut bergerak bersama Visual.
	position.y = _start_position.y - bob_height * progress

	# Patroli horizontal: hitbox ikut karena ini node Area2D yang sama.
	if patrol_distance > 0.0:
		position.x += absf(patrol_speed) * _patrol_direction * delta

		var left_limit := _start_position.x - patrol_distance
		var right_limit := _start_position.x + patrol_distance
		if position.x >= right_limit:
			position.x = right_limit
			_patrol_direction = -1.0
		elif position.x <= left_limit:
			position.x = left_limit
			_patrol_direction = 1.0

		# Hadapi arah jalan: cuma ubah tanda scale.x, ukuran tetap sama.
		visual.scale.x = absf(visual.scale.x) * _patrol_direction

	# Pose jongkok di setengah putaran bawah, pose memanjang di setengah atas.
	var should_be_high := progress >= 0.5
	if should_be_high != _is_high:
		_apply_pose(should_be_high)

# Ganti pose dan tempelkan sisi bawah sprite ke titik asal node.
func _apply_pose(is_high: bool) -> void:
	_is_high = is_high
	visual.texture = HIGH_TEXTURE if is_high else LOW_TEXTURE
	visual.offset.y = -visual.texture.get_height() * 0.5

# Dipanggil oleh sinyal body_entered (disambung manual di panel Signals).
func _on_body_entered(body: Node2D) -> void:
	if body.has_method("take_hit"):
		body.take_hit()
