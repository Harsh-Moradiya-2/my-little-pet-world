extends Node
## Handles offline-first local JSON persistence and Android/desktop lifecycle saves.

const DEFAULT_SAVE_PATH := "user://save_data.json"
const SAVE_VERSION := 1

var save_path: String = DEFAULT_SAVE_PATH
var data: Dictionary = {}


func _ready() -> void:
	load_game()


func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_PAUSED \
			or what == NOTIFICATION_APPLICATION_FOCUS_OUT \
			or what == NOTIFICATION_WM_CLOSE_REQUEST:
		save_game()


func create_default_data() -> Dictionary:
	return {
		"version": SAVE_VERSION,
		"coins": 100,
		"active_pet_id": "",
		"pets": {},
		"owned_items": [],
		"room": {
			"toys": "",
			"beds": "",
			"decor": "",
		},
		"high_scores": {
			"ball_catch": 0,
			"jump_challenge": 0,
			"food_catch": 0,
		},
		"settings": {
			"sfx_volume": 0.85,
			"bgm_volume": 0.60,
			"muted": false,
		},
	}


func load_game() -> Dictionary:
	data = create_default_data()
	if not FileAccess.file_exists(save_path):
		return data

	var file := FileAccess.open(save_path, FileAccess.READ)
	if file == null:
		push_warning("SaveManager: Could not open save file, using defaults.")
		return data

	var text := file.get_as_text()
	file.close()
	var parsed: Variant = JSON.parse_string(text)
	if typeof(parsed) != TYPE_DICTIONARY:
		push_warning("SaveManager: Corrupt save JSON, resetting to defaults.")
		return data

	_merge_defaults(data, parsed)
	return data


func save_game() -> bool:
	if data.is_empty():
		data = create_default_data()
	var tmp_path := save_path + ".tmp"
	var file := FileAccess.open(tmp_path, FileAccess.WRITE)
	if file == null:
		push_warning("SaveManager: Failed to open temp save file at %s" % tmp_path)
		return false
	file.store_string(JSON.stringify(data, "\t"))
	file.close()

	if FileAccess.file_exists(save_path):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(save_path))
	var err := DirAccess.rename_absolute(
		ProjectSettings.globalize_path(tmp_path),
		ProjectSettings.globalize_path(save_path)
	)
	if err != OK:
		# Fallback direct write if rename fails on some platforms
		var direct := FileAccess.open(save_path, FileAccess.WRITE)
		if direct == null:
			return false
		direct.store_string(JSON.stringify(data, "\t"))
		direct.close()
	return true


func reset_game() -> void:
	data = create_default_data()
	save_game()


func _merge_defaults(target: Dictionary, source: Dictionary) -> void:
	for key in source.keys():
		if not target.has(key):
			target[key] = source[key]
		elif typeof(target[key]) == TYPE_DICTIONARY and typeof(source[key]) == TYPE_DICTIONARY:
			_merge_defaults(target[key], source[key])
		else:
			target[key] = source[key]
