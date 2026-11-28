extends Control
## Pet Customization Screen to equip/unequip owned accessories and room items.

@onready var pet_char: PetCharacter = $Layout/VBox/ContentRow/PreviewPanel/PreviewAnchor/PetCharacter
@onready var bed_preview: TextureRect = $Layout/VBox/ContentRow/PreviewPanel/PreviewAnchor/BedPreview
@onready var decor_preview: TextureRect = $Layout/VBox/ContentRow/PreviewPanel/PreviewAnchor/DecorPreview
@onready var tabs_row: HBoxContainer = $Layout/VBox/ContentRow/ItemsPanel/VBox/TabsRow
@onready var owned_grid: GridContainer = $Layout/VBox/ContentRow/ItemsPanel/VBox/Scroll/OwnedGrid
@onready var empty_label: Label = $Layout/VBox/ContentRow/ItemsPanel/VBox/EmptyLabel

var current_category: String = "hats"
var _tab_buttons: Dictionary = {}


func _ready() -> void:
	var pet := GameManager.get_active_pet()
	if pet.is_empty():
		pet = GameManager.adopt_pet("puppy", "Sunny")

	pet_char.set_species(str(pet.get("species", "puppy")))
	pet_char.set_mood("happy")
	_refresh_preview()
	_build_tabs()
	_select_category("hats")


func _refresh_preview() -> void:
	pet_char.refresh_equipment()
	var room: Dictionary = SaveManager.data.get("room", {})

	var bed_id := str(room.get("beds", ""))
	if bed_id != "" and not CatalogData.get_shop_item(bed_id).is_empty():
		bed_preview.texture = load(CatalogData.get_shop_item(bed_id)["icon"])
		bed_preview.visible = true
	else:
		bed_preview.visible = false

	var decor_id := str(room.get("decor", ""))
	if decor_id != "" and not CatalogData.get_shop_item(decor_id).is_empty():
		decor_preview.texture = load(CatalogData.get_shop_item(decor_id)["icon"])
		decor_preview.visible = true
	else:
		decor_preview.visible = false


func _build_tabs() -> void:
	for child in tabs_row.get_children():
		child.queue_free()
	_tab_buttons.clear()

	for cat in CatalogData.SHOP_CATEGORIES:
		var btn := Button.new()
		btn.text = cat["label"]
		btn.custom_minimum_size = Vector2(96, 50)
		btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		btn.add_theme_font_size_override("font_size", 18)
		btn.pressed.connect(_select_category.bind(cat["id"]))
		tabs_row.add_child(btn)
		_tab_buttons[cat["id"]] = btn


func _select_category(category: String) -> void:
	current_category = category
	AudioManager.play_sfx("ui_pop")
	for cat_id in _tab_buttons.keys():
		var b: Button = _tab_buttons[cat_id]
		b.modulate = Color.WHITE if cat_id == category else Color(0.86, 0.86, 0.9, 0.9)
	_populate_owned()


func _populate_owned() -> void:
	for child in owned_grid.get_children():
		child.queue_free()

	var all_in_cat := CatalogData.get_items_by_category(current_category)
	var owned_in_cat: Array = []
	for item in all_in_cat:
		if GameManager.is_item_owned(item["id"]):
			owned_in_cat.append(item)

	empty_label.visible = owned_in_cat.is_empty()

	# Add Remove / Unequip card first if at least one owned item exists
	if not owned_in_cat.is_empty():
		var none_card := PanelContainer.new()
		none_card.custom_minimum_size = Vector2(180, 175)
		var nv := VBoxContainer.new()
		nv.alignment = BoxContainer.ALIGNMENT_CENTER
		none_card.add_child(nv)
		var nlbl := Label.new()
		nlbl.text = "Remove Item"
		nlbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		nv.add_child(nlbl)
		var nbtn := Button.new()
		nbtn.text = "Unequip"
		nbtn.custom_minimum_size = Vector2(0, 50)
		nbtn.pressed.connect(_on_unequip_pressed)
		nv.add_child(nbtn)
		owned_grid.add_child(none_card)

	for item in owned_in_cat:
		var item_id: String = item["id"]
		var equipped := GameManager.is_item_equipped(item_id)

		var card := PanelContainer.new()
		card.custom_minimum_size = Vector2(180, 175)
		var vbox := VBoxContainer.new()
		vbox.alignment = BoxContainer.ALIGNMENT_CENTER
		vbox.add_theme_constant_override("separation", 6)
		card.add_child(vbox)

		var icon := TextureRect.new()
		icon.custom_minimum_size = Vector2(76, 72)
		icon.texture = load(item["icon"])
		icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		vbox.add_child(icon)

		var lbl := Label.new()
		lbl.text = item["name"]
		lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		lbl.add_theme_font_size_override("font_size", 18)
		vbox.add_child(lbl)

		var btn := Button.new()
		btn.custom_minimum_size = Vector2(0, 48)
		btn.text = "Equipped" if equipped else "Wear / Use"
		btn.disabled = equipped
		btn.pressed.connect(_on_equip_pressed.bind(item_id))
		vbox.add_child(btn)

		owned_grid.add_child(card)


func _on_equip_pressed(item_id: String) -> void:
	GameManager.equip_item(item_id)
	AudioManager.play_sfx("ui_pop")
	pet_char.play_jump_happy()
	_refresh_preview()
	_populate_owned()


func _on_unequip_pressed() -> void:
	GameManager.unequip_category(current_category)
	AudioManager.play_sfx("ui_back")
	_refresh_preview()
	_populate_owned()


func _on_shop_button_pressed() -> void:
	AudioManager.play_sfx("ui_pop")
	GameManager.change_screen("res://scenes/screens/PetShopScreen.tscn")


func _on_back_button_pressed() -> void:
	AudioManager.play_sfx("ui_back")
	GameManager.change_screen("res://scenes/screens/PetHomeScreen.tscn")
