extends Control

@onready var level_select_panel: Control = $LevelSelectPanel
@onready var level_buttons: Array[Button] = [
	$LevelSelectPanel/Center/Card/VBox/Level1Btn,
	$LevelSelectPanel/Center/Card/VBox/Level2Btn,
	$LevelSelectPanel/Center/Card/VBox/Level3Btn,
]
@onready var stats_label: Label = $MainBox/Center/Card/VBox/ProgressLabel
@onready var chudjak_art: TextureRect = $ChudjakArt
@onready var roxana_art: TextureRect = $RoxanaArt

var _t: float = 0.0


func _ready() -> void:
	get_tree().paused = false
	level_select_panel.visible = false
	_refresh_stats()


func _process(delta: float) -> void:
	_t += delta * 2.5
	chudjak_art.position.y = 210.0 + sin(_t) * 6.0
	roxana_art.position.y = 180.0 + sin(_t + 1.4) * 7.0


func _refresh_stats() -> void:
	var cleared := 0
	for c in GameState.level_cleared:
		if c:
			cleared += 1
	stats_label.text = "Пройдено уровней: %d / 3   |   Сердца: %d / 3" % [
		cleared,
		GameState.get_hearts_count()
	]
	for i in range(3):
		var time_str := "—"
		if GameState.level_best_times[i] > 0.0:
			time_str = GameState.format_time(GameState.level_best_times[i])
		var heart_str := "♥" if GameState.hearts_collected[i] else "♡"
		var check_str := "✓ " if GameState.level_cleared[i] else ""
		level_buttons[i].text = "%s%s  [%s]  %s" % [
			check_str,
			GameState.LEVEL_NAMES[i],
			time_str,
			heart_str
		]


func _on_play_btn_pressed() -> void:
	GameState.start_new_run()


func _on_levels_btn_pressed() -> void:
	_refresh_stats()
	level_select_panel.visible = true


func _on_close_levels_pressed() -> void:
	level_select_panel.visible = false


func _on_level_1_pressed() -> void:
	GameState.start_level(1)


func _on_level_2_pressed() -> void:
	GameState.start_level(2)


func _on_level_3_pressed() -> void:
	GameState.start_level(3)


func _on_reset_btn_pressed() -> void:
	GameState.reset_progress()
	_refresh_stats()
