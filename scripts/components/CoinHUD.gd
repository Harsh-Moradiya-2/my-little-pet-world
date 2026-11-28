extends PanelContainer
class_name CoinHUD
## Displays current virtual coins and updates automatically.

@onready var amount_label: Label = $HBox/AmountLabel


func _ready() -> void:
	GameManager.coins_changed.connect(_on_coins_changed)
	_on_coins_changed(GameManager.get_coins())


func _on_coins_changed(new_coins: int) -> void:
	amount_label.text = str(new_coins)
