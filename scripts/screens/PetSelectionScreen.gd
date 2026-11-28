extends Control
## Pet Selection Screen for Cute Puppy, Cute Kitten, and Cute Bunny.

@onready var name_input: LineEdit = $Layout/VBox/BottomPanel/HBox/NameInput
@onready var tagline_label: Label = $Layout/VBox/TaglineLabel
@onready var adopt_btn: Button = $Layout/VBox/BottomPanel/HBox/AdoptButton
@onready var puppy_preview: PetCharacter = $Layout/VBox/CardsRow/PuppyCard/VBox/PreviewWrap/PetCharacter
@onready var kitten_preview: PetCharacter = $Layout/VBox/CardsRow/KittenCard/VBox/PreviewWrap/PetCharacter
@onready var bunny_preview: PetCharacter = $Layout/VBox/CardsRow/BunnyCard/VBox/PreviewWrap/PetCharacter
@onready var puppy_card: PanelContainer = $Layout/VBox/CardsRow/PuppyCard
@onready var kitten_card: PanelContainer = $Layout/VBox/CardsRow/KittenCard
@onready var bunny_card: PanelContainer = $Layout/VBox/CardsRow/BunnyCard
@onready var puppy_btn: Button = $Layout/VBox/CardsRow/PuppyCard/VBox/SelectButton
@onready var kitten_btn: Button = $Layout/VBox/CardsRow/KittenCard/VBox/SelectButton
@onready var bunny_btn: Button = $Layout/VBox/CardsRow/BunnyCard/VBox/SelectButton

var selected_species: String = "puppy"


func _ready() -> void:
	puppy_preview.set_species("puppy")
	puppy_preview.set_mood("happy")
	kitten_preview.set_species("kitten")
	kitten_preview.set_mood("happy")
	bunny_preview.set_species("bunny")
	bunny_preview.set_mood("happy")

	var active := GameManager.get_active_pet_id()
	if active != "" and CatalogData.PETS.has(active):
		selected_species = active
	_select_pet(selected_species, false)


func _select_pet(species: String, play_sound: bool = true) -> void:
	selected_species = species
	var info: Dictionary = CatalogData.PETS[species]
	tagline_label.text = info["tagline"]

	var existing: Dictionary = SaveManager.data.get("pets", {}).get(species, {})
	if not existing.is_empty():
		name_input.text = str(existing.get("custom_name", info["default_name"]))
		adopt_btn.text = "Play with %s!" % name_input.text
	else:
		name_input.text = str(info["default_name"])
		adopt_btn.text = "Adopt Pet!"

	puppy_card.modulate = Color.WHITE if species == "puppy" else Color(0.92, 0.92, 0.95, 0.92)
	kitten_card.modulate = Color.WHITE if species == "kitten" else Color(0.92, 0.92, 0.95, 0.92)
	bunny_card.modulate = Color.WHITE if species == "bunny" else Color(0.92, 0.92, 0.95, 0.92)

	puppy_btn.text = "Selected!" if species == "puppy" else "Choose Puppy"
	kitten_btn.text = "Selected!" if species == "kitten" else "Choose Kitten"
	bunny_btn.text = "Selected!" if species == "bunny" else "Choose Bunny"

	if play_sound:
		AudioManager.play_sfx(info["voice_sfx"])
		match species:
			"puppy": puppy_preview.play_jump_happy()
			"kitten": kitten_preview.play_jump_happy()
			"bunny": bunny_preview.play_jump_happy()


func _on_puppy_select_pressed() -> void:
	_select_pet("puppy")


func _on_kitten_select_pressed() -> void:
	_select_pet("kitten")


func _on_bunny_select_pressed() -> void:
	_select_pet("bunny")


func _on_adopt_button_pressed() -> void:
	AudioManager.play_sfx("happy")
	GameManager.adopt_pet(selected_species, name_input.text)
	GameManager.change_screen("res://scenes/screens/PetHomeScreen.tscn")


func _on_back_button_pressed() -> void:
	AudioManager.play_sfx("ui_back")
	GameManager.change_screen("res://scenes/screens/MainMenu.tscn")
