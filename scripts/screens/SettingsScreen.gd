extends Control
## Settings Screen with audio controls, child-safety pledge, and safe progress reset.

@onready var bgm_slider: HSlider = $Layout/VBox/ContentRow/AudioPanel/VBox/BgmSlider
@onready var sfx_slider: HSlider = $Layout/VBox/ContentRow/AudioPanel/VBox/SfxSlider
@onready var mute_btn: Button = $Layout/VBox/ContentRow/AudioPanel/VBox/MuteButton
@onready var reset_confirm: ConfirmationDialog = $ResetConfirmDialog
@onready var status_label: Label = $Layout/VBox/ContentRow/AudioPanel/VBox/StatusLabel


func _ready() -> void:
	var settings: Dictionary = SaveManager.data.get("settings", {})
	bgm_slider.value = float(settings.get("bgm_volume", 0.60))
	sfx_slider.value = float(settings.get("sfx_volume", 0.85))
	_update_mute_button()


func _update_mute_button() -> void:
	var muted: bool = bool(SaveManager.data.get("settings", {}).get("muted", false))
	mute_btn.text = "All Sound: MUTED" if muted else "All Sound: ON"


func _on_bgm_slider_value_changed(value: float) -> void:
	SaveManager.data["settings"]["bgm_volume"] = value
	AudioManager.apply_settings()
	SaveManager.save_game()


func _on_sfx_slider_value_changed(value: float) -> void:
	SaveManager.data["settings"]["sfx_volume"] = value
	AudioManager.apply_settings()
	SaveManager.save_game()


func _on_mute_button_pressed() -> void:
	var settings: Dictionary = SaveManager.data["settings"]
	settings["muted"] = not bool(settings.get("muted", false))
	AudioManager.apply_settings()
	SaveManager.save_game()
	AudioManager.play_sfx("ui_pop")
	_update_mute_button()


func _on_reset_button_pressed() -> void:
	AudioManager.play_sfx("ui_pop")
	reset_confirm.popup_centered()


func _on_reset_confirm_dialog_confirmed() -> void:
	SaveManager.reset_game()
	AudioManager.apply_settings()
	status_label.text = "Saved progress has been reset!"
	AudioManager.play_sfx("ui_back")
	GameManager.change_screen("res://scenes/screens/MainMenu.tscn")


func _on_back_button_pressed() -> void:
	AudioManager.play_sfx("ui_back")
	SaveManager.save_game()
	if GameManager.has_any_pet():
		GameManager.change_screen("res://scenes/screens/PetHomeScreen.tscn")
	else:
		GameManager.change_screen("res://scenes/screens/MainMenu.tscn")
