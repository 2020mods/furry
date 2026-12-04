extends Node2D

@export var level_number: int = 1
@export var pit_y: float = 950.0
@export var bg_top_color: Color = Color(0.11, 0.06, 0.1)
@export var bg_bottom_color: Color = Color(0.05, 0.03, 0.06)

var _level_finished: bool = false
var _splat_tex: Texture2D = preload("res://assets/sprites/splat.png")
var _splats: Array[Sprite2D] = []
const MAX_SPLATS := 140

@onready var player: CharacterBody2D = $Player
@onready var camera: Camera2D = $Camera2D
@onready var hud: CanvasLayer = $HUD
@onready var roxana_goal: Area2D = $RoxanaGoal
@onready var splat_layer: Node2D = $SplatLayer


func _ready() -> void:
	GameState.current_level = level_number
	GameState.level_deaths = 0
	GameState.level_time = 0.0

	hud.update_info(level_number)
	hud.restart_requested.connect(_on_restart_requested)

	player.died.connect(_on_player_died)
	roxana_goal.goal_reached.connect(_on_goal_reached)

	if camera.has_method("set_target"):
		camera.set_target(player)


func _process(delta: float) -> void:
	if _level_finished or get_tree().paused:
		return
	GameState.level_time += delta
	if not player.is_dead and player.global_position.y > pit_y:
		player.die()


func _on_player_died(death_pos: Vector2) -> void:
	if camera.has_method("shake"):
		camera.shake(11.0)
	_spawn_splat_decals(death_pos)


func _spawn_splat_decals(pos: Vector2) -> void:
	if splat_layer == null:
		return
	var space := get_world_2d().direct_space_state
	var dirs := [
		Vector2(0, 1), Vector2(1, 0), Vector2(-1, 0), Vector2(0, -1),
		Vector2(0.7, 0.7), Vector2(-0.7, 0.7), Vector2(0.7, -0.7), Vector2(-0.7, -0.7)
	]
	for d in dirs:
		var query := PhysicsRayQueryParameters2D.create(pos, pos + d * 48.0, 1)
		var hit := space.intersect_ray(query)
		if hit:
			var s := Sprite2D.new()
			s.texture = _splat_tex
			s.global_position = hit["position"]
			s.rotation = randf() * TAU
			var sc := randf_range(0.55, 1.15)
			s.scale = Vector2(sc, sc)
			s.modulate = Color(0.95, 0.15, 0.25, 0.85)
			splat_layer.add_child(s)
			_splats.append(s)
			if _splats.size() > MAX_SPLATS:
				var oldest := _splats.pop_front()
				if is_instance_valid(oldest):
					oldest.queue_free()


func _on_goal_reached(is_final_level: bool) -> void:
	if _level_finished:
		return
	_level_finished = true
	GameState.complete_current_level()
	if is_final_level:
		get_tree().change_scene_to_file("res://scenes/VictoryScreen.tscn")
	else:
		hud.show_level_clear(level_number)


func _on_restart_requested() -> void:
	GameState.start_level(level_number)
