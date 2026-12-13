extends CharacterBody2D

# Pengaturan yang bisa diubah di Inspector.
@export var speed: float = 300.0
@export var jump_strength: float = 580.0
@export var gravity: float = 1400.0

const IDLE_TEXTURE := preload("res://assets/ball_idle.png")
const DIZZY_TEXTURE := preload("res://assets/ball_dizzy.png")
const HAPPY_TEXTURE := preload("res://assets/ball_happy.png")
const ROLL_RADIUS := 32.0 # samakan dengan radius CircleShape2D di player.tscn

var controls_enabled: bool = true
var hearts := 3
var invulnerable := false
var _hit_serial := 0
var _face_serial := 0
var _dizzy := false

func _ready() -> void:
	add_to_group("player")
	AudioManager.play_music("game")

func _physics_process(delta: float) -> void:
	# Gravitasi: tarik ke bawah selama tidak berada di lantai.
	if not is_on_floor():
		velocity.y += gravity * delta

	# Lompat hanya saat tombol ditekan dan bola berada di lantai.
	if controls_enabled and Input.is_action_just_pressed("jump") and is_on_floor():
		velocity.y = -jump_strength
		AudioManager.play_sfx("jump")

	# Gerak kiri/kanan: -1 (kiri), 0 (diam), 1 (kanan).
	var direction := 0.0
	if controls_enabled:
		direction = Input.get_axis("move_left", "move_right")
	velocity.x = direction * speed

	# Gerakkan dan tangani tabrakan.
	move_and_slide()

	# Putar hanya Visual, mengikuti kecepatan nyata (rol tanpa selip).
	if controls_enabled and hearts > 0 and is_on_floor():
		$Visual.rotation = wrapf($Visual.rotation + velocity.x * delta / ROLL_RADIUS, -PI, PI)

# Kembali ke titik spawn setelah jatuh ke lubang.
func respawn(at_position: Vector2) -> void:
	global_position = at_position
	velocity = Vector2.ZERO
	$Camera2D.reset_smoothing()
	# Batalkan efek pusing yang mungkin masih berjalan.
	_hit_serial += 1
	_face_serial += 1
	_dizzy = false
	invulnerable = false
	$Visual.texture = IDLE_TEXTURE
	$Visual.modulate.a = 1.0
	$Visual.rotation = 0.0

# Matikan kontrol saat level selesai; gravitasi tetap aktif.
func freeze() -> void:
	controls_enabled = false

# Kehilangan 1 hati lalu respawn; jika habis, tampilkan Game Over.
func hit_and_respawn(spawn_pos: Vector2) -> void:
	if not controls_enabled:
		return
	if hearts <= 0:
		return
	hearts -= 1
	get_tree().call_group("hud", "update_hearts", hearts)
	if hearts <= 0:
		_die_and_show_game_over("Nyawa habis")
		return
	AudioManager.play_sfx("hit")
	respawn(spawn_pos)
	_play_dizzy(0.5)

# Kena monster: kehilangan 1 hati tanpa respawn.
func take_hit() -> void:
	if not controls_enabled:
		return
	if invulnerable:
		return

	hearts -= 1
	get_tree().call_group("hud", "update_hearts", hearts)
	if hearts <= 0:
		_die_and_show_game_over("Nyawa habis")
		return
	AudioManager.play_sfx("hit")

	invulnerable = true
	_hit_serial += 1
	var serial := _hit_serial

	# Ekspresi pusing, sedikit transparan, dan memantul kecil.
	var face := _set_face(DIZZY_TEXTURE)
	_dizzy = true
	$Visual.modulate.a = 0.45
	velocity.y = -300.0

	await get_tree().create_timer(0.5).timeout
	if not is_inside_tree() or serial != _hit_serial:
		return
	if face == _face_serial:
		_dizzy = false
		$Visual.texture = IDLE_TEXTURE

	await get_tree().create_timer(0.5).timeout
	if not is_inside_tree() or serial != _hit_serial:
		return
	$Visual.modulate.a = 1.0
	invulnerable = false

# Ganti tekstur wajah dan batalkan timer wajah yang lebih lama.
func _set_face(texture: Texture2D) -> int:
	_face_serial += 1
	$Visual.texture = texture
	return _face_serial

# Wajah pusing sebentar (spike/lubang), lalu kembali ke wajah idle.
func _play_dizzy(delay: float) -> void:
	_dizzy = true
	var serial := _set_face(DIZZY_TEXTURE)
	await get_tree().create_timer(delay).timeout
	if not is_inside_tree() or serial != _face_serial:
		return
	_dizzy = false
	$Visual.texture = IDLE_TEXTURE

# Nyawa habis: wajah pusing ditahan, Game Over tampil tanpa jeda.
func _die_and_show_game_over(reason: String) -> void:
	_dizzy = true
	_hit_serial += 1
	_set_face(DIZZY_TEXTURE)
	get_tree().call_group("game_over_screen", "show_screen", reason)

# Dipanggil coin.gd saat koin diambil; tidak menimpa wajah pusing.
func show_happy() -> void:
	if _dizzy or invulnerable or not controls_enabled or hearts <= 0:
		return
	var serial := _set_face(HAPPY_TEXTURE)
	await get_tree().create_timer(0.4).timeout
	if not is_inside_tree() or serial != _face_serial:
		return
	$Visual.texture = IDLE_TEXTURE
