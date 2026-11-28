extends Node
## Central game state, gentle stat simulation, care actions, shop/customization, and scene navigation.

signal stats_changed(pet_data: Dictionary)
signal coins_changed(new_coins: int)
signal pet_changed(pet_id: String)
signal equipment_changed()
signal pet_reaction_requested(reaction: String, message: String)

const STAT_MIN := 5.0
const STAT_MAX := 100.0
const DECAY_RATES := {
	"hunger": 0.45,
	"happiness": 0.30,
	"energy": 0.25,
	"cleanliness": 0.30,
}

var is_home_active: bool = false
var is_sleeping: bool = false
var _fade_layer: CanvasLayer
var _fade_rect: ColorRect
var _transitioning: bool = false


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_setup_fade_overlay()


func _process(delta: float) -> void:
	if not is_home_active or get_tree().paused:
		return
	var pet := get_active_pet()
	if pet.is_empty():
		return

	var changed := false
	if is_sleeping:
		var old_e: float = float(pet["energy"])
		pet["energy"] = minf(STAT_MAX, old_e + 6.5 * delta)
		if absf(pet["energy"] - old_e) > 0.001:
			changed = true
		if pet["energy"] >= 99.5:
			is_sleeping = false
			pet_reaction_requested.emit("happy", "Well rested and full of energy!")
			AudioManager.play_sfx("happy")
	else:
		# Gentle per-minute decay during active room time (never punishing)
		var dt_min := delta / 60.0
		for stat_key in DECAY_RATES.keys():
			var old_val: float = float(pet[stat_key])
			var new_val: float = maxf(STAT_MIN, old_val - float(DECAY_RATES[stat_key]) * dt_min)
			if absf(new_val - old_val) > 0.0001:
				pet[stat_key] = new_val
				changed = true

	if changed:
		stats_changed.emit(pet)


func _setup_fade_overlay() -> void:
	_fade_layer = CanvasLayer.new()
	_fade_layer.layer = 100
	add_child(_fade_layer)
	_fade_rect = ColorRect.new()
	_fade_rect.color = Color(1.0, 0.98, 0.94, 0.0)
	_fade_rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	_fade_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_fade_layer.add_child(_fade_rect)


func change_screen(scene_path: String) -> void:
	if _transitioning:
		return
	_transitioning = true
	get_tree().paused = false
	is_home_active = (scene_path.ends_with("PetHomeScreen.tscn"))
	if not is_home_active:
		is_sleeping = false

	_fade_rect.mouse_filter = Control.MOUSE_FILTER_STOP
	var tween := create_tween()
	tween.tween_property(_fade_rect, "color:a", 1.0, 0.16)
	await tween.finished

	var err := get_tree().change_scene_to_file(scene_path)
	if err != OK:
		push_error("GameManager: Failed to load scene %s (err=%d)" % [scene_path, err])

	var tween_in := create_tween()
	tween_in.tween_property(_fade_rect, "color:a", 0.0, 0.18)
	await tween_in.finished
	_fade_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_transitioning = false


func has_any_pet() -> bool:
	var pets: Dictionary = SaveManager.data.get("pets", {})
	return not pets.is_empty()


func get_active_pet_id() -> String:
	return str(SaveManager.data.get("active_pet_id", ""))


func get_active_pet() -> Dictionary:
	var pet_id := get_active_pet_id()
	var pets: Dictionary = SaveManager.data.get("pets", {})
	if pet_id != "" and pets.has(pet_id):
		return pets[pet_id]
	return {}


func adopt_pet(species: String, custom_name: String) -> Dictionary:
	if not CatalogData.PETS.has(species):
		return {}
	var clean_name := custom_name.strip_edges()
	if clean_name.is_empty():
		clean_name = CatalogData.PETS[species]["default_name"]
	clean_name = clean_name.substr(0, 16)

	var pets: Dictionary = SaveManager.data["pets"]
	if not pets.has(species):
		pets[species] = {
			"species": species,
			"custom_name": clean_name,
			"hunger": 82.0,
			"happiness": 86.0,
			"energy": 90.0,
			"cleanliness": 88.0,
			"equipped": {
				"hats": "",
				"glasses": "",
				"collars": "",
			},
		}
	else:
		pets[species]["custom_name"] = clean_name

	SaveManager.data["active_pet_id"] = species
	SaveManager.save_game()
	pet_changed.emit(species)
	stats_changed.emit(pets[species])
	return pets[species]


func get_coins() -> int:
	return int(SaveManager.data.get("coins", 0))


func add_coins(amount: int) -> void:
	if amount <= 0:
		return
	SaveManager.data["coins"] = get_coins() + amount
	coins_changed.emit(get_coins())
	SaveManager.save_game()


func feed_pet(food_id: String) -> bool:
	var pet := get_active_pet()
	var food := CatalogData.get_food(food_id)
	if pet.is_empty() or food.is_empty():
		return false

	is_sleeping = false
	pet["hunger"] = clampf(float(pet["hunger"]) + float(food["hunger"]), STAT_MIN, STAT_MAX)
	pet["happiness"] = clampf(float(pet["happiness"]) + float(food["happiness"]), STAT_MIN, STAT_MAX)
	pet["energy"] = clampf(float(pet["energy"]) + float(food["energy"]), STAT_MIN, STAT_MAX)

	AudioManager.play_sfx("drink" if bool(food["is_drink"]) else "eat")
	var msg := "Slurp! Refreshing!" if bool(food["is_drink"]) else "Yum! Delicious!"
	pet_reaction_requested.emit("happy", msg)
	stats_changed.emit(pet)
	SaveManager.save_game()
	return true


