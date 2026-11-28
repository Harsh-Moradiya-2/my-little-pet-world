extends PanelContainer
class_name StatBar
## Rounded pastel stat bar with friendly color feedback.

@export var stat_title: String = "Hunger"
@export var bar_color: Color = Color("#6EE7B7")

@onready var title_label: Label = $VBox/TopRow/TitleLabel
@onready var value_label: Label = $VBox/TopRow/ValueLabel
@onready var progress_bar: ProgressBar = $VBox/ProgressBar

var _fill_style: StyleBoxFlat


func _ready() -> void:
	title_label.text = stat_title
	_fill_style = StyleBoxFlat.new()
	_fill_style.bg_color = bar_color
	_fill_style.set_corner_radius_all(10)
	progress_bar.add_theme_stylebox_override("fill", _fill_style)


func set_stat_value(val: float) -> void:
	var clamped := clampf(val, 0.0, 100.0)
	progress_bar.value = clamped
	value_label.text = "%d%%" % roundi(clamped)
	if _fill_style:
		if clamped < 30.0:
			_fill_style.bg_color = Color("#FF8FA3")
		elif clamped < 55.0:
			_fill_style.bg_color = Color("#FFD166")
		else:
			_fill_style.bg_color = bar_color
