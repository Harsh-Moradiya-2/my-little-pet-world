extends Node2D
class_name PetCharacter
## Reusable animated 2D cartoon pet with species sprites, expressions, accessories, and reactions.

signal pet_tapped

@onready var body_group: Node2D = $BodyGroup
@onready var tail_sprite: Sprite2D = $BodyGroup/Tail
@onready var body_sprite: Sprite2D = $BodyGroup/Body
@onready var collar_sprite: Sprite2D = $BodyGroup/CollarSlot
@onready var head_group: Node2D = $BodyGroup/HeadGroup
@onready var ear_l_sprite: Sprite2D = $BodyGroup/HeadGroup/EarL
@onready var ear_r_sprite: Sprite2D = $BodyGroup/HeadGroup/EarR
@onready var head_sprite: Sprite2D = $BodyGroup/HeadGroup/Head
@onready var eyes_sprite: Sprite2D = $BodyGroup/HeadGroup/Eyes
@onready var mouth_sprite: Sprite2D = $BodyGroup/HeadGroup/Mouth
@onready var glasses_sprite: Sprite2D = $BodyGroup/HeadGroup/GlassesSlot
@onready var hat_sprite: Sprite2D = $BodyGroup/HeadGroup/HatSlot
@onready var dirt_overlay: Node2D = $BodyGroup/DirtOverlay
@onready var thought_bubble: Node2D = $ThoughtBubble
@onready var thought_icon: Sprite2D = $ThoughtBubble/ThoughtIcon
@onready var status_label: Label = $StatusLabel

var current_species: String = "puppy"
var current_mood: String = "normal"
var allow_tap: bool = true

var _time: float = 0.0
var _blink_timer: float = 2.8
var _is_blinking: bool = false
var _reaction_timer: float = 0.0
var _jump_offset: float = 0.0
var _tex_eyes_open: Texture2D
var _tex_eyes_happy: Texture2D
var _tex_eyes_closed: Texture2D
var _tex_eyes_dizzy: Texture2D
var _tex_mouth_happy: Texture2D
var _tex_mouth_normal: Texture2D
var _tex_mouth_sad: Texture2D
var _tex_mouth_open: Texture2D


func _ready() -> void:
	_tex_eyes_open = load("res://assets/sprites/pets/eyes_open.svg")
	_tex_eyes_happy = load("res://assets/sprites/pets/eyes_happy.svg")
	_tex_eyes_closed = load("res://assets/sprites/pets/eyes_closed.svg")
	_tex_eyes_dizzy = load("res://assets/sprites/pets/eyes_dizzy.svg")
	_tex_mouth_happy = load("res://assets/sprites/pets/mouth_happy.svg")
	_tex_mouth_normal = load("res://assets/sprites/pets/mouth_normal.svg")
	_tex_mouth_sad = load("res://assets/sprites/pets/mouth_sad.svg")
	_tex_mouth_open = load("res://assets/sprites/pets/mouth_open.svg")

	set_species(current_species)
	set_mood(current_mood)
	refresh_equipment()


func _process(delta: float) -> void:
	_time += delta

	# Gentle breathing & bounce
	var bounce_speed := 3.2
	var bounce_amp := 4.0
	var tail_speed := 6.0
	var tail_amp := 0.16

	if current_mood == "happy" or current_mood == "excited":
		bounce_speed = 6.5
		bounce_amp = 9.0
		tail_speed = 13.0
		tail_amp = 0.32
	elif current_mood == "sleepy":
		bounce_speed = 1.6
		bounce_amp = 2.0
		tail_speed = 1.2
		tail_amp = 0.04
	elif current_mood == "hungry" or current_mood == "dirty":
		bounce_speed = 2.2
		bounce_amp = 2.5
		tail_speed = 2.5
		tail_amp = 0.06

	body_group.position.y = sin(_time * bounce_speed) * bounce_amp + _jump_offset
	var stretch := 1.0 + sin(_time * bounce_speed) * 0.025
	body_group.scale = Vector2(2.0 - stretch, stretch)
	head_group.rotation = sin(_time * 1.8) * (0.04 if current_mood != "sleepy" else 0.08)
	tail_sprite.rotation = sin(_time * tail_speed) * tail_amp
	ear_l_sprite.rotation = -0.05 + sin(_time * bounce_speed) * 0.05
	ear_r_sprite.rotation = 0.05 - sin(_time * bounce_speed) * 0.05

	if thought_bubble.visible:
		thought_bubble.position.y = -152.0 + sin(_time * 3.0) * 6.0

	# Blinking when awake
	if current_mood != "sleepy" and current_mood != "happy" and current_mood != "excited":
		_blink_timer -= delta
		if _blink_timer <= 0.0:
			if _is_blinking:
				_is_blinking = false
				_blink_timer = randf_range(2.4, 4.5)
				_apply_face_textures()
			else:
				_is_blinking = true
				_blink_timer = 0.14
				eyes_sprite.texture = _tex_eyes_closed

	if _reaction_timer > 0.0:
		_reaction_timer -= delta
		if _reaction_timer <= 0.0:
			status_label.visible = false


