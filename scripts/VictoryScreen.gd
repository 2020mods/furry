extends Control

@onready var stats_label: Label = $Center/Card/VBox/StatsLabel
@onready var quote_label: Label = $Center/Card/VBox/QuoteLabel
@onready var chudjak_art: TextureRect = $Center/Card/VBox/DuoRow/Chudjak
@onready var roxana_art: TextureRect = $Center/Card/VBox/DuoRow/Roxana

var _t: float = 0.0


func _ready() -> void:
	get_tree().paused = false
	var hearts := GameState.get_hearts_count()
	stats_label.text = "Общее время забега: %s\nВсего смертей Чуджака: %d\nСобрано сердец: %d / 3" % [
		GameState.format_time(GameState.total_time),
		GameState.total_deaths,
		hearts
	]
	if hearts == 3:
		quote_label.text = "«Идеальное спасение! Все сердца собраны — теперь точно что-то произошло!»"
	elif GameState.total_deaths == 0:
		quote_label.text = "«НОЛЬ СМЕРТЕЙ?! Настоящий мастер Super Meat Boy!»"
	else:
		quote_label.text = "«Роксана в безопасности. Чуджак прошёл через все пилы и шипы!»"


func _process(delta: float) -> void:
	_t += delta * 3.0
	chudjak_art.pivot_offset = chudjak_art.size * 0.5
	roxana_art.pivot_offset = roxana_art.size * 0.5
	chudjak_art.rotation = sin(_t) * 0.05
	roxana_art.rotation = -sin(_t) * 0.05


func _on_replay_btn_pressed() -> void:
	GameState.start_new_run()


func _on_menu_btn_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/MainMenu.tscn")
