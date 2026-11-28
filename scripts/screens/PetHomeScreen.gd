extends Control
## Main cozy Pet Home room with live stats, room customization, care dock, and navigation.

@onready var pet_name_label: Label = $HUDMargin/HUDVBox/TopRow/PetBadge/HBox/PetNameLabel
@onready var mood_label: Label = $HUDMargin/HUDVBox/TopRow/PetBadge/HBox/MoodLabel
@onready var hunger_bar: StatBar = $HUDMargin/HUDVBox/StatsRow/HungerBar
@onready var happiness_bar: StatBar = $HUDMargin/HUDVBox/StatsRow/HappinessBar
@onready var energy_bar: StatBar = $HUDMargin/HUDVBox/StatsRow/EnergyBar
@onready var cleanliness_bar: StatBar = $HUDMargin/HUDVBox/StatsRow/CleanlinessBar
@onready var pet_char: PetCharacter = $RoomStage/PetAnchor/PetCharacter
@onready var bed_sprite: TextureRect = $RoomStage/BedSlot
@onready var decor_sprite: TextureRect = $RoomStage/DecorSlot
@onready var toy_btn: Button = $RoomStage/ToyButton
@onready var toy_icon: TextureRect = $RoomStage/ToyButton/ToyIcon
@onready var night_overlay: ColorRect = $NightOverlay
@onready var sleep_btn: Button = $HUDMargin/HUDVBox/BottomDock/VBox/CareRow/SleepButton
@onready var pause_overlay: PauseOverlay = $PauseOverlay


func _ready() -> void:
	AudioManager.play_bgm("cozy")
	if not GameManager.has_any_pet():
		GameManager.adopt_pet("puppy", "Sunny")

	GameManager.is_home_active = true
	GameManager.stats_changed.connect(_on_stats_changed)
	GameManager.equipment_changed.connect(_refresh_room_and_equipment)
	GameManager.pet_reaction_requested.connect(_on_pet_reaction)
	pause_overlay.exit_requested.connect(func(): GameManager.change_screen("res://scenes/screens/MainMenu.tscn"))

	_refresh_pet_display()
	_refresh_room_and_equipment()


func _exit_tree() -> void:
	GameManager.is_home_active = false


func _refresh_pet_display() -> void:
	var pet := GameManager.get_active_pet()
	if pet.is_empty():
		return
	pet_name_label.text = str(pet.get("custom_name", "Sunny"))
	pet_char.set_species(str(pet.get("species", "puppy")))
	pet_char.refresh_equipment()
	_on_stats_changed(pet)


func _refresh_room_and_equipment() -> void:
	pet_char.refresh_equipment()
	var room: Dictionary = SaveManager.data.get("room", {})

	var bed_id := str(room.get("beds", ""))
	if bed_id != "" and not CatalogData.get_shop_item(bed_id).is_empty():
		bed_sprite.texture = load(CatalogData.get_shop_item(bed_id)["icon"])
		bed_sprite.visible = true
	else:
		bed_sprite.visible = false

	var decor_id := str(room.get("decor", ""))
	if decor_id != "" and not CatalogData.get_shop_item(decor_id).is_empty():
		decor_sprite.texture = load(CatalogData.get_shop_item(decor_id)["icon"])
		decor_sprite.visible = true
	else:
		decor_sprite.visible = false

	var toy_id := str(room.get("toys", ""))
	if toy_id != "" and not CatalogData.get_shop_item(toy_id).is_empty():
		toy_icon.texture = load(CatalogData.get_shop_item(toy_id)["icon"])
		toy_btn.visible = true
	else:
		toy_btn.visible = false


func _on_stats_changed(pet_data: Dictionary) -> void:
	hunger_bar.set_stat_value(float(pet_data.get("hunger", 80.0)))
	happiness_bar.set_stat_value(float(pet_data.get("happiness", 80.0)))
	energy_bar.set_stat_value(float(pet_data.get("energy", 80.0)))
	cleanliness_bar.set_stat_value(float(pet_data.get("cleanliness", 80.0)))

	var mood := GameManager.get_pet_mood()
	pet_char.set_mood(mood)
	night_overlay.visible = GameManager.is_sleeping
	sleep_btn.text = "Wake Up" if GameManager.is_sleeping else "Sleep"

	match mood:
		"sleepy": mood_label.text = "Sleepy"
		"hungry": mood_label.text = "Hungry"
		"dirty": mood_label.text = "Needs Bath"
		"happy": mood_label.text = "Happy!"
		_: mood_label.text = "Cozy"


func _on_pet_reaction(reaction: String, message: String) -> void:
	pet_char.set_mood(reaction)
	pet_char.show_status(message, 2.2)
	if reaction == "happy" or reaction == "excited":
		pet_char.play_jump_happy()


func _on_feed_button_pressed() -> void:
	AudioManager.play_sfx("ui_pop")
	GameManager.change_screen("res://scenes/screens/FoodSelectionScreen.tscn")


func _on_water_button_pressed() -> void:
	GameManager.give_water()
	pet_char.play_eat_anim()


func _on_bathe_button_pressed() -> void:
	AudioManager.play_sfx("ui_pop")
	GameManager.change_screen("res://scenes/screens/BathingScreen.tscn")


func _on_sleep_button_pressed() -> void:
	var sleeping := GameManager.toggle_sleep()
	night_overlay.visible = sleeping
	sleep_btn.text = "Wake Up" if sleeping else "Sleep"


func _on_play_button_pressed() -> void:
	GameManager.play_with_pet()
	if toy_btn.visible:
		var t := create_tween()
		t.tween_property(toy_btn, "position:y", toy_btn.position.y - 36.0, 0.16)
		t.tween_property(toy_btn, "position:y", toy_btn.position.y, 0.20).set_trans(Tween.TRANS_BOUNCE)


func _on_toy_button_pressed() -> void:
	_on_play_button_pressed()


func _on_games_button_pressed() -> void:
	AudioManager.play_sfx("ui_pop")
	GameManager.change_screen("res://scenes/screens/MiniGamesScreen.tscn")


func _on_shop_button_pressed() -> void:
	AudioManager.play_sfx("ui_pop")
	GameManager.change_screen("res://scenes/screens/PetShopScreen.tscn")


func _on_customize_button_pressed() -> void:
	AudioManager.play_sfx("ui_pop")
	GameManager.change_screen("res://scenes/screens/PetCustomizationScreen.tscn")


func _on_pets_button_pressed() -> void:
	AudioManager.play_sfx("ui_pop")
	GameManager.change_screen("res://scenes/screens/PetSelectionScreen.tscn")


func _on_pause_button_pressed() -> void:
	pause_overlay.open_pause()


func _on_settings_button_pressed() -> void:
	AudioManager.play_sfx("ui_pop")
	GameManager.change_screen("res://scenes/screens/SettingsScreen.tscn")
