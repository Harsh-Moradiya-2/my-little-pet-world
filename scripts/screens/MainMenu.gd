extends Control
## Main Menu with Play/Continue, Adopt/Switch Pet, and Settings.

@onready var play_btn: Button = $Layout/VBox/MainRow/ButtonsPanel/VBox/PlayButton
@onready var switch_btn: Button = $Layout/VBox/MainRow/ButtonsPanel/VBox/AdoptButton
@onready var pet_preview: PetCharacter = $Layout/VBox/MainRow/PreviewCard/PreviewAnchor/PetCharacter
@onready var pet_greeting: Label = $Layout/VBox/MainRow/PreviewCard/VBox/PetGreeting


func _ready() -> void:
	AudioManager.play_bgm("cozy")
	var has_pet := GameManager.has_any_pet()
	play_btn.text = "Play with Pet" if has_pet else "Adopt Your First Pet!"
	switch_btn.text = "Switch / Adopt Pet" if has_pet else "Choose a Pet"

	if has_pet:
		var pet := GameManager.get_active_pet()
		pet_preview.set_species(str(pet.get("species", "puppy")))
		pet_preview.set_mood("happy")
		pet_preview.refresh_equipment()
		pet_greeting.text = "Hi! %s missed you!" % str(pet.get("custom_name", "Sunny"))
	else:
		pet_preview.set_species("puppy")
		pet_preview.set_mood("happy")
		pet_greeting.text = "3 cute pets are waiting!"


func _on_play_button_pressed() -> void:
	AudioManager.play_sfx("ui_pop")
	if GameManager.has_any_pet():
		GameManager.change_screen("res://scenes/screens/PetHomeScreen.tscn")
	else:
		GameManager.change_screen("res://scenes/screens/PetSelectionScreen.tscn")


func _on_adopt_button_pressed() -> void:
	AudioManager.play_sfx("ui_pop")
	GameManager.change_screen("res://scenes/screens/PetSelectionScreen.tscn")


func _on_settings_button_pressed() -> void:
	AudioManager.play_sfx("ui_pop")
	GameManager.change_screen("res://scenes/screens/SettingsScreen.tscn")
