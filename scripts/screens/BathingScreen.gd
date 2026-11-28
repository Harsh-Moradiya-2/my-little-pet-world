extends Control
## Interactive Bathing Screen with sponge scrubbing, soap bubbles, and shower rinse.

@onready var pet_char: PetCharacter = $Layout/VBox/StagePanel/PetAnchor/PetCharacter
@onready var cleanliness_bar: StatBar = $Layout/VBox/StagePanel/StatsOverlay/CleanlinessBar
@onready var hint_label: Label = $Layout/VBox/StagePanel/HintLabel
@onready var bubbles_layer: Control = $Layout/VBox/StagePanel/BubblesLayer
@onready var scrub_area: Control = $Layout/VBox/StagePanel/ScrubArea
@onready var sponge_cursor: TextureRect = $Layout/VBox/StagePanel/SpongeCursor

var _is_scrubbing: bool = false
var _bubble_tex: Texture2D
var _bubble_cooldown: float = 0.0
var _scrub_progress: float = 0.0


func _ready() -> void:
	_bubble_tex = load("res://assets/sprites/ui/bubble.svg")
	var pet := GameManager.get_active_pet()
	if pet.is_empty():
		pet = GameManager.adopt_pet("puppy", "Sunny")

	pet_char.set_species(str(pet.get("species", "puppy")))
	pet_char.refresh_equipment()
	_update_cleanliness_ui()


func _process(delta: float) -> void:
	if _bubble_cooldown > 0.0:
		_bubble_cooldown -= delta


func _update_cleanliness_ui() -> void:
	var pet := GameManager.get_active_pet()
	var clean := float(pet.get("cleanliness", 80.0))
	cleanliness_bar.set_stat_value(clean)
	pet_char.set_dirt_ratio(maxf(0.0, (95.0 - clean) / 95.0))
	if clean >= 99.0:
		pet_char.set_mood("happy")
		hint_label.text = "Squeaky clean! Tap Rinse or Back Home!"
	elif _scrub_progress > 0.0:
		hint_label.text = "Lots of bubbles! Tap Rinse with Shower!"
	else:
		hint_label.text = "Drag or tap over your pet to scrub bubbles, then Rinse!"


func _on_scrub_area_gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		_is_scrubbing = event.pressed
		sponge_cursor.visible = _is_scrubbing
		if _is_scrubbing:
			_do_scrub(event.position)
	elif event is InputEventScreenTouch:
		_is_scrubbing = event.pressed
		sponge_cursor.visible = _is_scrubbing
		if _is_scrubbing:
			_do_scrub(event.position)
	elif (event is InputEventMouseMotion and _is_scrubbing) or event is InputEventScreenDrag:
		sponge_cursor.visible = true
		_do_scrub(event.position)


func _do_scrub(pos: Vector2) -> void:
	sponge_cursor.position = pos - sponge_cursor.size * 0.5
	if _bubble_cooldown > 0.0:
		return
	_bubble_cooldown = 0.08
	_scrub_progress += 1.0
	GameManager.apply_bath_scrub(4.5)
	AudioManager.play_sfx("bubble")
	_spawn_bubble(pos + Vector2(randf_range(-28, 28), randf_range(-28, 28)))
	_update_cleanliness_ui()


func _spawn_bubble(pos: Vector2) -> void:
	var b := TextureRect.new()
	b.texture = _bubble_tex
	b.custom_minimum_size = Vector2(44, 44)
	b.size = Vector2(44, 44)
	b.position = pos - Vector2(22, 22)
	b.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bubbles_layer.add_child(b)

	var t := create_tween()
	t.set_parallel(true)
	t.tween_property(b, "position:y", b.position.y - randf_range(50.0, 100.0), 0.9)
	t.tween_property(b, "modulate:a", 0.0, 0.9)
	t.chain().tween_callback(b.queue_free)


func _on_scrub_button_pressed() -> void:
	for i in range(5):
		_spawn_bubble(Vector2(randf_range(420, 740), randf_range(160, 340)))
	GameManager.apply_bath_scrub(16.0)
	_scrub_progress += 4.0
	AudioManager.play_sfx("bubble")
	pet_char.play_jump_happy()
	_update_cleanliness_ui()


func _on_rinse_button_pressed() -> void:
	AudioManager.play_sfx("splash")
	for child in bubbles_layer.get_children():
		child.queue_free()
	GameManager.finish_bath()
	pet_char.play_jump_happy()
	pet_char.show_status("Sparkly Clean!", 2.0)
	_scrub_progress = 0.0
	_update_cleanliness_ui()


func _on_back_button_pressed() -> void:
	AudioManager.play_sfx("ui_back")
	SaveManager.save_game()
	GameManager.change_screen("res://scenes/screens/PetHomeScreen.tscn")
