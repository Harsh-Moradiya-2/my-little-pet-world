extends CanvasLayer
class_name MiniGameResult
## Reusable end-of-round celebration popup for all three mini-games.

signal play_again_pressed
signal hub_pressed
signal home_pressed

@onready var title_label: Label = $Center/Panel/VBox/TitleLabel
@onready var score_label: Label = $Center/Panel/VBox/ScoreLabel
@onready var best_label: Label = $Center/Panel/VBox/BestLabel
@onready var coins_label: Label = $Center/Panel/VBox/CoinsRow/CoinsLabel


func _ready() -> void:
	visible = false


func show_results(game_title: String, score: int, best_score: int, coins_earned: int, is_new_best: bool) -> void:
	title_label.text = "%s Complete!" % game_title
	score_label.text = "Score: %d" % score
	best_label.text = ("NEW BEST! %d" % best_score) if is_new_best else ("Best Score: %d" % best_score)
	coins_label.text = "+%d Coins Earned!" % coins_earned
	visible = true
	AudioManager.play_sfx("happy")


func _on_play_again_pressed() -> void:
	AudioManager.play_sfx("ui_pop")
	visible = false
	play_again_pressed.emit()


func _on_hub_pressed() -> void:
	AudioManager.play_sfx("ui_pop")
	visible = false
	hub_pressed.emit()


func _on_home_pressed() -> void:
	AudioManager.play_sfx("ui_back")
	visible = false
	home_pressed.emit()
