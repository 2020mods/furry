extends CanvasLayer

signal restart_requested

@onready var level_label: Label = $TopBar/HBox/InfoBox/VBox/LevelLabel
@onready var timer_label: Label = $TopBar/HBox/InfoBox/VBox/StatsRow/TimerLabel
@onready var death_label: Label = $TopBar/HBox/InfoBox/VBox/StatsRow/DeathLabel
@onready var heart_label: Label = $TopBar/HBox/InfoBox/VBox/StatsRow/HeartLabel

@onready var touch_controls: Control = $TouchControls
@onready var sprint_btn: TouchScreenButton = $TouchControls/RightPad/SprintBtn

@onready var pause_panel: Control = $PausePanel
@onready var auto_sprint_btn: Button = $PausePanel/Center/Card/VBox/AutoSprintBtn
@onready var touch_toggle_btn: Button = $PausePanel/Center/Card/VBox/TouchToggleBtn

@onready var clear_panel: Control = $LevelClearPanel
@onready var clear_subtitle: Label = $LevelClearPanel/Center/Card/VBox/SubtitleLabel
@onready var clear_stats: Label = $LevelClearPanel/Center/Card/VBox/StatsLabel


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	pause_panel.visible = false
	clear_panel.visible = false
	_sync_settings_ui()
	update_info(GameState.current_level)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("pause") and not clear_panel.visible:
		toggle_pause()
	elif event.is_action_pressed("restart") and not clear_panel.visible and not pause_panel.visible:
		restart_requested.emit()


func update_info(level_num: int) -> void:
	var idx := clampi(level_num - 1, 0, GameState.TOTAL_LEVELS - 1)
	level_label.text = GameState.LEVEL_NAMES[idx]
	_update_heart_text(idx)


func _process(_delta: float) -> void:
	timer_label.text = "⏱ " + GameState.format_time(GameState.level_time)
	death_label.text = "💀 %d" % GameState.level_deaths
	_update_heart_text(GameState.current_level - 1)


func _update_heart_text(idx: int) -> void:
	if GameState.hearts_collected[idx]:
		heart_label.text = "♥ Сердце: собрано"
		heart_label.add_theme_color_override("font_color", Color(1.0, 0.45, 0.72))
	else:
		heart_label.text = "♡ Сердце: нет"
		heart_label.add_theme_color_override("font_color", Color(0.75, 0.72, 0.8))


func toggle_pause() -> void:
	var paused := not get_tree().paused
	get_tree().paused = paused
	pause_panel.visible = paused
	_sync_settings_ui()


func show_level_clear(level_num: int) -> void:
	get_tree().paused = true
	clear_panel.visible = true
	var idx := clampi(level_num - 1, 0, GameState.TOTAL_LEVELS - 1)
	if level_num == 1:
		clear_subtitle.text = "Ты добрался до Роксаны, но тёмная ловушка утащила её в лес!"
	elif level_num == 2:
		clear_subtitle.text = "Почти успел! Роксану унесли в последнюю цитадель!"
	else:
		clear_subtitle.text = "Уровень пройден!"
	var heart_str := "Собрано ♥" if GameState.hearts_collected[idx] else "Пропущено ♡"
	clear_stats.text = "Время: %s   |   Смерти: %d   |   Сердце: %s" % [
		GameState.format_time(GameState.level_time),
		GameState.level_deaths,
		heart_str
	]


func _sync_settings_ui() -> void:
	touch_controls.visible = GameState.show_touch_controls
	sprint_btn.visible = not GameState.auto_sprint
	$TouchControls/RightPad/SprintLabel.visible = not GameState.auto_sprint
	auto_sprint_btn.text = "Авто-ускорение: " + ("ВКЛ" if GameState.auto_sprint else "ВЫКЛ")
	touch_toggle_btn.text = "Кнопки на экране: " + ("ВКЛ" if GameState.show_touch_controls else "ВЫКЛ")


func _on_pause_btn_pressed() -> void:
	toggle_pause()


func _on_restart_btn_pressed() -> void:
	if pause_panel.visible:
		get_tree().paused = false
		pause_panel.visible = false
	restart_requested.emit()


func _on_resume_btn_pressed() -> void:
	toggle_pause()


func _on_auto_sprint_btn_pressed() -> void:
	GameState.auto_sprint = not GameState.auto_sprint
	GameState.save_progress()
	_sync_settings_ui()


func _on_touch_toggle_btn_pressed() -> void:
	GameState.show_touch_controls = not GameState.show_touch_controls
	GameState.save_progress()
	_sync_settings_ui()


func _on_menu_btn_pressed() -> void:
	get_tree().paused = false
	get_tree().change_scene_to_file("res://scenes/MainMenu.tscn")


func _on_next_level_btn_pressed() -> void:
	GameState.start_level(GameState.current_level + 1)


func _on_replay_level_btn_pressed() -> void:
	GameState.start_level(GameState.current_level)
