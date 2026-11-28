extends Control
## Mini-Game 2: Jump Challenge — tap or press Jump to leap over fences and collect stars!

const GROUND_Y := 535.0
const GRAVITY := 1950.0
const JUMP_FORCE := -780.0

@onready var pet_char: PetCharacter = $Playfield/PetCharacter
@onready var obstacles_layer: Control = $Playfield/ObstaclesLayer
@onready var score_label: Label = $HUD/TopBar/ScoreLabel
@onready var hearts_label: Label = $HUD/TopBar/HeartsLabel
@onready var timer_label: Label = $HUD/TopBar/TimerLabel
@onready var pause_overlay: PauseOverlay = $PauseOverlay
@onready var result_popup: MiniGameResult = $MiniGameResult

var score: int = 0
var hearts: int = 3
var time_left: float = 35.0
var is_running: bool = true
var vel_y: float = 0.0
var jumps_left: int = 2
var scroll_speed: float = 360.0
var _spawn_timer: float = 1.0
var _invuln_timer: float = 0.0
var _entities: Array[Dictionary] = []

var _tex_fence: Texture2D
var _tex_star: Texture2D


func _ready() -> void:
	AudioManager.play_bgm("minigame")
	_tex_fence = load("res://assets/sprites/ui/obstacle_fence.svg")
	_tex_star = load("res://assets/sprites/ui/star.svg")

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
	for e in _entities:
		if is_instance_valid(e["node"]):
			e["node"].queue_free()
	_entities.clear()
	score = 0
	hearts = 3
	time_left = 35.0
	vel_y = 0.0
	jumps_left = 2
	scroll_speed = 360.0
	_spawn_timer = 0.9
	_invuln_timer = 0.0
	is_running = true
	pet_char.position = Vector2(240, GROUND_Y)
	pet_char.modulate.a = 1.0
	_update_hud()


func _unhandled_input(event: InputEvent) -> void:
	if not is_running or get_tree().paused:
		return
	if event.is_action_pressed("jump"):
		_perform_jump()


func _process(delta: float) -> void:
	if not is_running or get_tree().paused:
		return

	time_left = maxf(0.0, time_left - delta)
	if time_left <= 0.0:
		_end_round()
		return

	scroll_speed = minf(560.0, scroll_speed + 6.5 * delta)

	# Gravity & ground check
	vel_y += GRAVITY * delta
	pet_char.position.y += vel_y * delta
	if pet_char.position.y >= GROUND_Y:
		pet_char.position.y = GROUND_Y
		vel_y = 0.0
		jumps_left = 2

	if _invuln_timer > 0.0:
		_invuln_timer -= delta
		pet_char.modulate.a = 0.5 if int(_invuln_timer * 14.0) % 2 == 0 else 1.0
	else:
		pet_char.modulate.a = 1.0

	_spawn_timer -= delta
	if _spawn_timer <= 0.0:
		_spawn_obstacle_wave()
		_spawn_timer = randf_range(1.15, 1.85)

	var pet_rect := Rect2(pet_char.position - Vector2(44, 52), Vector2(88, 108))
	for i in range(_entities.size() - 1, -1, -1):
		var ent := _entities[i]
		var node: Sprite2D = ent["node"]
		if not is_instance_valid(node):
			_entities.remove_at(i)
			continue

		node.position.x -= scroll_speed * delta
		var ent_rect := Rect2(node.position - Vector2(28, 28), Vector2(56, 56))

		if ent["kind"] == "star" and pet_rect.intersects(ent_rect):
			score += 15
			AudioManager.play_sfx("coin")
			pet_char.show_status("+15!", 0.6)
			node.queue_free()
			_entities.remove_at(i)
			continue
		elif ent["kind"] == "fence":
			if not bool(ent["cleared"]) and node.position.x < pet_char.position.x - 50.0:
				ent["cleared"] = true
				score += 10
			if _invuln_timer <= 0.0 and pet_rect.intersects(ent_rect):
				hearts -= 1
				_invuln_timer = 1.2
				AudioManager.play_sfx("bonk")
				pet_char.show_status("Ouch!", 0.8)
				if hearts <= 0:
					_update_hud()
					_end_round()
					return

		if node.position.x < -80.0:
			node.queue_free()
			_entities.remove_at(i)

	_update_hud()


func _spawn_obstacle_wave() -> void:
	var fence := Sprite2D.new()
	fence.texture = _tex_fence
	fence.scale = Vector2(0.85, 0.85)
	fence.position = Vector2(1340.0, GROUND_Y + 28.0)
	obstacles_layer.add_child(fence)
	_entities.append({"node": fence, "kind": "fence", "cleared": false})

	# Place a collectible star above the fence or slightly after
	if randf() > 0.25:
		var star := Sprite2D.new()
		star.texture = _tex_star
		star.scale = Vector2(0.7, 0.7)
		star.position = Vector2(1340.0 + randf_range(-20.0, 90.0), randf_range(340.0, 420.0))
		obstacles_layer.add_child(star)
		_entities.append({"node": star, "kind": "star", "cleared": false})


func _perform_jump() -> void:
	if jumps_left <= 0:
		return
	jumps_left -= 1
	vel_y = JUMP_FORCE
	AudioManager.play_sfx("jump")


func _update_hud() -> void:
	score_label.text = "Score: %d" % score
	timer_label.text = "Time: %ds" % ceili(time_left)
	hearts_label.text = "Hearts: %d" % maxi(0, hearts)


func _end_round() -> void:
	is_running = false
	var coins := maxi(10, int(score / 4))
	var is_best := GameManager.finish_minigame("jump_challenge", score, coins)
	var best := int(SaveManager.data["high_scores"]["jump_challenge"])
	result_popup.show_results("Jump Challenge", score, best, coins, is_best)


func _on_playfield_gui_input(event: InputEvent) -> void:
	if not is_running or get_tree().paused:
		return
	if (event is InputEventMouseButton and event.pressed) or (event is InputEventScreenTouch and event.pressed):
		_perform_jump()


func _on_jump_button_pressed() -> void:
	if is_running and not get_tree().paused:
		_perform_jump()


func _on_pause_pressed() -> void:
	pause_overlay.open_pause()
