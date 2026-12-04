extends Camera2D

@export var target_path: NodePath
@export var follow_speed: float = 9.0
@export var lookahead_x: float = 70.0

var _target: Node2D
var _shake_strength: float = 0.0
var _shake_decay: float = 28.0


func _ready() -> void:
	if target_path != NodePath():
		_target = get_node_or_null(target_path) as Node2D
	if _target:
		global_position = _target.global_position


func set_target(node: Node2D) -> void:
	_target = node
	if _target:
		global_position = _target.global_position


func shake(amount: float = 10.0) -> void:
	_shake_strength = maxf(_shake_strength, amount)


func _process(delta: float) -> void:
	if _target and is_instance_valid(_target):
		var desired := _target.global_position + Vector2(0, -36)
		if _target is CharacterBody2D:
			var vx := (_target as CharacterBody2D).velocity.x
			desired.x += clampf(vx / 450.0, -1.0, 1.0) * lookahead_x
		global_position = global_position.lerp(desired, minf(1.0, delta * follow_speed))

	if _shake_strength > 0.05:
		offset = Vector2(
			randf_range(-_shake_strength, _shake_strength),
			randf_range(-_shake_strength, _shake_strength)
		)
		_shake_strength = maxf(0.0, _shake_strength - _shake_decay * delta)
	else:
		offset = Vector2.ZERO
