extends Control
## Mini-Game 3: Food Catch — collect healthy fruits, carrots, and milk while dodging mud!

@onready var pet_char: PetCharacter = $Playfield/PetCharacter
@onready var items_layer: Control = $Playfield/ItemsLayer
@onready var score_label: Label = $HUD/TopBar/ScoreLabel
@onready var timer_label: Label = $HUD/TopBar/TimerLabel
@onready var streak_label: Label = $HUD/TopBar/StreakLabel
@onready var pause_overlay: PauseOverlay = $PauseOverlay
@onready var result_popup: MiniGameResult = $MiniGameResult

var score: int = 0
var streak: int = 0
var time_left: float = 35.0
var is_running: bool = true
var move_dir: float = 0.0
var target_x: float = -1.0
var _spawn_timer: float = 0.4
var _items: Array[Dictionary] = []

var _healthy_textures: Array[Texture2D] = []
var _tex_mud: Texture2D


func _ready() -> void:
	AudioManager.play_bgm("minigame")
	_healthy_textures = [
		load("res://assets/sprites/foods/food_apple.svg"),
		load("res://assets/sprites/foods/food_carrot.svg"),
		load("res://assets/sprites/foods/food_berry.svg"),
		load("res://assets/sprites/foods/food_milk.svg"),
	]
	_tex_mud = load("res://assets/sprites/foods/item_mud.svg")

	var pet := GameManager.get_active_pet()
	pet_char.allow_tap = false
	pet_char.set_species(str(pet.get("species", "puppy")))
	pet_char.set_mood("happy")
	pet_char.refresh_equipment()

	pause_overlay.show_restart = true
	pause_overlay.restart_requested.connect(_restart_game)
	pause_overlay.exit_requested.connect(func(): GameManager.change_screen("res://scenes/screens/MiniGamesScreen.tscn"))
	result_popup.play_again_pressed.connect(_restart_game)
	result_popup.hub_pressed.connect(func(): GameManager.change_screen("res://scenes/screens/MiniGamesScreen.tscn"))
	result_popup.home_pressed.connect(func(): GameManager.change_screen("res://scenes/screens/PetHomeScreen.tscn"))

	_restart_game()


func _restart_game() -> void:
	for item in _items:
		if is_instance_valid(item["node"]):
			item["node"].queue_free()
	_items.clear()
	score = 0
	streak = 0
	time_left = 35.0
	is_running = true
	target_x = -1.0
	_spawn_timer = 0.35
	pet_char.position = Vector2(640, 545)
	_update_hud()


func _process(delta: float) -> void:
	if not is_running or get_tree().paused:
		return

	time_left = maxf(0.0, time_left - delta)
	if time_left <= 0.0:
		_end_round()
		return

	var input_axis := Input.get_axis("move_left", "move_right")
	if absf(move_dir) > 0.05:
		input_axis = move_dir

	if absf(input_axis) > 0.05:
		target_x = -1.0
		pet_char.position.x += input_axis * 560.0 * delta
	elif target_x >= 0.0:
		pet_char.position.x = move_toward(pet_char.position.x, target_x, 680.0 * delta)

	pet_char.position.x = clampf(pet_char.position.x, 90.0, 1190.0)

	_spawn_timer -= delta
	if _spawn_timer <= 0.0:
		_spawn_food()
		_spawn_timer = randf_range(0.50, 0.90)

	var catch_rect := Rect2(pet_char.position - Vector2(68, 70), Vector2(136, 130))
	for i in range(_items.size() - 1, -1, -1):
		var item := _items[i]
		var node: Sprite2D = item["node"]
		if not is_instance_valid(node):
			_items.remove_at(i)
			continue
		node.position.y += float(item["speed"]) * delta

		if catch_rect.has_point(node.position):
			_collect_food(item)
			node.queue_free()
			_items.remove_at(i)
		elif node.position.y > 760.0:
			node.queue_free()
			_items.remove_at(i)

	_update_hud()


func _spawn_food() -> void:
	var is_mud := randf() > 0.78
	var sprite := Sprite2D.new()
	sprite.texture = _tex_mud if is_mud else _healthy_textures[randi() % _healthy_textures.size()]
	sprite.scale = Vector2(0.78, 0.78)
	sprite.position = Vector2(randf_range(95.0, 1185.0), -40.0)
	items_layer.add_child(sprite)

	_items.append({
		"node": sprite,
		"is_mud": is_mud,
		"speed": randf_range(240.0, 360.0),
	})


func _collect_food(item: Dictionary) -> void:
	if bool(item["is_mud"]):
		score = maxi(0, score - 5)
		streak = 0
		AudioManager.play_sfx("bonk")
		pet_char.show_status("Yuck!", 0.7)
	else:
		streak += 1
		score += 12 + mini(streak, 12)
		AudioManager.play_sfx("eat")
		pet_char.play_eat_anim()
		pet_char.show_status("Yum!", 0.6)


func _update_hud() -> void:
	score_label.text = "Score: %d" % score
	timer_label.text = "Time: %ds" % ceili(time_left)
	streak_label.text = ("Healthy Streak x%d!" % streak) if streak >= 2 else ""


func _end_round() -> void:
	is_running = false
	var coins := maxi(10, int(score / 4))
	var is_best := GameManager.finish_minigame("food_catch", score, coins)
	var best := int(SaveManager.data["high_scores"]["food_catch"])
	result_popup.show_results("Food Catch", score, best, coins, is_best)


func _on_playfield_gui_input(event: InputEvent) -> void:
	if (event is InputEventMouseButton and event.pressed) \
			or (event is InputEventMouseMotion and Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT)) \
			or event is InputEventScreenTouch \
			or event is InputEventScreenDrag:
		target_x = event.position.x


func _on_left_down() -> void:
	move_dir = -1.0


func _on_right_down() -> void:
	move_dir = 1.0


func _on_dir_up() -> void:
	move_dir = 0.0


func _on_pause_pressed() -> void:
	pause_overlay.open_pause()