func set_species(species_id: String) -> void:
	if not CatalogData.PETS.has(species_id):
		species_id = "puppy"
	current_species = species_id
	if not is_node_ready():
		return
	body_sprite.texture = load("res://assets/sprites/pets/%s_body.svg" % species_id)
	head_sprite.texture = load("res://assets/sprites/pets/%s_head.svg" % species_id)
	tail_sprite.texture = load("res://assets/sprites/pets/%s_tail.svg" % species_id)
	ear_l_sprite.texture = load("res://assets/sprites/pets/%s_ear_l.svg" % species_id)
	ear_r_sprite.texture = load("res://assets/sprites/pets/%s_ear_r.svg" % species_id)

	# Adjust ear positions slightly per species
	if species_id == "bunny":
		ear_l_sprite.position = Vector2(-34, -84)
		ear_r_sprite.position = Vector2(34, -84)
		hat_sprite.position = Vector2(0, -82)
	elif species_id == "kitten":
		ear_l_sprite.position = Vector2(-42, -52)
		ear_r_sprite.position = Vector2(42, -52)
		hat_sprite.position = Vector2(0, -76)
	else:
		ear_l_sprite.position = Vector2(-62, -26)
		ear_r_sprite.position = Vector2(62, -26)
		hat_sprite.position = Vector2(0, -76)


func set_mood(mood: String) -> void:
	current_mood = mood
	if not is_node_ready():
		return
	_is_blinking = false
	_apply_face_textures()

	thought_bubble.visible = false
	dirt_overlay.visible = (mood == "dirty")

	if mood == "hungry":
		thought_bubble.visible = true
		thought_icon.texture = load("res://assets/sprites/foods/food_apple.svg")
	elif mood == "sleepy":
		thought_bubble.visible = true
		thought_icon.texture = load("res://assets/sprites/ui/star.svg")
		show_status("Zzz...", 2.5)
	elif mood == "dirty":
		thought_bubble.visible = true
		thought_icon.texture = load("res://assets/sprites/ui/bubble.svg")


func _apply_face_textures() -> void:
	match current_mood:
		"happy", "excited":
			eyes_sprite.texture = _tex_eyes_happy
			mouth_sprite.texture = _tex_mouth_happy
		"sleepy":
			eyes_sprite.texture = _tex_eyes_closed
			mouth_sprite.texture = _tex_mouth_normal
		"dirty":
			eyes_sprite.texture = _tex_eyes_dizzy
			mouth_sprite.texture = _tex_mouth_sad
		"hungry":
			eyes_sprite.texture = _tex_eyes_open
			mouth_sprite.texture = _tex_mouth_sad
		_:
			eyes_sprite.texture = _tex_eyes_open
			mouth_sprite.texture = _tex_mouth_normal


func set_dirt_ratio(ratio: float) -> void:
	if not is_node_ready():
		return
	dirt_overlay.visible = ratio > 0.03
	dirt_overlay.modulate.a = clampf(ratio, 0.0, 1.0)


func refresh_equipment(equipped_override: Dictionary = {}) -> void:
	if not is_node_ready():
		return
	var eq := equipped_override
	if eq.is_empty():
		var pet := GameManager.get_active_pet()
		eq = pet.get("equipped", {})

	_set_slot_texture(hat_sprite, str(eq.get("hats", "")))
	_set_slot_texture(glasses_sprite, str(eq.get("glasses", "")))
	_set_slot_texture(collar_sprite, str(eq.get("collars", "")))


func _set_slot_texture(slot: Sprite2D, item_id: String) -> void:
	if item_id == "":
		slot.visible = false
		slot.texture = null
		return
	var item := CatalogData.get_shop_item(item_id)
	if item.is_empty():
		slot.visible = false
		return
	slot.texture = load(item["icon"])
	slot.visible = true


func play_jump_happy() -> void:
	var tween := create_tween()
	tween.tween_property(self, "_jump_offset", -42.0, 0.18).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tween.tween_property(self, "_jump_offset", 0.0, 0.22).set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)


func play_eat_anim() -> void:
	mouth_sprite.texture = _tex_mouth_open
	play_jump_happy()
	await get_tree().create_timer(0.35).timeout
	_apply_face_textures()


func show_status(text: String, duration: float = 2.0) -> void:
	if not is_node_ready():
		return
	status_label.text = text
	status_label.visible = true
	_reaction_timer = duration


func _on_tap_button_pressed() -> void:
	if not allow_tap:
		return
	play_jump_happy()
	var species_info: Dictionary = CatalogData.PETS.get(current_species, {})
	if species_info.has("voice_sfx"):
		AudioManager.play_sfx(species_info["voice_sfx"])
	show_status("♥", 1.2)
	pet_tapped.emit()
