extends Control
## Animated splash screen that loads saved state and transitions to MainMenu.

@onready var logo_box: VBoxContainer = $Center/LogoBox
@onready var tap_label: Label = $Center/LogoBox/TapLabel

var _done: bool = false


func _ready() -> void:
	AudioManager.play_bgm("cozy")
	logo_box.modulate.a = 0.0
	logo_box.scale = Vector2(0.88, 0.88)

	var tween := create_tween()
	tween.set_parallel(true)
	tween.tween_property(logo_box, "modulate:a", 1.0, 0.55)
	tween.tween_property(logo_box, "scale", Vector2.ONE, 0.60).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

	var pulse := create_tween().set_loops()
	pulse.tween_property(tap_label, "modulate:a", 0.45, 0.7)
	pulse.tween_property(tap_label, "modulate:a", 1.0, 0.7)

	await get_tree().create_timer(2.2).timeout
	_go_next()


func _gui_input(event: InputEvent) -> void:
	if (event is InputEventMouseButton and event.pressed) or (event is InputEventScreenTouch and event.pressed):
		_go_next()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("jump") or event.is_action_pressed("ui_accept"):
		_go_next()


func _go_next() -> void:
	if _done:
		return
	_done = true
	GameManager.change_screen("res://scenes/screens/MainMenu.tscn")
