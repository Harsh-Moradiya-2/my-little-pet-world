extends Control
## Mini-Game 1: Ball Catch — move your pet left & right to catch falling balls & stars!

@onready var pet_char: PetCharacter = $Playfield/PetCharacter
@onready var items_layer: Control = $Playfield/ItemsLayer
@onready var score_label: Label = $HUD/TopBar/ScoreLabel
@onready var timer_label: Label = $HUD/TopBar/TimerLabel
@onready var combo_label: Label = $HUD/TopBar/ComboLabel
@onready var pause_overlay: PauseOverlay = $PauseOverlay
@onready var result_popup: MiniGameResult = $MiniGameResult

var score: int = 0
var combo: int = 0
var time_left: float = 35.0
var is_running: bool = true
var move_dir: float = 0.0
var target_x: float = -1.0
var _spawn_timer: float = 0.4
var _items: Array[Dictionary] = []

var _tex_ball: Texture2D
var _tex_star: Texture2D
var _tex_mud: Texture2D


func _ready() -> void:
	AudioManager.play_bgm("minigame")
	_tex_ball = load("res://assets/sprites/accessories/toy_ball.svg")
	_tex_star = load("res://assets/sprites/ui/star.svg")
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
	combo = 0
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
		_spawn_item()
		_spawn_timer = randf_range(0.55, 0.95)

	var catch_rect := Rect2(pet_char.position - Vector2(68, 70), Vector2(136, 130))
	for i in range(_items.size() - 1, -1, -1):
		var item := _items[i]
		var node: Sprite2D = item["node"]
		if not is_instance_valid(node):
			_items.remove_at(i)
			continue
		node.position.y += float(item["speed"]) * delta
		node.rotation += float(item["spin"]) * delta

		if catch_rect.has_point(node.position):
			_collect_item(item)
			node.queue_free()
			_items.remove_at(i)
		elif node.position.y > 760.0:
			node.queue_free()
			_items.remove_at(i)

	_update_hud()


func _spawn_item() -> void:
	var roll := randf()
	var kind := "ball"
	var tex := _tex_ball
	var speed := randf_range(240.0, 340.0)
	if roll > 0.80:
		kind = "mud"
		tex = _tex_mud
		speed = randf_range(250.0, 350.0)
	elif roll > 0.62:
		kind = "star"
		tex = _tex_star
		speed = randf_range(290.0, 390.0)

	var sprite := Sprite2D.new()
	sprite.texture = tex
	sprite.scale = Vector2(0.75, 0.75)
	sprite.position = Vector2(randf_range(95.0, 1185.0), -40.0)
	items_layer.add_child(sprite)

	_items.append({
		"node": sprite,
		"kind": kind,
		"speed": speed,
		"spin": randf_range(-2.2, 2.2),
	})


func _collect_item(item: Dictionary) -> void:
	var kind: String = item["kind"]
	if kind == "mud":
		score = maxi(0, score - 5)
		combo = 0
		AudioManager.play_sfx("bonk")
		pet_char.show_status("Oops!", 0.7)
	elif kind == "star":
		combo += 1
		score += 25 + mini(combo * 2, 15)
		AudioManager.play_sfx("coin")
		pet_char.play_jump_happy()
		pet_char.show_status("+25!", 0.7)
	else:
		combo += 1
		score += 10 + mini(combo, 10)
		AudioManager.play_sfx("ui_pop")
		pet_char.play_jump_happy()
		pet_char.show_status("+10", 0.5)


func _update_hud() -> void:
	score_label.text = "Score: %d" % score
	timer_label.text = "Time: %ds" % ceili(time_left)
	combo_label.text = ("Combo x%d!" % combo) if combo >= 2 else ""


func _end_round() -> void:
	is_running = false
	var coins := maxi(10, int(score / 4))
	var is_best := GameManager.finish_minigame("ball_catch", score, coins)
	var best := int(SaveManager.data["high_scores"]["ball_catch"])
	result_popup.show_results("Ball Catch", score, best, coins, is_best)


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
