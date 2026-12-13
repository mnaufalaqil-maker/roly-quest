extends Node

# --- Volume (dB). Ubah angka di sini untuk tuning. ---
const SFX_VOLUME_DB: float = -4.0
const MUSIC_VOLUME_DB: float = -12.0

const SFX_POOL_SIZE := 6

# Nama suara -> path. File tidak ada = suara diabaikan, game tetap jalan.
const SOUND_PATHS := {
	"jump": "res://audio/sfx/jump.mp3",
	"coin": "res://audio/sfx/coin.mp3",
	"hit": "res://audio/sfx/hit.mp3",
	"death": "res://audio/sfx/death.mp3",
	"finish": "res://audio/sfx/finish.mp3",
	"click": "res://audio/sfx/click.mp3",
	"tick": "res://audio/sfx/tick.mp3",
	"timeout": "res://audio/sfx/timeout.mp3",
}

const MUSIC_PATHS := {
	"game": "res://audio/music/game.mp3",
}

var _sfx: Dictionary = {}           # nama -> AudioStream
var _music: Dictionary = {}         # nama -> AudioStream
var _warned_paths: Dictionary = {}  # path -> true (warning cukup sekali)
var _sfx_players: Array[AudioStreamPlayer] = []
var _sfx_next := 0
var _music_player: AudioStreamPlayer
var _current_music := ""

func _ready() -> void:
	for i in SFX_POOL_SIZE:
		var player := AudioStreamPlayer.new()
		player.volume_db = SFX_VOLUME_DB
		add_child(player)
		_sfx_players.append(player)
	_music_player = AudioStreamPlayer.new()
	_music_player.volume_db = MUSIC_VOLUME_DB
	add_child(_music_player)
	for key in SOUND_PATHS.keys():
		_load_stream(key, SOUND_PATHS[key], _sfx)
	for key in MUSIC_PATHS.keys():
		_load_stream(key, MUSIC_PATHS[key], _music)

func _load_stream(key: String, path: String, target: Dictionary) -> void:
	if not ResourceLoader.exists(path):
		_warn_missing(path)
		return
	target[key] = load(path)

func _warn_missing(path: String) -> void:
	if _warned_paths.has(path):
		return
	_warned_paths[path] = true
	push_warning("AudioManager: file tidak ditemukan: %s" % path)

func _acquire_sfx_player() -> AudioStreamPlayer:
	# Pakai player yang kosong agar suara yang tumpang tindih tidak saling memotong.
	for player in _sfx_players:
		if not player.playing:
			return player
	# Kalau semua sibuk, bergiliran (round-robin).
	var chosen: AudioStreamPlayer = _sfx_players[_sfx_next]
	_sfx_next = (_sfx_next + 1) % _sfx_players.size()
	return chosen

func play_sfx(sound_name: String) -> void:
	if not _sfx.has(sound_name):
		return
	var player := _acquire_sfx_player()
	player.stream = _sfx[sound_name]
	player.play()

func play_music(track_name: String) -> void:
	if not _music.has(track_name):
		return
	# Sudah diputar? Jangan mulai ulang (misalnya setelah reload_current_scene).
	if _current_music == track_name and _music_player.playing:
		return
	var stream = _music[track_name]
	# Loop mengikuti Import setting file. Kalau tipenya punya properti "loop"
	# dan masih mati, nyalakan di kode. Tanpa sinyal, tanpa .connect().
	if "loop" in stream and not stream.get("loop"):
		stream.set("loop", true)
	_music_player.stream = stream
	_music_player.play()
	_current_music = track_name

func stop_music() -> void:
	_music_player.stop()
	_current_music = ""
