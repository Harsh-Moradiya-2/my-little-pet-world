extends Control
## Mini-Games Hub listing Ball Catch, Jump Challenge, and Food Catch with high scores.

@onready var ball_best: Label = $Layout/VBox/CardsRow/BallCard/VBox/BestLabel
@onready var jump_best: Label = $Layout/VBox/CardsRow/JumpCard/VBox/BestLabel
@onready var food_best: Label = $Layout/VBox/CardsRow/FoodCard/VBox/BestLabel


func _ready() -> void:
	AudioManager.play_bgm("cozy")
	var scores: Dictionary = SaveManager.data.get("high_scores", {})
	ball_best.text = "Best Score: %d" % int(scores.get("ball_catch", 0))
	jump_best.text = "Best Score: %d" % int(scores.get("jump_challenge", 0))
	food_best.text = "Best Score: %d" % int(scores.get("food_catch", 0))


func _on_play_ball_pressed() -> void:
	AudioManager.play_sfx("ui_pop")
	GameManager.change_screen("res://scenes/minigames/BallCatchGame.tscn")


func _on_play_jump_pressed() -> void:
	AudioManager.play_sfx("ui_pop")
	GameManager.change_screen("res://scenes/minigames/JumpChallengeGame.tscn")


func _on_play_food_pressed() -> void:
	AudioManager.play_sfx("ui_pop")
	GameManager.change_screen("res://scenes/minigames/FoodCatchGame.tscn")


func _on_back_button_pressed() -> void:
	AudioManager.play_sfx("ui_back")
	GameManager.change_screen("res://scenes/screens/PetHomeScreen.tscn")
