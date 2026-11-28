extends Node
## Lightweight cartoon SFX & looping BGM manager with child-friendly gentle volumes.

const SFX_PATHS := {
	"ui_pop": "res://assets/audio/ui_pop.wav",
	"ui_back": "res://assets/audio/ui_back.wav",
	"coin": "res://assets/audio/coin.wav",
	"happy": "res://assets/audio/happy.wav",
	"jump": "res://assets/audio/jump.wav",
	"eat": "res://assets/audio/eat.wav",
	"drink": "res://assets/audio/drink.wav",
	"bubble": "res://assets/audio/bubble.wav",
	"splash": "res://assets/audio/splash.wav",
	"bonk": "res://assets/audio/bonk.wav",
	"sleep": "res://assets/audio/sleep.wav",
	"pet_puppy": "res://assets/audio/pet_puppy.wav",
	"pet_kitten": "res://assets/audio/pet_kitten.wav",
	"pet_bunny": "res://assets/audio/pet_bunny.wav",
}

const BGM_PATHS := {
	"cozy": "res://assets/audio/bgm_cozy.wav",
	"minigame": "res://assets/audio/bgm_minigame.wav",
}

var _sfx_streams: Dictionary = {}
var _bgm_streams: Dictionary = {}
var _sfx_players: Array[AudioStreamPlayer] = []
var _bgm_player: AudioStreamPlayer
var _current_bgm_key: String = ""
var _sfx_index: int = 0


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	for i in range(6):
		var player := AudioStreamPlayer.new()
		add_child(player)
		_sfx_players.append(player)

	_bgm_player = AudioStreamPlayer.new()
	_bgm_player.finished.connect(_on_bgm_finished)
	add_child(_bgm_player)

	for key in SFX_PATHS.keys():
		var path: String = SFX_PATHS[key]
		if ResourceLoader.exists(path):
			_sfx_streams[key] = load(path)
	for key in BGM_PATHS.keys():
		var path: String = BGM_PATHS[key]
		if ResourceLoader.exists(path):
			_bgm_streams[key] = load(path)

	apply_settings()


func apply_settings() -> void:
	var settings: Dictionary = SaveManager.data.get("settings", {})
	var muted: bool = bool(settings.get("muted", false))
	var sfx_vol: float = clampf(float(settings.get("sfx_volume", 0.85)), 0.0, 1.0)
	var bgm_vol: float = clampf(float(settings.get("bgm_volume", 0.60)), 0.0, 1.0)

	var sfx_db := -80.0 if (muted or sfx_vol <= 0.01) else linear_to_db(sfx_vol)
	var bgm_db := -80.0 if (muted or bgm_vol <= 0.01) else linear_to_db(bgm_vol * 0.65)

	for p in _sfx_players:
		p.volume_db = sfx_db
	if _bgm_player:
		_bgm_player.volume_db = bgm_db


func play_sfx(key: String) -> void:
	if not _sfx_streams.has(key):
		return
	var settings: Dictionary = SaveManager.data.get("settings", {})
	if bool(settings.get("muted", false)):
		return
	var player := _sfx_players[_sfx_index]
	_sfx_index = (_sfx_index + 1) % _sfx_players.size()
	player.stream = _sfx_streams[key]
	player.play()


func play_bgm(key: String) -> void:
	if _current_bgm_key == key and _bgm_player.playing:
		return
	_current_bgm_key = key
	if not _bgm_streams.has(key):
		return
	_bgm_player.stream = _bgm_streams[key]
	_bgm_player.play()


func stop_bgm() -> void:
	_current_bgm_key = ""
	if _bgm_player:
		_bgm_player.stop()


func _on_bgm_finished() -> void:
	if _current_bgm_key != "" and _bgm_streams.has(_current_bgm_key):
		_bgm_player.play()
