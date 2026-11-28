extends Control
## Pet Shop Screen for unlocking Hats, Glasses, Collars, Toys, Beds, and Room Decor with coins.

@onready var tabs_row: HBoxContainer = $Layout/VBox/TabsRow
@onready var items_grid: GridContainer = $Layout/VBox/Scroll/ItemsGrid
@onready var status_label: Label = $Layout/VBox/StatusLabel

var current_category: String = "hats"
var _tab_buttons: Dictionary = {}


func _ready() -> void:
	_build_tabs()
	_select_category("hats")


func _build_tabs() -> void:
	for child in tabs_row.get_children():
		child.queue_free()
	_tab_buttons.clear()

	for cat in CatalogData.SHOP_CATEGORIES:
		var btn := Button.new()
		btn.text = cat["label"]
		btn.custom_minimum_size = Vector2(140, 56)
		btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		btn.pressed.connect(_select_category.bind(cat["id"]))
		tabs_row.add_child(btn)
		_tab_buttons[cat["id"]] = btn


func _select_category(category: String) -> void:
	current_category = category
	AudioManager.play_sfx("ui_pop")
	for cat_id in _tab_buttons.keys():
		var b: Button = _tab_buttons[cat_id]
		b.modulate = Color.WHITE if cat_id == category else Color(0.86, 0.86, 0.9, 0.9)
	_populate_items()


func _populate_items() -> void:
	for child in items_grid.get_children():
		child.queue_free()

	var items := CatalogData.get_items_by_category(current_category)
	var coins := GameManager.get_coins()

	for item in items:
		var item_id: String = item["id"]
		var owned := GameManager.is_item_owned(item_id)
		var equipped := GameManager.is_item_equipped(item_id)
		var price: int = int(item["price"])

		var card := PanelContainer.new()
		card.custom_minimum_size = Vector2(260, 235)
		card.size_flags_horizontal = Control.SIZE_EXPAND_FILL

		var vbox := VBoxContainer.new()
		vbox.alignment = BoxContainer.ALIGNMENT_CENTER
		vbox.add_theme_constant_override("separation", 8)
		card.add_child(vbox)

		var icon := TextureRect.new()
		icon.custom_minimum_size = Vector2(96, 86)
		icon.texture = load(item["icon"])
		icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		vbox.add_child(icon)

		var name_lbl := Label.new()
		name_lbl.text = item["name"]
		name_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		name_lbl.add_theme_font_size_override("font_size", 22)
		vbox.add_child(name_lbl)

		var action_btn := Button.new()
		action_btn.custom_minimum_size = Vector2(0, 56)
		if equipped:
			action_btn.text = "Equipped!"
			action_btn.disabled = true
		elif owned:
			action_btn.text = "Equip"
			action_btn.pressed.connect(_on_equip_pressed.bind(item_id, item["name"]))
		else:
			action_btn.text = "Buy (%d Coins)" % price
			if coins < price:
				action_btn.modulate = Color(0.95, 0.88, 0.88)
			action_btn.pressed.connect(_on_buy_pressed.bind(item_id, item["name"], price))
		vbox.add_child(action_btn)

		items_grid.add_child(card)


func _on_buy_pressed(item_id: String, item_name: String, price: int) -> void:
	if GameManager.buy_item(item_id):
		status_label.text = "Unlocked and equipped %s!" % item_name
		_populate_items()
	else:
		status_label.text = "Need %d coins! Play Mini-Games to earn more!" % price


func _on_equip_pressed(item_id: String, item_name: String) -> void:
	GameManager.equip_item(item_id)
	AudioManager.play_sfx("ui_pop")
	status_label.text = "Equipped %s!" % item_name
	_populate_items()


func _on_customize_button_pressed() -> void:
	AudioManager.play_sfx("ui_pop")
	GameManager.change_screen("res://scenes/screens/PetCustomizationScreen.tscn")


func _on_back_button_pressed() -> void:
	AudioManager.play_sfx("ui_back")
	GameManager.change_screen("res://scenes/screens/PetHomeScreen.tscn")
