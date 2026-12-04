extends Node

const SAVE_PATH := "user://chudjak_roxana_save.cfg"
const TOTAL_LEVELS := 3

const LEVEL_NAMES := [
	"Уровень 1: Завод Отчаяния",
	"Уровень 2: Тёмный Лес Небытия",
	"Уровень 3: Цитадель Роксаны",
]

const LEVEL_SCENES := [
	"res://scenes/levels/Level1.tscn",
	"res://scenes/levels/Level2.tscn",
	"res://scenes/levels/Level3.tscn",
]

var current_level: int = 1
var max_unlocked_level: int = 1

var total_deaths: int = 0
var level_deaths: int = 0
var total_time: float = 0.0
var level_time: float = 0.0

var hearts_collected: Array[bool] = [false, false, false]
var level_cleared: Array[bool] = [false, false, false]
var level_best_times: Array[float] = [0.0, 0.0, 0.0]

var auto_sprint: bool = false
var show_touch_controls: bool = true

var _sfx_players: Array[AudioStreamPlayer] = []
var _sfx_index: int = 0

var sfx_jump: AudioStream = preload("res://assets/audio/jump.wav")
var sfx_wall_jump: AudioStream = preload("res://assets/audio/wall_jump.wav")
var sfx_bounce: AudioStream = preload("res://assets/audio/bounce.wav")
var sfx_splat: AudioStream = preload("res://assets/audio/splat.wav")
var sfx_collect: AudioStream = preload("res://assets/audio/collect.wav")
var sfx_level_clear: AudioStream = preload("res://assets/audio/level_clear.wav")
var sfx_victory: AudioStream = preload("res://assets/audio/victory.wav")


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	for i in range(8):
		var p := AudioStreamPlayer.new()
		p.bus = "Master"
		add_child(p)
		_sfx_players.append(p)
	load_progress()


func play_sfx(stream: AudioStream, pitch_variance: float = 0.06, volume_db: float = -2.0) -> void:
	if stream == null or _sfx_players.is_empty():
		return
	var p := _sfx_players[_sfx_index]
	_sfx_index = (_sfx_index + 1) % _sfx_players.size()
	p.stream = stream
	p.volume_db = volume_db
	p.pitch_scale = randf_range(1.0 - pitch_variance, 1.0 + pitch_variance)
	p.play()


func start_new_run() -> void:
	total_deaths = 0
	total_time = 0.0
	start_level(1)


func start_level(level_num: int) -> void:
	current_level = clampi(level_num, 1, TOTAL_LEVELS)
	level_deaths = 0
	level_time = 0.0
	get_tree().paused = false
	get_tree().change_scene_to_file(LEVEL_SCENES[current_level - 1])


func record_death() -> void:
	level_deaths += 1
	total_deaths += 1


func complete_current_level() -> void:
	var idx := current_level - 1
	level_cleared[idx] = true
	if level_best_times[idx] <= 0.0 or level_time < level_best_times[idx]:
		level_best_times[idx] = level_time
	total_time += level_time
	if current_level < TOTAL_LEVELS and max_unlocked_level < current_level + 1:
		max_unlocked_level = current_level + 1
	save_progress()


func collect_heart(level_num: int) -> void:
	var idx := clampi(level_num - 1, 0, TOTAL_LEVELS - 1)
	if not hearts_collected[idx]:
		hearts_collected[idx] = true
		save_progress()


func get_hearts_count() -> int:
	var c := 0
	for h in hearts_collected:
		if h:
			c += 1
	return c


func format_time(t: float) -> String:
	var mins := int(t) / 60
	var secs := int(t) % 60
	var tenths := int((t - floor(t)) * 10.0)
	return "%02d:%02d.%d" % [mins, secs, tenths]


func save_progress() -> void:
	var cfg := ConfigFile.new()
	cfg.set_value("progress", "max_unlocked", max_unlocked_level)
	cfg.set_value("settings", "auto_sprint", auto_sprint)
	cfg.set_value("settings", "show_touch_controls", show_touch_controls)
	for i in range(TOTAL_LEVELS):
		cfg.set_value("levels", "cleared_%d" % i, level_cleared[i])
		cfg.set_value("levels", "best_time_%d" % i, level_best_times[i])
		cfg.set_value("levels", "heart_%d" % i, hearts_collected[i])
	cfg.save(SAVE_PATH)


func load_progress() -> void:
	var cfg := ConfigFile.new()
	if cfg.load(SAVE_PATH) != OK:
		return
	max_unlocked_level = cfg.get_value("progress", "max_unlocked", 1)
	auto_sprint = cfg.get_value("settings", "auto_sprint", false)
	show_touch_controls = cfg.get_value("settings", "show_touch_controls", true)
	for i in range(TOTAL_LEVELS):
		level_cleared[i] = cfg.get_value("levels", "cleared_%d" % i, false)
		level_best_times[i] = cfg.get_value("levels", "best_time_%d" % i, 0.0)
		hearts_collected[i] = cfg.get_value("levels", "heart_%d" % i, false)


func reset_progress() -> void:
	max_unlocked_level = 1
	total_deaths = 0
	total_time = 0.0
	hearts_collected = [false, false, false]
	level_cleared = [false, false, false]
	level_best_times = [0.0, 0.0, 0.0]
	save_progress()
