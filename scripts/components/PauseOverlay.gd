extends CanvasLayer
class_name PauseOverlay
## Reusable pause/resume modal overlay for Pet Home and Mini-Games.

signal resumed
signal restart_requested
signal exit_requested

@export var show_restart: bool = false

@onready var restart_btn: Button = $Center/Panel/VBox/RestartButton
@onready var mute_btn: Button = $Center/Panel/VBox/MuteButton


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	visible = false
	restart_btn.visible = show_restart
	_update_mute_text()


func open_pause() -> void:
	AudioManager.play_sfx("ui_pop")
	_update_mute_text()
	visible = true
	get_tree().paused = true


func close_pause() -> void:
	AudioManager.play_sfx("ui_pop")
	visible = false
	get_tree().paused = false
	resumed.emit()


func _update_mute_text() -> void:
	var muted: bool = bool(SaveManager.data.get("settings", {}).get("muted", false))
	mute_btn.text = "Sound: OFF" if muted else "Sound: ON"


func _on_resume_button_pressed() -> void:
	close_pause()


func _on_restart_button_pressed() -> void:
	AudioManager.play_sfx("ui_pop")
	visible = false
	get_tree().paused = false
	restart_requested.emit()


func _on_mute_button_pressed() -> void:
	var settings: Dictionary = SaveManager.data["settings"]
	settings["muted"] = not bool(settings.get("muted", false))
	AudioManager.apply_settings()
	SaveManager.save_game()
	AudioManager.play_sfx("ui_pop")
	_update_mute_text()


func _on_home_button_pressed() -> void:
	AudioManager.play_sfx("ui_back")
	visible = false
	get_tree().paused = false
	SaveManager.save_game()
	exit_requested.emit()
