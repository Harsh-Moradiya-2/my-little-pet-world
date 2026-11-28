extends Node
## Static game catalog: starter pets, foods, drinks, and virtual-coin shop items.

const PETS := {
	"puppy": {
		"id": "puppy",
		"species_name": "Cute Puppy",
		"default_name": "Sunny",
		"tagline": "Playful, bouncy, and loves catching balls!",
		"accent": Color("#F7C588"),
		"voice_sfx": "pet_puppy",
	},
	"kitten": {
		"id": "kitten",
		"species_name": "Cute Kitten",
		"default_name": "Mochi",
		"tagline": "Sweet, curious, and loves cozy naps!",
		"accent": Color("#FFB5C5"),
		"voice_sfx": "pet_kitten",
	},
	"bunny": {
		"id": "bunny",
		"species_name": "Cute Bunny",
		"default_name": "Pip",
		"tagline": "Fluffy, cheerful, and super good at jumping!",
		"accent": Color("#C5B4E3"),
		"voice_sfx": "pet_bunny",
	},
}

const FOODS := [
	{
		"id": "kibble",
		"name": "Yummy Kibble",
		"description": "Wholesome crunchies for happy tummies!",
		"hunger": 24.0,
		"happiness": 6.0,
		"energy": 4.0,
		"is_drink": false,
		"icon": "res://assets/sprites/foods/food_kibble.svg",
	},
	{
		"id": "apple",
		"name": "Crisp Apple",
		"description": "Sweet and crunchy healthy fruit snack.",
		"hunger": 18.0,
		"happiness": 10.0,
		"energy": 6.0,
		"is_drink": false,
		"icon": "res://assets/sprites/foods/food_apple.svg",
	},
	{
		"id": "carrot",
		"name": "Garden Carrot",
		"description": "Bright orange snack full of vitamins!",
		"hunger": 20.0,
		"happiness": 8.0,
		"energy": 5.0,
		"is_drink": false,
		"icon": "res://assets/sprites/foods/food_carrot.svg",
	},
	{
		"id": "berry",
		"name": "Berry Bowl",
		"description": "Juicy pastel berries for extra smiles.",
		"hunger": 16.0,
		"happiness": 14.0,
		"energy": 6.0,
		"is_drink": false,
		"icon": "res://assets/sprites/foods/food_berry.svg",
	},
	{
		"id": "milk",
		"name": "Warm Milk",
		"description": "Cozy sip before a relaxing nap.",
		"hunger": 12.0,
		"happiness": 10.0,
		"energy": 12.0,
		"is_drink": true,
		"icon": "res://assets/sprites/foods/food_milk.svg",
	},
	{
		"id": "water",
		"name": "Fresh Water",
		"description": "Cool refreshing water to stay hydrated!",
		"hunger": 8.0,
		"happiness": 8.0,
		"energy": 10.0,
		"is_drink": true,
		"icon": "res://assets/sprites/foods/food_water.svg",
	},
]

const SHOP_CATEGORIES := [
	{"id": "hats", "label": "Hats"},
	{"id": "glasses", "label": "Glasses"},
	{"id": "collars", "label": "Collars"},
	{"id": "toys", "label": "Toys"},
	{"id": "beds", "label": "Beds"},
	{"id": "decor", "label": "Room Decor"},
]

const SHOP_ITEMS := [
	# Hats
	{"id": "hat_party", "name": "Party Hat", "category": "hats", "price": 35, "icon": "res://assets/sprites/accessories/hat_party.svg"},
	{"id": "hat_bow", "name": "Sweet Bow", "category": "hats", "price": 45, "icon": "res://assets/sprites/accessories/hat_bow.svg"},
	{"id": "hat_beanie", "name": "Cozy Beanie", "category": "hats", "price": 50, "icon": "res://assets/sprites/accessories/hat_beanie.svg"},
	{"id": "hat_crown", "name": "Star Crown", "category": "hats", "price": 75, "icon": "res://assets/sprites/accessories/hat_crown.svg"},
	# Glasses
	{"id": "glasses_round", "name": "Round Specs", "category": "glasses", "price": 40, "icon": "res://assets/sprites/accessories/glasses_round.svg"},
	{"id": "glasses_sun", "name": "Cool Shades", "category": "glasses", "price": 60, "icon": "res://assets/sprites/accessories/glasses_sun.svg"},
	{"id": "glasses_star", "name": "Star Glasses", "category": "glasses", "price": 75, "icon": "res://assets/sprites/accessories/glasses_star.svg"},
	# Collars
	{"id": "collar_bell", "name": "Bell Collar", "category": "collars", "price": 35, "icon": "res://assets/sprites/accessories/collar_bell.svg"},
	{"id": "collar_heart", "name": "Heart Collar", "category": "collars", "price": 50, "icon": "res://assets/sprites/accessories/collar_heart.svg"},
	{"id": "collar_scarf", "name": "Mint Scarf", "category": "collars", "price": 55, "icon": "res://assets/sprites/accessories/collar_scarf.svg"},
	# Toys
	{"id": "toy_ball", "name": "Bouncy Ball", "category": "toys", "price": 30, "icon": "res://assets/sprites/accessories/toy_ball.svg"},
	{"id": "toy_yarn", "name": "Purple Yarn", "category": "toys", "price": 40, "icon": "res://assets/sprites/accessories/toy_yarn.svg"},
	{"id": "toy_duck", "name": "Squeaky Duck", "category": "toys", "price": 50, "icon": "res://assets/sprites/accessories/toy_duck.svg"},
	# Beds
	{"id": "bed_cloud", "name": "Cloud Cushion", "category": "beds", "price": 70, "icon": "res://assets/sprites/accessories/bed_cloud.svg"},
	{"id": "bed_strawberry", "name": "Berry Bed", "category": "beds", "price": 85, "icon": "res://assets/sprites/accessories/bed_strawberry.svg"},
	{"id": "bed_star", "name": "Starlight Bed", "category": "beds", "price": 100, "icon": "res://assets/sprites/accessories/bed_star.svg"},
	# Room Decor
	{"id": "decor_plant", "name": "Sunny Plant", "category": "decor", "price": 45, "icon": "res://assets/sprites/rooms/decor_plant.svg"},
	{"id": "decor_lamp", "name": "Cozy Lamp", "category": "decor", "price": 65, "icon": "res://assets/sprites/rooms/decor_lamp.svg"},
	{"id": "decor_rainbow", "name": "Rainbow Art", "category": "decor", "price": 85, "icon": "res://assets/sprites/rooms/decor_rainbow.svg"},
]


func get_food(food_id: String) -> Dictionary:
	for food in FOODS:
		if food["id"] == food_id:
			return food
	return {}


func get_shop_item(item_id: String) -> Dictionary:
	for item in SHOP_ITEMS:
		if item["id"] == item_id:
			return item
	return {}


func get_items_by_category(category: String) -> Array:
	var result: Array = []
	for item in SHOP_ITEMS:
		if item["category"] == category:
			result.append(item)
	return result