func give_water() -> void:
	feed_pet("water")


func apply_bath_scrub(amount: float) -> void:
	var pet := get_active_pet()
	if pet.is_empty():
		return
	is_sleeping = false
	pet["cleanliness"] = clampf(float(pet["cleanliness"]) + amount, STAT_MIN, STAT_MAX)
	pet["happiness"] = clampf(float(pet["happiness"]) + amount * 0.25, STAT_MIN, STAT_MAX)
	stats_changed.emit(pet)


func finish_bath() -> void:
	var pet := get_active_pet()
	if pet.is_empty():
		return
	pet["cleanliness"] = STAT_MAX
	pet["happiness"] = clampf(float(pet["happiness"]) + 10.0, STAT_MIN, STAT_MAX)
	AudioManager.play_sfx("happy")
	pet_reaction_requested.emit("happy", "Sparkling clean!")
	stats_changed.emit(pet)
	SaveManager.save_game()


func play_with_pet() -> void:
	var pet := get_active_pet()
	if pet.is_empty():
		return
	is_sleeping = false
	pet["happiness"] = clampf(float(pet["happiness"]) + 14.0, STAT_MIN, STAT_MAX)
	pet["energy"] = clampf(float(pet["energy"]) - 4.0, STAT_MIN, STAT_MAX)
	pet["hunger"] = clampf(float(pet["hunger"]) - 3.0, STAT_MIN, STAT_MAX)
	var species: String = str(pet["species"])
	AudioManager.play_sfx(CatalogData.PETS[species]["voice_sfx"])
	pet_reaction_requested.emit("excited", "Yay! That was so fun!")
	stats_changed.emit(pet)
	SaveManager.save_game()


func toggle_sleep() -> bool:
	var pet := get_active_pet()
	if pet.is_empty():
		return false
	is_sleeping = not is_sleeping
	if is_sleeping:
		AudioManager.play_sfx("sleep")
		pet_reaction_requested.emit("sleepy", "Sweet dreams...")
	else:
		AudioManager.play_sfx("ui_pop")
		pet_reaction_requested.emit("happy", "Good morning!")
	SaveManager.save_game()
	return is_sleeping


func is_item_owned(item_id: String) -> bool:
	var owned: Array = SaveManager.data.get("owned_items", [])
	return owned.has(item_id)


func is_item_equipped(item_id: String) -> bool:
	var item := CatalogData.get_shop_item(item_id)
	if item.is_empty():
		return false
	var cat: String = item["category"]
	if cat in ["toys", "beds", "decor"]:
		var room: Dictionary = SaveManager.data.get("room", {})
		return str(room.get(cat, "")) == item_id
	var pet := get_active_pet()
	if pet.is_empty():
		return false
	var eq: Dictionary = pet.get("equipped", {})
	return str(eq.get(cat, "")) == item_id


func buy_item(item_id: String) -> bool:
	var item := CatalogData.get_shop_item(item_id)
	if item.is_empty() or is_item_owned(item_id):
		return false
	var price: int = int(item["price"])
	if get_coins() < price:
		AudioManager.play_sfx("bonk")
		return false

	SaveManager.data["coins"] = get_coins() - price
	SaveManager.data["owned_items"].append(item_id)
	equip_item(item_id)
	coins_changed.emit(get_coins())
	AudioManager.play_sfx("coin")
	SaveManager.save_game()
	return true


func equip_item(item_id: String) -> bool:
	if not is_item_owned(item_id):
		return false
	var item := CatalogData.get_shop_item(item_id)
	if item.is_empty():
		return false
	var cat: String = item["category"]
	if cat in ["toys", "beds", "decor"]:
		SaveManager.data["room"][cat] = item_id
	else:
		var pet := get_active_pet()
		if pet.is_empty():
			return false
		pet["equipped"][cat] = item_id
	equipment_changed.emit()
	SaveManager.save_game()
	return true


func unequip_category(category: String) -> void:
	if category in ["toys", "beds", "decor"]:
		SaveManager.data["room"][category] = ""
	else:
		var pet := get_active_pet()
		if not pet.is_empty():
			pet["equipped"][category] = ""
	equipment_changed.emit()
	SaveManager.save_game()


func finish_minigame(game_id: String, score: int, coins_earned: int) -> bool:
	var scores: Dictionary = SaveManager.data.get("high_scores", {})
	var prev_best: int = int(scores.get(game_id, 0))
	var is_new_best := score > prev_best
	if is_new_best:
		scores[game_id] = score

	if coins_earned > 0:
		SaveManager.data["coins"] = get_coins() + coins_earned
		coins_changed.emit(get_coins())

	var pet := get_active_pet()
	if not pet.is_empty():
		pet["happiness"] = clampf(float(pet["happiness"]) + 12.0, STAT_MIN, STAT_MAX)
		pet["energy"] = clampf(float(pet["energy"]) - 6.0, STAT_MIN, STAT_MAX)
		pet["cleanliness"] = clampf(float(pet["cleanliness"]) - 4.0, STAT_MIN, STAT_MAX)
		stats_changed.emit(pet)

	SaveManager.save_game()
	return is_new_best


func get_pet_mood() -> String:
	var pet := get_active_pet()
	if pet.is_empty():
		return "normal"
	if is_sleeping:
		return "sleepy"
	if float(pet["cleanliness"]) < 35.0:
		return "dirty"
	if float(pet["hunger"]) < 35.0:
		return "hungry"
	if float(pet["energy"]) < 30.0:
		return "sleepy"
	if float(pet["happiness"]) >= 70.0:
		return "happy"
	return "normal"
