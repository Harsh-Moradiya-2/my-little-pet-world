extends Control
## Food & Drink Selection Screen where kids feed healthy snacks and water to their pet.

@onready var pet_char: PetCharacter = $Layout/VBox/ContentRow/PetCard/PetAnchor/PetCharacter
@onready var hunger_bar: StatBar = $Layout/VBox/ContentRow/PetCard/VBox/HungerBar
@onready var happiness_bar: StatBar = $Layout/VBox/ContentRow/PetCard/VBox/HappinessBar
@onready var reaction_label: Label = $Layout/VBox/ContentRow/PetCard/VBox/ReactionLabel
@onready var food_grid: GridContainer = $Layout/VBox/ContentRow/FoodGrid


func _ready() -> void:
	var pet := GameManager.get_active_pet()
	if pet.is_empty():
		pet = GameManager.adopt_pet("puppy", "Sunny")

	pet_char.set_species(str(pet.get("species", "puppy")))
	pet_char.refresh_equipment()
	_refresh_bars()
	_build_food_cards()


func _refresh_bars() -> void:
	var pet := GameManager.get_active_pet()
	hunger_bar.set_stat_value(float(pet.get("hunger", 80.0)))
	happiness_bar.set_stat_value(float(pet.get("happiness", 80.0)))
	pet_char.set_mood(GameManager.get_pet_mood())


func _build_food_cards() -> void:
	for child in food_grid.get_children():
		child.queue_free()

	for food in CatalogData.FOODS:
		var card := PanelContainer.new()
		card.custom_minimum_size = Vector2(230, 210)
		card.size_flags_horizontal = Control.SIZE_EXPAND_FILL

		var vbox := VBoxContainer.new()
		vbox.alignment = BoxContainer.ALIGNMENT_CENTER
		vbox.add_theme_constant_override("separation", 6)
		card.add_child(vbox)

		var icon := TextureRect.new()
		icon.custom_minimum_size = Vector2(76, 76)
		icon.texture = load(food["icon"])
		icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		vbox.add_child(icon)

		var title := Label.new()
		title.text = food["name"]
		title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		title.add_theme_font_size_override("font_size", 20)
		vbox.add_child(title)

		var info := Label.new()
		info.text = "+%d Hunger  +%d Happy" % [int(food["hunger"]), int(food["happiness"])]
		info.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		info.add_theme_font_size_override("font_size", 15)
		vbox.add_child(info)

		var btn := Button.new()
		btn.text = "Give Drink" if bool(food["is_drink"]) else "Feed Snack"
		btn.custom_minimum_size = Vector2(0, 50)
		btn.pressed.connect(_on_food_chosen.bind(food["id"], food["name"]))
		vbox.add_child(btn)

		food_grid.add_child(card)


func _on_food_chosen(food_id: String, food_name: String) -> void:
	GameManager.feed_pet(food_id)
	pet_char.play_eat_anim()
	reaction_label.text = "Yum! Loved the %s!" % food_name
	_refresh_bars()


func _on_back_button_pressed() -> void:
	AudioManager.play_sfx("ui_back")
	GameManager.change_screen("res://scenes/screens/PetHomeScreen.tscn")
